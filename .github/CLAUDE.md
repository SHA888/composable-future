# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> **Corrected 2026-12-22 (CF-DEC-008)** against the current Lean source and the
> CF-R01 audit (`audit-r01/CF-R01_Independent-Review-Package.md` v1.2, Appendix C).
> Earlier architecture text described the v0.1 design; the parts that are still
> useful are kept below under clearly labeled historical notes.

## Project Nature

This is a research repository, not a typical software project. It contains three parallel tracks:

1. **Lean 4 formalization** (`lean/`) — the active development surface
2. **LaTeX positioning paper** (`paper/`) — Level 1 publication artifact (preprint v0.2 is published on Zenodo; do not edit without explicit researcher authorization)
3. **Python audit tooling** (`search.py`, `refinement.py`, `audit/`) — **frozen**; Phase 0 synthesis is complete

The central object is a `ComposableFuture`, a 4-tuple `F = (S₀, τ, S₁, Φ)` representing a paradigmatic transition. The theory is mechanized in Lean 4 with Mathlib.

## Commands

### Lean (primary)

```bash
cd lean
lake exe cache get   # fetch prebuilt Mathlib for the locked revision (optional; speeds up the first build)
lake build           # build the exported library (ComposableFuture)
```

Dependencies are **locked** by `lean/lake-manifest.json` (Mathlib rev `0c154d67103f74be3a0f2c509f72ccbf5be9f2a7`). **Do not run `lake update` routinely.** It re-resolves dependencies from `lakefile.lean`, and several transitive packages in the manifest track `main`, so it can change the locked resolution. Change the manifest only as a deliberate, separately approved pin change.

The Lean toolchain is pinned in `lean/lean-toolchain` (`leanprover/lean4:v4.30.0-rc1`) and managed by elan; do not edit unless intentionally bumping. Mathlib is pinned in `lean/lakefile.lean` to `v4.30.0-rc1` and must match the toolchain.

**A successful `lake build` does not establish the absence of admitted proofs**, nor scientific correctness of the claims. Lean accepts `sorry` with only a warning, so build output alone is insufficient to establish the absence of admitted proofs. To check admitted proofs and axioms:

- Search the sources for real (non-comment) `sorry`/`admit` tokens. At present there is exactly one, at `Equivalence.lean:230` (`parTensor_comm_iso.phi`).
- Run `#print axioms <declaration>`. Distinguish the standard axioms (`propext`, `Classical.choice`, `Quot.sound`) from `sorryAx`, which marks a dependence on an admitted proof.

### CF-R01 audit and validator

The CF-R01 audit modules live in `lean/Audit/`. They are **not** part of the exported library or `lean_lib` target, so `lake build` does not check them.

```bash
audit-r01/run-audit.sh                                              # full audit: pins, build, sorry scans, audit modules, log validation
bash audit-r01/test_validate.sh                                     # validator regression tests (21 cases; no Lean needed)
python3 audit-r01/validate_logs.py audit-r01/logs audit-r01/expected  # validate committed logs (no Lean needed)
```

Scope:
- **`run-audit.sh`** runs Lean, and rewrites `audit-r01/logs/`. Run it in a disposable worktree when you only need verification, so the historical logs stay untouched.
- **`test_validate.sh` and `validate_logs.py`** check the validator and the committed logs only; they do **not** re-execute Lean.
- **`lean/Audit/PaperNames.lean` fails by design:** its 11 expected diagnostics record that the paper's `[Lean: …]` tags do not resolve as printed.

Do not modify historical CF-R01 evidence (`audit-r01/logs/`, `audit-r01/expected/`, the review package).

### Python audit scripts — DO NOT RUN on the main `audit/` tree

```bash
uv sync                                  # install deps
uv run search.py --version audit-v2 all  # only with --version flag, into a NEW directory
uv run refinement.py --version audit-v2 4
```

Running `search.py` or `refinement.py` without `--version` will prompt and *overwrite* the manually completed synthesis in `audit/domain-N-*.md`. Phase 0 is complete; treat those files as read-only artifacts. New audit work goes in a separate directory (e.g., `audit-v2/`) via the `--version` flag.

### LaTeX paper

```bash
cd paper && latexmk -pdf composable-future-level1.tex
```

The compiled `paper/*.pdf` is checked in (note the `!paper/*.pdf` exception in `.gitignore`).

## Architecture

