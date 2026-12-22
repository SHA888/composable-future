# Composable Future — Development TODO

> Format: `[ ]` open · `[x]` done · `[-]` deferred · `[~]` in progress
> Legend: 🔴 blocks next phase · 🟡 important · 🟢 nice to have
> Phases map to Formalization Roadmap in README.

---

## CURRENT STATE

```
[x]  Foundational audit tooling (search.py, refinement.py)
[x]  Domain files generated (5 domains, 166 papers)
[x]  Preprint written and compiled (composable-future.tex)
[x]  All 14 citations verified — no hallucinations
[x]  Zenodo preprint live — v0.1 …19433811, v0.2 …20250638 (concept …19433810)
[x]  Domain synthesis sections — COMPLETE (all 5 domains filled)
[x]  Lean 4 scaffold — COMPLETE (lake build passes, all sorry documented)
[x]  Lean 4 + Mathlib installation — COMPLETE
[x]  Phase 1 gate check — COMPLETE
[x]  Phase 2 gate check — COMPLETE (assoc proved, paper drafted)
[x]  Level 1 positioning paper — COMPLETE (8 pages, 16 priors, PDF compiled)
[x]  ADR-0002 — trajectory enrichment (path field, substantive associativity)
[x]  ADR-0003 — non-commutativity strategy (Path 3 accepted-final; strengthened by parTensor_comm_iso)
[x]  ADR-0004 — Mathlib PMF upgrade (Kleisli over real distributions)
[x]  OP3 — FutureIso + PathIso + TrajectoryEquiv + parTensor_comm_iso
[x]  ADR-0005 — null future design decision locked (Option B, 2026-05-15)
[x]  ADR-0005 — Lean implementation (state-anchored 4-tuple, commit 0b1b66a)
[x]  Preprint v0.2 — revisions (fa5c0de) + §7 bridge (784566e) + 8-item coherence pass + citation/Turkish-char render fixes + PDF 12pp; Zenodo v0.2 LIVE (10.5281/zenodo.20250638; concept 10.5281/zenodo.19433810; supersedes v0.1 …19433811)
[x]  CF-R01 audit (P6.2.0, R01.1–R01.8) — COMPLETE, ACCEPTED AND MERGED (PR #1, merge 74fd284; audit-r01/CF-R01_Closeout.md)
[x]  P6.2.0 gate decided — FAIL for the current (unchanged v0.2) manuscript (CF-DEC-007)
[ ]  CF-R02-A comparative/feasibility research — AUTHORIZED, NOT YET STARTED (CF-DEC-012; starts after closeout merge) — NEXT
[-]  CF-R02-B (architecture change) — NOT AUTHORIZED
[ ]  ACT 2027 submission — optional, evidence-dependent (CF-DEC-013); unchanged v0.2 not to be submitted (abstract 14 Mar 2027, full 21 Mar 2027, AoE)
[-]  LMCS submission — ON HOLD (mandatory CoRR/arXiv cs.LO; endorsement unavailable)
[x]  Zenodo Lean codebase DOI — 10.5281/zenodo.20300703
```

---

## PROGRESS TRACKING

| Phase | Description                   | Status         | Gate                                                |
| ----- | ----------------------------- | -------------- | --------------------------------------------------- |
| 0     | Audit + repo foundation       | ✅ complete    | All 5 syntheses filled; DOI live                    |
| 1     | Lean 4 scaffold               | ✅ complete    | `lake build` passes, no sorry                       |
| 2     | Stateless associativity proof | ✅ complete    | `assoc_stateless` + indexed monad + paper drafted   |
| 3     | Probabilistic extension       | ✅ complete    | Kleisli proved (no sorry); Furter et al. documented |
| 4     | Φ as dependent type           | ✅ complete    | OP1–OP4 resolved; v0.2 derived-Φ refactor           |
| 5     | Full mechanized proof         | ✅ complete    | ADR-0005 ✅ + ADR-0003 Path 3 accepted; 0 errors, 1 documented Phase-4 sorry (amended gate) |
| 6     | Paper/Lean coherence + v0.2   | ✅ complete    | P6.1 revisions + §7 bridge + coherence/render passes; Zenodo v0.2 LIVE (10.5281/zenodo.20250638) |

