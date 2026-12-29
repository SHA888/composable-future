import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.NC1
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H, scenario NC1 (negative control: status-determined ticket
lifecycle).

The core is the unchanged R-LTS model of NC1 (`CFR02B.P2.LTS.NC1.machine`: memoryless, with the
structural status function as its only constraint). It is lifted by the R-LTS-H framework, which
appends each admitted event to the event log and each reached status to the status log. The
core's guard sees only `(q, m, e)` and never the log.

History-aware profile:
* QH-a and QH-b are the event log and the status log.
* QH-c counts how many times the status Resolved was entered, i.e. the logged transitions whose
  target status is Resolved.
* `explain` takes its verdict from the lifted step. Since `HAdm ≡ true` in NC1, there is no
  history conjunct to witness: a structurally admissible event gets the empty fact set, and a
  structurally inadmissible one gets `{STATUS(obs(h))}` (supplied by the framework).
-/

namespace CFR02B.P2.LTSH.NC1

open CFR02B.NC1

/-- The R-LTS core machine of NC1, reused unchanged. -/
abbrev machine := CFR02B.P2.LTS.NC1.machine

/-- R-LTS-H configuration: the R-LTS configuration `(q, ())` plus the event and status logs. -/
abbrev Cfg : Type := CFR02B.P2.LTSH.Config Ev St Unit

/-- The shared harness interface for NC1 in R-LTS-H. -/
def R : CFR02B.Rep CFR02B.NC1.Ev CFR02B.NC1.St Cfg :=
  CFR02B.P2.LTSH.toRep machine

/-- QH-c: the number of times the status Resolved was entered, counted over the logged
transitions (a transition enters Resolved when its target status is Resolved). -/
def timesResolvedEntered (c : Cfg) : CFR02B.HP.NC1.QC :=
  (c.transitions.filter fun t => t.dst == St.Resolved).length

/-- NC1 has no history conjunct (`HAdm ≡ true`), so the history witness is empty. -/
def witness : CFR02B.P2.LTSH.Witness Ev St Unit :=
  CFR02B.P2.LTSH.Witness.none

/-- The history-aware profile of NC1 in R-LTS-H. -/
def HPR : CFR02B.HP.Profile CFR02B.NC1.Ev CFR02B.NC1.St Cfg CFR02B.HP.NC1.QC :=
  CFR02B.P2.LTSH.profile machine timesResolvedEntered witness

end CFR02B.P2.LTSH.NC1
