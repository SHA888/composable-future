import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.W09
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H, scenario W09 (authorization expiry, discrete time).

The R-LTS model of W09 (`LTS.W09.machine`: status plus a saturating tick counter reset by
`approve`) is lifted unchanged with the framework's event and status logs. Its guards see only
`(q, m, e)`, never the log. The history-aware functions read only the configuration:
* QH-a and QH-b are the event log and the status log;
* QH-c counts the `tick` events strictly between the two `approve` events of the log;
* `explain` takes its verdict from the lifted step. Where the structural conjunct holds, the
  witness for the expiry conjunct (`approve`, `release`) is the most recent `approve` together
  with the number of `tick` events after it, computed from the log.
-/

namespace CFR02B.P2.LTSH.W09

open CFR02B.W09
open CFR02B.HP (Fact)

/-! ### The logged machine and the harness interface -/

/-- The underlying R-LTS machine of W09 (input model, unchanged). -/
abbrev machine : LTS.Machine Ev St LTS.W09.Mem := LTS.W09.machine

/-- R-LTS-H configuration: the R-LTS configuration with the event log and the status log. -/
abbrev Cfg := Config Ev St LTS.W09.Mem

/-- R-LTS-H model of W09 for the shared harness: the R-LTS step, lifted with the logs. -/
def R : CFR02B.Rep CFR02B.W09.Ev CFR02B.W09.St Cfg := toRep machine

/-! ### QH-c -/

/-- QH-c: the number of `tick` events strictly between the two `approve` events of the logged
history. The query presupposes exactly two `approve` events; otherwise the answer is `none`. -/
def ticksBetweenApprovals (c : Cfg) : Option Nat :=
  match positionsOf Ev.approve c.events with
  | [i, j] => some (countInRange Ev.tick (i + 1) j c.events)
  | _ => none

/-! ### Witnesses for the history conjuncts -/

/-- Expiry witness from the log: the most recent `approve` (`LAST({approve}, i)`, `OCC(approve, i)`)
and `CNT(tick, n, i+1, |h|)`, i.e. `ticksSinceApprove(h) = n`. When `approve` has not occurred the
witness is `ABS({approve})` (then `ticksSinceApprove(h) = 0` and `expired(h)` is false). -/
def expiryWitness (c : Cfg) : List (Fact Ev St) :=
  let h := c.events
  match lastIn [Ev.approve] h with
  | some i => lastWitness [Ev.approve] h ++ [cntFrom Ev.tick (i + 1) h]
  | none => lastWitness [Ev.approve] h

/-- Witness for the history conjunct of `e`, used when the structural conjunct holds:
* `approve`: `O(h) = Pending ∨ expired(h)`: the observed status, and the expiry witness;
* `release`: `¬expired(h)`: the observed status, and the expiry witness;
* `submit`, `tick`: no history conjunct, so no facts. -/
def witness : Witness Ev St LTS.W09.Mem
  | c, .approve => statusFact c :: expiryWitness c
  | c, .release => statusFact c :: expiryWitness c
  | _, .submit => []
  | _, .tick => []

/-! ### History-aware profile -/

/-- History-aware profile of the R-LTS-H model of W09. -/
def HPR : CFR02B.HP.Profile CFR02B.W09.Ev CFR02B.W09.St Cfg CFR02B.HP.W09.QC :=
  profile machine ticksBetweenApprovals witness

end CFR02B.P2.LTSH.W09
