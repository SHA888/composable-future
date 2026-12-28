import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.W04
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H, scenario W04 (approval revocation and reauthorization).

The R-LTS model of W04 (`CFR02B.P2.LTS.W04.machine`) is lifted unchanged with an event log and a
status log by the R-LTS-H framework. Its guards see only `(q, m, e)` and never the log.

The history-aware profile reads only the logs of the configuration:
* QH-a and QH-b are the event log and the status log;
* QH-c is the position of the most recent `revoke` in the event log;
* `explain` justifies the single history conjunct of W04, `active(h)`
  (`last_{approve, revoke}(h) = approve`), by a recency witness computed from the event log.
-/

namespace CFR02B.P2.LTSH.W04

open CFR02B.W04
open CFR02B.HP (Fact)

/-! ### Logged machine -/

/-- The R-LTS machine of W04, used unchanged as the core of the logged machine. -/
abbrev machine : LTS.Machine Ev St LTS.W04.Mem :=
  LTS.W04.machine

/-- Configuration type: the R-LTS configuration of W04 with the event and status logs. -/
abbrev Cfg := Config Ev St LTS.W04.Mem

/-- The R-LTS-H model of W04 for the shared harness: the R-LTS step lifted with the logs. -/
def R : CFR02B.Rep CFR02B.W04.Ev CFR02B.W04.St Cfg :=
  toRep machine

/-! ### History-aware queries over the event log -/

/-- The event class of the recency predicate `active`: `{approve, revoke}`. -/
def approvalClass : List Ev :=
  [.approve, .revoke]

/-- QH-c: the position of the most recent `revoke` in the logged history; `none` when no
`revoke` has occurred. -/
def lastRevoke (c : Cfg) : CFR02B.HP.W04.QC :=
  lastIn [.revoke] c.events

/-! ### Explanation witness -/

/-- Facts establishing the value of `active(h)` from the event log `h`.

* If an event of `{approve, revoke}` has occurred, the recency witness
  `{LAST({approve, revoke}, i), OCC(h_i, i)}` for its most recent occurrence: `h_i = approve`
  establishes `active(h)`, `h_i = revoke` establishes `¬active(h)`.
* Otherwise `active(h)` is false because no `approve` has occurred at all: `{ABS({approve})}`. -/
def activeWitness (h : List Ev) : List (Fact Ev St) :=
  match lastEventIn approvalClass h with
  | some (e, i) => [.LAST approvalClass i, .OCC e i]
  | none => [absAll [.approve] h]

/-- The witness for the history conjunct of `e` at a structurally admissible configuration.
`approve` (requires `¬active`), `revoke` and `release` (require `active`) are all decided by
`active(h)`, so their facts are the witness of `active(h)` read from the event log. `submit`
has no history conjunct and needs no fact. -/
def witness : Witness Ev St LTS.W04.Mem :=
  fun c e =>
    match e with
    | .approve | .revoke | .release => activeWitness c.events
    | .submit => []

/-! ### History-aware profile -/

/-- The history-aware profile of the R-LTS-H model of W04. -/
def HPR : CFR02B.HP.Profile CFR02B.W04.Ev CFR02B.W04.St Cfg CFR02B.HP.W04.QC :=
  profile machine lastRevoke witness

end CFR02B.P2.LTSH.W04