---

## PHASE 5 — Full Mechanized Proof (continued)

> Gate: all non-open theorems proved in Lean 4, no sorry remaining
> Status: ✅ COMPLETE (gate met as amended — 0 errors; 1 documented Phase-4 `sorry`, ADR-0005 amendment)

### P5.1 — ADR-0005: Restore 4-tuple (Option B — DONE 2026-05-15, state-anchored)

**Status: ✅ COMPLETE** (commit `0b1b66a`). Build: 3298 jobs, 0 errors, 0 warnings
except 1 documented Phase-4 `sorry` (`parTensor_comm_iso.phi`).

**Correction record:** ADR-0005's original `Φ : Set ComposableFuture` was
**kernel-falsified** — `Set T = T → Prop` places `ComposableFuture` in a
contravariant (negative) position, a strict-positivity violation
(`(kernel) arg #4 of 'ComposableFuture.mk' has a non positive occurrence`). The
ADR's "no strict positive occurrence" claim was wrong; its own
Falsifying-Outcome #2 fired. Per the locked process (ADR-update then implement),
ADR-0005 was amended and the **state-anchored** representation implemented:
`Φ : Set ParadigmaticState` stores the affordance *anchor states*; the paper's
`𝒫(F)` is recovered on demand by `afforded F := {G | G.S₀ ∈ F.Φ}`. The 3-tuple
remains rejected. Content-equivalence proved: `afforded_eq_affordanceSet`.

**Decision record (Option B preserved):** `idFuture S` carries `Φ = {S}` so that
`afforded (idFuture S) = AffordanceSet S`. The null future preserves all
affordances accessible from S because a transition that changes nothing changes
nothing about what is accessible. The terminate operator (Paper 2, unary) is the
operation that genuinely zeros affordances, distinguished from identity by its
resource signature under Coecke–Fritz–Spekkens enrichment. Remark 4.1 in the
preprint conflated identity with termination and must be revised in v0.2.

- [x] ✅ Add `Φ : Set ParadigmaticState` field to `ComposableFuture` in `Future.lean`
      (literal `Set ComposableFuture` kernel-rejected; state-anchored carrier used)
      `lean
    structure ComposableFuture where
      S₀ : ParadigmaticState
      τ  : Trajectory
      S₁ : ParadigmaticState
      Φ  : Set ParadigmaticState   -- anchor states (no positivity issue)

    def ComposableFuture.afforded (F : ComposableFuture) : Set ComposableFuture :=
      { G : ComposableFuture | G.S₀ ∈ F.Φ }   -- recovers the paper's 𝒫(F)
    `

- [x] ✅ Update `idFuture` in `Operators.lean`
      `lean
    def idFuture (S : ParadigmaticState) : ComposableFuture :=
      { S₀ := S
        τ  := { source := S, path := [], target := S }
        S₁ := S
        Φ  := {S} }   -- Option B: afforded (idFuture S) = AffordanceSet S
    `

