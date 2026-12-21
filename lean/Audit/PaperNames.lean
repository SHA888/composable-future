import ComposableFuture

/-! CF-R01 R01.3 — qualified-name check: names exactly as printed in the paper's
    `[Lean: …]` tags. Errors here are EXPECTED evidence, not build failures. -/

#check @Laws.left_identity
#check @Laws.right_identity
#check @Laws.closure
#check @Laws.seqBind_well_formed
#check @Laws.seqBind_assoc
#check @WeakAssoc.weak_assoc_affordance
#check @ComposableFuture.well_formed
#check @afforded_eq_affordanceSet
#check @affordanceSet_nonempty
#check @seqBind_Φ_eq
#check @seqBind_mem_affordanceSet
