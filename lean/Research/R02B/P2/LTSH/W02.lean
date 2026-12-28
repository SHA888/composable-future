import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.W02
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H, scenario W02 (two independent approvers, 2-of-2, any order).

The R-LTS machine of W02 (`CFR02B.P2.LTS.W02.machine`) is lifted unchanged with an event log
and a status log by the R-LTS-H framework. Its guards see only `(q, m, e)`; the logs are never
consulted by `step`.

History-aware profile (derived only from the configuration and its logs):
* QH-a: the event log; QH-b: the status log (`Stat(h)`);
* QH-c: the first approval event (of `approve1`, `approve2`) and its position in the log;
* M6 `explain`: verdict from the lifted step; facts from the event log.
  - `approve_i` (history conjunct `approve_i ∉ h`): `ABS({approve_i})` when enabled, the
    occurrence `OCC(approve_i, k)` when disabled;
  - `release` (history conjunct `approve1 ∈ h ∧ approve2 ∈ h`): `OCC(approve1, i)` and
    `OCC(approve2, j)` when enabled; `ABS({approve_k})` for each missing approver when disabled;
  - `submit`, `reject`: no history conjunct, no facts;
  - structural failure: `STATUS(obs(h))` (framework).
-/

namespace CFR02B.P2.LTSH.W02

open CFR02B.W02
open CFR02B.HP (Fact)

/-- The underlying R-LTS machine of W02 (not modified). -/
abbrev machine : CFR02B.P2.LTS.Machine Ev St CFR02B.P2.LTS.W02.Mem :=
  CFR02B.P2.LTS.W02.machine

/-- R-LTS-H configuration for W02: the R-LTS configuration with event and status logs. -/
abbrev Cfg := CFR02B.P2.LTSH.Config Ev St CFR02B.P2.LTS.W02.Mem

/-- The harness interface for W02 in R-LTS-H: the R-LTS machine lifted with the logs. -/
def R : CFR02B.Rep Ev St Cfg := CFR02B.P2.LTSH.toRep machine

/-! ### History-aware functions -/

/-- The class of approval events. -/
def approvals : List Ev := [.approve1, .approve2]

/-- QH-c: the first approval event and its position in the logged history (`none` if no
approval has occurred). -/
def firstApproval (c : Cfg) : Option (Ev × Nat) :=
  firstEventIn approvals c.events

/-- Witness for the once-only conjunct of an approver event `a` (`a ∉ h`): `ABS({a})` if `a` has
not occurred, otherwise its logged occurrence(s). -/
def onceWitness (a : Ev) (h : List Ev) : List (Fact Ev St) :=
  if occurs a h then occFacts [a] h else [absAll [a] h]

/-- Witness for the release conjunct (`approve1 ∈ h ∧ approve2 ∈ h`): if both approvals have
occurred, their occurrences; otherwise `ABS({approve_k})` for every approver still missing. -/
def releaseWitness (h : List Ev) : List (Fact Ev St) :=
  let missing := approvals.filter fun a => !occurs a h
  if missing.isEmpty then occFacts approvals h
  else missing.map fun a => absAll [a] h

/-- Scenario witness for the history conjunct of `e` (used where `e` is structurally
admissible), computed from the event log. -/
def witness : Witness Ev St CFR02B.P2.LTS.W02.Mem := fun c e =>
  match e with
  | .approve1 => onceWitness .approve1 c.events
  | .approve2 => onceWitness .approve2 c.events
  | .release => releaseWitness c.events
  | .submit => []
  | .reject => []

/-- The history-aware profile of W02 in R-LTS-H. -/
def HPR : CFR02B.HP.Profile Ev St Cfg CFR02B.HP.W02.QC :=
  CFR02B.P2.LTSH.profile machine firstApproval witness

end CFR02B.P2.LTSH.W02
