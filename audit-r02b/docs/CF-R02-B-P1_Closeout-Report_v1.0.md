# CF-R02-B-P1 — Closeout Report v1.0

**Nature of this work.** Experimental research infrastructure for a pre-registered comparison of history-sensitive workflow representations. It is **not** an accepted architectural replacement. It contains **no comparative results and no superiority claim**. The comparative phases (P2 onward) have not started and are not authorized.

## 1. What P1 delivered (base-safe set)

| Area | Artifacts |
|---|---|
| Reference oracle | `audit-r02b/oracle/`: base oracle, deterministic enumeration outputs for 14 scenarios, bounded property checks, acceptance and regression suites |
| Shared Lean infrastructure | `lean/Research/R02B/`: harness (`Rep`, `run`, `enabled`, prefix-invalidity lemma), scenario types, shared property statements and unfolding lemmas. These are non-exported research modules; the exported library and dependency pins are unchanged. |
| Calibration | PX practice scenario in two styles, 6 proved obligations, timing records (`audit-r02b/px/`) |
| Documentation | Base Implementation Brief v1.1, Counting Guide v1.1 (final candidate), PX calibration report, reproduction guide, R1 change note |

## 2. Verification results (at the P1-R2 local commit)

| Check | Result |
|---|---|
| Base oracle acceptance (original suite) | 706 checks, 0 failures |
| M6 input-contract regressions | 107 checks, 0 failures (Q26 elapsed time printed as a diagnostic, not checked) |
| Bounded property checks (base) | 42 properties, 0 violations |
| Enumeration outputs | byte-identical to P1 after every correction |
| Restricted materials' own checks | pass (not disclosed) |
| Lean modules (Lean v4.30.0-rc1, pinned Mathlib) | all compile; 0 `sorry`/`admit`/`axiom`/`native_decide`; axioms only `propext`, `Quot.sound` and, for one shared lemma, `Classical.choice` (`audit-r02b/logs/lean_compile_R1.log`) |
| PX model dependency boundary | models reach only the harness and PX types (`audit-r02b/px/R1/px_deps_R1.log`) |
| Sealed-term scan of the base set | 0 hits |
| Base manifest | `audit-r02b/B_MANIFEST.sha256` (CF-R02-B files only) |

## 3. Review history

- **P1:** submitted for independent G1 review. The reviewer reproduced the oracle checks, enumerations, property checks and package manifests, and returned **CONDITIONAL PASS** with four findings.
- **P1-R1:**
  - M6 witness input contract (REV-001);
  - comparative commentary removed from the Base Implementation Brief (REV-002);
  - PX dependency boundary corrected, with a practice-exposed proof repeat (REV-003);
  - restricted-material archives verified recoverable by the researcher (REV-004);
  - counting-guide clarifications PC-1 to PC-3 adopted.
- **P1-R2:**
  - empty event sets are accepted by the M6 validator, following the fact semantics (REV-001-R1);
  - CF-R02-A source entries removed from the CF-R02-B base manifest (REV-004-R1). CF-R02-A artifacts and history are unchanged.
- **Public PR #3 review:** PX.Types compiled before PX.Spec in the documented commands; GA constructor-pattern rule applied consistently in the illustrative counting examples (totals recalculated, rule text unchanged); recorded LTS-S3/CF-S3 durations restored in the calibration report; R1-only timing boundary clarified; bounded exception-safe validator diagnostics, a linear-time Q26 pattern check and de-duplication of normalized facts before pattern matching, with 14 regression checks (elapsed time is a diagnostic only).

## 4. Commitment to restricted materials

Some later-phase material is restricted until a pre-registered disclosure gate. Its contents are not published here. The SHA-256 values below commit to it, so that the disclosed material can later be checked against what existed at P1 closeout.

| Restricted item | SHA-256 |
|---|---|
| Restricted set manifest (lists every restricted file with its SHA-256) | `61d1101bf245b9b5b03f0b533ff53bf2377c4f2b3e4af3da912abd1c1dd248c8` |
| Restricted set archive, plaintext tar | `16a94b808c2d1f047d78bd4342f705b0379b67c8bc274dc1c0ae485c8507dc2b` |
| Restricted set archive, encrypted | `f4152c4e4aa5e5504d592429416beaec334dd31d9e24d1c11155bb3e88c2820f` |
| Design and pre-registration manifest | `7dc00bc8e6b839c5bcf642ad5420e39d1f0d0b6c39eaac70192f726d10410cb9` |
| Ratified scenario corpus v1.2 | `d0ea92a07cc96dfc1a974f0bd5bb7b6efe894e8e2ca650c500124e1d8447de83` |
| Ratified experimental design v1.2.1 | `5bd8b753d233f1b66ca9b013ad5ae8c3cee4b44e07ba4ab6e35532c959257e79` |

## 5. Methodological limitations

1. **Information isolation is procedural, not blinded or technically guaranteed.** Restricted material is kept out of the base workspace and the public repository. Base implementation sessions are fresh, and deviations are reported. However:
   - all work ran on one researcher-controlled machine and account;
   - the researcher, and the AI sessions that prepared P1, have read the restricted material;
   - a zero-hit term scan does not prove that nothing was disclosed indirectly.
2. **Oracle independence is partial.** The oracle and the corpus were produced with the same AI model family, under the same researcher.
3. **The PX calibration is weak evidence.** It is six small obligations, all proved on the first or second try, so it gives no information about the failure tail. The R1 repeat was practice-exposed and is not used. The original verification allocation and caps remain binding.
4. **Minutes are AI-assisted wall-clock time,** not human-productivity measures.

## 6. Deviations (summary)

Every deviation is recorded in the restricted deviation register. The base-relevant ones are:
- the oracle version string was kept unchanged so that outputs stay byte-identical;
- in the R1 practice-exposed repeat only, three PX end markers were written late, so the R1 minutes run from the start marker to the successful compile; the original P1 calibration keeps its recorded start-to-end-marker convention (`audit-r02b/px/px_summary.txt`);
- counting-guide label corrections;
- two implementation hints were removed from the Base Implementation Brief along with the comparative commentary.

## 7. Budget

P1 used about 1.1 h of its 16 h ceiling. No contingency or later-phase budget was used.