- [x] ✅ Extend `well_formed` with Φ constraint in `Future.lean`
      `lean
    def ComposableFuture.well_formed (F : ComposableFuture) : Prop :=
      F.τ.source = F.S₀ ∧ F.τ.target = F.S₁ ∧ F.Φ = {F.S₁}
    `
      (plus theorem `afforded_eq_affordanceSet`: well-formed ⇒
      `afforded F = AffordanceSet F.S₁` — faithful to the paper's `Φ : S₁ → 𝒫(F)`)

- [x] ✅ Update `seqBind` in `Operators.lean` — result carries `G.Φ`
      `lean
    def seqBind (F G : ComposableFuture) (_h : F.S₁ = G.S₀) : ComposableFuture :=
      { S₀ := F.S₀
        τ  := { source := F.τ.source, path := F.τ.path ++ G.τ.path, target := G.τ.target }
        S₁ := G.S₁
        Φ  := G.Φ }
    `

- [x] ✅ Update `parTensor` in `Operators.lean` — result carries `Φ^A × Φ^B`
      (state-anchored: `{ s | ∃ a ∈ F.Φ, ∃ b ∈ G.Φ, s = paradigmaticTensor a b }`
      — the natural set of component-wise tensored anchor states)

- [x] ✅ Update `fork` in `Operators.lean` — result carries `F.Φ ∪ G.Φ`
      (left-biased placeholder sufficient for Paper 1; symmetric coproduct is Paper 2)

- [x] ✅ Update `merge` in `Operators.lean` — result carries `F.Φ ∩ G.Φ`
      (symmetric case only; absorptive merge deferred to Paper 2)

- [x] ✅ Update `right_identity` proof in `Laws.lean` — both sides reduce to
      `{F.S₁}`; proof holds for well-formed F via `hF.2.2 : F.Φ = {F.S₁}`.
      No `Subsingleton` guard. Proof term contains no `sorry`; depends only on `propext`.

- [x] ✅ Update `left_identity` proof in `Laws.lean` — symmetric (axiom-free)

- [x] ✅ `Effect.lean` — no change needed: `EffectfulFuture`/`EffectfulComputation`
      do not carry Φ (separate indexed structures); `effect` stays `AffordanceSet S₁`.
      Only the doc reference to `seqBind_Φ_eq` is now satisfied (it is restored).

- [x] ✅ Update `Affordance.lean` — `AffordanceDescriptor` remains a construction
      helper; `toFuture` carries `Φ := {φ.S₁}`; `seqBind_Φ_eq` restored
      (`(seqBind F G h).Φ = G.Φ` by `rfl`, field equality not derivation)

- [x] ✅ Update `Equivalence.lean` — `FutureIso` gains `phi` field:
      `lean
    structure FutureIso (F G : ComposableFuture) where
      src  : StateIso F.S₀ G.S₀
      traj : TrajectoryEquiv F.τ G.τ
      tgt  : StateIso F.S₁ G.S₁
      phi  : F.Φ = G.Φ    -- propositional equality on Set ParadigmaticState
    `
      `refl`/`symm`/`trans` and the identity laws satisfy `phi` definitionally.

- [x] ✅ Gate check: `lake build` passes, 0 errors, 0 warnings except 1
      documented Phase-4 `sorry`. `#print right_identity` confirmed: proof term
      uses `have hphi := hF.right.right` (= `hF.2.2`) substantively via
      `congrArg (fun _a => … Φ := _a) hphi` — not `rfl`/`Subsingleton`;
      `#print axioms` → `[propext]` only (no `sorryAx`).

- [ ] 🟡 **Phase-4 carry-over:** `parTensor_comm_iso.phi := sorry` — affordance-level
      SMC commutativity needs type-level `A×B = B×A` (univalence); same pre-existing
      debt as `parTensor_not_comm_of_type_ne`. Permitted by ADR-0005 gate amendment.
      Alternative if 0-sorry is required: weaken `FutureIso.phi` to equality-up-to-`StateIso`.

### P5.2 — ADR-0003 Gap — ✅ CLOSED (Path 3 accepted, 2026-05-15)

- [x] ✅ Unconditional `∃ F G, parTensor F G ≠ parTensor G F` — **closed as a
  decision, not a proof gap.** The target is provably independent of Lean's base
  theory: `(A × B) = (B × A)` is unprovable (no univalence) and irrefutable
  (equinumerous; every Lean-definable invariant is equiv-invariant). Path 1
  (`axiom Prod.type_inj`) rejected — violates the no-new-axioms constraint;
  Path 2 (decidable `ParadigmaticState`) rejected — theory change + Zenodo churn.
  **Path 3 adopted:** the conditional pair (`parTensor_comm_implies_prod_comm` +
  `parTensor_not_comm_of_type_ne`) plus structural witness
  (`parTensor_component_order`) is the complete Lean-4 result, strengthened by
  OP3 `parTensor_comm_iso` (commutativity up to symmetric-monoidal iso — the
  categorically correct statement; strict `≠` is the wrong question). See
  `docs/adr/0003-noncommutativity-strategy.md` Decision.

### P5.3 — Open Problem 5 (Completeness)

- [-] 🟢 Non-trivial form deferred — requires semantic model specifying which transitions
  exist outside the formalization. Trivial form closed by type system.

---

## PHASE 6 — Paper/Lean Coherence + Preprint v0.2

> Gate: Lean 4-tuple matches paper 4-tuple; preprint v0.2 uploaded to Zenodo
> Status: ✅ COMPLETE — P6.1 revisions + §7 bridge + coherence/render passes done; Zenodo v0.2 LIVE 2026-05-17 (10.5281/zenodo.20250638; concept 10.5281/zenodo.19433810; supersedes v0.1 …19433811)
> Depends on: ADR-0005 Lean implementation complete

### P6.1 — Preprint v0.2 Revisions

Eight critique responses (ordered by severity for LMCS/ACT venue).
**✅ All revisions applied (commit `fa5c0de`); §7 OP1→OP2 bridge added and PDF
recompiled (commit `784566e`, 12pp, 0 undefined refs); eight-item pre-upload
coherence pass + §3.5 𝒫→𝒟 + citation author-duplication / Şahin Turkish-char
render fixes (below). Zenodo v0.2 PUBLISHED 2026-05-17 — v0.2 DOI
`10.5281/zenodo.20250638`, concept `10.5281/zenodo.19433810`, supersedes v0.1
`10.5281/zenodo.19433811`. Phase 6 closed.**

- [x] ✅ **C2 — OP1 status update** (highest priority)
      OP1 resolved: five Lean theorems, all substantive, 0 sorry
      Add footnote pointing to Lean artifact (Zenodo DOI for codebase, separate from paper DOI)

- [x] ✅ **C3 — Affordance circularity note** (CORRECTED — do not repeat the falsified claim)
      Add Remark after Def 2.2: a *stored* `Φ : Set ComposableFuture` field is
      **NOT** admissible in Lean 4 — `Set T = T → Prop` is a negative/contravariant
      occurrence, a strict-positivity violation (kernel-rejected, verified 2026-05-15).
      The formalization stores `Φ : Set ParadigmaticState` (anchor states) and
      recovers the paper's `𝒫(F)` via `afforded F := {G | G.S₀ ∈ F.Φ}`, proved
      content-equivalent to `AffordanceSet F.S₁` for well-formed futures
      (`afforded_eq_affordanceSet`). A coinductive `ComposableFuture` is the only
      route to the literal `Set ComposableFuture` type; deferred indefinitely.

- [x] ✅ **C4 — Path-dependence argument**
      Revise §4.3: path-dependence tracked in `path : List ParadigmaticState`;
      `seqBind` concatenates paths; `List.append_assoc` gives unconditional associativity

- [x] ✅ **Remark 4.1 revision** (locked by ADR-0005 Option B)
      Replace: "The affordance set of the result is Φ∅, not Φ."
      With: "The affordance set of `F >>= Id_S₁` equals `F.Φ`: composing with the null
      future preserves all affordances accessible from S₁, because a transition that changes
      nothing changes nothing about what is accessible. The operation that genuinely zeros
      affordances is the terminate operator, deferred to Paper 2 where it becomes substantive
      under resource enrichment (Coecke, Fritz, Spekkens 2016)."

- [x] ✅ **Null future definition revision** (locked by ADR-0005 Option B)
      Revise Def 2.3: `Id_S := (S, id_S, S, AffordanceSet S)`
      The null future preserves all affordances at S; Φ∅ = ∅ is the terminate operator,
      not the identity.

- [x] ✅ **C1 — State identity criterion**
      Add Remark after Def 2.1: equality is propositional equality of the triple (A, C, I);
      `FutureIso` (Lean: `Core.Equivalence`) provides the weaker component-wise bijection notion

- [x] ✅ **C5 — Semantic level separation**
      Add §2.5 "Interpretations of F" distinguishing: - Morphism reading (§2–4): F as categorical morphism - Affordance reading (§5): Φ as relational structure - Probabilistic reading (§6): τ as Markov kernel
      These are three compatible instantiations of the same structure, not competing definitions

- [x] ✅ **C6 — Fork/merge temporal semantics**
      Add explicit deferral Remark in §3.3 and §3.4: - Fork: when branching occurs, observer-relativity, and whether histories coexist are
      parameters of the theory; Paper 2's time enrichment provides the formal account - Merge: current definition covers symmetric case only; absorptive merge (asymmetric
      resource transfer + source termination) is a Paper 2 question

