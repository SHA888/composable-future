import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.CF.Framework

/-
R-CF encoding of scenario W02 (two independent approvers, 2-of-2, any order).

The scenario supplies its own structural status function `st_CF`, initial status `q₀ = Draft`
and history conjunct `hadm_CF`; the R-CF framework turns them into rooted structural paths,
`step`, `observe` and the harness representation.
-/

namespace CFR02B.P2.CF.W02

open CFR02B.W02

/-- Initial status `q₀ = Draft`. -/
def q0 : St := .Draft

/-- R-CF's structural status function `st_CF` for W02:
Draft –submit→ Pending; Pending –approve1/approve2→ Pending; Pending –reject→ Rejected;
Pending –release→ Released. Rejected and Released have no outgoing edges (terminal). -/
def stCF : St → Ev → Option St
  | .Draft,   .submit   => some .Pending
  | .Pending, .approve1 => some .Pending
  | .Pending, .approve2 => some .Pending
  | .Pending, .reject   => some .Rejected
  | .Pending, .release  => some .Released
  | _,        _         => none

/-- History conjunct `hadm_CF t e`, evaluated on the complete rooted path `t` preceding `e`:
- `approve_i` requires `approve_i ∉ h` (each approver approves at most once);
- `release` requires `approve1 ∈ h ∧ approve2 ∈ h` (both approvals, in either order);
- every other event: `true`. -/
def hadmCF (t : Path Ev St) : Ev → Bool
  | .approve1 => !t.has .approve1
  | .approve2 => !t.has .approve2
  | .release  => t.has .approve1 && t.has .approve2
  | _         => true

/-- The W02 scenario model in R-CF. -/
def model : Model Ev St := ⟨q0, stCF, hadmCF⟩

/-- `Config_CF = Root`: structural paths located at `q₀ = Draft` at their source. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- `init = ⟨Draft⟩`, the empty path located at `q₀`. -/
def init : Config := model.init

/-- `step(t, e)`: append the edge `(tgt t, e, q′)` if `st_CF (tgt t) e = some q′` and
`hadm_CF t e`; otherwise `none`. -/
def step (t : Config) (e : Ev) : Option Config := model.step t e

/-- `observe(t) = tgt(t)`. -/
def observe (t : Config) : St := Root.observe t

/-- History-aware query `events`: `labels(t)`. -/
def events (t : Config) : List Ev := Root.events t

/-- History-aware query `statuses`: the status sequence `Stat(h)` read off the path. -/
def statuses (t : Config) : List St := Root.statuses t

/-- The R-CF representation of W02 for the shared harness. -/
def R : CFR02B.Rep CFR02B.W02.Ev CFR02B.W02.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.W02
