import Research.R02B.PX.CF
import Research.R02B.PX.Spec

/- PX calibration obligation CF-S3 (practice only). -/

namespace CFR02B.PX.CF

open CFR02B.PX.Ev CFR02B.PX.St

theorem px_S3 : CFR02B.Obligation R CFR02B.PX.S3 := by
  intro h c _ he
  have hst : step c «return» ≠ none := he
  simp only [R]
  simp only [step] at hst
  cases ht : c.tgt with
  | Available => simp [ht, edge] at hst
  | OnLoan => rfl

end CFR02B.PX.CF

#print axioms CFR02B.PX.CF.px_S3