- [x] ✅ **C7 — CT maximalism**
      Tag every proved claim with `[Lean: theorem_name]` in footnote or appendix table
      Example: Proposition 4.1 → `[Lean: Laws.left_identity, Laws.right_identity]`

- [x] ✅ **C8 — Operational falsifiability**
      Add worked instance to §8 or new §8.1:
      The composition-vs-extension test: a claimed new paradigm is a composition if expressible
      as a finite term in the pre-existing operator set without loss; an extension if it requires
      a new operator. Real shifts: backprop (1986), attention (2017), score-matching (2020).
      Rebranded compositions: "Agentic AI" = LLM + tool-calling + retrieval + control flow
      (expressible in existing operators).

- [x] ✅ **Conclusion revision** — add Paper 2/3 forward pointer
      Name Lawvere enrichment (time) and Coecke–Fritz–Spekkens (resources) as Paper 2 directions.
      Note terminate operator as the fifth unary op deferred to Paper 2.
      Note symmetric-only scope of current merge definition.

- [x] ✅ **§7 OP1→OP2 bridge** (pre-ACT polish, identified in v0.2 pre-upload review)
      "Open Problems" opened directly at OP2 with no transition; added one line
      noting OP1 (associativity) is resolved in `§\ref{sec:assoc}`. Commit `784566e`.

