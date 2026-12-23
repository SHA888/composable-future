# CF-R02-B-P1 — Counting Guide (final candidate) v1.1

**Status: FINAL CANDIDATE FOR G1 (CF-R02-B-P1-R1). Incorporates the independent reviewer's rulings on PC-1 to PC-3. G1 NOT YET ACCEPTED. NOT FROZEN. Freezing is the independent reviewer's decision at G1.**
**Supersedes:** v1.0 (commit 9dc1ddf). Changes in v1.1: PC-1 to PC-3 adopted as worded below; cross-reference labels corrected (see "Label corrections"). No metric, category, weighting or counting rule in G.1–G.8 is changed.
**Classification:** base-safe (set B). The sealed annex is separate.

**Source.** This guide reproduces design v1.2.1 §9 (§9.1–§9.5, §9.7, §9.8) **verbatim** as G.1–G.5, G.7 and G.8 (G.n is design §9.n), with four base-safety redactions (table below). No metric, category, weighting, counting rule, boundary, amortization rule, helper-attribution rule, shared-infrastructure exclusion or style rule is changed.
- One section of design §9 that applies only to later phases is preserved unchanged in a **sealed annex**, withheld from base sessions until disclosure.
- The shared-infrastructure list and helper-attribution rule cited in G.4 rule 8 are those of design §8.1. They are restated in the Base Implementation Brief §2.

## Base-safety redactions (non-semantic for base counting)

| # | Location | Base-safe text (the verbatim design text is recorded in the sealed annex) |
|---|---|---|
| X1 | G.2 | category, a stable unit identity (representation, defining function or type, clause key, category, ordinal within the clause) and source location. |
| X2 | G.2 | - Rules for comparing inventories in later phases are not part of this base-safe guide (sealed until disclosure). |
| X3 | G.7 | (frozen at G1; checked by the reviewer on a sample during verification) |
| X4 | G.8 | over every inventory used in M3, M3-HP and M5a (and in every later-phase inventory). |

## Adopted clarifications (accepted by the independent G1 review; binding once G1 freezes this guide)

**PC-1 — Approved shared infrastructure (ACCEPTED).** Shared infrastructure, excluded from every measure under G.4 rule 1, is exactly the **declarations** listed here. The exclusion applies to these approved declarations, not to the files that contain them: any other definition later placed in these files is counted under the normal rules for the inventory that uses it.

| File (`lean/Research/R02B/`) | Approved declarations (all in namespace `CFR02B`) |
|---|---|
| `Scenarios.lean` | the inductive types `Ev` and `St`, with their `deriving` clauses, in each of `W01`–`W12`, `NC1`, `NC2` |
| `Harness.lean` | `Rep` (structure), `Rep.stepOpt`, `Rep.run`, `Rep.enabled`, and the lemmas listed under PC-2 |
| `BaseStatements.lean` | `Obligation`, `NVStatement`, `Hist.lastIn`, `Hist.afterLast`, the lemmas listed under PC-2; in each of `W01`–`W12`, `NC1`, `NC2`: the properties `S1`, `S2`, `S3` and the list `NV`; and the statement-only helpers `W03.Pr`, `W03.submitOf`, `W03.approveOf`, `W06.elevated`, `W09.ticksSinceApprove`, `W12.linkedAfterVerify` |
| `PX/Types.lean`, `PX/Spec.lean` | practice scenario only (excluded from all measures in any case): `PX.Ev`, `PX.St`, `PX.renewFreeSinceBorrow`, `PX.S1`, `PX.S2`, `PX.S3` |

Also shared and excluded: the base oracle and its outputs (`audit-r02b/oracle/`) and the measurement tools of design §8.1. Models may import `Scenarios.lean` and `Harness.lean` only; `BaseStatements.lean` is for proofs only. The approved file contents are fixed by the B manifest at the G1 commit.

**PC-2 — Frozen shared unfolding lemmas (ACCEPTED).** The "G1-listed unfolding lemmas" of G.7 are exactly: `Hist.lastIn_nil`, `Hist.lastIn_snoc`, `Hist.afterLast_of_not_mem`, `Hist.afterLast_snoc_self`, `Hist.afterLast_snoc_ne`, `Hist.count_snoc` (`BaseStatements.lean`) and `Rep.run_nil`, `Rep.run_append`, `Rep.run_snoc`, `Rep.foldl_stepOpt_none`, `Rep.run_none_append`, `Rep.mem_enabled` (`Harness.lean`). No other lemma is shared proof infrastructure.

**PC-3 — Lean pattern-matching equations (ACCEPTED WITH CLARIFICATION).** Lean pattern-matching equations are counted under the existing non-default defining-clause rule (G.4 rule 3):
- each equation, match arm or `if` branch that yields a non-default result counts 1 TR;
- at most one catch-all per function that returns the default (`none`, `false`, or `true` for a history conjunct) is uncounted, as before;
- each non-default result is counted once, at its innermost clause: an equation whose body is itself an `if` or `match` is not counted in addition to its branches, so nested Lean syntax never causes double counting (as in the G.5 examples, where `step c borrow := if … then some … ` counts TR 1);
- the category definitions (G.3), equal weighting and all other rules are unchanged.

