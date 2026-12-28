import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.CF.Framework

/-
W06 (step-up authentication) in R-CF (CF-R02-B, phase P2).

Configurations are rooted structural paths located at `q₀ = LoggedOut` (§7.6 item 5). The model
supplies its own structural status function `st_CF` and its own history conjunct `hadm_CF`,
evaluated on the complete rooted path preceding the event.
-/

namespace CFR02B.P2.CF.W06

open CFR02B.W06

/-- Initial status `q₀ = LoggedOut`. -/
def q0 : St := .LoggedOut

/-- Structural status function `st_CF`:
LoggedOut –login→ Active; Active –logout→ LoggedOut; Active –stepup/view/transfer→ Active. -/
def st : St → Ev → Option St
  | .LoggedOut, .login    => some .Active
  | .Active,    .logout   => some .LoggedOut
  | .Active,    .stepup   => some .Active
  | .Active,    .view     => some .Active
  | .Active,    .transfer => some .Active
  | _,          _         => none

/-- `elevated(h)`: false if `login ∉ h`; otherwise, with `h′ = after_login(h)`,
`last_{stepup, transfer}(h′) = stepup` (false when neither occurs in `h′`). Evaluated on the
history recorded by the rooted path `t`. -/
def elevated (t : Path Ev St) : Bool :=
  match t.after .login with
  | none => false
  | some h' => Hist.lastAmongIs [.stepup, .transfer] .stepup h'

/-- History conjunct `hadm_CF(t, e)`: `stepup` requires `¬elevated`, `transfer` requires
`elevated`; every other event is unconstrained (`true`). -/
def hadm (t : Path Ev St) : Ev → Bool
  | .stepup   => !elevated t
  | .transfer => elevated t
  | _         => true

/-- The R-CF scenario model for W06. -/
def model : Model Ev St where
  q0 := q0
  st := st
  hadm := hadm

/-- `Config_CF = Root`: rooted paths with source `q₀`. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- `init = ⟨q₀⟩`. -/
def init : Config := model.init

/-- `step(t, e)`: append the edge `(tgt t, e, q′)` if `st_CF(tgt t, e) = some q′` and
`hadm_CF(t, e)`; otherwise `none`. -/
def step (t : Config) (e : Ev) : Option Config := model.step t e

/-- `observe(t) = tgt(t)`. -/
def observe (t : Config) : St := Root.observe t

/-- The R-CF representation of W06 for the shared harness. -/
def R : CFR02B.Rep CFR02B.W06.Ev CFR02B.W06.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.W06
