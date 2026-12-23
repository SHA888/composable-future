# CF-R02-B-P1 — PX Feasibility Calibration Report v1.0

**Status:** P1 calibration evidence, submitted for independent G1 review. **Practice scenario only.** PX is excluded from every confirmatory and comparative measure (corpus §10). Nothing here is comparative evidence about R-LTS or R-CF.
**Classification:** base-safe.

---

## 1. Procedure

- **Specification:** corpus §10 PX, encoded once in `lean/Research/R02B/PX/Spec.lean`. It uses the uniform obligation schema `CFR02B.Obligation` from the shared statement module and the shared harness.
- **Practice models.** These are minimal and standalone. They are not reusable frameworks and must not be used in P2.
  - `PX/LTS.lean`, R-LTS style: status plus a `renewed` flag.
  - `PX/CF.lean`, R-CF style: a rooted edge trace with explicit target, admissibility re-checked against the full prefix, and `observe` returning the target.
- **Obligations:** PX-S1, PX-S2 and PX-S3 in both styles, giving 6 practice obligations. Exposure was symmetric, and the order was interleaved: LTS-S1, CF-S1, CF-S2, LTS-S2, LTS-S3, CF-S3.
- **Rules:**
  - the same proof restrictions as the corpus obligations: no `sorry`, `admit`, `axiom` or `native_decide`; `#print axioms` recorded; the style rule applied;
  - the ratified cap: 45 min or 15 compile–check iterations per obligation.
- **Measurement:**
  - `audit-r02b/px/pxlog.sh` records a UTC start marker before the proof is written, one row per compile–check iteration, and an end marker.
  - Every iteration's source and output is kept in `audit-r02b/px/attempts/`. The raw events are in `px_events.csv`.
- **Elapsed minutes.** These are AI-assisted session wall-clock time between the start and end markers, under researcher supervision. They are not human-productivity measures.

## 2. Results (per obligation)

| Obligation | Style | Exact statement | Outcome | Minutes | Iterations | Error history | `#print axioms` |
|---|---|---|---|---|---|---|---|
| LTS-S1 | R-LTS | `CFR02B.Obligation CFR02B.PX.LTS.R CFR02B.PX.S1` | PROVED | 0.33 | 1 | none | `[propext, Quot.sound]` |
| CF-S1 | R-CF | `CFR02B.Obligation CFR02B.PX.CF.R CFR02B.PX.S1` | PROVED | 0.25 | 1 | none | `[propext, Quot.sound]` |
| CF-S2 | R-CF | `CFR02B.Obligation CFR02B.PX.CF.R CFR02B.PX.S2` | PROVED | 0.27 | 1 | none | `[propext, Quot.sound]` |
| LTS-S2 | R-LTS | `CFR02B.Obligation CFR02B.PX.LTS.R CFR02B.PX.S2` | PROVED | 0.18 | 1 | none | `[propext]` |
| LTS-S3 | R-LTS | `CFR02B.Obligation CFR02B.PX.LTS.R CFR02B.PX.S3` | PROVED | 0.25 | 1 | none | `[propext]` |
| CF-S3 | R-CF | `CFR02B.Obligation CFR02B.PX.CF.R CFR02B.PX.S3` | PROVED | 0.18 | 1 | none | `[propext]` |

- **Outcome:** all six were PROVED, so the calibration is **complete**. No attempt failed, and nothing was discarded.
- **Auxiliary lemmas:**
  - the S1 proofs each needed one auxiliary invariant (`PX.LTS.inv`, `PX.CF.labels_run`);
  - S2 and S3 needed none.

## 3. Projection (design §13.3, RD-14)

- **Inputs:** the six times in minutes were 0.33, 0.25, 0.27, 0.18, 0.25 and 0.18, so the median is **t = 0.25 min** (mean 0.243, maximum 0.33).
- **Projection:** `projected_base_proof_hours = 84 × t × 1.5 / 60` = **0.525 h**.
- **Allocation:** 22 h.
- **Result under the ratified rule:** 0.525 ≤ 22, which gives **provisional feasibility**, subject to the other G1 criteria.

## 4. Interpretation limits (material; for the researcher and reviewer)

The projection satisfies the ratified trigger. **Its evidential weight is nonetheless very low**, for these reasons:
1. **PX is much simpler than the corpus.**
   - PX has 2 statuses, 3 events and one history conjunct.
   - Corpus obligations involve up to 6 events, counters, recency and session reset (for example W06-S3, W11-S3 and W09-S1). They need inductive invariants over the full fold, and the R-CF ones also need trace-to-history correspondence lemmas.
2. **Minutes are AI wall-clock time.** They measure generation and one compile per obligation in a session that had just designed the encodings. Planning and reading time are not separated from proof time, and P4a's fresh-session protocol adds overhead that PX did not have.
3. **There was no failure.** All six succeeded on the first iteration, so the calibration gives no information about the failure tail. The FAILED-CAP and TIMEOUT risk is not estimated.
4. **The sample is six obligations,** and the median is insensitive to the hard cases that dominate P4a.

**Recommendation.**
- Treat the provisional-feasibility result as **meeting the ratified trigger only**.
- Do **not** treat it as evidence that 22 h suffices for the 84 base obligations.
- The P4a budget, caps and exhaustion rules (§13.3–13.5) remain the binding safeguards.
- The reviewer may wish to consider whether the PX trigger is informative at all, given this outcome. **No budget, corpus, proof-rule or threshold change is made or proposed here.**

**No comparative reading.** The R-LTS times (0.33, 0.18, 0.25) and R-CF times (0.25, 0.27, 0.18) are within seconds of each other. They carry **no** comparative meaning and must not be reported as such.

## 5. Reproduction

```
cd lean
mkdir -p .lake/build/lib/lean/Research/R02B/PX
lake env lean -o .lake/build/lib/lean/Research/R02B/Harness.olean Research/R02B/Harness.lean
lake env lean -o .lake/build/lib/lean/Research/R02B/Scenarios.olean Research/R02B/Scenarios.lean
lake env lean -o .lake/build/lib/lean/Research/R02B/BaseStatements.olean Research/R02B/BaseStatements.lean
for m in Types Spec LTS CF; do lake env lean -o .lake/build/lib/lean/Research/R02B/PX/$m.olean Research/R02B/PX/$m.lean; done
for f in Research/R02B/PX/Proofs/*.lean; do lake env lean "$f"; done
```