- [x] ✅ **v0.2 pre-upload coherence pass** (eight-item careful-reader review,
      addressed before the Zenodo upload supersedes v0.1)
      1. `\cite{orchard2014}` inserted at §1.2, §5.3, §9 (entry existed in
         references.bib but was never invoked).
      2. Internal OP-numbering leak removed from §4.1.2 Parallel Tensor
         ("Open Problem 2" → "The state-product structure"; §op3 ref kept).
      3. §3.4 well-formedness + §4.1.5 identity restated in the Lean
         state-anchored encoding (`F.Φ = {S₁}`, `Φ : Set 𝒮`; `AffordanceSet`
         routed through `afforded`), with entailed consistency edits at
         left/right identity, wf-preservation, weak-assoc, OP2/OP8 — paper now
         matches `ComposableFuture.well_formed` / `afforded_eq_affordanceSet`
         verbatim (§C7 discipline; "more honest" restatement chosen).
      4. `wang2021` (Wang, *Truly Concurrent Process Algebra with Localities*,
         arXiv:2109.05936) added to references.bib + cited at §7.2 OP3.
      5. §6 Markov-kernel notation `𝒫(S₁)→𝒟(S₁)` (Giry distribution monad,
         disjoint from §3.3's powerset `𝒫`).
      6. §8 schema-level caveat sentence (operator vocabulary / loss criterion /
         decidability operationalized in Papers 2–3, not Paper 1).
      7. Reader-facing internal nomenclature removed: "Phase-4 sorry" →
         "documented sorry on `parTensor_comm_iso.phi`" (×3); §6 "Phase 3
         extends" → "A probabilistic extension lifts".
      8. `\date{Version 0.2 --- May 2026}` (was "April 2026"; mirrors README
         version convention).
      PDF recompiled 12pp, bibtex clean, 0 undefined refs/citations
      (`orchard2014` + `wang2021` resolved). README preprint card + internal
      "Phase-4 sorry" terminology intentionally left unchanged (internal docs;
      item 7 scoped to the paper). README card v0.2/DOI update is a
      user-controlled step at upload time.

- [x] ✅ **v0.2 render-bug pass** (post-coherence, pre-upload): systemic
      citation author-duplication — natbib+plainnat routes bare `\cite` to
      `\citet` ("Lakatos Lakatos [1978]"); fixed by global `\cite`→`\citeyearpar`
      (this style emits `[year]`, so already-parenthesised sites stay clean,
      no `\citeyear` downgrade needed). Şahin reference: UTF-8 Ş/ğ dropped under
      utf8→T1; replaced with TeX escapes (`{\c S}`, `{\u g}`, …) in
      `references.bib` + the two in-prose sites. Both verified against the
      *rendered* PDF (mutool PNG, not text layer). Commit `02bce17`.
- [x] ✅ Gate (part 1): compile PDF — done (12pp, bibtex clean, no undefined refs;
      commits `fa5c0de` revisions + `784566e` §7 bridge + coherence + render passes)
- [x] ✅ Gate (part 2): Zenodo v0.2 PUBLISHED 2026-05-17 — user-performed
      external publish. v0.2 `10.5281/zenodo.20250638`; concept
      `10.5281/zenodo.19433810` (auto-latest); v0.1 `10.5281/zenodo.19433811`
      superseded, version banner links forward. README badge=concept,
      BibTeX=v0.2-pinned. **Phase 6 gate fully met.**

### P6.2 — Publication Submissions

### P6.2.0 — CF-R01 Pre-Submission Validation Gate

> Added 2026-12-22 (CF-DEC-002, CF-DEC-007). Independent of the Phase 0–6
> milestones, which stay complete (CF-DEC-001). Blocks the P6.2 submission
> items below, nothing else. Source: `CF-R00_Research-Reactivation-and-Scientific-Audit_v1.0.md` §5.
>
> Scope: audit only, in an isolated local branch or worktree. Pinned toolchain
> v4.30.0-rc1. No new axioms. No edits to exported modules, the paper, Zenodo,
> or the public repo. No external contact. No ADR amendments, no redesign, no
> Paper 2 work.

> **Status (2026-12-22): CF-R01 audit COMPLETE, ACCEPTED AND MERGED** (PR #1,
> approved HEAD `226842d`, merge `74fd284`). **Gate outcome: FAIL** for the
> current manuscript (CF-DEC-007). Deliverables are marked delivered below with
> their qualifications. Record: `audit-r01/CF-R01_Closeout.md`; evidence:
> `audit-r01/CF-R01_Independent-Review-Package.md` v1.2.

- [x] R01.1 Provenance: HEAD SHA, clean tree, tag `paper-v0.2`, code DOI
      10.5281/zenodo.20300703, toolchain and manifest hashes
      — *delivered; DOI-byte comparison not done*
- [x] R01.2 Reproduce `lake build`; log the exit code; inventory real `sorry`/`admit`
      occurrences (excluding comments)
      — *delivered from recorded evidence (clean snapshot `99bb07d`: 3,298 jobs, exit 0;
      one real `sorry`, Equivalence.lean:230); not independently re-run by the reviewer*
- [x] R01.3 `#print axioms` on every paper-tagged `[Lean: …]` claim; flag
      `sorryAx` dependence
      — *delivered: 31 declarations audited; only `parTensor_comm_iso` depends on
      `sorryAx`; 11 paper name tags do not resolve as printed*
- [x] R01.4 Non-exported audit module (not imported by `ComposableFuture.lean`):
      machine-check A01, A02 (seam witness), A03 (fork/merge ¬well_formed), A04
      (well-formed + `FutureIso` ⇒ S₁ = S₁'), all without `sorry`
      — *delivered within the formalizable scope: 24 results, none depending on
      `sorryAx`; A06 novelty/decidability not machine-proved*
- [x] R01.5 Claim-to-theorem matrix (paper claim → declaration → hypotheses →
      axioms → actual scope → status) — *delivered (package Appendix A)*
- [x] R01.6 Evaluate the scientific consequences of every paper/code mismatch,
      then produce a list of candidate errata. List only; not applied.
      — *delivered (package §4, Appendix B); errata NOT applied*
- [x] R01.7 A02 alternatives analysis (CF-DEC-006, decision deferred until after CF-R01):
      (A) path = designated events; (B) junction-preserving state/edge trace,
      checking whether strict identity and associativity survive; (C) a suitable
      equivalence relation. Do not assume that preserving junctions requires
      identity laws that hold only up to isomorphism.
      — *delivered (package §5); CF-DEC-006: B2 prioritized for experiments only,
      compared with B1 and A; C only if necessary; no architectural replacement*
- [x] R01.8 Document stale `.github/CLAUDE.md` architecture guidance; propose
      corrections for separate approval (CF-DEC-008)
      — *proposal delivered (package Appendix C); corrections applied in the
      CF-R01 closeout PR under CF-DEC-008*

**Still open after CF-R01:** prior-art comparison (required before any novelty
claim, CF-DEC-011), human specialist review, DOI-byte comparison, and any new
manuscript-readiness gate. Accepting the audit does not make the manuscript
ready for submission.

**Gate outcomes (CF-DEC-007):**
- **PASS**: R01.1–R01.6 complete, with no critical verification item outstanding.
- **CONDITIONAL PASS**: a critical item is outstanding or failed, and the researcher
  has explicitly accepted the issue and its scientific consequences in writing.
- **FAIL**: otherwise. ACT then remains an opportunity, not a deadline obligation.

**Recorded outcome: FAIL** for the current (unchanged v0.2) manuscript (CF-DEC-007).

### P6.2.0a — Ratified research decisions (2026-12-22)

- **CF-DEC-006:** prioritize B2 (edge-based traces) for experimental evaluation;
  compare B1 (vertex traces) and A (designated-event baseline); C (quotient)
  only if necessary. No architectural replacement authorized.
- **CF-DEC-008:** documentation-only correction of stale `.github/CLAUDE.md`
  guidance (applied in the CF-R01 closeout PR).
- **CF-DEC-010:** A01, A02, A06 are the next sequential-core research
  objectives; A03, A04, A05, A07, A08 are documented or deferred.
- **CF-DEC-011:** prior-art comparison before any novelty claim; a negative
  novelty result is acceptable.
- **CF-DEC-012:** bounded, isolated CF-R02-A authorized after the closeout PR is
  independently reviewed, merged and verified. No CF-R02-B, no exported
  architecture changes.
- **CF-DEC-013:** ACT 2027 optional and evidence-dependent; do not submit
  unchanged v0.2; LMCS on hold while legitimate arXiv endorsement is unavailable.

### P6.2.0b — CF-R02-A Comparative and Feasibility Research — AUTHORIZED, NOT YET STARTED

> Starts only after the CF-R01 closeout PR is reviewed, merged and verified
> (CF-DEC-012). Isolated, non-exported workspace. No exported Lean, ADR,
> manuscript or pin changes. No publication of results without separate
> permission. Does not authorize CF-R02-B or any manuscript revision.

- [ ] Prior-art comparison (CF-DEC-011)
- [ ] Trace candidates B2 / B1 / A, with precise laws (CF-DEC-006)
- [ ] Finite observable-affordance falsification test and augmented-state
      comparison (A01, A06; CF-DEC-010)
- [ ] Evidence report and a candidate disposition for researcher decision

### P6.2.1 — Submissions (blocked on P6.2.0)

> 2026-12-22: P6.2.0 = FAIL for the unchanged v0.2 manuscript. ACT 2027 stays an
> optional, evidence-dependent opportunity (CF-DEC-013); LMCS stays on hold.
> Dates and policies below are unchanged.

- [ ] 🟡 ACT 2027 conference submission (blocked on P6.2.0) - Deadlines: abstract **14 March 2027**, full submission **21 March 2027** (AoE); decisions 3 May; conference 28 June–2 July 2027 (verified 2026-12-22, zardini.mit.edu/act2027) - ACT does not require arXiv; submission via OpenReview - Tracks (verified 2026-12-22): research paper ≤12 pp EPTCS (archival) or research talk ≤2 pp extended abstract (non-archival). An 8-page manuscript fits within the research-paper limit; the talk track would need a separate ≤2 pp abstract. Track selection is decided after P6.2.0 - 8-page positioning paper + Lean artifact reference - Right community for categorical structure feedback

- [-] 🟡 LMCS submission — **ON HOLD** (CF-DEC-005, 2026-12-22). LMCS requires a CoRR/arXiv preprint with subject cs.LO (lmcs.episciences.org/page/authors-submit, verified 2026-12-22); arXiv endorsement is currently unavailable (docs/constraints.md §4). Not removed: resume if legitimate endorsement is obtained. - Logical Methods in Computer Science — diamond open access - Scope: cs.LO, formal methods, mechanized proofs - Target length: ~25 pages (critiques + ADR-0005 + enrichment forward pointer) - Lean artifact as primary contribution, not supplementary

- [x] ✅ Zenodo — separate DOI for Lean codebase artifact: 10.5281/zenodo.20300703
      (distinct from paper DOI; allows Paper 2 to cite specific Lean version;
      wired in README, commit `32dd4af`) (CF-DEC-004)

- [ ] 🟢 categorytheory.zulipchat.com — post DOI after ACT submission

---

## PAPER 2 — Enriched Composable Future (future scope)

> Not started. Blocked on Paper 1 submission (not publication).
> Venue: Theory and Applications of Categories (TAC) or JPAA

### Open items for Paper 2 scoping session

- [ ] 🔴 Is absorptive merge a primitive or a derived compound?
      Candidate: `absorb(A, B) := (A ⊗ B) >>= terminate(B_product)`
      vs. a new primitive `⊗_abs` with asymmetric resource semantics

- [ ] 🔴 Pick one concrete AI-era paradigm transition with measurable (time, resource) signature
      as the Paper 2 worked example (generic — not tied to private Track 2)

- [ ] 🔴 How does enrichment interact with the four operators' associativity laws?
      Enriched associativity: does `List.append_assoc` survive under (ℝ₊,+,0) enrichment?
      Lawvere's enriched category theory provides the framework; confirm it composes with
      the existing indexed monad structure

- [ ] 🟡 Bitcoin PoW orphan chain as terminate textbook example
      `A ⊗ B >>= terminate(B)` — both paths briefly realized, one terminated
      Landauer erasure: orphan blocks produce no persistent state but dissipate real entropy
      Clean example for motivating time-resolved enrichment

---

## COLLABORATOR PROFILE (when ready)

```
Required:
  - Lean 4 / Mathlib experience
  - Category theory background (enriched categories, Lawvere)
  - Familiarity with resource theories (Coecke–Fritz–Spekkens 2016)

Useful:
  - Indexed monad / effect system background
  - Dependent type theory
  - Process algebra background

Where to find:
  - categorytheory.zulipchat.com
  - ACT conference community (after Paper 1 submission)
  - leanprover.zulipchat.com
  - Authors of Orchard et al. 2014, Coecke et al. 2016
```

---

## IMMEDIATE NEXT ACTIONS (in order)

```
   ✅ P5.1 ADR-0005 Lean implementation — DONE (state-anchored, commit 0b1b66a)
   ✅ P5.2 ADR-0003 gap — CLOSED (Path 3 accepted; strengthened by parTensor_comm_iso)
   ✅ Phase 5 — gate met as amended (0 errors; 1 documented Phase-4 sorry)
   ✅ Phase 6 — Zenodo v0.2 PUBLISHED 2026-05-17 (10.5281/zenodo.20250638;
      concept 10.5281/zenodo.19433810); README badge/BibTeX wired; tag paper-v0.2

✅ CF-R01 audit (P6.2.0) — COMPLETE, ACCEPTED AND MERGED (PR #1).
   Gate outcome: FAIL for the current manuscript (CF-DEC-007).

0.  CF-R02-A comparative/feasibility research (P6.2.0b) — AUTHORIZED, NOT
    YET STARTED; begins after the CF-R01 closeout PR is merged and verified.
    CF-R02-B: NOT AUTHORIZED.

1.  ACT 2027 submission (P6.2.1) — optional and evidence-dependent
    (CF-DEC-013); unchanged v0.2 not to be submitted.
    Abstract 14 March 2027, full submission 21 March 2027 (AoE).
    Submit: 8-page positioning paper + Lean artifact reference.
    Cite v0.2 pinned DOI 10.5281/zenodo.20250638.

2.  LMCS submission (P6.2.1) — ON HOLD: requires a CoRR/arXiv cs.LO preprint;
    endorsement unavailable. Not removed; resume if endorsement is obtained.

3.  ✅ Zenodo — separate DOI for the Lean codebase artifact — DONE
    (10.5281/zenodo.20300703)

4.  Paper 2 scoping session — after Paper 1 submitted (not published)
    Absorptive merge primitive vs derived
    Worked example selection
    Enrichment + associativity interaction
```
