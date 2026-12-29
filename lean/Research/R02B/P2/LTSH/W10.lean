import Research.R02B.Harness
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.W10
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H, scenario W10 (repeated action with quota).

The R-LTS model of W10 (`CFR02B.P2.LTS.W10.machine`, unchanged) is lifted with an event log and
a status log by the R-LTS-H framework. Its guard sees only `(q, m, e)`, never the log.

History-aware profile:
* QH-a / QH-b: the event log and the status log.
* QH-c: the number of `refund` events, counted on the event log.
* M6: the only history conjunct is `refund : #refund(h) < 2`; its witness is
  `CNT(refund, n)` with `n` the number of refunds in the log. Structural failures are explained
  by the framework with `STATUS(obs(h))`.
-/

namespace CFR02B.P2.LTSH.W10

open CFR02B.W10
open CFR02B.HP (Fact)

/-- The underlying R-LTS machine of W10 (input model, not modified). -/
abbrev machine := CFR02B.P2.LTS.W10.machine

/-- The R-LTS-H configuration type for W10: R-LTS configuration plus event and status logs. -/
abbrev Cfg := Config Ev St CFR02B.P2.LTS.W10.Mem

/-- W10 in the shared harness interface: the R-LTS step lifted to append to the logs. -/
def R : CFR02B.Rep CFR02B.W10.Ev CFR02B.W10.St Cfg :=
  toRep machine

/-- QH-c: the number of `refund` events in the logged history. -/
def refundCount (c : Cfg) : CFR02B.HP.W10.QC :=
  count Ev.refund c.events

/-- Witness for the history conjunct of `e` (structure already admits `e`):
`refund` is admissible iff `#refund(h) < 2`, witnessed by `CNT(refund, #refund(h))` over the
whole log; `open` and `close` carry no history conjunct. -/
def witness : Witness Ev St CFR02B.P2.LTS.W10.Mem
  | c, .refund => [cntAll Ev.refund c.events]
  | _, _ => []

/-- The W10 history-aware profile over the R-LTS-H configuration. -/
def HPR : CFR02B.HP.Profile CFR02B.W10.Ev CFR02B.W10.St Cfg CFR02B.HP.W10.QC :=
  profile machine refundCount witness

end CFR02B.P2.LTSH.W10
