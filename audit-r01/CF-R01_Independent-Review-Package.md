# CF-R01 — Pre-Submission Validation: Independent Review Package

**Version:** 1.0 | **Date:** 2026-12-22 | **Gate:** TODO.md P6.2.0
**Authorization:** CF-DEC-009 (execution), with CF-DEC-001…008 applied
**Location:** local worktree `../composable-future-cf-r01`, branch `audit/cf-r01` (local only; nothing pushed, committed, or published)
**Nature:** AI-assisted reproducibility and falsification audit. Machine-checked statements are marked **[Lean ✓]**. Arguments that were not machine-checked are marked **[argument]**. This is not human peer review.

---

## 0. Summary for the researcher

1. **Build reproduced.** `lake build` exits 0 (3298 jobs) at the published code (`lean/` and `paper/` are byte-identical to tags `code-v0.2` and `paper-v0.2`). Exactly one `sorry` (`parTensor_comm_iso.phi`). No user `axiom` declarations. Every paper-tagged theorem is free of `sorryAx`; they use only `propext`, `Quot.sound`, and `Classical.choice` (the last via Mathlib PMF).
2. **All four CF-R00 counterexample claims (A01–A04) are machine-checked as true** under the existing definitions, without `sorry` or new axioms. A05 and A07 are also machine-checked. A08's closure triviality is confirmed.
3. **Two verified findings go beyond CF-R00:**
   - **A04d [Lean ✓]:** the obligation behind `phi := sorry` implies `∀ A B : Type, A × B = B × A`. So the sorry is not a pending proof. `parTensor_comm_iso`, as typed, cannot be completed without an axiom at least that strong. Yet the paper calls it "fully proved".
   - **A02c [Lean ✓]:** the ADR-0002 spec `path ++ [F.S₁] ++ path` is incompatible with strict identity given an empty-path identity. This explains, but does not record, the silent divergence.
4. **Recommended gate outcome: not PASS.** CONDITIONAL PASS is available only with your written acceptance of the critical items in §6. My recommendation by track is also in §6.

---

## 1. Provenance (R01.1)

| Item | Value |
|---|---|
| HEAD | `df4ab790066f785bd37492371e7ef4c46e7c306e` (clean tree at worktree creation) |
| `paper-v0.2` | `5c28cba2…` · `code-v0.2` `461bc098…` |
| Diff `code-v0.2..HEAD` and `paper-v0.2..HEAD` over `lean/` and `paper/` | **empty** (only README/doc commits since) |
| Paper DOI v0.2 / code DOI | 10.5281/zenodo.20250638 / 10.5281/zenodo.20300703 (DOI bytes **not** downloaded and compared; outstanding) |
| Toolchain | `leanprover/lean4:v4.30.0-rc1` (Lean commit `714601ba`), Lake 5.0.0 |
| Mathlib | rev `0c154d67103f…` (inputRev `v4.30.0-rc1`) |
| sha256 | lean-toolchain `13998846…`, lakefile.lean `d2942400…`, lake-manifest.json `6a0dec4c…`, paper .tex `2fb7a4a9…`, paper .pdf `8d117d84…` |
| CF-R00 §7 blob SHAs | **all 19 match HEAD exactly**, so CF-R00 audited the same snapshot |

Dependency packages were copied from the main checkout's `.lake/packages`, not re-fetched. Project build artifacts were rebuilt from scratch (no `lean/.lake/build` existed in the worktree).

## 2. Build reproduction (R01.2)

`logs/lake-build.log`: `Build completed successfully (3298 jobs)`, exit 0, ~19 s.
One warning: `Equivalence.lean:212:4: declaration uses 'sorry'`.

Token inventory over `lean/ComposableFuture**` (excluding `.lake`):

| Kind | Real occurrences | Comment-only occurrences |
|---|---|---|
| `sorry` | 1 — `Equivalence.lean:230` (`phi := sorry`) | 3 (Equivalence.lean 53, 208, 209) |
| `admit` | 0 | 0 |
| `axiom` | 0 | — |
| `opaque` / `unsafe` / `implemented_by` | 0 | — |

