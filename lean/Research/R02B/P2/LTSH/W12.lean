import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.W12
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H, scenario W12 (event-order dependency).

The R-LTS model of W12 (`CFR02B.P2.LTS.W12.machine`, unchanged) is lifted with an event log and
a status log by the R-LTS-H framework. Its guards see only `(q, m, e)` and never the log.

The history-aware functions read only the configuration: the event log (QH-a), the status log
(QH-b), a query over the event log (QH-c) and explanations whose facts are computed from the
event log (M6). Positions index the logged history from 0.
-/

namespace CFR02B.P2.LTSH.W12

open CFR02B.W12
open CFR02B.HP (Verdict Fact Profile)

/-! ### Representation -/

/-- Configuration type: the R-LTS configuration of W12 with an event log and a status log. -/
abbrev Cfg := LTSH.Config Ev St CFR02B.P2.LTS.W12.Mem

/-- W12 in R-LTS-H: the R-LTS machine of W12, lifted with the logs. -/
def R : CFR02B.Rep CFR02B.W12.Ev CFR02B.W12.St Cfg :=
  LTSH.toRep CFR02B.P2.LTS.W12.machine

/-! ### History predicates over the event log -/

/-- The link events `{linkAccount, relink}` of `linkedAfterVerify`, as a fact class. -/
def linkClass : List Ev := [.linkAccount, .relink]

/-- Witness of `linkedAfterVerify(h)` (`∃ i < j. h_i = verifyId ∧ h_j ∈ {linkAccount, relink}`):
the first `verifyId` position `i` and the earliest link event `x` at a position `j > i`.
Taking the first `verifyId` loses nothing: any later `verifyId` leaves fewer link events after
it. `none` iff the predicate is false (in particular when `verifyId ∉ h`). -/
def linkedAfterVerifyWitness (h : List Ev) : Option (Nat × Ev × Nat) := do
  let i ← LTSH.firstIn [.verifyId] h
  let j ← (LTSH.positionsInRange linkClass (i + 1) h.length h).head?
  let x ← LTSH.eventAt h j
  pure (i, x, j)

/-! ### QH-c -/

/-- QH-c: did `linkAccount` occur before the first `verifyId`? Following the absence convention
for `first_S`, the answer is `false` when either event is absent. -/
def linkBeforeFirstVerify (c : Cfg) : Bool :=
  match LTSH.firstIn [.linkAccount] c.events, LTSH.firstIn [.verifyId] c.events with
  | some l, some v => decide (l < v)
  | _, _ => false

/-! ### Explanation witnesses for the history conjuncts -/

/-- Facts for a "not yet occurred" conjunct `e ∉ h`: `ABS({e})` when it holds, otherwise the
occurrences `OCC(e, i)` that falsify it. -/
def notOccurredFacts (e : Ev) (h : List Ev) : List (Fact Ev St) :=
  if LTSH.occurs e h then LTSH.occFacts [e] h else [LTSH.absAll [e] h]

/-- Facts settling `linkedAfterVerify(h)`.
* True: `{OCC(verifyId, i), OCC(x, j)}` with `x ∈ {linkAccount, relink}` and `i < j`.
* False, `verifyId ∉ h`: `{ABS({verifyId})}`.
* False otherwise: `{FIRST({verifyId}, i), ABS({linkAccount, relink}, i+1, |h|)}`. -/
def linkedAfterVerifyFacts (h : List Ev) : List (Fact Ev St) :=
  match linkedAfterVerifyWitness h with
  | some (i, x, j) => [.OCC .verifyId i, .OCC x j]
  | none =>
    match LTSH.firstIn [.verifyId] h with
    | some i => [.FIRST [.verifyId] i, LTSH.absFrom linkClass (i + 1) h]
    | none => [LTSH.absAll [.verifyId] h]

/-- Facts for the `relink` conjunct
`verifyId ∈ h ∧ linkAccount ∈ h ∧ ¬linkedAfterVerify(h) ∧ relink ∉ h`.
When it holds, a fact for every conjunct; when it fails, facts for the first failing conjunct
(in the order written). -/
def relinkFacts (h : List Ev) : List (Fact Ev St) :=
  if !LTSH.occurs .verifyId h then
    [LTSH.absAll [.verifyId] h]
  else if !LTSH.occurs .linkAccount h then
    [LTSH.absAll [.linkAccount] h]
  else if (linkedAfterVerifyWitness h).isSome then
    linkedAfterVerifyFacts h
  else if LTSH.occurs .relink h then
    LTSH.occFacts [.relink] h
  else
    LTSH.occFacts [.verifyId] h ++ LTSH.occFacts [.linkAccount] h ++
      linkedAfterVerifyFacts h ++ [LTSH.absAll [.relink] h]

/-- The W12 witness for the history conjunct of `e`, computed from the event log only. -/
def witness : LTSH.Witness Ev St CFR02B.P2.LTS.W12.Mem :=
  fun c e =>
    let h := c.events
    match e with
    | .verifyId => notOccurredFacts .verifyId h
    | .linkAccount => notOccurredFacts .linkAccount h
    | .relink => relinkFacts h
    | .enableTransfers => linkedAfterVerifyFacts h

/-! ### History-aware profile -/

/-- The history-aware profile of W12 in R-LTS-H. -/
def HPR : CFR02B.HP.Profile CFR02B.W12.Ev CFR02B.W12.St Cfg CFR02B.HP.W12.QC :=
  LTSH.profile CFR02B.P2.LTS.W12.machine linkBeforeFirstVerify witness

end CFR02B.P2.LTSH.W12
