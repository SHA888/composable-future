import ComposableFuture

/-! CF-R01 R01.3 — axiom audit of exported declarations cited by the paper or
    by TODO/ADR gates. NON-EXPORTED. -/

open ComposableFuture

-- Paper-tagged [Lean: …] claims (actual qualified names)
#print axioms ComposableFuture.well_formed
#print axioms ComposableFuture.ComposableFuture.afforded_eq_affordanceSet
#print axioms ComposableFuture.left_identity
#print axioms ComposableFuture.right_identity
#print axioms ComposableFuture.closure
#print axioms ComposableFuture.seqBind_well_formed
#print axioms ComposableFuture.seqBind_assoc
#print axioms ComposableFuture.weak_assoc_affordance
#print axioms ComposableFuture.affordanceSet_nonempty
#print axioms ComposableFuture.seqBind_Φ_eq
#print axioms ComposableFuture.seqBind_mem_affordanceSet
-- Other claims referenced in paper text / ADR-0003 / TODO
#print axioms ComposableFuture.parTensor_comm_iso
#print axioms ComposableFuture.parTensor_comm_iso_self_inv
#print axioms ComposableFuture.parTensor_component_order
#print axioms ComposableFuture.parTensor_comm_implies_prod_comm
#print axioms ComposableFuture.parTensor_not_comm_of_type_ne
#print axioms ComposableFuture.assoc_stateless
#print axioms ComposableFuture.IndexedFuture.assoc
#print axioms ComposableFuture.IndexedFuture.left_id
#print axioms ComposableFuture.IndexedFuture.right_id
#print axioms ComposableFuture.EffectfulFuture.seq_assoc
#print axioms ComposableFuture.EffectfulFuture.seq_left_id
#print axioms ComposableFuture.EffectfulFuture.seq_right_id
#print axioms ComposableFuture.kleisli_left_id
#print axioms ComposableFuture.kleisli_right_id
#print axioms ComposableFuture.kleisli_assoc
#print axioms ComposableFuture.detToProb_id
#print axioms ComposableFuture.detToProb_comp
#print axioms ComposableFuture.weak_assoc_states
#print axioms ComposableFuture.weak_assoc_corollary
#print axioms ComposableFuture.instSetoidComposableFuture