## 3. Axiom audit and qualified-name check (R01.3)

`logs/axioms.log`, via `Audit/Axioms.lean`:

- `sorryAx`: **only** `parTensor_comm_iso`. No other audited declaration depends on it, including the `Setoid` instance and `parTensor_comm_iso_self_inv`.
- Axiom-free: `left_identity`, `closure`, `seqBind_well_formed`, `weak_assoc_affordance`, `affordanceSet_nonempty`, `seqBind_Φ_eq`, `seqBind_mem_affordanceSet`, `parTensor_component_order`, `parTensor_comm_implies_prod_comm`, `parTensor_not_comm_of_type_ne`.
- `[propext]`: `right_identity` (the paper's claim "uses only propext" is confirmed), `seqBind_assoc`, `assoc_stateless`, `IndexedFuture.{assoc,left_id,right_id}`, `EffectfulFuture.seq_{assoc,left_id,right_id}`.
- `[propext, Quot.sound]`: `afforded_eq_affordanceSet`, `parTensor_comm_iso_self_inv`. The `Setoid` instance uses `[Quot.sound]`.
- `[propext, Classical.choice, Quot.sound]`: all Kleisli/PMF results (inherited from Mathlib `PMF`). These are standard axioms, consistent with the "no new axioms" claim.
- `seqBind_assoc` proof term contains `List.append_assoc` (`logs/proofterm.log`), so the **ADR-0002 gate is met**.

**Qualified-name check** (`logs/papernames.log`): **none of the 11 paper `[Lean: …]` tags resolves as printed.** `Laws.` and `WeakAssoc.` are file names, not namespaces. The actual names are `ComposableFuture.left_identity` and similar. `well_formed` and `afforded_eq_affordanceSet` live under the doubled namespace `ComposableFuture.ComposableFuture.*`. Consequence: traceability. A reader or reviewer cannot `#check` the paper's citations verbatim. No mathematical consequence.

## 4. Findings with reconciled classification and verified evidence (R01.4)

All witnesses are in `lean/Audit/CFR01.lean` (non-exported; `lake env lean` exit 0; zero `sorryAx`; `logs/cfr01.log`).
Classification key: (1) new defect · (2) acknowledged limitation · (3) intentional decision · (4) explicitly deferred · (5) contradiction requiring verification.

### A01 — Endpoint-only affordance · reconciled class **3 + 4**, residual **1**
- **[Lean ✓] A01a:** well-formed F, G with `F.S₁ = G.S₁` give `F.Φ = G.Φ` and `F.afforded = G.afforded`.
- **[Lean ✓] A01b:** two *distinct* well-formed futures (paths `[sE]` vs `[]`, same endpoints) have equal Φ.
- **[Lean ✓] A01c:** for all S, T there is a well-formed F : S → T.
- **[Lean ✓] A01d:** `AffordanceSet S` contains non-well-formed futures.
- **Scientific consequence.** The S₁-only design is the accepted ADR-0005 Option B, and unrestricted reachability is the deferred OP5, so neither is new. But together they mean the recorded path is **unobservable by the affordance component**. The paper's motivating gloss ("path-dependence … τ may depend on history", "Φ: new compositions that become possible") has no formal counterpart in which history changes what is afforded. This is not a wording issue. It bounds what Paper 1 can claim about path-dependence: path-dependence is *recorded*, not *consequential*. A01d is new but minor.

### A02 — Junction lost in `seqBind` · reconciled class **1 (new defect)**
- **[Lean ✓] A02a:** `seqBind (U→E) (E→U) = seqBind (U→U) (U→U)` while `(U→E) ≠ (U→U)`.
- **[Lean ✓] A02b:** no function `j` on composites satisfies `j (seqBind F G h) = F.S₁` for all F, G. The junction is information-theoretically gone, not merely unexposed.
- **[Lean ✓] A02c:** `[] ++ [S] ++ p ≠ p` for all S, p. So ADR-0002's own specification cannot satisfy strict identity with an empty-path identity, and ADR-0002's text ("identity laws remain conditional on well_formed") is mathematically wrong about this.
- **History:** ADR-0002 (Accepted) and `proofs/notes.md:146` specify `F.τ.path ++ [F.S₁] ++ G.τ.path`. Commit `1a857bb` implemented `F.τ.path ++ G.τ.path` with no ADR amendment. Same in `IndexedFuture.seqBind` and `EffectfulFuture.seq`.
- **Scientific consequence.** `seqBind_assoc` remains true and substantive (it uses `List.append_assoc`). What fails is the paper's semantic reading: §3.1/§1 say `path` "records the sequence of intermediate paradigmatic states". Under the implemented definition, the *join point* of every composition is not recorded, so the path is not a complete record of visited states. The "substantive associativity" claim is therefore associativity of a lossy trace. Disposition is deferred per CF-DEC-006; see §5.

### A03 — Fork/merge vs well-formedness · reconciled class **2 + 1**
- **[Lean ✓] A03a/b:** for well-formed F, G: `(fork F G).well_formed ↔ G.S₁ = F.S₁`, and the same for `merge`. This is an exact characterization, stronger than CF-R00's counterexample.
- **[Lean ✓] A03c:** concrete non-closure witnesses (targets sE vs sU).
- **[Lean ✓] A03d (positive control):** `parTensor` preserves well-formedness.
- **[Lean ✓] A03e:** `fork F G` depends on G **only through `G.Φ`**: `G.Φ = G'.Φ → fork F G = fork F G'`.
- **Scientific consequence.** Fork and merge are well-formedness-preserving only in the degenerate case where both branches end in the same state, so for branching futures they leave the well-formed fragment on which all identity laws are proved. The paper's contribution list ("four primitive operators with categorical semantics", "well-formedness preservation") is supported for `seqBind` and `parTensor` only. A03e also bears on §8 (see A06). The left-biased deferral is documented (class 2). The non-closure is not documented anywhere (class 1).

### A04 — `FutureIso.phi` · reconciled class **3 (sorry) + 1 (newly verified strength) + 5 → resolved**
Per scientific requirement 2, strict equality and redundancy are kept separate:
- **[Lean ✓] A04a (strict equality):** on well-formed futures, `FutureIso F G → F.S₁ = G.S₁`.
- **[Lean ✓] A04b (relation-level redundancy):** on well-formed futures, `Nonempty (FutureIso F G) ↔ Nonempty (StateIso F.S₀ G.S₀) ∧ Nonempty (TrajectoryEquiv F.τ G.τ) ∧ F.S₁ = G.S₁`. As a **relation** (the Setoid), the `tgt : StateIso` field imposes no constraint beyond strict target equality.
- **[Lean ✓] A04c (data-level non-redundancy):** the `tgt` witness is **not** redundant as data. The same well-formed future has two `FutureIso` self-witnesses differing in `tgt` (identity vs Bool negation). Strict equality therefore does **not** establish that `StateIso` is redundant. It establishes only that `tgt` is unconstrained by the relation and carries an automorphism that nothing downstream uses.
- **[Lean ✓] A04d (new):** `(∀ F G, (parTensor F G).Φ = (parTensor G F).Φ) → ∀ A B : Type, A × B = B × A`.
- **[argument] A04e:** `A × B = B × A` fails for `Bool, Unit` in the standard set-theoretic semantics of Lean's type theory, so it is not provable in Lean. Hence `parTensor_comm_iso` **cannot be completed** as typed without adding an axiom. The ADR-0003 claim that the statement is also *irrefutable* remains an unverified meta-claim. Not checked; not needed for the consequence.
- **Limitation of A04:** Lean cannot exhibit a concrete pair of provably *distinct* but isomorphic states (the same independence phenomenon). So "FutureIso is strictly finer than target isomorphism" cannot be witnessed concretely. Only the conditional `F.S₁ ≠ G.S₁ → IsEmpty (FutureIso F G)` holds, which is immediate from A04a.
- **Scientific consequence.** The phi sorry is accepted under the amended Phase 5 gate (class 3), and that status is preserved. But the paper's Conclusion says commutativity up to braiding "is **fully proved** (`parTensor_comm_iso`)" and in the next sentence reports a sorry on the same declaration. A04d shows the gap is permanent under the current `FutureIso` design, so "fully proved" is a verified overclaim, not a wording issue. The defect lies in `phi : F.Φ = G.Φ`: it demands strict equality where the rest of `FutureIso` is up-to-isomorphism. That is the CF-R00 A04 diagnosis, now machine-checked.

### A05 — Trivial grading · reconciled class **2 (code) + 1 (paper)**
- **[Lean ✓] A05a–c:** all `TrajectoryType` values are equal. `statelessType = linearType = branchingType`. `IndexedFuture statelessType = IndexedFuture branchingType` (phantom index).
- **[Lean ✓] A05d:** indexed affordances depend only on the endpoint.
- Paper §5.3 presents `t = (name : String, isStateless : Bool)` and claims fine-grained type-level tracking. The code (honestly, in comments) uses `Unit`.
- **Scientific consequence.** Contribution 4 ("indexed monad construction resolving associativity under path-dependence via Orchard et al.") has no content beyond `seqBind_assoc`. With a one-element grading, the graded laws are the ungraded laws. This removes a listed contribution, so it is substantive. A further stale artifact: `Indexed.lean` still contains the block "Indexed Endpoint-Extraction Associativity … Both are open Phase 2 refactors" above a path-concatenating proof.

### A06 — Novelty / §8 criterion · reconciled class **4**, residual **1**; requirement 3 applied
- **Unsupported, not contradictory.** §8 says membership "is decidable in principle" and also that "decidability … [is] operationalized … in Papers 2–3". No mathematical contradiction is proved or claimed. The two sentences are in tension, and the first is unsupported:
  - **[argument]** in Lean's classical logic every proposition is (noncomputably) decidable, so "decidable in principle" is either trivially true or, read computationally, unsupported. No decision procedure, no fixed generator vocabulary, and no loss criterion exist in the formalization (`ParadigmaticState` has no `DecidableEq`; its fields are `Type`).
- **[Lean ✓] bearing on the worked example:** by A03e, `fork` discards the right operand's trajectory and target. So "LLM >>= tool-call >>= retrieval | control-flow … with no loss" cannot hold under Paper 1's semantics if loss is measured on trajectories. The example's "no loss" is unsupported by the formal operator it uses.
- Prior-art comparison (Behr & Sobociński 2020; Cicala 2026 postdates v0.2; free/path categories) was **not** performed in R01. It is outstanding.

### A07 — Parallel history erased · reconciled class **3**, residual **5 → confirmed**
- **[Lean ✓] A07a:** `(parTensor F G).τ.path = []` always.
- **[Lean ✓] A07b:** `parTensor` ignores operand paths entirely.
- **Consequence:** OP3's "bisimulation sub-problem ✓" for the tensor is discharged by `PathIso.nil` between two empty paths. It is vacuous for `parTensor`. The design is accepted, but the claim must be scoped.

### A08 — Proof/claim audit · reconciled class **1 (paper) + 3 (sorry) + 5 → resolved**
- **[Lean ✓] A08a:** the statement shape of `Laws.closure` (`∃ H, seqBind F G h = H`) is inhabited for any term whatsoever, so it carries no content.
- The paper states closure as `∀ F, G ∈ 𝓕 : F >>= G ∈ 𝓕` (composability condition omitted) and glosses it as "any composition of valid futures is itself a valid future". That gloss is `seqBind_well_formed`, which is proved and axiom-free, not `closure`.
- Build, sorry and axiom status are now reproduced (§2–3).

### Additional verified mismatches (requirement 1: consequences evaluated)

| Paper claim | Verified status | Consequence |
|---|---|---|
| §3 "the formalization shows [morphism / affordance / probabilistic readings] mutually consistent (the same operators and laws hold under all three)" | No theorem relates `ComposableFuture`/`seqBind` to `ProbabilisticFuture`/`kleisliBind`. The probabilistic module defines no fork, merge or tensor. `detToProb_comp` embeds plain functions, not futures. | **Unsupported claim.** Removes a stated consistency result, so it is substantive. |
| Conclusion "fully proved (`parTensor_comm_iso`)" | Depends on `sorryAx`; A04d shows it cannot be completed as typed | Verified overclaim |
| `[Lean: Laws.*]` tags | Do not resolve (§3) | Traceability only |

## 5. A02 alternatives for a separate researcher decision (R01.7, CF-DEC-006)

None is implemented, and no ADR is amended. Statements marked [sketch] are **not** machine-checked and are proposed for CF-R02 verification.

**A. Keep the implementation; define `path` as designated events.**
`path` records only explicitly designated intermediate events; junctions of composition are not events.
- Laws: unchanged. Strict identity and associativity are already proved.
- Cost: the paper's "records the sequence of intermediate states" and path-dependence claims must narrow. A02b becomes a stated property rather than a defect. A01's "recorded, not consequential" point stands.
- Risk: the trace semantics becomes partly arbitrary (who designates?). It weakens the substantive-associativity narrative, though not the theorem.

**B. Junction-preserving trace while keeping strict laws.** Two candidates. CF-DEC-006's caution is borne out: neither requires laws up to isomorphism.
- **B1 vertex trace incl. endpoints** [sketch]: `path` = full vertex list `[S₀, …, S₁]` (non-empty). Well-formedness: `head = S₀`, `last = S₁`. Identity path `[S]`. Composition `p ++ q.tail`. Then for well-formed F: `[S₀] ++ p.tail = p` gives strict left identity, `p ++ [S₁].tail = p` gives strict right identity, and associativity `(p ++ q.tail) ++ r.tail = p ++ (q ++ r.tail).tail` holds whenever q is non-empty, i.e. under well-formedness. The junction is recoverable as an element of the composite. Cost: associativity becomes conditional on well-formedness, as identity already is.
- **B2 edge trace (free category on a graph)** [sketch]: a trajectory is a chained list of edges `(Sᵢ, Sᵢ₊₁)`; identity `[]`; composition `++`. Strict identity and associativity follow unconditionally from list laws, and junctions are the edge endpoints. Consequences: (i) a future from A to B with A ≠ B now needs at least one primitive edge, which **restricts A01c's universal constructibility**; whether that is a feature (admissibility) or a regression is for you to decide. (ii) The sequential fragment becomes literally the free category on a graph (Fong–Spivak §3.2.1), which **sharpens the A06 novelty challenge**.
- Both B variants interact with `PathIso`/`TrajectoryEquiv` (lengths change) and with Option B's identity. Both require an ADR-0002 supersession plus a Zenodo note, since the v0.2 artifact would change.

**C. Equivalence relation instead of strict equality.**
Adopt the ADR-0002 spec (`p ++ [F.S₁] ++ q`). By A02c, strict identity then fails, so identity holds only modulo **stutter equivalence** on the full vertex sequence `S₀ :: path ++ [S₁]` (collapse consecutive duplicates), which is standard in temporal logic and process theory.
- Cost: every operator must be shown to be a congruence for the equivalence; the laws hold in the quotient. This interacts with `FutureIso` (which already has its own A04 issue), so the two equivalences should be designed together.
- Benefit: keeps the ADR-0002 text nearly intact and makes the categorical content explicit.

**Cross-cutting:** none of A, B or C changes A01. With `Φ = {S₁}`, affordances stay history-blind under every option. Making history *consequential* is the separate CF-R00 §3 research question (admissibility / enabled continuations).

## 6. Gate assessment (CF-DEC-007)

| Item | Status |
|---|---|
| R01.1 Provenance | Complete. DOI-byte comparison outstanding (non-critical: tags and blob hashes match) |
| R01.2 Build | Complete |
| R01.3 Axioms / names | Complete |
| R01.4 Counterexamples | Complete for A01–A05, A07 and A08. A06 is not Lean-formalizable as stated (argument given) |
| R01.5 Claim matrix | Complete (Appendix A) |
| R01.6 Mismatch consequences / errata list | Complete (§4, Appendix B); **not applied** |
| R01.7 A02 alternatives | Complete (§5); decision outstanding by design |
| R01.8 CLAUDE.md proposal | Complete (Appendix C); approval outstanding |
| Prior-art comparison (CF-R00 gate) | **Outstanding** |
| Human specialist review | **Outstanding** |

**Critical items outstanding or failed:**
1. A02: verified defect against an accepted ADR; disposition deferred.
2. A04d: published "fully proved" claim is verified false under the current design.
3. A05 + "mutually consistent readings": two listed contributions lack formal support.
4. Prior-art comparison not done.

**Outcome:** **PASS is excluded.** Status: **pending your decision between CONDITIONAL PASS and FAIL.**

Recommendation:
- **FAIL** for submitting v0.2 unchanged to the ACT *archival* research-paper track. Its stated contributions do not survive this audit as written.
- **CONDITIONAL PASS** is defensible for a *non-archival* ACT research-talk abstract (≤2 pp), **if** you accept items 1–4 in writing and the abstract states the verified scope: substantive associativity of a lossy trace; fork/merge outside the well-formed fragment; braiding open at the affordance level; prior-art comparison pending.

## Appendix A — Claim-to-theorem matrix (R01.5)

| Paper claim | Lean declaration (actual name) | Hypotheses | Axioms | Actual scope | Status |
|---|---|---|---|---|---|
| Def. well-formedness | `ComposableFuture.ComposableFuture.well_formed` | — | none | as stated | ✓ |
| `afforded F = AffordanceSet S₁` | `…ComposableFuture.afforded_eq_affordanceSet` | wf F | propext, Quot.sound | as stated | ✓ |
| Left identity | `ComposableFuture.left_identity` | wf F | none | strict, wf only | ✓ |
| Right identity ("only propext") | `ComposableFuture.right_identity` | wf F | propext | strict, wf only | ✓ |
| Closure "valid ∘ valid is valid" | `ComposableFuture.closure` | composable | none | **contentless** (A08a); the real result is `seqBind_well_formed` | ✗ mis-cited |
| Well-formedness preservation | `ComposableFuture.seqBind_well_formed` | wf F, wf G, composable | none | `seqBind` only; false for fork/merge in general (A03) | ✓ / scope |
| General associativity (substantive) | `ComposableFuture.seqBind_assoc` | composable | propext | strict; term uses `List.append_assoc`; trace loses junctions (A02) | ✓ / semantics |
| Stateless associativity | `ComposableFuture.assoc_stateless` | stateless | propext | specialization | ✓ |
| Indexed monad construction | `IndexedFuture.{assoc,left_id,right_id}` | — | propext | grading trivial (A05) | ✓ formally / ✗ as contribution |
| Weak associativity | `ComposableFuture.weak_assoc_affordance` | composable | none | S₀/S₁ equality only | ✓ |
| OP2 non-empty affordance set | `ComposableFuture.affordanceSet_nonempty` | — | none | as stated | ✓ |
| OP4 Φ composition | `seqBind_Φ_eq`, `seqBind_mem_affordanceSet` | composable | none | `rfl` by definition | ✓ (definitional) |
| OP3 setoid | `instSetoidComposableFuture` | — | Quot.sound | coarse at targets (A04a/b) | ✓ / scope |
| ⊗ commutative up to iso "fully proved" | `ComposableFuture.parTensor_comm_iso` | — | **sorryAx** | phi permanently open (A04d) | ✗ overclaim |
| Non-commutativity (conditional) | `parTensor_not_comm_of_type_ne`, `parTensor_comm_implies_prod_comm`, `parTensor_component_order` | type inequality | none | as stated | ✓ |
| Kleisli laws | `kleisli_{left_id,right_id,assoc}` | — | propext, choice, Quot.sound | Markov kernels; pointwise | ✓ |
| Det → prob conservativity | `detToProb_{id,comp}` | — | std | functions only, not futures | ✓ / scope |
| Three readings mutually consistent | — | — | — | no theorem | ✗ unsupported |
| §8 decidability of composition | — | — | — | no formal object | ✗ unsupported (not contradictory) |

## Appendix B — Candidate errata list for a future v0.3 (R01.6; NOT applied)

1. §1 / §3.1 / §4: path "records intermediate states", pending the A02 decision.
2. §4 Closure: replace the citation with `seqBind_well_formed`, or restate `closure` honestly.
3. §1 contributions 2 and 5: scope fork/merge outside the well-formed fragment (A03a/b).
4. §5.3 indexed monad: state the trivial grading; withdraw or downgrade contribution 4.
5. §3 readings: remove "the formalization shows them mutually consistent", or add the theorem.
6. §7 OP3 / Conclusion: replace "fully proved" with an exact statement (state and trajectory components proved; affordance component not provable under strict `phi`).
7. §7 OP3: scope "bisimulation sub-problem ✓" for `parTensor` (vacuous, A07).
8. §8: drop "decidable in principle" or define the decision problem; re-examine "no loss" for `fork` (A03e).
9. All `[Lean: …]` tags: use resolvable fully qualified names.
10. Path-dependence narrative: "recorded, not consequential" (A01), unless redesigned.

## Appendix C — `.github/CLAUDE.md` stale-guidance proposal (R01.8, CF-DEC-008; NOT applied)

Stale statements (verified against HEAD):

| Line(s) / section | Stale text | Current fact | Proposed replacement |
|---|---|---|---|
| Architecture: `Future.lean` | "`AffordanceSet` is currently `Unit` … not yet wired in due to a universe mismatch" | `AffordanceSet S : Set ComposableFuture`; Φ stored as `Set ParadigmaticState` (ADR-0005) | "4-tuple with state-anchored `Φ : Set ParadigmaticState`; `afforded` recovers the paper's 𝒫(F); well-formedness forces `Φ = {S₁}`." |
| Architecture: `Operators.lean` | "endpoint-only v0.1 semantics … `seqBind` … discards intermediate trajectory data" | `seqBind` concatenates paths (without junction, see CF-R01 A02); fork/merge left-biased; parTensor path `[]` | State the current semantics, including the A02 junction caveat |
| Architecture: `Laws.lean` | "endpoint-extraction associativity" | `seqBind_assoc` substantive via `List.append_assoc` | Update |
| Architecture: `Stateless.lean` | "currently vacuous: … predicate is `True`" | `isStateless := path = []` | Update |
| "The associativity caveat" section | Whole section describes the pre-ADR-0002 state as current | Resolved by ADR-0002 (`1a857bb`) | Convert to a historical note; add the A02 caveat |
| Commands | "no unfilled `sorry`s outside those documented" | One `sorry`, permanent under current design (A04d) | Name it explicitly |
| (missing) | — | CF-R00 instructs "examine AGENTS.md"; there is none | Point to `.github/CLAUDE.md` as the instruction file, or add AGENTS.md (your choice) |

Related stale in-code comment (exported module; not touched): `Indexed.lean`, block "Indexed Endpoint-Extraction Associativity … Both are open Phase 2 refactors".

## Appendix D — Files

- `lean/Audit/CFR01.lean`: counterexample and witness module (23 results, 0 sorry)
- `lean/Audit/Axioms.lean`: axiom audit · `lean/Audit/PaperNames.lean`: name check (errors expected) · `lean/Audit/ProofTerm.lean`
- `audit-r01/logs/`: `lake-build.log`, `cfr01.log`, `axioms.log`, `papernames.log`, `proofterm.log`

Not done: DOI byte comparison, prior-art comparison, human specialist review, any external contact or publication.
