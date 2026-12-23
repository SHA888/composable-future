import Research.R02B.PX.CF
import Research.R02B.PX.Spec

/- PX calibration obligation CF-S1 (practice only). -/

namespace CFR02B.PX.CF

open CFR02B.PX.Ev CFR02B.PX.St CFR02B.Hist

theorem labels_run (h : List Ev) : ∀ c, R.run h = some c → labels c = h := by
  induction h using List.reverseRecOn with
  | nil =>
    intro c hc
    simp [CFR02B.Rep.run, R] at hc
    subst hc
    rfl
  | append_singleton h e ih =>
    intro c hc
    rw [CFR02B.Rep.run_snoc] at hc
    cases hr : R.run h with
    | none => simp [hr] at hc
    | some c0 =>
      rw [hr] at hc
      simp only [Option.bind_some, R, step] at hc
      split at hc
      · split at hc
        · cases hc
          simp [labels, ← ih c0 hr]
        · simp at hc
      · simp at hc

theorem px_S1 : CFR02B.Obligation R CFR02B.PX.S1 := by
  intro h c hc hen
  have hst : step c renew ≠ none := hen
  rw [← labels_run h c hc]
  simp only [step] at hst
  split at hst
  · split at hst
    · rename_i hh
      simp only [hadm, Bool.and_eq_true, decide_eq_true_eq] at hh
      obtain ⟨-, hm⟩ := hh
      split at hm
      · rename_i s hs
        exact ⟨s, hs, by simpa using hm⟩
      · simp at hm
    · simp at hst
  · simp at hst

end CFR02B.PX.CF

#print axioms CFR02B.PX.CF.px_S1
