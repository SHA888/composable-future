import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.W11
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H, scenario W11: break-glass override with
review-before-re-override, lifted with an event log.

The core is the unchanged R-LTS machine `CFR02B.P2.LTS.W11.machine` (status plus the memory
record `granted` / `overrides`). The framework lifts it: every admitted event is appended to the
event log and the reached status to the status log. Guards are those of the core and only see
`(q, m, e)`, never the log.

History-aware profile (all answers read from the configuration's own logs):
* QH-a: the event log;
* QH-b: the status log `Stat(h)`;
* QH-c: ascending positions of `access` events taken while the status before the event was
  `Emergency`, read off the logged transitions;
* M6 `explain`: the verdict comes from the lifted step; facts justify the history conjunct of
  the queried event (or `STATUS(q)` when the structural conjunct fails):
  * `grant`    (¬granted(h)): enabled → `ABS({grant})`; disabled → `OCC(grant, i)` for its
    occurrence(s);
  * `access`   (granted(h) ∨ obs(h) = Emergency): in `Emergency` the status disjunct holds
    (`STATUS(Emergency)`, an extra true fact); in `Normal` either `OCC(grant, i)` (enabled) or
    `ABS({grant})` together with `STATUS(Normal)` (both disjuncts fail, disabled);
  * `override` (#override(h) < 2): `CNT(override, n)` with the actual count, plus
    `OCC(override, i)` for each occurrence when the limit is reached;
  * `review`   (no history conjunct): no facts.
-/

namespace CFR02B.P2.LTSH.W11

open CFR02B.W11
open CFR02B.HP (Fact)

/-- The underlying R-LTS machine of W11 (unchanged). -/
abbrev core : LTS.Machine Ev St LTS.W11.Mem := LTS.W11.machine

/-- R-LTS-H configuration: the R-LTS configuration together with the event and status logs. -/
abbrev Cfg := Config Ev St LTS.W11.Mem

/-- W11 in the shared harness interface: the R-LTS step lifted with the logs. -/
def R : CFR02B.Rep CFR02B.W11.Ev CFR02B.W11.St Cfg :=
  toRep core

/-! ### QH-c -/

/-- Positions (ascending) of `access` events performed while the status before the event was
`Emergency`, read from the logged transitions. -/
def emergencyAccesses (c : Cfg) : CFR02B.HP.W11.QC :=
  (c.transitions.filter fun t => t.ev == .access && t.src == .Emergency).map (·.pos)

/-! ### M6 witnesses for the history conjuncts -/

/-- Witness for `grant` (¬granted(h)): absence of `grant`, or its occurrence(s). -/
def grantWitness (h : List Ev) : List (Fact Ev St) :=
  if occurs Ev.grant h then occFacts [Ev.grant] h else [absAll [Ev.grant] h]

/-- Witness for `access` (granted(h) ∨ obs(h) = Emergency). In `Emergency` the status disjunct
holds; in `Normal` the verdict rests on `grant`: an occurrence (enabled) or its absence together
with the failing status disjunct (disabled). -/
def accessWitness (c : Cfg) : List (Fact Ev St) :=
  match c.observe with
  | .Emergency => [statusFact c]
  | .Normal =>
    if occurs Ev.grant c.events then occFacts [Ev.grant] c.events
    else [absAll [Ev.grant] c.events, statusFact c]

/-- Witness for `override` (#override(h) < 2): the actual count; when the lifetime limit is
reached, also the occurrences that exhaust it. -/
def overrideWitness (h : List Ev) : List (Fact Ev St) :=
  if count Ev.override h < LTS.W11.overrideLimit then [cntAll Ev.override h]
  else cntAll Ev.override h :: occFacts [Ev.override] h

/-- Scenario witness for the history conjunct of `e` (called only when `e` is structurally
admissible at `c`). -/
def witness : Witness Ev St LTS.W11.Mem := fun c e =>
  match e with
  | .grant    => grantWitness c.events
  | .access   => accessWitness c
  | .override => overrideWitness c.events
  | .review   => []

/-! ### History-aware profile -/

/-- The R-LTS-H history-aware profile of W11. -/
def HPR : CFR02B.HP.Profile CFR02B.W11.Ev CFR02B.W11.St Cfg CFR02B.HP.W11.QC :=
  profile core emergencyAccesses witness

end CFR02B.P2.LTSH.W11