**Constructor patterns versus variable bindings (application note for G.4 rule 4; the rule text is unchanged).** G.4 rule 4 counts each non-wildcard constructor pattern in a match discriminant position as 1 GA. An argument position of a pattern-matching equation is such a position. The rule applies identically in every representation style:
- **counted (1 GA each):** a constructor pattern for a status (`Available` in `edge Available borrow`) or for an event (`borrow` in `step c borrow`, `renew` in `hadm t renew` or `explain c renew`), including each constructor pattern when one equation matches several arguments;
- **not counted:** variable bindings (`c`, `t`, `h`, `q`), the wildcard `_`, and the uncounted default catch-all.
The G.5 worked examples were recalculated on this basis during the public review of the P1 PR (R-LTS 15 → 18, R-CF 12 → 16, R-LTS-H additions 5 → 6). Earlier totals had counted only the source-status pattern. These examples are illustrative only.

## Label corrections (non-semantic)

v1.0 cited some sections by the wrong label. v1.1 uses: G.4 rule 8 (helper attribution), X3 in G.7 (style rule), X4 in G.8 (double counting), worked examples in G.5. The guide text itself was not changed.

The PX examples in G.5 remain the only worked examples. No research scenario was counted in P1.

---

### G.1 Status

- This guide is a **draft specification**.
- It must be independently reviewed and frozen at **G1**, before any comparative implementation.
- No counting script is specified or written in P0.
- Worked examples use the practice scenario PX (C§10), which is excluded from all measures, so that no corpus encoding is primed.

### G.2 Inventory

- Each counting pass produces a **unit inventory**: one row per counted unit, with representation, profile (CP or HP), scope (model-specific or framework, and scenario), category, a stable unit identity (representation, defining function or type, clause key, category, ordinal within the clause) and source location.
- SSU totals are sums over the inventory.
- Rules for comparing inventories in later phases are not part of this base-safe guide (sealed until disclosure).

### G.3 Categories and weighting

| Category | One unit is… |
|---|---|
| **SC** state component | A field of a model-specific or framework configuration or memory type; a constructor of a model-specific inductive type |
| **TR** defining clause | A defining equation, match arm or `if` branch that yields a non-default result in a counted function; a named-constant definition; an `init` definition |
| **GA** guard atom | An atomic proposition or Boolean primitive in a guard, predicate body or condition |
| **UA** update assignment | An explicitly written component value in a constructed configuration or edge target; an emitted fact constructor in `explain` |
| **OC** observation clause | A defining clause of `observe` |

**Equal weighting justification.**
- Each unit is one independently specified modelling decision.
- No validated empirical basis exists in this domain for unequal weights, and choosing weights would add a researcher degree of freedom.
- Equal weights are therefore the least-assumption default.
- **Mitigations:**
  - all five category counts are reported separately per scenario and representation;
  - pre-registered sensitivity aggregates are TR+GA only and NCLOC (§11.10);
  - disagreement between sensitivity and confirmatory results is reported prominently, but does not decide.

### G.4 Counting rules

1. **Scope.** Count only definitions in the profile's inventory. Exclude shared infrastructure, Lean core and Mathlib, proofs, tests, comments, `#eval` and `deriving` clauses. Hand-written instances for model-specific types count as TR per clause.
2. **SC.**
   - Each field counts 1, whatever its type (Bool, Nat, Option, List, …).
   - Each constructor of a model-specific inductive type counts 1.
   - Type parameters are not counted.
   - For R-CF, the trace field of the framework configuration counts once, in the framework.
3. **TR.**
   - Each clause, arm or branch with a non-default result counts 1.
   - One catch-all arm per function that returns the default (`none`, `false`, or `true` for a history conjunct) is **not** counted.
   - A single-body definition counts 1.
   - Named constants count 1.
   - `init` counts 1; its component initializations are **not** UA.
4. **GA.**
   - Each equality, inequality, order comparison, membership or non-membership test counts 1.
   - Each Boolean field read used as a condition counts 1.
   - Each call to a Bool- or Prop-valued function (model, framework or library) counts 1.
   - Each non-wildcard constructor pattern in a match discriminant position counts 1. For example, the source-status match in an edge clause counts 1, like `c.status = Draft`.
   - Not counted: connectives, quantifiers, `if`/`match` keywords, literals, and term-valued sub-expressions (e.g. `afterLast borrow (labels t)` inside `renew ∉ …`).
5. **UA.**
   - Each explicitly written component value in a constructed result counts 1. `{c with f := v}` counts 1 per assigned field; `⟨OnLoan, false⟩` counts 2.
   - An edge target (`some OnLoan`) counts 1.
   - Each fact constructor emitted by `explain` counts 1.