### Lean module layout (`lean/ComposableFuture/Core/`)

- **`Future.lean`** — `ParadigmaticState` (three `Type`-valued fields), `Trajectory` (`source`, `path : List ParadigmaticState`, `target`), and the state-anchored 4-tuple `ComposableFuture` with **stored `Φ : Set ParadigmaticState`** (anchor states; ADR-0005).
  - The literal `Set ComposableFuture` field is kernel-rejected (strict positivity).
  - `AffordanceSet S : Set ComposableFuture := {F | F.S₀ = S}`, and `afforded F := {G | G.S₀ ∈ F.Φ}`.
  - `well_formed F` means `τ.source = S₀ ∧ τ.target = S₁ ∧ Φ = {S₁}`. So for well-formed F, `afforded F = AffordanceSet F.S₁` (`afforded_eq_affordanceSet`).
  - **Affordances are history-blind:** well-formed futures with the same `S₁` have the same Φ, whatever their paths (CF-R01 A01).
  - **Constructibility is not admissibility:** a well-formed future exists between any two states (A01c), so membership in `AffordanceSet` is syntactic constructibility, not externally admissible reachability (paper OP5).
- **`Operators.lean`** — `seqBind`, `parTensor`, `fork`, `merge`, `idFuture`.
  - **`seqBind`** concatenates operand paths as `F.τ.path ++ G.τ.path` **without inserting the junction state** `F.S₁`, and carries `Φ := G.Φ`. ADR-0002's text specifies `F.τ.path ++ [F.S₁] ++ G.τ.path`; the implementation differs (CF-R01 A02), and ADR-0002 is not amended. Consequence: the junction state can be absent from the composite's full vertex sequence (A02d), so the trace **does not preserve all visited states**. Recovering the original decomposition boundary is a separate, stronger property and not a requirement.
  - **`parTensor`** takes component-wise products of states and anchor sets, and **resets the path to `[]`**. Parallel history is not preserved (A07).
  - **`fork` and `merge`** are left-biased; `fork` uses only `G.Φ` from its right operand. For well-formed operands, each result is well-formed **iff the two targets are equal** (A03). So these operators generally leave the well-formed fragment.
- **`Laws.lean`** — strict identity laws, closure, associativity, well-formedness preservation, and the conditional non-commutativity results.
  - **Identity laws:** `left_identity` and `right_identity` are strict equalities under `well_formed F`.
  - **Closure:** `closure` only states `∃ H, seqBind F G h = H`, which holds trivially for any value. The meaningful result is `seqBind_well_formed` (well-formed ∧ well-formed ∧ composable ⇒ well-formed). Cite that one.
  - **Associativity:** `seqBind_assoc` is a strict equality whose proof term uses `List.append_assoc`.
  - **Non-commutativity:** `parTensor_component_order`, `parTensor_comm_implies_prod_comm` and `parTensor_not_comm_of_type_ne` (conditional on a type inequality hypothesis).
