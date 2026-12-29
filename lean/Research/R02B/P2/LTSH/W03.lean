import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.W03
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H: scenario W03 (separation of duties, approver ≠ submitter).

The R-LTS machine of W03 is reused unchanged; the framework lifts it with an event log and a
status log. Its guard reads only the memory record (the remembered submitter), never the log.
The history-aware functions read only the configuration: QH-a and QH-b are the logs, QH-c and
the explanation witnesses are computed from the event log.
-/

namespace CFR02B.P2.LTSH.W03

open CFR02B.W03

/-! ### Representation -/

/-- The R-LTS model of W03 (memory: the submitter's identity). -/
abbrev machine := CFR02B.P2.LTS.W03.machine

/-- Configuration: the R-LTS configuration together with the event and status logs. -/
abbrev Cfg := Config Ev St CFR02B.P2.LTS.W03.Mem

/-- The R-LTS step lifted with the event log (guards see only `(q, m, e)`). -/
def R : CFR02B.Rep Ev St Cfg := toRep machine

/-! ### History queries over the event log -/

/-- The class of submit events; `submitter(h)` is the identity of the submit in this class. -/
def submitEvents : List Ev := [.submitP1, .submitP2]

/-- QH-c: the submitter's identity, given as the submit event found in the log (`none` = ⊥). -/
def submitterEvent (c : Cfg) : CFR02B.HP.W03.QC :=
  (firstEventIn submitEvents c.events).map Prod.fst

/-! ### Explanation witnesses -/

/-- Witness for the history conjunct of `e`. Only `approveX` has one (`X ≠ submitter(h)`); it
depends on who submitted, so the witness is the logged submit occurrence `OCC(submitY, i)`
(for both verdicts: `Y ≠ X` justifies ENABLED, `Y = X` justifies DISABLED). With no submit in
the log, `submitter(h) = ⊥` and the conjunct fails, witnessed by `ABS({submitP1, submitP2})`.
Every other event has no history conjunct, so its witness is empty. -/
def witness : Witness Ev St CFR02B.P2.LTS.W03.Mem := fun c e =>
  match CFR02B.P2.LTS.W03.approverOf e with
  | some _ =>
      match occFacts submitEvents c.events with
      | [] => [absAll submitEvents c.events]
      | facts => facts
  | none => []

/-! ### History-aware profile -/

/-- QH-a: event log; QH-b: status log; QH-c: submitter identity; M6: `explain`. -/
def HPR : CFR02B.HP.Profile Ev St Cfg CFR02B.HP.W03.QC :=
  profile machine submitterEvent witness

end CFR02B.P2.LTSH.W03
