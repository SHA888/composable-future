import Research.R02B.Harness
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS-H (R-LTS with an event log, design §7.5): history-aware
framework.

A configuration wraps an R-LTS configuration `(q, m)` together with an event log (the events
admitted so far, in order) and a status log (the status sequence `Stat(h)`, of length `|h| + 1`).
A step is the R-LTS step, lifted: the core step is taken unchanged and, when it succeeds, the
event and the reached status are appended to the logs. Guards are those of the underlying
`LTS.Machine`; they receive only `(q, m, e)` and therefore cannot read the log. The observation
is the R-LTS observation of the core.

This module is scenario-independent: everything is parameterized over the event type `Ev`, the
status type `St` and the memory type `Mem`. It provides
* `Config`, the logged configuration, with `init`, `step`, `observe` and `toRep` building the
  shared harness interface `CFR02B.Rep` from an `LTS.Machine`;
* history helpers over the event log (occurrences, counts, first and last positions within a
  class of events) and an indexed view of the logged transitions;
* fact builders for the M6 fact vocabulary, computed from the log;
* `explain`, which takes the verdict from the step function and a scenario-supplied witness for
  the history conjunct, and `profile`, which assembles the history-aware profile.
-/

namespace CFR02B.P2.LTSH

open CFR02B.HP (Verdict Fact Profile)

/-! ### Logged configuration -/

/-- R-LTS-H configuration: the R-LTS core configuration plus the event log and the status log.
Invariant (maintained by `init` and `step`): `statuses.length = events.length + 1`, `statuses`
ends with the observed status, and `statuses[i]` is the status before `events[i]`. -/
structure Config (Ev St Mem : Type) where
  core : LTS.Config St Mem
  events : List Ev
  statuses : List St

namespace Config

variable {Ev St Mem : Type}

/-- The observed status: the R-LTS observation of the core. -/
def observe (c : Config Ev St Mem) : St :=
  LTS.observe c.core

end Config

variable {Ev St Mem : Type}

/-- Initial configuration: the R-LTS initial configuration, an empty event log and the status
log `[q₀]`. -/
def init (M : LTS.Machine Ev St Mem) : Config Ev St Mem where
  core := M.init
  events := []
  statuses := [M.q₀]

