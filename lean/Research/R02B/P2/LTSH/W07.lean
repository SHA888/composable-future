import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.W07
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H: scenario W07 (delegated authorization).

The R-LTS model of W07 (status plus the delegation toggle in memory) is lifted unchanged with an
event log and a status log by the R-LTS-H framework. Its guards are those of the R-LTS machine
and see only `(q, m, e)`, never the log. The history-aware profile reads the log:
* QH-a, QH-b: the event log and the status log;
* QH-c: the number of `delegate` events in the event log;
* M6: the history conjunct of `delegate`, `undelegate` and `approveD` is about
  `delegated(h) ⇔ last_{delegate, undelegate}(h) = delegate`, so the witness is the most recent
  delegation event (`LAST` with its `OCC`), or, when there is none, the absence of `delegate`.
-/

namespace CFR02B.P2.LTSH.W07

open CFR02B.W07
open CFR02B.HP (Fact Profile)

/-- The events that decide whether a delegation is in force (`delegated(h)` looks at the most
recent of these). -/
def delegationClass : List Ev := [Ev.delegate, Ev.undelegate]

/-- Configuration type: the R-LTS configuration of W07 with event and status logs. -/
abbrev Cfg := Config Ev St LTS.W07.Mem

/-- The R-LTS-H representation of W07: the R-LTS machine of W07, lifted with the logs. -/
def R : CFR02B.Rep Ev St Cfg := toRep LTS.W07.machine

/-- Facts deciding `delegated(h)` for the logged history `h`:
* if a delegation event occurred, the most recent one, `{LAST({delegate, undelegate}, i),
  OCC(h_i, i)}` (delegated iff `h_i = delegate`);
* otherwise `{ABS({delegate})}`: no delegation was ever granted, so none is in force. -/
def delegationFacts (h : List Ev) : List (Fact Ev St) :=
  match lastEventIn delegationClass h with
  | some (e, i) => [.LAST delegationClass i, .OCC e i]
  | none => [absAll [Ev.delegate] h]

/-- Witness for the history conjunct of `e` at `c` (only consulted when `e` is structurally
admissible): `delegate` needs ¬delegated, `undelegate` and `approveD` need delegated; in either
direction the facts deciding `delegated` justify the verdict. Other events have no history
conjunct. -/
def witness : Witness Ev St LTS.W07.Mem := fun c e =>
  match e with
  | .delegate | .undelegate | .approveD => delegationFacts c.events
  | .submit | .approveO | .release => []

/-- QH-c: the number of `delegate` events in the logged history. -/
def queryC (c : Cfg) : CFR02B.HP.W07.QC :=
  count Ev.delegate c.events

/-- The history-aware profile of the W07 model. -/
def HPR : Profile Ev St Cfg CFR02B.HP.W07.QC :=
  profile LTS.W07.machine queryC witness

end CFR02B.P2.LTSH.W07
