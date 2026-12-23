import Research.R02B.PX.LTS
import Research.R02B.PX.Spec

/- PX calibration obligation LTS-S1 (practice only). -/

namespace CFR02B.PX.LTS

open CFR02B.PX.Ev CFR02B.PX.St CFR02B.Hist

theorem inv (h : List Ev) :
    ∀ c, R.run h = some c → c.status = OnLoan →
      ∃ s, afterLast borrow h = some s ∧ (c.renewed = false → renew ∉ s) := by
  induction h using List.reverseRecOn with
  | nil =>
    intro c hc hs
    simp [CFR02B.Rep.run, R] at hc
    subst hc
    simp at hs
  | append_singleton h e ih =>
    intro c hc hs
    rw [CFR02B.Rep.run_snoc] at hc
    cases hr : R.run h with
    | none => simp [hr] at hc
    | some c0 =>
      rw [hr] at hc
      cases e with
      | borrow =>
        refine ⟨[], afterLast_snoc_self _ _, ?_⟩
        simp
      | renew =>
        simp only [Option.bind_some, R, step] at hc
        split at hc
        · rename_i hg
          obtain ⟨s, hs0, -⟩ := ih c0 hr hg.1
          refine ⟨s ++ [renew], ?_, ?_⟩
          · rw [afterLast_snoc_ne (by decide), hs0]
            rfl
          · intro hf
            cases hc
            simp at hf
        · simp at hc
      | «return» =>
        simp only [Option.bind_some, R, step] at hc
        split at hc
        · cases hc
          simp at hs
        · simp at hc

theorem px_S1 : CFR02B.Obligation R CFR02B.PX.S1 := by
  intro h c hc hen
  have hst : step c renew ≠ none := hen
  simp only [step] at hst
  split at hst
  · rename_i hg
    obtain ⟨s, hs, hnr⟩ := inv h c hc hg.1
    exact ⟨s, hs, hnr hg.2⟩
  · simp at hst

end CFR02B.PX.LTS

#print axioms CFR02B.PX.LTS.px_S1