/-- The R-LTS step, lifted: take the core step (whose guard sees only `(q, m, e)`) and, if it
succeeds, append the event to the event log and the reached status to the status log. -/
def step (M : LTS.Machine Ev St Mem) (c : Config Ev St Mem) (e : Ev) :
    Option (Config Ev St Mem) :=
  (M.step c.core e).map fun core' =>
    { core := core'
      events := c.events ++ [e]
      statuses := c.statuses ++ [LTS.observe core'] }

/-- The shared harness interface for the logged machine (`init`, `step`, `observe`). -/
def toRep (M : LTS.Machine Ev St Mem) : CFR02B.Rep Ev St (Config Ev St Mem) where
  init := init M
  step := step M
  observe := Config.observe

/-! ### History helpers over the event log

All positions index the logged history from 0. A class of events is given as a list `S`, the
same form the fact vocabulary uses. Absent cases follow the corpus conventions (§1.4): counts
are `0`, first/last positions are `none`. -/

section History

variable [DecidableEq Ev]

/-- The event at position `i`, if any. -/
def eventAt (h : List Ev) (i : Nat) : Option Ev :=
  h[i]?

/-- Whether position `i` holds an event of the class `S`. -/
def inClassAt (S : List Ev) (h : List Ev) (i : Nat) : Bool :=
  match eventAt h i with
  | some e => S.contains e
  | none => false

/-- Ascending positions within the half-open range `[a, b)` (clipped to `h`) whose event lies
in the class `S`. -/
def positionsInRange (S : List Ev) (a b : Nat) (h : List Ev) : List Nat :=
  ((List.range (min b h.length)).filter fun i => decide (a ≤ i)).filter (inClassAt S h)

/-- Ascending positions of all events of the class `S`. -/
def positionsIn (S : List Ev) (h : List Ev) : List Nat :=
  positionsInRange S 0 h.length h

/-- Ascending positions of the event `e`. -/
def positionsOf (e : Ev) (h : List Ev) : List Nat :=
  positionsIn [e] h

/-- Whether `e` occurs in `h` (`e ∈ h`). -/
def occurs (e : Ev) (h : List Ev) : Bool :=
  h.contains e

/-- Number of positions in `[a, b)` holding `e`. -/
def countInRange (e : Ev) (a b : Nat) (h : List Ev) : Nat :=
  (positionsInRange [e] a b h).length

/-- Number of occurrences of `e` (`#e(h)`; `0` when absent). -/
def count (e : Ev) (h : List Ev) : Nat :=
  countInRange e 0 h.length h

/-- Least position holding an event of `S` (`first_S`); `none` when absent. -/
def firstIn (S : List Ev) (h : List Ev) : Option Nat :=
  (positionsIn S h).head?

/-- Greatest position holding an event of `S` (`last_S`); `none` when absent. -/
def lastIn (S : List Ev) (h : List Ev) : Option Nat :=
  (positionsIn S h).getLast?

/-- The earliest event of `S` together with its position; `none` when absent. -/
def firstEventIn (S : List Ev) (h : List Ev) : Option (Ev × Nat) :=
  (firstIn S h).bind fun i => (eventAt h i).map fun e => (e, i)

/-- The most recent event of `S` together with its position; `none` when absent. -/
def lastEventIn (S : List Ev) (h : List Ev) : Option (Ev × Nat) :=
  (lastIn S h).bind fun i => (eventAt h i).map fun e => (e, i)

end History

/-! ### Logged transitions

The event log and the status log together record every admitted transition: the `i`-th
transition leaves `statuses[i]` by `events[i]` and reaches `statuses[i+1]`. -/

/-- One logged transition with its position in the history. -/
structure Transition (Ev St : Type) where
  pos : Nat
  src : St
  ev : Ev
  dst : St
  deriving Repr

/-- The logged transitions, in history order. -/
def Config.transitions (c : Config Ev St Mem) : List (Transition Ev St) :=
  go 0 c.events c.statuses
where
  go : Nat → List Ev → List St → List (Transition Ev St)
    | i, e :: es, q :: q' :: qs => ⟨i, q, e, q'⟩ :: go (i + 1) es (q' :: qs)
    | _, _, _ => []

/-! ### Fact builders (corpus §8.1)

Each builder computes its parameters from the logged history `h`, so every fact it returns is
true of `h` by construction. -/

section Facts

variable [DecidableEq Ev]

/-- `STATUS(q)` for the observed status of `c`. -/
def statusFact (c : Config Ev St Mem) : Fact Ev St :=
  .STATUS c.observe

/-- `ABS(S, a, |h|)`: no event of `S` from position `a` on. Only meaningful when true; callers
check absence first (e.g. with `positionsInRange`). -/
def absFrom (S : List Ev) (a : Nat) (h : List Ev) : Fact Ev St :=
  .ABS S a h.length

/-- `ABS(S) = ABS(S, 0, |h|)`. -/
def absAll (S : List Ev) (h : List Ev) : Fact Ev St :=
  absFrom S 0 h

/-- `CNT(e, n, a, b)` with `n` the actual number of occurrences of `e` in `[a, b)`. -/
def cntRange (e : Ev) (a b : Nat) (h : List Ev) : Fact Ev St :=
  .CNT e (countInRange e a b h) a b

/-- `CNT(e, n, a, |h|)` with the actual count from position `a` on. -/
def cntFrom (e : Ev) (a : Nat) (h : List Ev) : Fact Ev St :=
  cntRange e a h.length h

/-- `CNT(e, n)` over the whole history, with `n = #e(h)`. -/
def cntAll (e : Ev) (h : List Ev) : Fact Ev St :=
  cntFrom e 0 h

/-- `OCC(e, i)` for every occurrence of an event `e` of `S` (empty when absent). -/
def occFacts (S : List Ev) (h : List Ev) : List (Fact Ev St) :=
  (positionsIn S h).filterMap fun i => (eventAt h i).map fun e => .OCC e i

/-- Recency witness for the class `S`: `{LAST(S, i), OCC(h_i, i)}` for the most recent event of
`S`, or `{ABS(S)}` when no event of `S` has occurred. -/
def lastWitness (S : List Ev) (h : List Ev) : List (Fact Ev St) :=
  match lastEventIn S h with
  | some (e, i) => [.LAST S i, .OCC e i]
  | none => [absAll S h]

end Facts

/-! ### Explanations and the history-aware profile -/

/-- A scenario's witness for the history conjunct of `e` at a structurally admissible
configuration: a list of facts about the logged history (empty where no history conjunct
applies). -/
abbrev Witness (Ev St Mem : Type) := Config Ev St Mem → Ev → List (Fact Ev St)

/-- The trivial witness, for scenarios whose history conjunct is `true`. -/
def Witness.none : Witness Ev St Mem :=
  fun _ _ => []

/-- `explain(c, e)`. The verdict is read off the lifted step (so it agrees with the harness's
`enabled` by construction). If the structural conjunct fails, the fact set is
`{STATUS(obs(h))}`; otherwise it is the scenario's witness for the history conjunct. -/
def explain (M : LTS.Machine Ev St Mem) (witness : Witness Ev St Mem)
    (c : Config Ev St Mem) (e : Ev) : Verdict × List (Fact Ev St) :=
  let verdict := if (step M c e).isSome then Verdict.ENABLED else Verdict.DISABLED
  match M.st c.observe e with
  | none => (verdict, [statusFact c])
  | some _ => (verdict, witness c e)

/-- The history-aware profile of the logged machine: QH-a is the event log, QH-b the status
log, QH-c the scenario query, and M6 `explain` with the scenario witness. -/
def profile {QC : Type} (M : LTS.Machine Ev St Mem) (queryC : Config Ev St Mem → QC)
    (witness : Witness Ev St Mem) : Profile Ev St (Config Ev St Mem) QC where
  events := Config.events
  statuses := Config.statuses
  queryC := queryC
  explain := explain M witness

end CFR02B.P2.LTSH
