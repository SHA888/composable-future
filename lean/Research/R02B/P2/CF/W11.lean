import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.CF.Framework

/-
W11 — Break-glass override with review-before-re-override, in R-CF (CF-R02-B, phase P2).

The model supplies its own structural status function `st`, the initial status `q₀ = Normal`
and the history conjunct `hadm`, evaluated on the complete rooted path preceding the event.
The framework turns these into rooted paths (`Config_CF = Root`), `step` and `observe`.

Review-before-re-override (W11-S3) is not a history conjunct: it follows structurally, since
`override` leaves only Normal, lands in Emergency, and only `review` returns to Normal.
-/

namespace CFR02B.P2.CF.W11

open CFR02B.W11

/-- R-CF's own encoding of the structural status function `st_CF`. `access` labels two edges
(Normal –access→ Normal and Emergency –access→ Emergency); each is determined by its source. -/
def st : St → Ev → Option St
  | .Normal,    .override => some .Emergency
  | .Emergency, .review   => some .Normal
  | .Normal,    .grant    => some .Normal
  | .Normal,    .access   => some .Normal
  | .Emergency, .access   => some .Emergency
  | _,          _         => none

/-- Initial status `q₀`. -/
def q0 : St := .Normal

/-- `granted(h) ⇔ grant ∈ h` (false when absent), read off the path's history. -/
def granted (t : Path Ev St) : Bool := t.has .grant

/-- `#override(h)` (0 when absent), read off the path's history. -/
def overrides (t : Path Ev St) : Nat := t.count .override

/-- The history conjunct `hadm_CF(t, e)` over the complete preceding rooted path `t`; the
current observation `O(h)` is `tgt t`. Events without a stated conjunct get `true`. -/
def hadm (t : Path Ev St) : Ev → Bool
  | .grant    => !granted t
  | .access   => granted t || t.tgt == .Emergency
  | .override => decide (overrides t < 2)
  | .review   => true

/-- The W11 scenario model in R-CF. -/
def model : Model Ev St := ⟨q0, st, hadm⟩

/-- Configurations: rooted structural paths located at `q₀` at their source. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- `init = ⟨q₀⟩`, the empty path located at `Normal`. -/
def init : Config := model.init

/-- `step(t, e)`: append the unique edge `(tgt t, e, q′)` when `st_CF (tgt t) e = some q′` and
`hadm_CF t e` holds; otherwise `none`. -/
def step (t : Config) (e : Ev) : Option Config := model.step t e

/-- `observe(t) = tgt(t)`. -/
def observe (t : Config) : St := Root.observe t

/-- The R-CF representation of W11 for the shared harness. -/
def R : CFR02B.Rep CFR02B.W11.Ev CFR02B.W11.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.W11
