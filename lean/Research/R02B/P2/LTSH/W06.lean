import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.W06
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H, scenario W06 (step-up authentication).

The R-LTS model of W06 (`CFR02B.P2.LTS.W06.machine`, unchanged) is lifted with an event log and
a status log by the R-LTS-H framework. Its guards see only `(q, m, e)`; they never read the log.

History-aware profile:
* QH-a / QH-b are the event and status logs.
* QH-c is the position of the most recent `login` in the event log (`none` if absent).
* `explain` takes its verdict from the lifted step. Where the structural conjunct holds, the
  facts justify the value of `elevated(h)` from the event log; this is the history conjunct of
  both `stepup` (`¬elevated`) and `transfer` (`elevated`). Other events have no history
  conjunct and get no facts.

`elevated(h)` witnesses (positions index the logged history `h`):
* `login ∉ h`: `{ABS({login})}` (not elevated).
* `i` = position of the last `login`, and among positions after `i` the last event of
  `{stepup, transfer}` is at `j`: `{LAST({login}, i), LAST({stepup, transfer}, j), OCC(h_j, j)}`
  (elevated iff `h_j = stepup`).
* `i` as above and no `stepup` after `i`: `{LAST({login}, i), ABS({stepup}, i+1, |h|)}`
  (not elevated).
-/

namespace CFR02B.P2.LTSH.W06

open CFR02B.W06
open CFR02B.HP (Fact)

/-- The underlying R-LTS machine for W06 (not changed here). -/
abbrev machine := CFR02B.P2.LTS.W06.machine

/-- R-LTS-H configuration: the R-LTS configuration with event and status logs. -/
abbrev Cfg := Config Ev St CFR02B.P2.LTS.W06.Mem

/-- The shared harness interface for W06 in R-LTS-H: the R-LTS step lifted with the logs. -/
def R : CFR02B.Rep CFR02B.W06.Ev CFR02B.W06.St Cfg :=
  toRep machine

/-! ### History-aware helpers over the event log -/

/-- The session-opening event. -/
def sessionStart : List Ev := [.login]

/-- The events whose most recent occurrence decides elevation (`last_{stepup, transfer}`). -/
def elevationEvents : List Ev := [.stepup, .transfer]

/-- QH-c: the position of the most recent `login` in the logged history (`none` if absent). -/
def lastLogin (c : Cfg) : Option Nat :=
  lastIn sessionStart c.events

/-- Facts establishing the value of `elevated(h)` for the logged history `h`, following the
corpus predicate: false without a `login`; otherwise decided by the most recent event of
`{stepup, transfer}` strictly after the last `login`. -/
def elevationFacts (h : List Ev) : List (Fact Ev St) :=
  match lastIn sessionStart h with
  | none => [absAll sessionStart h]
  | some i =>
    let lastLoginFact : Fact Ev St := .LAST sessionStart i
    match (positionsInRange elevationEvents (i + 1) h.length h).getLast? with
    | some j =>
      match eventAt h j with
      | some e => [lastLoginFact, .LAST elevationEvents j, .OCC e j]
      | none => [lastLoginFact]
    | none => [lastLoginFact, absFrom [.stepup] (i + 1) h]

/-- Witness for the history conjunct of `e` (only `stepup` and `transfer` have one). -/
def witness : Witness Ev St CFR02B.P2.LTS.W06.Mem
  | c, .stepup => elevationFacts c.events
  | c, .transfer => elevationFacts c.events
  | _, _ => []

/-- The history-aware profile of W06 in R-LTS-H. -/
def HPR : CFR02B.HP.Profile CFR02B.W06.Ev CFR02B.W06.St Cfg CFR02B.HP.W06.QC :=
  profile machine lastLogin witness

end CFR02B.P2.LTSH.W06
