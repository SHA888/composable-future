import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.W05
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H, scenario W05 (rejection and bounded resubmission).

The R-LTS model of W05 (`CFR02B.P2.LTS.W05.machine`, unchanged) lifted by the R-LTS-H framework:
the configuration carries the R-LTS core `(q, m)` plus the event log and the status log. The
guard is the R-LTS guard, which sees only `(q, m, e)` and never the log.

History-aware profile:
* QH-a: the event log; QH-b: the status log;
* QH-c: the number of `resubmit` events, counted on the event log;
* M6: the only history conjunct is `HAdm(h, resubmit) ⇔ #resubmit(h) < 2`, so the witness for
  `resubmit` is `CNT(resubmit, n, 0, |h|)` with `n` counted on the log. The other events have no
  history conjunct, so their witness is empty.
-/

namespace CFR02B.P2.LTSH.W05

open CFR02B.W05
open CFR02B.HP (Fact)

/-- The W05 R-LTS machine, reused unchanged. -/
abbrev machine : LTS.Machine Ev St LTS.W05.Mem :=
  LTS.W05.machine

/-- Configuration type of the W05 R-LTS-H model: R-LTS core plus event and status logs. -/
abbrev Cfg := Config Ev St LTS.W05.Mem

/-- The W05 R-LTS-H model in the shared harness interface. -/
def R : CFR02B.Rep CFR02B.W05.Ev CFR02B.W05.St Cfg :=
  toRep machine

/-- QH-c: the number of `resubmit` events in the logged history. -/
def resubmitCount (c : Cfg) : CFR02B.HP.W05.QC :=
  count Ev.resubmit c.events

/-- Witness for the history conjunct of `e` (called only when `e` is structurally admissible).
`resubmit` is admitted iff `#resubmit(h) < 2`; the fact `CNT(resubmit, n)` over the whole log
states the actual count and so justifies either verdict. Other events carry no history
conjunct. -/
def witness : Witness Ev St LTS.W05.Mem
  | c, .resubmit => [cntAll Ev.resubmit c.events]
  | _, _ => []

/-- The W05 history-aware profile. -/
def HPR : CFR02B.HP.Profile CFR02B.W05.Ev CFR02B.W05.St Cfg CFR02B.HP.W05.QC :=
  profile machine resubmitCount witness

end CFR02B.P2.LTSH.W05
