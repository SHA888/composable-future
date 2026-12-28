# CF-R02-B-P2 — Base Comparative Implementation: Completion Report v1.0

**Status:** P2 implementation complete. G2A review of `82fc6d0` returned CONDITIONAL PASS; targeted corrections G2A-REV-001 to -003 applied (§10). Submitted for targeted G2A re-review. G2A NOT YET ACCEPTED.
**Base:** `main` at `2df01f8f459545e5dd92531dfa2fa7815c16ff52`. **Branch:** `research/cf-r02-b-p2`.
**Scope:** R-OBS, R-LTS, R-LTS-H and R-CF on all 14 base scenarios (W01–W12, NC1, NC2); Stage C history-aware interfaces; Stage D M1. No M2/M6 scoring, no FR1/P3a/P4a work, no confirmatory proofs, no comparative claims.

## 1. Completion matrix

| Scenario | R-OBS | R-LTS | R-LTS-H | R-CF | R-CF history-aware | First (counterbalanced) |
|---|---|---|---|---|---|---|
| W01, W03, W05, W07, W09, W11, NC1 | done | done | done | done | done | R-LTS |
| W02, W04, W06, W08, W10, W12, NC2 | done | done | done | done | done | R-CF |

70 scenario modules and 4 frameworks were produced by 74 fresh sessions, with no coordinator edits to any session output (`audit-r02b/p2/sessions.csv`, column `coordinator_edits = none` for all rows). For every scenario the first representation's session finished before the second one started, and every history-aware session started after both core models for its scenario existed (checked from `sessions.csv`).

## 2. M1 results (C1–C6 against the frozen oracle, bound K, 600 s timeout)

Source: `audit-r02b/p2/m1/m1_run.log` and `audit-r02b/p2/m1/results/<REP>_<S>.json`. The runner exits nonzero on any gate failure (§10); final run: 44 PASS, 12 DESCRIPTIVE (R-OBS W01–W12), 0 FAIL, exit 0. NV coverage equals the frozen G1 NV sets exactly (68 histories; no missing, duplicate or unexpected records) for all 56 pairs. C4 is implied by C3 and the shared lemma `Rep.run_none_append`. "extra" = histories of length ≤ K accepted by the model but not specification-valid (descriptive). NV = the scenario's NV histories from `BaseStatements`, all accepted (C6 = 0) and all inside the oracle enumeration.

**R-LTS, R-LTS-H, R-CF:** 0 violations on all 14 scenarios (C1 = C2 = C3 = C5 = C6 = 0, extra = 0), no enabled-vs-run incoherence, no dump errors. Gate met.

| Scenario | V_K | NV | R-LTS | R-LTS-H | R-CF |
|---|---|---|---|---|---|
| W01 | 8 | 5 | 0 | 0 | 0 |
| W02 | 13 | 5 | 0 | 0 | 0 |
| W03 | 7 | 5 | 0 | 0 | 0 |
| W04 | 9 | 5 | 0 | 0 | 0 |
| W05 | 13 | 7 | 0 | 0 | 0 |
| W06 | 408 | 5 | 0 | 0 | 0 |
| W07 | 90 | 4 | 0 | 0 | 0 |
| W08 | 8 | 4 | 0 | 0 | 0 |
| W09 | 78 | 5 | 0 | 0 | 0 |
| W10 | 7 | 6 | 0 | 0 | 0 |
| W11 | 218 | 7 | 0 | 0 | 0 |
| W12 | 8 | 4 | 0 | 0 | 0 |
| NC1 | 10 | 3 | 0 | 0 | 0 |
| NC2 | 32 | 3 | 0 | 0 | 0 |

**R-OBS (frozen structural-permissive fibre policy):** 0 violations on NC1 and NC2 (gate met). Discrepancies on W01–W12 are recorded as descriptive data and were not corrected.

| Scenario | C1 | C2 | C3 | C5 | C6 | extra |
|---|---|---|---|---|---|---|
| W01 | 0 | 3 | 6 | 0 | 0 | 54 |
| W02 | 0 | 5 | 9 | 0 | 0 | 49 |
| W03 | 0 | 2 | 2 | 0 | 0 | 4 |
| W04 | 0 | 6 | 9 | 0 | 0 | 86 |
| W05 | 0 | 1 | 1 | 0 | 0 | 3 |
| W06 | 0 | 288 | 288 | 0 | 0 | 1814 |
| W07 | 0 | 36 | 52 | 0 | 0 | 1834 |
| W08 | 0 | 3 | 3 | 0 | 0 | 17 |
| W09 | 0 | 49 | 49 | 0 | 0 | 298 |
| W10 | 0 | 1 | 1 | 0 | 0 | 3 |
| W11 | 0 | 120 | 176 | 0 | 0 | 1378 |
| W12 | 0 | 6 | 17 | 0 | 0 | 477 |
| NC1 | 0 | 0 | 0 | 0 | 0 | 0 |
| NC2 | 0 | 0 | 0 | 0 | 0 | 0 |

These are measurements of one fixed policy on one corpus. They are not evidence about the relative merit of R-LTS and R-CF.

