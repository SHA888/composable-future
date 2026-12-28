import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.W08
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H: scenario W08 (conditional escalation on a hidden attribute).

The R-LTS model `CFR02B.P2.LTS.W08.machine` is reused unchanged and lifted with an event log by
the R-LTS-H framework. Its guards see only `(q, m, e)` and never read the log.

History-aware profile (all answers are read from the configuration's own logs):
* QH-a: the event log;
* QH-b: the status log `Stat(h)`;
* QH-c: which submit event occurred (the first, and in a valid history the only, event of
  `{submitLow, submitHigh}` in the log; `none` before submission);
* M6 `explain`: the verdict is read off the step; facts witness the history conjunct
  * `escalate`: `high(h) ∧ escalate ∉ h`;
  * `approve` : `¬high(h) ∨ escalate ∈ h`;
  where `high(h) ⇔ submitHigh ∈ h`. Every fact is computed from the event log.
-/

namespace CFR02B.P2.LTSH.W08

open CFR02B.W08
open CFR02B.HP (Verdict Fact Profile)

/-! ### Representation -/

/-- The underlying R-LTS machine for W08 (not modified). -/
abbrev machine := CFR02B.P2.LTS.W08.machine

/-- Configuration: the R-LTS configuration plus the event log and the status log. -/
abbrev Cfg := Config Ev St CFR02B.P2.LTS.W08.Mem

/-- The shared harness interface for W08 in R-LTS-H. -/
def R : CFR02B.Rep Ev St Cfg := toRep machine

/-! ### History predicates over the event log -/

/-- The submit events. -/
def submitEvents : List Ev := [.submitLow, .submitHigh]

/-- `high(h) ⇔ submitHigh ∈ h` (false when absent), read from the log. -/
def high (h : List Ev) : Bool :=
  occurs .submitHigh h

/-- `escalate ∈ h`, read from the log. -/
def escalated (h : List Ev) : Bool :=
  occurs .escalate h

/-! ### Witness facts -/

/-- Witness that `high(h)` holds: the occurrence(s) of `submitHigh`. -/
def highFacts (h : List Ev) : List (Fact Ev St) :=
  occFacts [.submitHigh] h

/-- Witness that `¬high(h)` holds: `ABS({submitHigh})`, together with the occurrence(s) of
`submitLow` (the low submission actually made). -/
def lowFacts (h : List Ev) : List (Fact Ev St) :=
  absAll [.submitHigh] h :: occFacts [.submitLow] h

/-- Witness that `escalate ∈ h`: the occurrence(s) of `escalate`. -/
def escalatedFacts (h : List Ev) : List (Fact Ev St) :=
  occFacts [.escalate] h

/-- Witness that `escalate ∉ h`: `ABS({escalate})`. -/
def notEscalatedFacts (h : List Ev) : List (Fact Ev St) :=
  [absAll [.escalate] h]

/-- Facts establishing the state of the two history predicates both conjuncts depend on.
Three cases are possible:
* low submission (`¬high(h)`): `ABS({submitHigh})` (with the `submitLow` occurrence). This
  falsifies the `escalate` conjunct and satisfies the `approve` conjunct;
* high and escalated: `OCC(escalate, i)`. This falsifies the `escalate` conjunct and satisfies
  the `approve` conjunct;
* high and not escalated: `OCC(submitHigh, i)` and `ABS({escalate})`. This satisfies the
  `escalate` conjunct and falsifies both disjuncts of the `approve` conjunct. -/
def submissionWitness (h : List Ev) : List (Fact Ev St) :=
  if !high h then lowFacts h
  else if escalated h then escalatedFacts h
  else highFacts h ++ notEscalatedFacts h

/-- Witness for the `escalate` conjunct `high(h) ∧ escalate ∉ h`: when it holds both conjuncts
are witnessed; when it fails, one failing conjunct is. -/
def escalateWitness (h : List Ev) : List (Fact Ev St) :=
  submissionWitness h

/-- Witness for the `approve` conjunct `¬high(h) ∨ escalate ∈ h`: when it holds one true
disjunct is witnessed; when it fails, both disjuncts are falsified. -/
def approveWitness (h : List Ev) : List (Fact Ev St) :=
  submissionWitness h

/-- The scenario witness for the history conjunct of `e` (used by the framework only when the
structural conjunct holds). Events without a history conjunct need no facts. -/
def witness : Witness Ev St CFR02B.P2.LTS.W08.Mem := fun c e =>
  match e with
  | .escalate => escalateWitness c.events
  | .approve  => approveWitness c.events
  | _         => []

/-! ### QH-c -/

/-- QH-c: which submit event occurred, read from the event log; `none` if none has. -/
def queryC (c : Cfg) : CFR02B.HP.W08.QC :=
  (firstEventIn submitEvents c.events).map Prod.fst

/-! ### History-aware profile -/

/-- The history-aware profile of R-LTS-H for W08. -/
def HPR : Profile Ev St Cfg CFR02B.HP.W08.QC :=
  profile machine queryC witness

end CFR02B.P2.LTSH.W08
