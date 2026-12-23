import Research.R02B.PX.CF
import Research.R02B.PX.Spec

/- PX calibration obligation CF-S2 (practice only). -/

namespace CFR02B.PX.CF

open CFR02B.PX.Ev CFR02B.PX.St

theorem px_S2 : CFR02B.Obligation R CFR02B.PX.S2 := by
  intro h c _ hq e he
  have hst : step c e ≠ none := he
  simp only [R] at hq
  simp only [step, hq] at hst
  cases e with
  | borrow => rfl
  | renew => simp [edge] at hst
  | «return» => simp [edge] at hst

end CFR02B.PX.CF

#print axioms CFR02B.PX.CF.px_S2