6. **OC.** Each defining clause of `observe` counts 1.
7. **Framework.** Counted once in pooled totals; amortized only for per-scenario descriptive values (§8.1).
8. **Helper attribution and inventory completeness.** As in §8.1.
9. **Macros and notation.**
   - Macro and notation definitions are framework TR.
   - A use is counted by what it syntactically shows.
   - Macros that hide guards or updates are prohibited in models (FR1).
10. **Formatting irrelevance.** SSU counts semantic units, not lines.

### G.5 Worked SSU examples (PX; illustrative, non-evidential)

These encodings are hypothetical illustrations of the rules. They are not measurements or predictions, and not templates that implementations must follow.

**PX in R-LTS.**
```
Cfg := { status : Status, renewed : Bool }                                  -- SC 2
init := ⟨Available, false⟩                                                   -- TR 1
observe c := c.status                                                       -- OC 1
step c borrow := if c.status = Available then some ⟨OnLoan, false⟩          -- TR 1, GA 2, UA 2
step c renew  := if c.status = OnLoan ∧ ¬c.renewed then some {c with renewed := true}  -- TR 1, GA 3, UA 1
step c return := if c.status = OnLoan then some {c with status := Available}           -- TR 1, GA 2, UA 1
step _ _      := none                                                       -- default, not counted
```
Totals: SC 2, TR 4, GA 7, UA 4, OC 1 → **18 SSU**. (GA per `step` clause: one for the event pattern `borrow`/`renew`/`return`, plus the guard atoms; `c` is a variable binding and counts 0.)

**PX in R-CF** (framework trace, `observe`, `labels` and `afterLast` counted once in the framework inventory; not shown).
```
edge Available borrow := some OnLoan                         -- TR 1, GA 2, UA 1
edge OnLoan    renew  := some OnLoan                         -- TR 1, GA 2, UA 1
edge OnLoan    return := some Available                      -- TR 1, GA 2, UA 1
edge _ _              := none                                -- default, not counted
q0 := Available                                              -- TR 1
hadm t renew := renew ∉ afterLast borrow (labels t)          -- TR 1, GA 2
hadm _ _     := true                                         -- default, not counted
```
Model-specific totals: SC 0, TR 5, GA 8, UA 3, OC 0 → **16 SSU**, plus the framework share. (GA per `edge` clause: the status pattern and the event pattern; `hadm t renew`: the event pattern `renew` plus the non-membership test; `t` is a variable binding and counts 0.)

**PX history-aware additions (R-LTS-H, model-specific).**
```
explain c renew :=                                                                              -- GA 1 (event pattern `renew`)
                   if c.base.renewed
                   then (DISABLED, [OCC(renew, lastIndex renew c.log)])                         -- TR 1, GA 1, UA 1
                   else (ENABLED,  [ABS({renew}, lastIndex borrow c.log + 1, length c.log)])     -- TR 1, UA 1
```
Totals: TR 2, GA 2, UA 2 → 6 SSU, plus framework (`WithLog` wrapper, `events`, `statuses`, `lastIndex`) counted once.

### G.7 Proof NCLOC boundary (M5a)

**Counted:**
- the body lines of each obligation theorem, i.e. everything after its `:=`; if `:= by` ends the statement line, that line is not counted;
- entire auxiliary proof-only declarations (lemmas, theorems, invariant or helper definitions used only in proofs), statements included;
- framework proof lemmas, once.

**Not counted:**
- obligation statement lines;
- comments and blank lines;
- `import`, `namespace`, `section`, `open`, `variable` and `end` lines;
- attribute-only lines;
- `#print axioms` lines;
- shared proof infrastructure (the harness lemma and the G1-listed unfolding lemmas).

**No double counting:**
- A definition used by both model and proofs is M3 only.
- A lemma used by several obligations is counted once.
- Nothing appears in both the pooled framework total and an amortized share.

**Style rule** (frozen at G1; checked by the reviewer on a sample during verification):
- one tactic per line;
- at most 100 characters per line;
- `;` chaining is not allowed (`<;>` is).

Non-compliant lines are reformatted before counting. This is a non-semantic change and is logged.

### G.8 Double counting and adjudication

- **Two passes.** Two independent counting passes are made in separate AI-assisted sessions, without access to each other's inventories, over every inventory used in M3, M3-HP and M5a (and in every later-phase inventory).
- **Disagreements.**
  - **Every** disagreeing unit is adjudicated by the researcher against this guide; there is no tolerance band.
  - Per-category agreement rates before adjudication are reported.
- **Clarifications.** A ruling that clarifies the guide is recorded as a numbered clarification. It is applied **symmetrically** to all representations and scenarios, followed by re-counting of the affected inventories. After G1, every clarification is reported at G5.
- **Acceptance.** Measurements are accepted only after adjudication is complete.
