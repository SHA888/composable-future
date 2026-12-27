import Research.R02B.BaseStatements
import Research.R02B.PX.Types

/-
CF-R02-B PX practice scenario (corpus v1.2 §10): the three PX properties, in the uniform statement
schema. Plays the role of `BaseStatements.lean` for PX: imported by the proof files only, never by
the practice models. CALIBRATION ONLY: excluded from every confirmatory and comparative measure.
-/

namespace CFR02B.PX

open Ev St CFR02B.Hist

/-- `renew ∉ after_borrow(h)`; false when `borrow ∉ h` (corpus §10: renew is then false). -/
def renewFreeSinceBorrow (h : List Ev) : Prop :=
  ∃ s, afterLast borrow h = some s ∧ renew ∉ s

/-- PX-S1: `renew ∈ E(h) → renew ∉ after_borrow(h)`. -/
def S1 (h : List Ev) (_ : St) (E : Set Ev) : Prop := renew ∈ E → renewFreeSinceBorrow h
/-- PX-S2: `O(h) = Available → E(h) ⊆ {borrow}`. -/
def S2 (_ : List Ev) (q : St) (E : Set Ev) : Prop := q = Available → E ⊆ {borrow}
/-- PX-S3: `return ∈ E(h) → O(h) = OnLoan`. -/
def S3 (_ : List Ev) (q : St) (E : Set Ev) : Prop := «return» ∈ E → q = OnLoan

end CFR02B.PX
