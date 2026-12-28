import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B P2, representation R-LTS (idiomatic state-augmented LTS, design §7.4): core framework.

A configuration is a pair `(q, m)` of an observed status `q` and a model-specific memory record
`m`. A step is `step((q, m), e) = some (st(q, e), upd(m, e))` when `st(q, e)` is defined and
`guard(q, m, e)` holds, and `none` otherwise; the observation is `fst`. There is no event log.

This module is scenario-independent: everything is parameterized over the event type `Ev`, the
status type `St` and the memory type `Mem`. It provides
* `Machine`, the ingredients of a state-augmented LTS, and `Machine.toRep`, which builds the
  shared harness interface `CFR02B.Rep` from them;
* `Machine.structural`, the memoryless machine for scenarios whose history conjunct is `true`;
* reusable memory sub-machines (`Flag`, `Toggle`, `Counter`) used as named fields of a
  scenario's memory record, each with its own update on events;
* `EvClass`, event classifiers used to drive those sub-machines.
-/

namespace CFR02B.P2.LTS

/-! ### Event classes -/

/-- An event classifier: the class of events that triggers some memory update. -/
abbrev EvClass (Ev : Type) := Ev → Bool

namespace EvClass

variable {Ev : Type}

/-- The class consisting of exactly the listed events. -/
def ofList [DecidableEq Ev] (es : List Ev) : EvClass Ev :=
  fun e => es.contains e

/-- The class consisting of a single event. -/
def just [DecidableEq Ev] (a : Ev) : EvClass Ev :=
  fun e => decide (e = a)

/-- The empty class (no event triggers the update). -/
def empty : EvClass Ev :=
  fun _ => false

end EvClass

/-! ### The state-augmented LTS -/

/-- The ingredients of an R-LTS model of a scenario:
* `q₀` and `st` are the model's own encoding of the initial status and the partial structural
  status function `st : Q × Σ ⇀ Q`;
* `m₀` is the initial memory;
* `guard q m e` is the model's admissibility condition beyond structure (default: `true`);
* `upd m e` is the memory update performed by an admitted step (default: identity). -/
structure Machine (Ev St Mem : Type) where
  q₀ : St
  m₀ : Mem
  st : St → Ev → Option St
  guard : St → Mem → Ev → Bool := fun _ _ _ => true
  upd : Mem → Ev → Mem := fun m _ => m

/-- R-LTS configuration: observed status together with the memory record (`Config = Q × M`). -/
abbrev Config (St Mem : Type) := St × Mem

/-- Observation: the status component of a configuration (`observe = fst`). -/
def observe {St Mem : Type} : Config St Mem → St :=
  Prod.fst

namespace Machine

variable {Ev St Mem : Type} (M : Machine Ev St Mem)

/-- Initial configuration `(q₀, m₀)`. -/
def init : Config St Mem :=
  (M.q₀, M.m₀)

/-- One step: follow the structural edge and update memory if the guard holds; otherwise `none`. -/
def step : Config St Mem → Ev → Option (Config St Mem)
  | (q, m), e =>
    match M.st q e with
    | some q' => if M.guard q m e then some (q', M.upd m e) else none
    | none => none

/-- The shared harness interface for this machine (`init`, `step`, `observe`). -/
def toRep : CFR02B.Rep Ev St (Config St Mem) where
  init := M.init
  step := M.step
  observe := observe

/-- The memoryless machine for a scenario whose history conjunct is `true`: validity coincides
with structural validity, so the memory is `Unit` and the guard is trivially true. -/
def structural (q₀ : St) (st : St → Ev → Option St) : Machine Ev St Unit where
  q₀ := q₀
  m₀ := ()
  st := st

end Machine

/-! ### Memory sub-machines

Each sub-machine is a small record that tracks one history fact and is updated on every admitted
event; a scenario's memory record holds them as named fields. -/

/-- Once-set flag: whether an event of a given class has occurred (`e ∈ h` for that class). -/
structure Flag where
  seen : Bool := false
  deriving DecidableEq, Repr, Inhabited

namespace Flag

variable {Ev : Type}

/-- The unset flag (no triggering event yet). -/
def init : Flag := {}

/-- Set the flag when `e` belongs to class `c`; it is never cleared. -/
def update (c : EvClass Ev) (f : Flag) (e : Ev) : Flag :=
  ⟨f.seen || c e⟩

end Flag

/-- Last-of toggle: whether the most recent event among the classes `on` and `off` belongs to
`on` (`last_{on ∪ off}(h) ∈ on`); false when neither has occurred. -/
structure Toggle where
  active : Bool := false
  deriving DecidableEq, Repr, Inhabited

namespace Toggle

variable {Ev : Type}

/-- The inactive toggle (neither class has occurred yet). -/
def init : Toggle := {}

/-- Switch on for events of `on`, off for events of `off`, unchanged otherwise. If an event lies
in both classes, `off` takes precedence. -/
def update (on off : EvClass Ev) (t : Toggle) (e : Ev) : Toggle :=
  if off e then ⟨false⟩ else if on e then ⟨true⟩ else t

end Toggle

/-- Saturating counter with cap `cap`: counts events of a class, stopping at `cap`. Any guard of
the form `#e(h) < k` (or its negation) with `k ≤ cap` is decided exactly by the capped value. -/
structure Counter (cap : Nat) where
  val : Nat := 0
  deriving DecidableEq, Repr, Inhabited

namespace Counter

variable {Ev : Type} {cap : Nat}

/-- The zero counter. -/
def init : Counter cap := {}

/-- Increment, saturating at `cap`. -/
def inc (c : Counter cap) : Counter cap :=
  ⟨min (c.val + 1) cap⟩

/-- Whether the counted number is strictly below `k` (exact for `k ≤ cap`). -/
def lt (c : Counter cap) (k : Nat) : Bool :=
  decide (c.val < k)

/-- Reset to zero on events of `rst`, increment on events of `incr`, unchanged otherwise. If an
event lies in both classes, the reset takes precedence. -/
def update (incr : EvClass Ev) (rst : EvClass Ev := EvClass.empty) (c : Counter cap) (e : Ev) :
    Counter cap :=
  if rst e then init else if incr e then c.inc else c

end Counter

end CFR02B.P2.LTS