## 3. Stage C (history-aware functions; not scored)

- R-LTS-H (`P2/LTSH/<S>.lean`): `R` is the LTS-H framework's `toRep` applied to the unchanged R-LTS machine. The framework step runs the R-LTS core step on `(q, m)` and only then appends to the event and status logs, so guards never read the log. R-LTS models declare no list or array fields (no log). Check: `audit-r02b/p2/checks/check_stageC.py` — 0 findings.
- R-CF history-aware (`P2/CFHP/<S>.lean`): profiles over the R-CF model's own configuration (rooted path); no module redefines `R` or `step`, so structural-path and full-prefix admissibility semantics are those of the M1-checked R-CF model.
- Execution smoke test at the initial configuration only. That configuration is the empty history, which the checker asserts is not a pre-registered M2/M6 query. For all 28 profiles:
  - `events` is exactly `[]`;
  - `statuses` is exactly `[q0]`, with q0 taken from the oracle's empty-history record;
  - `queryC` evaluates, and its value is recorded but not judged;
  - `explain` evaluates for every event, and its verdict matches the oracle's enabled set at the empty history.

  The log is `audit-r02b/p2/checks/hp_smoke.log`. Confirmatory M2/M6 scoring was not performed.

## 4. Compilation and dependency boundary

- Full rebuild of all 79 modules in dependency order (shared modules, M1 tool, 4 frameworks, 70 scenario modules): 0 errors, 0 warnings (`audit-r02b/p2/checks/build_all.log`). The only messages are the intentional `#print axioms` reports in the shared G1 modules `Harness` and `BaseStatements`, which list only `propext`, `Classical.choice` and `Quot.sound`.
- Boundary check over 74 P2 modules (`audit-r02b/p2/checks/check_boundaries.py`, log `boundaries.log`): 0 findings. Direct imports are within per-representation allow-lists; the transitive import closure of no model reaches `BaseStatements`, the competing representation or the M1 tool; no `sorry`, `admit`, `axiom`, `native_decide`, `unsafe`, `implemented_by`, `extern` or `IO` outside comments; no reference to the oracle or its outputs.
- G1 baseline unchanged: `sha256sum -c audit-r02b/B_MANIFEST.sha256` 91/91; `acceptance_base.py` 706/0; `acceptance_m6_inputs.py` 107/0. No tracked file modified.
- Pins: Lean v4.30.0-rc1, Mathlib `0c154d67` (unchanged).

## 5. Framework hashes

Recorded before any scenario implementation (Stage A, `audit-r02b/p2/FRAMEWORK_HASHES_stageA.txt`) and before any per-scenario history-aware implementation (Stage C, `FRAMEWORK_HASHES_stageC.txt`). At original submission all six were byte-identical. Since then, `HPInterface.lean` has had one documentation-only change (G2A-REV-002; its declarations are unchanged). That change is logged with before and after hashes in `audit-r02b/p2/FRAMEWORK_CHANGES.txt`, and all affected checks were rerun. The other five files are unchanged. Final artifact hashes: `audit-r02b/P2_MANIFEST.sha256`.

## 6. Budget and effort

| Item | Authorized (h) | Recorded |
|---|---|---|
| Frameworks | 4 | 4 sessions; logged spans total ≈ 0.4 h |
| R-LTS / R-CF base models | 14 | 28 sessions; ≈ 1.5 h |
| R-LTS-H additions (and R-CF history-aware) | 2 | 28 sessions; ≈ 2.4 h |
| R-OBS | 1 | 14 sessions; ≈ 0.4 h |
| M1 / NV verification | 3 | runner + checks; < 1 h coordinator time |
| **Total** | **24** | **well under 24 h; contingency not used** |

Session spans run from the batch start to the time the coordinator logged completion, so they are upper bounds and overlap (sessions ran in parallel). Wall-clock time from the baseline verification (12:49Z) to the last session (13:31Z) was under one hour. The final M1 and verification pass ran on the following day, after an interruption.

## 7. Deviations

1. **Output-compression proxy.** A shell output-compression hook on the host shortened some tool outputs inside sessions. The prompt template was amended (before the R-LTS/R-CF scenario prompts were generated) to require re-reading any truncated input. Effects reported by sessions:
   - CF-W09: did not see the control pair, the expected outputs or K;
   - LTS-W09: lines 28–45 of `scen_W09.md` were partly unreadable;
   - LTS-W10 and LTSH-NC2: `common.md` §7.x was not recovered verbatim;
   - several others re-read and recovered the text.

   M1 checks every resulting model independently of what each session saw.
2. **R-OBS W01–W09 prompts** were generated before the re-read instruction was added, so they differ from later prompts by that one line.
3. **Isolation lapses** (procedural):
   - CF-W02 ran one `ls` of `P2/CF/` and saw only `Framework.lean`.
   - Several R-CF history-aware sessions learned the R-CF core framework API through `#print`/`#check` rather than reading `CF/Framework.lean`, which the coordinator had omitted from their input list.
