import Research.R02B.PX.LTS
import Research.R02B.PX.Spec

/- PX calibration obligation LTS-S2 (practice only). -/

namespace CFR02B.PX.LTS

open CFR02B.PX.Ev CFR02B.PX.St

theorem px_S2 : CFR02B.Obligation R CFR02B.PX.S2 := by
  intro h c _ hq e he
  have hst : step c e ≠ none := he
  simp only [R] at hq
  cases e with
  | borrow => rfl
  | renew => simp [step, hq] at hst
  | «return» => simp [step, hq] at hst

end CFR02B.PX.LTS

#print axioms CFR02B.PX.LTS.px_S2
