import Research.R02B.PX.LTS
import Research.R02B.PX.Spec

/- PX calibration obligation LTS-S3 (practice only). -/

namespace CFR02B.PX.LTS

open CFR02B.PX.Ev CFR02B.PX.St

theorem px_S3 : CFR02B.Obligation R CFR02B.PX.S3 := by
  intro h c _ he
  have hst : step c «return» ≠ none := he
  simp only [step] at hst
  split at hst
  · assumption
  · simp at hst

end CFR02B.PX.LTS

#print axioms CFR02B.PX.LTS.px_S3
