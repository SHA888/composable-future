import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.CF.Framework

/-
R-CF model of scenario W07 (delegated authorization), CF-R02-B phase P2.

The structural status function `st` encodes the W07 edges; the history conjunct `hadm` encodes
the delegation toggle `delegated(h) ⇔ last_{delegate, undelegate}(h) = delegate`, evaluated on
the complete rooted path preceding the event (BIB §7.6 item 4).
-/

namespace CFR02B.P2.CF.W07

open CFR02B.W07

/-- Initial status `q₀ = Draft`. -/
def q0 : St := .Draft

/-- R-CF's own structural status function `st_CF` for W07:
Draft –submit→ Pending; Pending –approveO/approveD→ Approved; Approved –release→ Released;
Draft –delegate/undelegate→ Draft; Pending –delegate/undelegate→ Pending. -/
def st : St → Ev → Option St
  | .Draft,    .submit     => some .Pending
  | .Draft,    .delegate   => some .Draft
  | .Draft,    .undelegate => some .Draft
  | .Pending,  .delegate   => some .Pending
  | .Pending,  .undelegate => some .Pending
  | .Pending,  .approveO   => some .Approved
  | .Pending,  .approveD   => some .Approved
  | .Approved, .release    => some .Released
  | _,         _           => none

/-- The toggle events whose last occurrence determines the delegation fact. -/
def toggles : List Ev := [.delegate, .undelegate]

/-- `delegated(t) ⇔ last_{delegate, undelegate}(t) = delegate`; false if neither occurs. -/
def delegated (t : Path Ev St) : Bool :=
  t.lastAmongIs toggles .delegate

/-- R-CF's own history conjunct `hadm_CF(t, e)` over the complete preceding rooted path `t`:
`delegate` needs ¬delegated, `undelegate` and `approveD` need delegated; otherwise true. -/
def hadm (t : Path Ev St) : Ev → Bool
  | .delegate   => !delegated t
  | .undelegate => delegated t
  | .approveD   => delegated t
  | _           => true

/-- The W07 scenario model in R-CF. -/
def model : Model Ev St := ⟨q0, st, hadm⟩

/-- `Config_CF = Root`: structural paths located at `q₀` at their source. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- `init = ⟨Draft⟩`. -/
def init : Config := model.init

/-- `step(t, e)`: append the edge `(tgt t, e, q′)` if `st_CF (tgt t) e = some q′` and
`hadm_CF t e`; otherwise `none`. -/
def step (t : Config) (e : Ev) : Option Config := model.step t e

/-- `observe(t) = tgt(t)`. -/
def observe (t : Config) : St := Root.observe t

/-- The R-CF representation of W07 for the shared harness. -/
def R : CFR02B.Rep CFR02B.W07.Ev CFR02B.W07.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.W07