4. **New shared infrastructure written by the coordinator, flagged for G2A:**
   - `lean/Research/R02B/HPInterface.lean`: a type-only, representation-neutral interface (verdict and fact types, the `Profile` structure and per-scenario query result types, mirroring the BIB M2/M6 interface). It is not excluded from any measure. Its declarations must be considered symmetrically under the frozen counting rules, with their attribution adjudicated before any comparative measurement (G2A-REV-002).
   - The M1 tool `P2/M1/Dump.lean` and `audit-r02b/p2/m1/run_m1.py`.

   None of these modifies an existing shared module, the oracle or the harness.
5. **R-LTS-H framework design:** it stores a status log alongside the event log; guards still never read either log.
6. **History-aware inputs.** These sessions received the BIB M2/M6 protocol text and query rows as part of their base specification and self-checked against them. This is permitted base material, but G2A should know the implementations were written with the confirmatory queries visible.
7. **Build environment:** `lean/.lake/packages` is a symlink to an identical pinned package set in another local worktree (gitignored).

## 8. Limitations

- **Isolation is procedural, not technical.** Each session was a fresh subagent with an explicit input list, but it had filesystem access. Auto-broadcast was disabled; no claim of technical blinding is made.
- **Same model.** All sessions and the coordinator are the same model (`claude-opus-5-5`). The coordinator wrote the input extracts, prompts, `HPInterface`, the M1 tool and the checks, but did not edit any model output or use one representation's code as a template for the other.
- **What the checks cover.** M1 is bounded by K, and checks against the frozen oracle only. The Stage C checks are structural plus an initial-configuration smoke test; they do not show that the history-aware answers are correct.

## 9. Unresolved defects and notes for G2A

There are no M1 defects. The following session notes concern representation choices or how sessions resolved specification ambiguities:
- **LTS-W09:** the tick counter also counts ticks while Pending; this does not affect decisions.
- **LTS-W06:** logout does not clear the elevated flag; this does not affect decisions.
- **CF-W12:** `linkedAfterVerify` is anchored at the first `verifyId`.
- **W09 QH-c (both representations):** returns `none` unless exactly two approvals occurred.
- **W12 QH-c:** returns `false` when `verifyId` is absent.
- **W11 (both representations):** the explanation for an ENABLED Emergency `access` includes an extra true `STATUS` fact.
- **W06 (R-LTS-H):** emits an empty-range `ABS` fact.
- **Witness form:** several history-aware witnesses emit extra true facts beyond the minimal pattern.

These are for G2A attention only; P2 does not score them.

## 10. Targeted G2A corrections (after CONDITIONAL PASS of `82fc6d0`)

The scenario implementations, the frameworks other than the `HPInterface` doc comment, the G1 artifacts and the frozen guide and metric definitions are all unchanged.

- **G2A-REV-001 (M1 failure detection).** `audit-r02b/p2/m1/run_m1.py` now assigns every pair a gate result (PASS, DESCRIPTIVE or FAIL) and exits 1 if any pair fails.
  - **FAIL conditions:**
    - a mandatory model or dependency source, or the oracle output, is missing;
    - compilation or execution fails or times out;
    - the dump reports errors, has malformed or duplicate lines, or `enabled` disagrees with `run`;
    - NV coverage differs from the frozen G1 NV sets in `acceptance_base.NV`: a record is missing, duplicated or unexpected, or an NV history lies outside the oracle enumeration;
    - a mandatory correctness clause is violated.
  - **R-OBS W01–W12:** discrepancies there are DESCRIPTIVE, not failures. Evidence-integrity conditions still apply to those pairs.
  - **Regression tests:** `audit-r02b/p2/m1/test_run_m1.py` has 29 stdlib tests, all passing (`test_run_m1.log`). They cover:
    - missing, duplicate, unexpected, substituted or absent NV records;
    - rejected NV histories, dump errors, malformed, truncated or empty output, and incoherence;
    - a missing source, compile errors and timeouts, execution errors and timeouts;
    - a missing oracle file;
    - nonzero exit status;
    - R-OBS W versus NC classification.
- **G2A-REV-002 (shared interface accounting).** The blanket "excluded from every measure" statement was removed from `HPInterface.lean`. The file now records that its declarations count symmetrically under the frozen counting rules, with attribution adjudicated before comparative measurement. The change is logged in `audit-r02b/p2/FRAMEWORK_CHANGES.txt`.
- **G2A-REV-003 (smoke test).** `audit-r02b/p2/checks/hp_smoke.py` now evaluates `queryC` and checks the exact empty event history and the exact initial status (§3).
- **Reruns:**

  | Check | Result |
  |---|---|
  | Full build | 79 modules, 0 failures or warnings |
  | Boundary | 0 findings |
  | Stage C structure | 0 findings |
  | M1, all 56 pairs | 0 gate failures, exit 0; R-OBS figures identical to §2 |
  | Smoke test | 28/28 |
  | G1 manifest | 91/91 |
  | `acceptance_base.py` | 706/0 |
  | `acceptance_m6_inputs.py` | 107/0 |

  The P2 manifest was regenerated.
