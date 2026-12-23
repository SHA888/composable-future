# CF-R02-B-P1-R1 — Base-Safe Change Note v1.0

**Status:** targeted G1 remediation, submitted for independent G1 re-review. G1 NOT YET ACCEPTED. P2 NOT AUTHORIZED.
**Classification:** base-safe (set B).
**Previous local commit:** `9dc1ddf5b1176d22a0cf4dc46f855c41d174df93`. The P1 commit is not rewritten; superseded files remain in its history.

## 1. What changed

| Finding | Base-safe change |
|---|---|
| REV-001 | M6 input contract added to `audit-r02b/oracle/cfr02b_oracle_base.py` (`fact_error`, hardened `_norm_fact` and `fact_true`, `validate_explanation` status field). New regression suite `audit-r02b/oracle/acceptance_m6_inputs.py`. |
| REV-002 | Base Implementation Brief regenerated as v1.1. Non-normative commentary lines removed; no binding content changed. v1.0 removed from the working tree. |
| REV-003 | PX types split into `lean/Research/R02B/PX/Types.lean`. Both PX practice models import only `Harness` and `PX.Types`. Proof files import `PX.Spec`. R-CF practice model has its own history helper. Practice-exposed repeat recorded in `audit-r02b/px/R1/`. |
| PC-1 to PC-3 | Counting guide v1.1 (final candidate). v1.0 removed from the working tree. |

## 2. REV-001 — M6 input contract

- **Boundary.** Python objects only. No serialized form (for example JSON) is accepted. Callers must convert arrays to tuples. A list where a fact tuple is expected is malformed.
- **Facts.** A non-empty tuple with a known constructor and exact arity:
  - `OCC(e, i)`
  - `ABS(S)` or `ABS(S, a, b)`
  - `CNT(e, n)` or `CNT(e, n, a, b)`
  - `LAST(S, i)`
  - `FIRST(S, i)`
  - `STATUS(q)`
- **Values.**
  - Events must be in the query scenario's alphabet. Statuses must be in its status set.
  - `S` is a set, frozenset, list or tuple of alphabet events, possibly empty. A `str` is not accepted as a container. Since P1-R2 (REV-001-R1), the empty set is well formed: `ABS(∅, …)` is true and `LAST`/`FIRST(∅, i)` is false.
  - Positions, counts and range bounds are exact non-negative `int`s. `bool` is rejected.
  - Ranges are half-open and need `a <= b`.
- **Well formed but false.** Non-negative positions or range ends beyond `|h|`, and counts that do not match, are well formed. They fail V2 and are not reported as malformed.
- **Verdict and container.** The verdict must be the `str` `"ENABLED"` or `"DISABLED"`. The fact-set container must be a set, frozenset, list or tuple. The query id must exist.
- **Result.**
  - Malformed input returns `status: "MALFORMED"`, a list of `errors`, `V1`/`V2`/`V3 = None` and `valid = False`.
  - Well-formed input returns `status: "VALID"` or `"INVALID"` with Boolean V1, V2 and V3.
  - No input raises an uncontrolled exception. `fact_true` returns `False` for malformed facts.
- **Unchanged.**
  - `ORACLE_VERSION` is unchanged, because it is written into the enumeration outputs.
  - All base enumeration outputs and `o6_base.json` are byte-identical to commit 9dc1ddf.

| Suite | Checks | Failures |
|---|---|---|
| `acceptance_base.py` (original, unchanged) | 706 | 0 |
| `acceptance_m6_inputs.py` (new; 93 since P1-R2; 108 after the PR #3 review) | 88 → 93 → 108 | 0 |
| Base O6 bounded properties (`run_base.py`) | 42 | 0 violations |

`logs/acceptance_m6_inputs_vs_original_oracle.log` records the new suite run against the 9dc1ddf oracle. It aborts on the first defect, because the original returns no `status` field and accepts `CNT(submitP2, True)`.

## 3. REV-003 — PX dependency boundary and practice-exposed calibration

- **Import closure** of the practice models, by source scan (`px/R1/check_px_deps.py`) and by compiled-module headers (`px/R1/check_px_deps_olean.lean`):
  - `PX.LTS` and `PX.CF` reach exactly `Research.R02B.Harness` and `Research.R02B.PX.Types`, plus `Mathlib.Data.Set.Defs`;
  - neither reaches `BaseStatements` or `PX.Spec`.
  - Result: PASS (`px/R1/px_deps_R1.log`).
- **Statements.** The PX obligation statements `PX.S1`–`PX.S3` and `renewFreeSinceBorrow` are textually unchanged. They moved with `PX/Spec.lean`, which now imports `PX.Types` and `BaseStatements`.
- **R-CF practice model.** Its history conjunct now uses its own helper, `renewFreeRev`, instead of the shared `afterLast`. Proof CF-S1 needed a bridge lemma, `renewFreeRev_spec`.

**Practice-exposed calibration.** These six runs are not an independent sample and do not replace the P1 calibration. The P1 records (`px/px_events.csv`, `px/px_summary.txt`, `px/attempts/`) are unchanged.

| Obligation | Outcome | Minutes | Iterations | Error history | `#print axioms` |
|---|---|---|---|---|---|
| LTS-S1 | PROVED | 0.12 | 1 | — | propext, Quot.sound |
| CF-S1 | PROVED | 0.22 | 2 | iter 1: proof still used the shared helper's structure, so `cases` failed on the new `renewFreeRev` guard; iter 2: added the bridge lemma | propext, Quot.sound |
| CF-S2 | PROVED | 0.02 | 1 | — | propext, Quot.sound |
| LTS-S2 | PROVED | 0.02 | 1 | — | propext |
| LTS-S3 | PROVED | 0.02 | 1 | — | propext |
| CF-S3 | PROVED | 0.02 | 1 | — | propext |

- **Totals.** Median 0.02 min, mean 0.07 min, maximum 0.22 min, 7 iterations. No obligation came near the 45 min / 15 iteration cap.
- **Why this is practice-exposed.**
  - Only CF-S1 needed new proof work.
  - The other five reused their P1 proof text with one added `import` line. Their minutes measure about one compile, not proof construction.
  - The session had written the P1 proofs.
- **Status of the numbers.** The projection at this median (0.042 h) is reported for reference only and is **not adopted**.
- **Still binding:**
  - the original 22 h base-obligation allocation;
  - the base NV allocation;
  - the verification caps.
- **Minutes.** Minutes are taken from the start marker to the successful compile-check. For CF-S2, LTS-S2 and LTS-S3 the end markers were appended late because of a logging script error. For uniformity, all six use the check timestamp.

## 4. Reproduction (additions to the P1 Reproduction Guide)

```
cd audit-r02b/oracle
python3 -I -B acceptance_base.py          # 706 checks, 0 failures
python3 -I -B acceptance_m6_inputs.py     # 108 checks, 0 failures
python3 -I -B run_base.py && git diff --exit-code out/   # outputs byte-identical
cd ../../lean
lake env lean -o .lake/build/lib/lean/Research/R02B/PX/Types.olean Research/R02B/PX/Types.lean
# then PX/Spec, PX/LTS, PX/CF and PX/Proofs/*.lean in that order (see logs/lean_compile_R1.log)
python3 -I -B ../audit-r02b/px/R1/check_px_deps.py .
lake env lean ../audit-r02b/px/R1/check_px_deps_olean.lean
```

A zero-hit term scan does not establish perfect information isolation.