- **`Stateless.lean`** — `isStateless τ := τ.path = []` (path-empty, not universally true); `assoc_stateless` specializes `seqBind_assoc`.
- **`Indexed.lean`** — graded/indexed scaffolding with **`TrajectoryType := Unit`**: the grading is trivial, and `statelessType = linearType = branchingType`. The indexed laws are proved by the same path-append argument as `seqBind_assoc`. Do not describe this as an established non-trivial grading or as fine-grained type-level tracking. (An in-file comment block "Indexed Endpoint-Extraction Associativity … open Phase 2 refactors" is stale; the exported module is not edited.)
- **`WeakAssoc.lean`** — `FutureEquiv` asserts only equality of `S₀` and `S₁`. The weak associativity theorems hold at that level.
- **`Probabilistic.lean`** — Markov kernels `α → PMF β`. Kleisli identity and associativity laws are proved (`kleisli_*`, using Mathlib's `PMF`, hence `Classical.choice`). `detToProb` embeds deterministic *functions*. No theorem relates `ProbabilisticFuture` to `ComposableFuture.seqBind`, and the module defines no fork, merge or tensor.
- **`Affordance.lean`** — `AffordanceDescriptor` (a construction/witness helper), `affordanceSet_nonempty`, `seqBind_Φ_eq` (by `rfl`), `seqBind_mem_affordanceSet`. Its OP1/OP2/OP4 comments are historical (see the module header).
- **`Effect.lean`** — `EffectfulFuture S₀ S₁` (indexed by endpoints), sequencing with path concatenation, and strict identity and associativity laws.
- **`Equivalence.lean`** — `StateIso`, `PathIso`, `TrajectoryEquiv`, `FutureIso` (with `phi : F.Φ = G.Φ`), the `Setoid`, and `parTensor_comm_iso`.
  - **Strict targets:** on well-formed futures, `FutureIso` forces **strict** target equality `F.S₁ = G.S₁` (A04a). The `tgt` isomorphism is then unconstrained by the relation but not redundant as data (A04b/c).
  - **Admitted obligation:** `parTensor_comm_iso` has **one admitted obligation**, `phi := sorry`. It is the only declaration among the 31 audited exported declarations depending on `sorryAx`. Discharging it requires at least `∀ A B : Type, A × B = B × A` (machine-checked implication, A04d). **Whether that is provable or independent in Lean is not established;** do not assert impossibility, independence, or "requires univalence" as proved fact. `parTensor_comm_iso` is therefore **not currently fully proved**. Its state and trajectory components are constructed (the trajectory via `PathIso.nil`, since both paths are empty).

### Associativity: what is and is not established

**Established:** `seqBind_assoc` is substantive list associativity. The proof term uses `List.append_assoc` on concatenated paths, not `rfl` endpoint re-pairing (ADR-0002 gate met).

**Not established:**
- **Not a complete history.** Because `seqBind` drops the junction state, associativity holds for a trace that can lose visited states (A02).
- **Not a richer indexed result.** The indexed construction adds no non-trivial grading (A05).

Do not conflate these when writing comments, commit messages or paper text.

**Historical note (v0.1, superseded by ADR-0002, commit `1a857bb`):** v0.1 `Trajectory` had only `source`/`target`, and `seqBind` re-paired endpoints. Theorems such as `seqBind_endpoint_assoc`, `assoc_stateless_endpoint` and `IndexedFuture.endpoint_assoc` then closed by `rfl` because of that trivial extraction. Commits `becd8d7` and `bafc41d` relabeled those overclaims. Those declarations no longer exist; a few stale in-source comments still mention them.

### Open-problem numbering

Two parallel OP numbering systems exist. Don't conflate them:

- **Internal** (`proofs/notes.md`, OP1–OP17) — used in Lean source comments and `sorry` annotations. Internal OP1 is the affordance-set structure problem.
- **Paper / gap summary** (`audit/gap-summary.md` §7, paper §7 OP1–OP5, README) — `OP1` there means associativity. Paper §7 also lists some internal numbers (OP8, OP9, OP10, OP17) explicitly as internal problems.

The mapping is documented per-OP in `proofs/notes.md`. When adding a `sorry`, reference the *internal* number. Parts of `proofs/notes.md` describe the v0.1 state (e.g. `AffordanceSet` as `Unit`) and are historical.

## Conventions

From `CONTRIBUTING.md`:

- Types `PascalCase`, functions `camelCase`, theorems `snake_case`, namespaces `PascalCase`.
- Every `sorry` must carry a comment naming what is unproved, the OP number, and the current obstacle. Do not introduce undocumented `sorry`s.
- Paper `[Lean: …]` tags should use resolvable fully qualified names. The current paper's tags do not (CF-R01 R01.3; fix only as part of an authorized manuscript revision).

## What lives where

- `proofs/notes.md` — running record of internal OP1–OP17 status (partly historical); check before adding a new open problem to avoid duplicating an existing entry.
- `proofs/attempt-associativity.md` — design history of the associativity refactor; consult before proposing a new approach.
- `proofs/stateless-case.md` — restricted-domain analysis.
- `docs/adr/` — accepted ADRs (0001–0005). Do not amend them without explicit researcher authorization.
- `docs/constraints.md` — constraint inventory, including publication constraints (LMCS on hold).
- `TODO.md` — Phase 0–6 roadmap (complete), plus the P6.2 publication and validation items (P6.2.0 CF-R01 gate, CF-R02-A).
- `audit/domain-N-*.md` — completed Phase 0 synthesis. **Read-only.**
- `audit-r01/` — CF-R01 audit: review package, closeout record, runner, validator, expected outputs and logs. **Historical evidence; do not modify.**
- `lean/Audit/` — non-exported CF-R01 audit modules.
