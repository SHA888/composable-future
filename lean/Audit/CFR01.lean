import ComposableFuture

/-!
# CF-R01 audit module (NON-EXPORTED)

Not imported by `ComposableFuture.lean`; not a `lean_lib` root. Checked with
`lake env lean Audit/CFR01.lean` against the unchanged library at HEAD `df4ab79`.

Rules: no `sorry`, no `axiom`, no edits to exported modules. Every witness
below uses only the existing definitions. Distinct states are separated by
`Empty` vs `Unit` (provably distinct), never by unproved product-type inequality.
-/

namespace CFR01
open ComposableFuture

/-! ## Fixtures -/

/-- Canonical well-formed future with an explicit path. -/
def mk (S T : ParadigmaticState) (p : List ParadigmaticState := []) : ComposableFuture :=
  { S₀ := S, τ := { source := S, path := p, target := T }, S₁ := T, Φ := {T} }

theorem mk_wf (S T : ParadigmaticState) (p : List ParadigmaticState) :
    (mk S T p).well_formed := ⟨rfl, rfl, rfl⟩

def sE : ParadigmaticState := ⟨Empty, Unit, Unit⟩
def sU : ParadigmaticState := ⟨Unit, Unit, Unit⟩

theorem sE_ne_sU : sE ≠ sU := by
  intro h
  have h' : (Empty : Type) = Unit := congrArg ParadigmaticState.assumptions h
  exact (cast h'.symm ()).elim

/-! ## A01 — endpoint-only affordance; unrestricted constructibility -/

/-- A01a: for well-formed futures, the stored anchor set and the recovered
    future-set depend only on the target state. -/
theorem A01a_endpoint_only (F G : ComposableFuture) (hF : F.well_formed)
    (hG : G.well_formed) (h : F.S₁ = G.S₁) :
    F.Φ = G.Φ ∧ F.afforded = G.afforded := by
  refine ⟨by rw [hF.2.2, hG.2.2, h], ?_⟩
  rw [ComposableFuture.afforded_eq_affordanceSet F hF,
      ComposableFuture.afforded_eq_affordanceSet G hG, h]

/-- A01b: two distinct well-formed futures (different recorded history,
    same endpoints) have identical affordances. -/
theorem A01b_history_invisible :
    mk sU sU [sE] ≠ mk sU sU [] ∧ (mk sU sU [sE]).Φ = (mk sU sU []).Φ := by
  refine ⟨fun h => ?_, rfl⟩
  have := congrArg (fun F => F.τ.path) h
  simp [mk] at this

/-- A01c: every target is well-formed-constructible from every source. -/
theorem A01c_universal_construction (S T : ParadigmaticState) :
    ∃ F : ComposableFuture, F.well_formed ∧ F.S₀ = S ∧ F.S₁ = T :=
  ⟨mk S T, mk_wf S T [], rfl, rfl⟩

/-- A01d: `AffordanceSet S` contains futures that are not well-formed. -/
theorem A01d_affordanceSet_admits_ill_formed (S : ParadigmaticState) :
    ∃ F ∈ AffordanceSet S, ¬ F.well_formed := by
  refine ⟨{ S₀ := S, τ := { source := S, path := [], target := S }, S₁ := S, Φ := ∅ },
          rfl, fun h => ?_⟩
  have h3 : (∅ : Set ParadigmaticState) = {S} := h.2.2
  have : S ∈ (∅ : Set ParadigmaticState) := by rw [h3]; rfl
  exact this

/-! ## A02 — the junction state is lost under `seqBind` -/

/-- A02a: concrete seam-loss witness. Different junctions (sE vs sU),
    identical composites. -/
theorem A02a_seam_witness :
    seqBind (mk sU sE) (mk sE sU) rfl = seqBind (mk sU sU) (mk sU sU) rfl ∧
    mk sU sE ≠ mk sU sU := by
  refine ⟨rfl, fun h => sE_ne_sU ?_⟩
  exact congrArg ComposableFuture.S₁ h

/-- A02b (property 3, composition boundary): no function of the composite
    recovers the junction at which it was composed. NOTE (CF-REV-002): this is
    stronger than trace preservation — a complete trace can preserve every
    visited state yet still be produced by several decompositions. A02b is
    evidence about the current model, not a requirement on alternatives. -/
theorem A02b_boundary_unrecoverable :
    ¬ ∃ j : ComposableFuture → ParadigmaticState,
        ∀ (F G : ComposableFuture) (h : F.S₁ = G.S₀), j (seqBind F G h) = F.S₁ := by
  rintro ⟨j, hj⟩
  have h1 := hj (mk sU sE) (mk sE sU) rfl
  have h2 := hj (mk sU sU) (mk sU sU) rfl
  rw [A02a_seam_witness.1] at h1
  exact sE_ne_sU (h1.symm.trans h2)

/-- A02d (property 1, visited states): the junction state sE, visited by the
    first operand, does not occur anywhere in the composite's full vertex
    sequence `source :: path ++ [target]`. This is history loss in the weaker
    sense, independent of any decomposition-recovery requirement. -/
theorem A02d_visited_state_lost :
    sE ∈ (mk sU sE).τ.source :: ((mk sU sE).τ.path ++ [(mk sU sE).τ.target]) ∧
    sE ∉ (seqBind (mk sU sE) (mk sE sU) rfl).τ.source ::
          ((seqBind (mk sU sE) (mk sE sU) rfl).τ.path ++
            [(seqBind (mk sU sE) (mk sE sU) rfl).τ.target]) := by
  refine ⟨by simp [mk], ?_⟩
  simp [seqBind, mk, sE_ne_sU]

/-- A02c: the ADR-0002 specification `F.path ++ [F.S₁] ++ G.path` cannot
    satisfy strict left identity with an empty-path identity: the spec'd
    composite path of `id_S ; F` is never equal to `F.path`. -/
theorem A02c_adr0002_spec_breaks_strict_identity (S : ParadigmaticState)
    (p : List ParadigmaticState) :
    ([] ++ [S] ++ p : List ParadigmaticState) ≠ p := by
  intro h
  have := congrArg List.length h
  simp at this

/-! ## A03 — fork/merge and well-formedness -/

/-- A03a: for well-formed operands, `fork` preserves well-formedness iff the
    targets coincide. -/
theorem A03a_fork_wf_iff (F G : ComposableFuture) (hF : F.well_formed)
    (hG : G.well_formed) : (fork F G).well_formed ↔ G.S₁ = F.S₁ := by
  simp only [ComposableFuture.well_formed, fork, hF.2.2, hG.2.2]
  constructor
  · rintro ⟨-, -, h⟩
    have : G.S₁ ∈ ({F.S₁} ∪ {G.S₁} : Set ParadigmaticState) := Or.inr rfl
    rw [h] at this; exact this
  · intro h; exact ⟨hF.1, hF.2.1, by rw [h, Set.union_self]⟩

/-- A03b: same for `merge`. -/
theorem A03b_merge_wf_iff (F G : ComposableFuture) (hF : F.well_formed)
    (hG : G.well_formed) : (merge F G).well_formed ↔ G.S₁ = F.S₁ := by
  simp only [ComposableFuture.well_formed, merge, hF.2.2, hG.2.2]
  constructor
  · rintro ⟨-, -, h⟩
    have : F.S₁ ∈ ({F.S₁} ∩ {G.S₁} : Set ParadigmaticState) := by rw [h]; rfl
    exact this.2.symm
  · intro h; exact ⟨trivial, trivial, by rw [h, Set.inter_self]⟩

/-- A03c: concrete non-closure witnesses. -/
theorem A03c_witness :
    ¬ (fork (mk sU sE) (mk sU sU)).well_formed ∧
    ¬ (merge (mk sU sE) (mk sU sU)).well_formed := by
  refine ⟨fun h => ?_, fun h => ?_⟩
  · exact sE_ne_sU ((A03a_fork_wf_iff _ _ (mk_wf _ _ _) (mk_wf _ _ _)).1 h).symm
  · exact sE_ne_sU ((A03b_merge_wf_iff _ _ (mk_wf _ _ _) (mk_wf _ _ _)).1 h).symm

/-- A03d (positive control): `parTensor` does preserve well-formedness. -/
theorem A03d_parTensor_wf (F G : ComposableFuture) (hF : F.well_formed)
    (hG : G.well_formed) : (parTensor F G).well_formed := by
  refine ⟨rfl, rfl, ?_⟩
  ext s
  simp only [parTensor, hF.2.2, hG.2.2, Set.mem_singleton_iff, Set.mem_setOf_eq]
  constructor
  · rintro ⟨a, rfl, b, rfl, rfl⟩; rfl
  · rintro rfl; exact ⟨_, rfl, _, rfl, rfl⟩

/-- A03e: `fork` forgets the right operand except for its anchors. -/
theorem A03e_fork_forgets_right (F G G' : ComposableFuture) (h : G.Φ = G'.Φ) :
    fork F G = fork F G' := by
  simp [fork, h]

/-! ## A04 — `FutureIso.phi` -/

/-- A04a: on well-formed futures, `FutureIso` forces strict target equality. -/
theorem A04a_strict_target (F G : ComposableFuture) (hF : F.well_formed)
    (hG : G.well_formed) (e : FutureIso F G) : F.S₁ = G.S₁ := by
  have h := e.phi
  rw [hF.2.2, hG.2.2] at h
  exact Set.singleton_eq_singleton_iff.mp h

/-- A04b (relation level): on well-formed futures the `tgt` witness adds no
    constraint to the setoid relation beyond strict target equality. -/
theorem A04b_relation_characterisation (F G : ComposableFuture) (hF : F.well_formed)
    (hG : G.well_formed) :
    Nonempty (FutureIso F G) ↔
      Nonempty (StateIso F.S₀ G.S₀) ∧ Nonempty (TrajectoryEquiv F.τ G.τ) ∧ F.S₁ = G.S₁ := by
  constructor
  · rintro ⟨e⟩; exact ⟨⟨e.src⟩, ⟨e.traj⟩, A04a_strict_target F G hF hG e⟩
  · rintro ⟨⟨s⟩, ⟨t⟩, h⟩
    obtain ⟨S₀, τ, S₁, Φ⟩ := F
    obtain ⟨S₀', τ', S₁', Φ'⟩ := G
    simp only at h s t
    subst h
    exact ⟨{ src := s, traj := t, tgt := StateIso.refl _,
             phi := by rw [hF.2.2, hG.2.2] }⟩

def sB : ParadigmaticState := ⟨Bool, Unit, Unit⟩

def swapIso : StateIso sB sB :=
  { assumptions := ⟨not, not, Bool.not_not, Bool.not_not⟩,
    constraints := Equiv.refl _, infrastructure := Equiv.refl _ }

/-- A04c (data level): the `tgt` witness is NOT redundant as data — the same
    well-formed future admits two `FutureIso` self-witnesses that differ in `tgt`. -/
theorem A04c_tgt_not_unique :
    ∃ e₁ e₂ : FutureIso (mk sB sB) (mk sB sB), e₁.tgt ≠ e₂.tgt := by
  refine ⟨FutureIso.refl _, { FutureIso.refl _ with tgt := swapIso }, fun h => ?_⟩
  have := congrArg (fun i : StateIso sB sB => i.assumptions true) h
  change (true : Bool) = false at this
  exact Bool.noConfusion this

/-- A04d: the general obligation behind the `phi := sorry` field implies
    universal commutativity of `Prod` at the type level. -/
theorem A04d_phi_obligation_strength
    (H : ∀ F G : ComposableFuture, (parTensor F G).Φ = (parTensor G F).Φ) :
    ∀ A B : Type, (A × B) = (B × A) := by
  intro A B
  let a : ParadigmaticState := ⟨A, Unit, Unit⟩
  let b : ParadigmaticState := ⟨B, Unit, Unit⟩
  have h := H (mk a a) (mk b b)
  have mem : paradigmaticTensor a b ∈ (parTensor (mk a a) (mk b b)).Φ :=
    ⟨a, rfl, b, rfl, rfl⟩
  rw [h] at mem
  obtain ⟨x, hx, y, hy, hxy⟩ := mem
  simp only [mk, Set.mem_singleton_iff] at hx hy
  subst hx hy
  exact congrArg ParadigmaticState.assumptions hxy

/-! ## A05 — trivial grading -/

theorem A05a_grading_trivial (a b : TrajectoryType) : a = b := rfl

theorem A05b_named_classes_collapse :
    statelessType = linearType ∧ linearType = branchingType := ⟨rfl, rfl⟩

/-- The index is phantom: the indexed types coincide. -/
theorem A05c_index_phantom :
    IndexedFuture statelessType = IndexedFuture branchingType := rfl

/-- Indexed affordances depend only on the endpoint. -/
theorem A05d_indexed_affordance_endpoint_only {t : TrajectoryType}
    (F G : IndexedFuture t) (h : F.S₁ = G.S₁) : F.Φ = G.Φ := by
  simp [IndexedFuture.Φ, h]

/-! ## A07 — parallel history is erased -/

theorem A07a_parTensor_path_nil (F G : ComposableFuture) :
    (parTensor F G).τ.path = [] := rfl

/-- `parTensor` ignores operand paths entirely. -/
theorem A07b_parTensor_history_blind (F G F' G' : ComposableFuture)
    (h0 : F.S₀ = F'.S₀) (h1 : F.S₁ = F'.S₁) (k0 : G.S₀ = G'.S₀) (k1 : G.S₁ = G'.S₁)
    (hΦ : F.Φ = F'.Φ) (kΦ : G.Φ = G'.Φ) :
    parTensor F G = parTensor F' G' := by
  simp [parTensor, h0, h1, k0, k1, hΦ, kΦ]

/-! ## A08 — `Laws.closure` is a tautology of its form -/

/-- Any value whatsoever satisfies the statement shape of `closure`. -/
theorem A08a_closure_shape_trivial {α : Sort _} (x : α) : ∃ y : α, x = y := ⟨x, rfl⟩

end CFR01

/-! ## Axiom report -/
#print axioms CFR01.A01a_endpoint_only
#print axioms CFR01.A01b_history_invisible
#print axioms CFR01.A01c_universal_construction
#print axioms CFR01.A01d_affordanceSet_admits_ill_formed
#print axioms CFR01.A02a_seam_witness
#print axioms CFR01.A02b_boundary_unrecoverable
#print axioms CFR01.A02d_visited_state_lost
#print axioms CFR01.A02c_adr0002_spec_breaks_strict_identity
#print axioms CFR01.A03a_fork_wf_iff
#print axioms CFR01.A03b_merge_wf_iff
#print axioms CFR01.A03c_witness
#print axioms CFR01.A03d_parTensor_wf
#print axioms CFR01.A03e_fork_forgets_right
#print axioms CFR01.A04a_strict_target
#print axioms CFR01.A04b_relation_characterisation
#print axioms CFR01.A04c_tgt_not_unique
#print axioms CFR01.A04d_phi_obligation_strength
#print axioms CFR01.A05a_grading_trivial
#print axioms CFR01.A05b_named_classes_collapse
#print axioms CFR01.A05c_index_phantom
#print axioms CFR01.A05d_indexed_affordance_endpoint_only
#print axioms CFR01.A07a_parTensor_path_nil
#print axioms CFR01.A07b_parTensor_history_blind
#print axioms CFR01.A08a_closure_shape_trivial
