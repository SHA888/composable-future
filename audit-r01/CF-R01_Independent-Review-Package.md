# CF-R01 — Pre-Submission Validation: Independent Review Package

**Version:** 1.2 (revised after review of PR #1: CF-REV-001…007, CF-REV-003-R1) | **Date:** 2026-12-22 | **Gate:** TODO.md P6.2.0
**Authorization:** CF-DEC-009 (execution), with CF-DEC-001…008 applied
**Execution vs publication (CF-REV-007):** the audit was *executed* locally in worktree `../composable-future-cf-r01` on branch `audit/cf-r01`, from clean HEAD `df4ab79`, with nothing committed or pushed during execution. It was *subsequently* committed and published for review as PR #1 at the researcher's request ("create branch and PR for review"). PR #1 is open and unmerged. No exported module, ADR, paper source or Zenodo record was changed at any stage.
**Reproduce:** `audit-r01/run-audit.sh` (see §2a); it records the tested commit SHA in `logs/run-summary.txt`.
**Nature:** AI-assisted reproducibility and falsification audit. Machine-checked statements are marked **[Lean ✓]**. Arguments that were not machine-checked are marked **[argument]**. This is not human peer review.

---

## 0. Summary for the researcher

1. **Build reproduced.** `lake build` exits 0 (3298 jobs) at the published code (`lean/` and `paper/` are byte-identical to tags `code-v0.2` and `paper-v0.2`). Exactly one `sorry` (`parTensor_comm_iso.phi`). No user `axiom` declarations. Every paper-tagged theorem is free of `sorryAx`; they use only `propext`, `Quot.sound`, and `Classical.choice` (the last via Mathlib PMF).
2. **All four CF-R00 counterexample claims (A01–A04) are machine-checked as true** (24 results in total) under the existing definitions, without `sorry` or new axioms. A05 and A07 are also machine-checked. A08's closure triviality is confirmed.
3. **Two verified findings go beyond CF-R00:**
   - **A04d [Lean ✓]:** the obligation behind `phi := sorry` implies `∀ A B : Type, A × B = B × A`. Discharging the sorry therefore requires proving at least that statement. Whether it is provable in Lean is **not established here** (A04e is an unverified metatheoretic argument). What is established: `parTensor_comm_iso` is **not currently fully proved**, yet the paper calls it "fully proved".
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

## 1a. Clean-snapshot audit run (CF-REV-003-R1)

The authoritative run uses a **fresh detached git worktree** of the tested commit, so no uncommitted file can influence it. Its outputs are recorded in:
- `logs/clean-snapshot-provenance.txt`: tested commit SHA, worktree status, how the dependency packages were provided, and the runner exit code;
- `logs/run-summary.txt`: the runner's own provenance block and results.

These logs are committed in the commit immediately after the tested commit. That follow-up commit changes **only** `audit-r01/logs/`, so the tested `lean/` sources and audit tooling are identical at both commits.

## 2. Build reproduction (R01.2)

`logs/lake-build-initial-clean.log` (cold build of the project, the original R01.2 record): `Build completed successfully (3298 jobs)`, exit 0, ~19 s. `logs/lake-build.log` is overwritten by each runner invocation (usually a cached build).
One warning: `Equivalence.lean:212:4: declaration uses 'sorry'`.

Token inventory over `lean/ComposableFuture**` (excluding `.lake`):

| Kind | Real occurrences | Comment-only occurrences |
|---|---|---|
| `sorry` | 1 — `Equivalence.lean:230` (`phi := sorry`) | 3 (Equivalence.lean 53, 208, 209) |
| `admit` | 0 | 0 |
| `axiom` | 0 | — |
| `opaque` / `unsafe` / `implemented_by` | 0 | — |

## 2a. Reproducing the audit (CF-REV-003, CF-REV-003-R1)

```
audit-r01/run-audit.sh        # from anywhere inside the repo; ~5 s warm, longer on a cold Mathlib build
audit-r01/test_validate.sh    # validator regression tests only (no Lean needed)
```

The runner exits 0 only if every check passes. It records date, **commit SHA**, the `lean/` tree hash, tree cleanliness (over `lean/`, the audit tooling, expected outputs and fixtures), tool versions, and sha256 of the tooling and expected outputs in `logs/run-summary.txt`. Steps:
1. **Validator self-test:** `test_validate.sh` must pass (`logs/regression-tests.log`).
2. Toolchain pin `v4.30.0-rc1` and Mathlib rev `0c154d67…` match.
3. `lake build` (exit code recorded; validated in step 6).
4. Comment-stripped source scans: exactly one real `sorry` in the exported sources, at `Equivalence.lean:230`. A source scan is used because Lake does not replay the warning on cached builds. No `sorry`, `admit` or `axiom` in `lean/Audit/*.lean`.
5. The four audit modules run in parallel; each log ends with its recorded `exit=<code>`.
6. `validate_logs.py` checks every log against the pinned outputs in `audit-r01/expected/` (`logs/validation.log`):
   - **Build:** exit 0 and "Build completed successfully".
   - **CFR01:** exit 0; no line other than axiom reports; **exactly 24 results** with the expected names; per-result axiom sets equal `expected/cfr01.expected` exactly; no `sorryAx` or non-standard axiom.
   - **Axioms:** exit 0; same line discipline; **exactly 31 declarations** equal to `expected/axioms.expected`; `sorryAx` exactly in `parTensor_comm_iso`; otherwise only `propext`, `Classical.choice`, `Quot.sound`.
   - **ProofTerm:** exit 0; no error or warning diagnostics; prints `ComposableFuture.seqBind_assoc`, whose term uses `List.append_assoc`.
   - **PaperNames:** **exit 1 exactly** (expected failure); diagnostics equal the 11 lines of `expected/papernames.expected` exactly.

**Regression tests** (`test_validate.sh`, 21 cases, all behaving as expected): the known-good fixtures (`tests/fixtures-good/`) pass. The validator rejects each of the following mutations:
- the three required by CF-REV-003-R1: successful proof-term output followed by `exit=1`; the expected PaperNames diagnostics followed by `exit=137`; a missing axiom-audit declaration;
- missing, extra or nonstandard-axiom declarations;
- `sorryAx` spreading to another declaration;
- CFR01 missing result, `sorryAx` dependency, non-standard axiom, error line with exit 0, and exit 1;
- ProofTerm error diagnostic with exit 0, and a term lacking `List.append_assoc`;
- PaperNames exit 0, extra diagnostic, and missing diagnostic;
- a missing exit line, build exit 1, and a missing log file.

**End-to-end negative test** (real Lean, 2026-12-22): appending a `sorry` theorem to `CFR01.lean` made the runner fail on the source scan and on five validator checks. After restoring the file it passed. Prerequisite: `elan` installed and Mathlib fetched (`lake exe cache get` or `lake update`). A hosted CI workflow is not included; it may be proposed separately.

**Clean-snapshot provenance:** see `logs/run-summary.txt` and §1a.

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
Per CF-REV-002, three properties are kept distinct:
**(P1) preservation of visited states**, **(P2) preservation of transition history** (which steps occurred, in order), and **(P3) recovery of the original composition boundary**. P3 is strictly stronger than trace preservation. A complete trace can preserve every visited state and transition while being produced by several different decompositions, and that is not a defect. The defect claim rests on P1/P2 only.
- **[Lean ✓] A02a:** `seqBind (U→E) (E→U) = seqBind (U→U) (U→U)` while `(U→E) ≠ (U→U)`.
- **[Lean ✓] A02d (P1, visited states):** the junction state `sE`, visited by the first operand, occurs nowhere in the composite's full vertex sequence `source :: path ++ [target]`. This is the core evidence of history loss.
- **[Lean ✓] A02b (P3, boundary; renamed `A02b_boundary_unrecoverable`):** no function `j` on composites satisfies `j (seqBind F G h) = F.S₁` for all F, G. In the **current** model this follows from the P1 loss. It is **not** a requirement on alternative models: a model satisfying P1 and P2 may legitimately fail P3.
- **[Lean ✓] A02c:** `[] ++ [S] ++ p ≠ p` for all S, p. So ADR-0002's own specification cannot satisfy strict identity with an empty-path identity, and ADR-0002's text ("identity laws remain conditional on well_formed") is mathematically wrong about this.
- **History:** ADR-0002 (Accepted) and `proofs/notes.md:146` specify `F.τ.path ++ [F.S₁] ++ G.τ.path`. Commit `1a857bb` implemented `F.τ.path ++ G.τ.path` with no ADR amendment. Same in `IndexedFuture.seqBind` and `EffectfulFuture.seq`.
- **Scientific consequence.** `seqBind_assoc` remains true and substantive (it uses `List.append_assoc`). What fails is the paper's semantic reading: §3.1/§1 say `path` "records the sequence of intermediate paradigmatic states". Under the implemented definition, the join state of every composition is not recorded (A02d), so the path is not a complete record of visited states (P1 fails), hence not of transition history either (P2 fails). The "substantive associativity" claim is therefore associativity of a lossy trace. Disposition is deferred per CF-DEC-006; see §5.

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
- **[argument — UNVERIFIED] A04e (CF-REV-001):** a proposed independence argument runs as follows. Under a set-theoretic model of Lean's type theory, `Bool × Unit` and `Unit × Bool` would denote distinct sets, which would make `∀ A B, A × B = B × A` unprovable. This argument is **not** machine-checked and not rigorously developed here. It depends on details of the model (the interpretation of universes, type equality and inductive types) that this audit did not verify. ADR-0003's further claim that the statement is *irrefutable* is likewise unverified. **No conclusion of this package depends on A04e.**
- **Limitation of A04:** this audit could not exhibit a concrete pair of *provably distinct* but isomorphic states (proving distinctness would again need type inequalities beyond `Empty`/`Unit`-style arguments). So "FutureIso is strictly finer than target isomorphism" cannot be witnessed concretely. Only the conditional `F.S₁ ≠ G.S₁ → IsEmpty (FutureIso F G)` holds, which is immediate from A04a.
- **Scientific consequence.** The phi sorry is accepted under the amended Phase 5 gate (class 3), and that status is preserved. But the paper's Conclusion says commutativity up to braiding "is **fully proved** (`parTensor_comm_iso`)" and in the next sentence reports a sorry on the same declaration. The declaration depends on `sorryAx` (verified), so "fully proved" is a verified overclaim, not a wording issue. A04d shows *how strong* the open obligation is: at least universal commutativity of `Prod` at the type level. Whether that is unprovable is an open metatheoretic question here (A04e). The defect lies in `phi : F.Φ = G.Φ`: it demands strict equality where the rest of `FutureIso` is up-to-isomorphism. That is the CF-R00 A04 diagnosis, now machine-checked.

### A05 — Trivial grading · reconciled class **2 (code) + 1 (paper)**
- **[Lean ✓] A05a–c:** all `TrajectoryType` values are equal. `statelessType = linearType = branchingType`. `IndexedFuture statelessType = IndexedFuture branchingType` (phantom index).
- **[Lean ✓] A05d:** indexed affordances depend only on the endpoint.
- Paper §5.3 presents `t = (name : String, isStateless : Bool)` and claims fine-grained type-level tracking. The code (honestly, in comments) uses `Unit`.
- **Scientific consequence (scoped per CF-REV-005).** What is established: the **grading** component is trivial. With a one-element index, the graded-monad laws impose no constraint beyond the ungraded ones, and `IndexedFuture.assoc` is proved by the same path-append argument as `seqBind_assoc` (both `simp [… List.append_assoc]`). What is **not** established: that the indexed construction has no other mathematical content. For example, it differs from `ComposableFuture` in carrying well-formedness as a field and omitting stored Φ, and this audit did not assess the value of that typed packaging. Consequence for the paper: the claim that the construction "resolves associativity under path-dependence" and provides "fine-grained type-level tracking" is not supported by the trivial grading. That is substantive for contribution 4 as stated; whether a weaker claim survives is for the researcher. A further stale artifact: `Indexed.lean` still contains the block "Indexed Endpoint-Extraction Associativity … Both are open Phase 2 refactors" above a path-concatenating proof.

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
| Conclusion "fully proved (`parTensor_comm_iso`)" | Depends on `sorryAx`; A04d gives the strength of the open obligation (provability unresolved) | Verified overclaim |
| `[Lean: Laws.*]` tags | Do not resolve (§3) | Traceability only |

## 5. A02 alternatives for a separate researcher decision (R01.7, CF-DEC-006)

None is implemented, and no ADR is amended. Statements marked [sketch] are **not** machine-checked and are proposed for CF-R02 verification.

**A. Keep the implementation; define `path` as designated events.**
`path` records only explicitly designated intermediate events; junctions of composition are not events.
- Laws: unchanged. Strict identity and associativity are already proved.
- Cost: the paper's "records the sequence of intermediate states" and path-dependence claims must narrow. The P1/P2 loss (A02d) becomes a stated design property rather than a defect. A01's "recorded, not consequential" point stands.
- Risk: the trace semantics becomes partly arbitrary (who designates?). It weakens the substantive-associativity narrative, though not the theorem.

**B. Junction-preserving trace while keeping strict laws.** Two candidates. CF-DEC-006's caution is borne out: neither requires laws up to isomorphism.
- **B1 vertex trace incl. endpoints** [sketch]: `path` = full vertex list `[S₀, …, S₁]` (non-empty). Well-formedness: `head = S₀`, `last = S₁`. Identity path `[S]`. Composition `p ++ q.tail`. Then for well-formed F: `[S₀] ++ p.tail = p` gives strict left identity, `p ++ [S₁].tail = p` gives strict right identity, and associativity `(p ++ q.tail) ++ r.tail = p ++ (q ++ r.tail).tail` holds whenever q is non-empty, i.e. under well-formedness. Satisfies P1 (every visited state, including each junction, occurs in the composite). P2 holds to the extent that consecutive vertices denote transitions. P3 (which element was *the* composition boundary) is not recoverable, and per CF-REV-002 that is not required. Cost: associativity becomes conditional on well-formedness, as identity already is.
- **B2 edge trace (free category on a graph)** [sketch]: a trajectory is a chained list of edges `(Sᵢ, Sᵢ₊₁)`; identity `[]`; composition `++`. Strict identity and associativity follow unconditionally from list laws, and junctions are the edge endpoints. Satisfies P1 and P2; P3 not recovered (not required). Consequences: (i) a future from A to B with A ≠ B needs at least one edge, so constructibility becomes reachability in the edge relation. **Whether this restricts A01c depends on which primitive edges are admitted (CF-REV-004):** if every pair `(S, T)` is an admissible edge, universal constructibility is unchanged; it is restricted only under a non-total edge relation. Choosing that relation is the admissibility question of CF-R00 §3, and is for you to decide. (ii) The sequential fragment becomes literally the free category on a graph (Fong–Spivak §3.2.1), which **sharpens the A06 novelty challenge**.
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
2. A04: published "fully proved" claim is a verified overclaim (`sorryAx` dependence); A04d bounds the strength of the open obligation.
3. A05 + "mutually consistent readings": two listed contributions lack formal support.
4. Prior-art comparison not done.

**Outcome:** **PASS is excluded.**

**Researcher decision recorded (review of PR #1, 2026-12-22):** P6.2.0 = **FAIL for the current manuscript**. The ACT 2027 research talk remains viable as a target; the unchanged archival manuscript is withheld. CF-R02 (mathematical refinement) is **not yet authorized**. PR #1 is not to be merged until the review findings are addressed and independently re-reviewed.

The original audit recommendation is kept below for the record.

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
| ⊗ commutative up to iso "fully proved" | `ComposableFuture.parTensor_comm_iso` | — | **sorryAx** | phi open; obligation implies ∀ A B, A×B = B×A (A04d); provability unresolved (A04e unverified) | ✗ overclaim |
| Non-commutativity (conditional) | `parTensor_not_comm_of_type_ne`, `parTensor_comm_implies_prod_comm`, `parTensor_component_order` | type inequality | none | as stated | ✓ |
| Kleisli laws | `kleisli_{left_id,right_id,assoc}` | — | propext, choice, Quot.sound | Markov kernels; pointwise | ✓ |
| Det → prob conservativity | `detToProb_{id,comp}` | — | std | functions only, not futures | ✓ / scope |
| Three readings mutually consistent | — | — | — | no theorem | ✗ unsupported |
| §8 decidability of composition | — | — | — | no formal object | ✗ unsupported (not contradictory) |

## Appendix B — Candidate errata list for a future v0.3 (R01.6; NOT applied)

1. §1 / §3.1 / §4: path "records intermediate states", pending the A02 decision.
2. §4 Closure: replace the citation with `seqBind_well_formed`, or restate `closure` honestly.
3. §1 contributions 2 and 5: scope fork/merge outside the well-formed fragment (A03a/b).
4. §5.3 indexed monad: state the trivial grading; remove the unsupported "resolves associativity under path-dependence / fine-grained tracking" claims; whether a weaker contribution remains is a researcher decision (CF-REV-005).
5. §3 readings: remove "the formalization shows them mutually consistent", or add the theorem.
6. §7 OP3 / Conclusion: replace "fully proved" with an exact statement (state and trajectory components proved; affordance component open, and its obligation implies `∀ A B, A × B = B × A`).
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
| Commands | "no unfilled `sorry`s outside those documented" | One `sorry` (`parTensor_comm_iso.phi`), open; obligation strength per A04d | Name it explicitly |
| (missing) | — | CF-R00 instructs "examine AGENTS.md"; there is none | Point to `.github/CLAUDE.md` as the instruction file, or add AGENTS.md (your choice) |

Related stale in-code comment (exported module; not touched): `Indexed.lean`, block "Indexed Endpoint-Extraction Associativity … Both are open Phase 2 refactors".

## Appendix D — Files

- `lean/Audit/CFR01.lean`: counterexample and witness module (24 results, 0 sorry)
- `audit-r01/run-audit.sh`: reproducible runner (§2a) · `audit-r01/validate_logs.py`: log validator · `audit-r01/test_validate.sh` + `audit-r01/tests/fixtures-good/`: regression tests · `audit-r01/expected/`: pinned expected outputs · `logs/run-summary.txt`: last run with tested SHA
- `lean/Audit/Axioms.lean`: axiom audit · `lean/Audit/PaperNames.lean`: name check (errors expected) · `lean/Audit/ProofTerm.lean`
- `audit-r01/logs/`: `lake-build.log`, `cfr01.log`, `axioms.log`, `papernames.log`, `proofterm.log`

Not done: DOI byte comparison, prior-art comparison, human specialist review, any external contact. Publication: only the review PR (#1); no Zenodo, paper, or release change.

## Appendix E — Revision log

| Version | Change |
|---|---|
| 1.0 | Initial package (commit `10eb965`) |
| 1.2 | CF-REV-003-R1: log validation moved to `validate_logs.py` with pinned expected outputs (exact 24 CFR01 results and 31 axiom-audit declarations with exact axiom sets, CFR01 unexpected-axiom rejection, ProofTerm exit 0 with no diagnostics, PaperNames exit 1 with exact diagnostics); `test_validate.sh` with 21 regression cases; runner records tooling hashes; audit re-run from a clean committed snapshot (§1a). No scientific finding changed. |
| 1.1 | CF-REV-001: A04e marked unverified; "cannot be completed" / "permanent" assertions removed; "not currently fully proved" retained. CF-REV-002: P1/P2/P3 distinction; new A02d (visited-state loss); A02b renamed and scoped to the current model. CF-REV-003: `run-audit.sh` + §2a, with negative tests. CF-REV-004: B2 constructibility qualified by the edge relation. CF-REV-005: A05 consequence scoped to the grading. CF-REV-006: TODO ACT track note corrected. CF-REV-007: execution vs publication clarified. Researcher gate decision recorded (§6). |
