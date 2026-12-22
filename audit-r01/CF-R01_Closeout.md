# CF-R01 — Closeout Record

**Date:** 2026-12-22 | **Type:** documentation-only closeout (Stage 1)
**Supersedes for status only:** the PR-status statements inside `CF-R01_Independent-Review-Package.md` v1.2. That package and all logs under `audit-r01/logs/` are preserved unchanged as historical evidence.

## 1. Status

| Item | Status |
|---|---|
| **CF-R01 audit** (TODO P6.2.0, R01.1–R01.8) | **COMPLETE, ACCEPTED AND MERGED** |
| **P6.2.0 submission gate** (CF-DEC-007) | **FAIL** for the current (unchanged v0.2) manuscript. Unchanged by this closeout |
| **CF-R02-A** (bounded comparative research) | **AUTHORIZED, NOT YET STARTED.** Starts only after this closeout is reviewed, merged and verified |
| **CF-R02-B** (architecture change) | **NOT AUTHORIZED** |

Accepting the audit does **not** make the manuscript ready for submission.

## 2. Provenance

| Item | Value |
|---|---|
| Original audit baseline | `df4ab790066f785bd37492371e7ef4c46e7c306e` |
| PR #1 | https://github.com/SHA888/composable-future/pull/1 |
| PR #1 approved HEAD | `226842df5855f043158cad2bfb77e50b96c6c579` |
| PR #1 merge commit (verified `main` at closeout start) | `74fd284699e7116f2b2598292fba85e505092b66` |
| Clean-snapshot Lean execution source | `99bb07da07f31b01783864a92b7616f8bbc4bbb0` |
| Audit package | `audit-r01/CF-R01_Independent-Review-Package.md` v1.2 |
| Closeout base | `74fd284699e7116f2b2598292fba85e505092b66` |

According to the independent post-merge verification, the post-merge file tree was identical to the approved PR HEAD. The public manuscript, exported Lean modules, ADRs, release tags, and the paper and code Zenodo records (10.5281/zenodo.20250638, 10.5281/zenodo.20300703) were preserved.

## 3. Review findings

All seven review findings on PR #1 are **resolved**: CF-REV-001, 002, 003, 004, 005, 006, 007. This includes the follow-up **CF-REV-003-R1**, which was closed after re-review. See the package's revision log (Appendix E) and the PR #1 discussion.

## 4. Evidence

| Evidence | Value | Source |
|---|---|---|
| Lean build (clean snapshot `99bb07d`, cold project build) | 3,298 jobs, exit 0 | `logs/lake-build.log`, `logs/clean-snapshot-provenance.txt` |
| Audit witness results (`lean/Audit/CFR01.lean`) | 24, none depending on `sorryAx` | `logs/cfr01.log`, `expected/cfr01.expected` |
| Audited exported declarations (`lean/Audit/Axioms.lean`) | 31; **only** `parTensor_comm_iso` depends on `sorryAx`; all others use only standard axioms (`propext`, `Classical.choice`, `Quot.sound`) | `logs/axioms.log`, `expected/axioms.expected` |
| Paper `[Lean: …]` name tags | 11 fail to resolve as printed (expected diagnostics) | `logs/papernames.log`, `expected/papernames.expected` |
| Validator regression suite | 21/21 | `test_validate.sh` |
| Committed-log validation | 21/21 checks | `validate_logs.py` |
| Independent pre- and post-merge checks | regression suite 21/21 and log validation 21/21 on each run; all six tooling SHA-256 hashes matched | independent reviewer (reported) |

**Evidence limitations:**
- **No independent Lean rerun.** The independent reviewer did **not** rerun Lean compilation, because Lean was unavailable in that environment. The compiler evidence is the committed clean-snapshot run.
- **No hosted CI.** No CI runs exist for this repository.
- **The validator checks logs, not Lean.** The regression suite and log validation check the committed logs and the validator itself; they do not re-execute Lean.
- **AI-assisted review.** This is AI-assisted audit and independent re-review, **not** external human peer review.

## 5. Ratified researcher decisions (2026-12-22)

| Decision | Accepted scope |
|---|---|
| **CF-DEC-006** | Prioritize **B2** (edge-based traces) for *experimental evaluation*. Compare **B1** (vertex-based traces) and **A** (designated-event baseline). Consider **C** (quotient-based semantics) only if necessary. **No architectural replacement is authorized.** |
| **CF-DEC-008** | Correct stale `.github/CLAUDE.md` guidance through a documentation-only change, based on current source and CF-R01 Appendix C. Applied in this closeout. |
| **CF-DEC-010** | Prioritize **A01, A02, A06** as the next sequential-core research objectives. Document or defer the broader redesign associated with A03, A04, A05, A07, A08. |
| **CF-DEC-011** | Require a prior-art comparison before asserting mathematical novelty. A negative novelty finding is acceptable. |
| **CF-DEC-012** | Authorize bounded, isolated **CF-R02-A** feasibility and comparative mathematical research, after this closeout PR is independently reviewed, merged and verified. **No CF-R02-B and no exported architecture changes.** |
| **CF-DEC-013** | ACT 2027 is an optional, evidence-dependent opportunity. **Do not submit unchanged v0.2.** LMCS stays **on hold** while legitimate arXiv endorsement is unavailable. |
| **CF-DEC-007** (unchanged) | P6.2.0 = **FAIL** for the current manuscript. |

## 6. Outstanding limitations and open items

- **DOI-byte comparison** of the Zenodo records against the tagged sources: not done.
- **Prior-art comparison** (free/path categories; Behr & Sobociński 2020; structured-cospan rewriting; transition-system and state-augmentation constructions): not done. It is a prerequisite for any novelty claim (CF-DEC-011).
- **Human specialist review:** not done.
- **A04e** (independence of `∀ A B, A × B = B × A`): an unverified metatheoretic argument; no conclusion depends on it. `parTensor_comm_iso` is **not currently fully proved**. Neither impossibility nor independence is asserted.
- **A06:** the novelty and decidability claims are not machine-checked. The decidability statement is unsupported, not proved contradictory.
- **Candidate errata** (package Appendix B) are listed but **not applied**. No manuscript revision is authorized.
- **No new manuscript-readiness gate** has been defined. P6.2.0 remains FAIL.

The source-level scientific disposition of each finding is in package §4 and Appendix B.

## 7. Research boundaries

- No changes to the manuscript, accepted ADRs, exported Lean modules, dependency pins, release tags, Zenodo records, or historical CF-R01 audit evidence.
- CF-R02-A is bounded comparative and feasibility research in an isolated, non-exported workspace. It needs no architecture decision, and its results will not be published without separate permission.
- No Paper 2/3 implementation, venue submission, arXiv attempt, or external contact.
