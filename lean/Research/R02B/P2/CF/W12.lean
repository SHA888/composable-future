import Research.R02B.P2.CF.Framework

/-
R-CF model of scenario W12 (event-order dependency), CF-R02-B phase P2.
Structural status function `st_CF`, history conjunct `hadm_CF` over the complete rooted path,
and the resulting `CFR02B.Rep` built by the R-CF framework.
-/

namespace CFR02B.P2.CF.W12

open CFR02B.W12

/-- `st_CF`: Setup –verifyId/linkAccount/relink→ Setup; Setup –enableTransfers→ Live.
Live has no outgoing edge (terminal). -/
def st : St → Ev → Option St
  | .Setup, .verifyId => some .Setup
  | .Setup, .linkAccount => some .Setup
  | .Setup, .relink => some .Setup
  | .Setup, .enableTransfers => some .Live
  | .Live, _ => none

/-- `linkedAfterVerify(h) ⇔ ∃ i < j. h_i = verifyId ∧ h_j ∈ {linkAccount, relink}`.
Equivalently: some linking event occurs strictly after the first `verifyId`; false when
`verifyId ∉ h`. -/
def linkedAfterVerify (t : Path Ev St) : Bool :=
  match t.labels.dropWhile (· ≠ .verifyId) with
  | [] => false
  | _ :: rest => rest.any fun e => e == .linkAccount || e == .relink

/-- `hadm_CF t e`, evaluated on the complete rooted path `t` preceding `e`. -/
def hadm (t : Path Ev St) : Ev → Bool
  | .verifyId => !t.has .verifyId
  | .linkAccount => !t.has .linkAccount
  | .relink =>
    t.has .verifyId && t.has .linkAccount && !linkedAfterVerify t && !t.has .relink
  | .enableTransfers => linkedAfterVerify t

/-- The R-CF scenario model. -/
def model : Model Ev St := ⟨.Setup, st, hadm⟩

/-- `Config_CF = Root`: structural paths rooted at `q₀ = Setup`. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- `init = ⟨Setup⟩`. -/
def init : Config := model.init

/-- `step(t, e)`: append the edge from `tgt t` if `st_CF` defines it and `hadm_CF t e` holds. -/
def step : Config → Ev → Option Config := model.step

/-- `observe(t) = tgt(t)`. -/
def observe : Config → St := Root.observe

def R : CFR02B.Rep CFR02B.W12.Ev CFR02B.W12.St Config := model.toRep

end CFR02B.P2.CF.W12
