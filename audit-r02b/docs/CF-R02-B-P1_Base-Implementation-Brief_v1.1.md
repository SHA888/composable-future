# CF-R02-B-P1 — Base Implementation Brief (BIB) v1.1

**Status: CANDIDATE — FOR RESEARCHER AND INDEPENDENT REVIEWER INSPECTION AT G1 (indirect-disclosure check). NOT CERTIFIED.**
**Version note:** v1.1 (CF-R02-B-P1-R1) supersedes v1.0. It removes non-normative commentary lines; no scenario definition, transition, admissibility predicate, property, NV history, bound or acceptance case changed.
**Classification:** base-safe (set B). This is the only specification text that base framework, implementation, counting and verification sessions receive.

**What this brief is.** A redacted derivative of the ratified scenario corpus (Part A) and of the design sections needed for base implementation. The source text is reproduced verbatim except for the numbered redactions recorded in the restricted redaction log.

**Sealed material.** Some later-phase material is sealed and will be disclosed only at the disclosure gate (G3B). This brief gives no further information about it.

**Shared infrastructure available to base sessions** (excluded from every measure):
- `lean/Research/R02B/Scenarios.lean`: corpus event and status types (models may import);
- `lean/Research/R02B/Harness.lean`: `Rep`, `run`, `enabled`, prefix-invalidity lemma (models may import);
- `lean/Research/R02B/BaseStatements.lean`: properties, NV histories, obligation and NV templates, unfolding lemmas (**models must not import**; proofs only);
- `audit-r02b/oracle/`: base oracle and its outputs (**models must not import, call or copy**);
- `audit-r02b/docs/CF-R02-B-P1_Counting-Guide_v1.1.md`: counting guide and proof style rule.

---

## 1. Scenario corpus (Part A)

### 1. Common semantics (representation-independent)

#### 1.1 Ingredients of a scenario

| Item | Definition |
|---|---|
| Event alphabet `Σ` | Finite set of ground events. Actor identity is part of the event name where it matters (e.g. `approveP1`) |
| Status set `Q`, initial status `q₀` | Finite set of observed statuses |
| Structural status function `st : Q × Σ ⇀ Q` | Partial function. It defines the **structural graph** `G = (Q, E)`, with labelled edges `E = {(q, e, q′) \| st(q, e) = q′}` |
| History | A finite sequence `h ∈ Σ*`; positions are numbered from 0; `\|h\|` is its length; `h_i` is the event at position i |
| History conjunct `HAdm(h, e)` | Boolean condition over `h` and `obs(h)`. It is `true` where nothing is stated |
| Observation `obs(h)` | `obs([]) = q₀`; `obs(h·e) = st(obs(h), e)`. Defined exactly on structurally valid histories |

#### 1.2 Validity, enabled sets and status sequence

- `Struct(q, e) ⇔ st(q, e)` is defined.
- `Adm(h, e) ⇔ Struct(obs(h), e) ∧ HAdm(h, e)`.
- `[]` is valid; `h·e` is valid iff `h` is valid and `Adm(h, e)`. Validity is prefix-closed.
- `Enabled(h) = {e ∈ Σ | Adm(h, e)}` for valid `h`.
- **Status sequence:** `Stat(h) = [obs(h₍₀..₀₎), obs(h₍₀..₁₎), …, obs(h)]`. It has length `|h| + 1`, and `Stat(h)_i` is the status *before* event `h_i`.

#### 1.3 Structural versus history admissibility

- A history is **structurally valid** iff every step follows an edge of `G` from `q₀`. Such histories are exactly the rooted paths of `G`, identified by their label sequences (§1.6).
- Every path has explicit source and target vertices. The empty history corresponds to the **empty path located at `q₀`**. Path segments starting elsewhere are composable with a path only when the endpoints coincide (BIB §3, R-CF).
- A history is **valid** (history-admissible) iff it is structurally valid and every step also satisfies `HAdm` *relative to the complete preceding history*.
- Every valid history is structurally valid. The converse fails in every history-sensitive scenario. Example from W01: `[submit, release]` follows edges Draft→Pending→Released but is invalid.
- **Negative controls** (NC1, NC2) are the scenarios where `HAdm ≡ true`, so validity coincides with structural validity.

#### 1.4 History predicates and absence conventions (binding)

| Notation | Meaning | When the relevant events are absent |
|---|---|---|
| `e ∈ h` / `e ∉ h` | `e` occurs / does not occur in `h` | `e ∈ h` is false |
| `#e(h)` | Number of occurrences of `e` | `0` |
| `last_S(h)` | Event at the greatest position i with `h_i ∈ S` | `⊥`; any formula `last_S(h) = x` is **false** |
| `first_S(h)` | Least such position | `⊥`; any comparison involving `⊥` is **false** |
| `after_e(h)` | Suffix of `h` strictly after the last occurrence of `e` | Undefined. Each predicate that uses it states its absent case explicitly |
| `pos` quantifiers | `∃ i < j …` range over positions of `h` | False if no such positions |

Each scenario's predicates below repeat their absent case explicitly.

#### 1.5 Terminal statuses and terminal configurations

- A **terminal status** is a status with no outgoing structural edge.
- A **terminal configuration** is a valid history with `Enabled(h) = ∅`.
- A non-terminal status may still yield a terminal configuration when every history conjunct fails. This is a **conditional terminal**, listed per scenario.

#### 1.6 Uniqueness of lifting (needed by R-CF)

- An event label may label several edges. In this corpus: `approve` and `tick` (W09), `delegate` and `undelegate` (W07), `access` (W11), `comment` (NC2).
- Because `st` is a function of (status, event), the pair (source status, label) determines at most one edge.
- Hence every history has at most one rooted edge path (its **lift**), computed by following `st` from `q₀`.

#### 1.7 Hand derivation and oracle acceptance

- All expected values here are hand-derived.
- In the authorized P1 they become oracle acceptance tests (§3, O2). Any discrepancy is recorded as a **specification finding** and resolved by researcher decision before any representation is implemented. It is never resolved silently.

---

### 2. Scenario specifications

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.

In properties, `E(h)` abbreviates `Enabled(h)` and `O(h)` abbreviates `obs(h)`. Every property is implicitly universally quantified over **valid** `h`; BIB §3 (obligation schema) turns it into a per-representation obligation.

#### W01 — Sequential two-stage approval

- **Purpose:** admissibility depends on the presence *and order* of approvals, while the status stays `Pending`.
- **Alphabet and statuses:**
  - `Σ = {submit, approveM, approveF, reject, release}` (|Σ| = 5).
  - `Q = {Draft, Pending, Rejected, Released}`; `q₀ = Draft`.
- **Edges:** Draft –submit→ Pending; Pending –approveM→ Pending; Pending –approveF→ Pending; Pending –reject→ Rejected; Pending –release→ Released.
- **Terminal statuses:** Rejected, Released. **Conditional terminals:** none.
- **HAdm:**
  - `approveM`: approveM ∉ h
  - `approveF`: approveM ∈ h ∧ approveF ∉ h
  - `release`: approveM ∈ h ∧ approveF ∈ h
- **Divergent pair:** `[submit]` and `[submit, approveM]`, both Pending.
- **Control pair:** `[submit, reject]` and `[submit, approveM, reject]`, both Rejected with ∅.

| h | obs | Enabled |
|---|---|---|
| `[]` | Draft | {submit} |
| `[submit]` | Pending | {approveM, reject} |
| `[submit, approveM]` | Pending | {approveF, reject} |
| `[submit, approveM, approveF]` | Pending | {reject, release} |
| `[submit, approveM, approveF, release]` | Released | ∅ |
| `[submit, approveF]` | *invalid* (HAdm fails) | — |
| `[submit, release]` | *invalid* (structurally valid, HAdm fails) | — |

- **Safety properties:**
  - W01-S1: `release ∈ E(h) → ∃ i < j. h_i = approveM ∧ h_j = approveF`
  - W01-S2: `O(h) ∈ {Rejected, Released} → E(h) = ∅`
  - W01-S3: `#approveM(h) ≤ 1 ∧ #approveF(h) ≤ 1`
- **Bound:** longest valid history 4, so K = 5.
- **Risks:** low.

#### W02 — Two independent approvers (2-of-2, any order)

- **Purpose:** history sensitivity *without* order sensitivity.
- **Alphabet and statuses:**
  - `Σ = {submit, approve1, approve2, reject, release}` (|Σ| = 5).
  - `Q = {Draft, Pending, Rejected, Released}`; `q₀ = Draft`.
- **Edges:** Draft –submit→ Pending; Pending –approve1/approve2→ Pending; Pending –reject→ Rejected; Pending –release→ Released.
- **Terminal statuses:** Rejected, Released.
- **HAdm:**
  - `approve_i`: approve_i ∉ h
  - `release`: approve1 ∈ h ∧ approve2 ∈ h
- **Divergent pair:** `[submit, approve1]` → {approve2, reject}; `[submit, approve2]` → {approve1, reject}.
- **Control pair:** `[submit, approve1, approve2]` and `[submit, approve2, approve1]`, both {reject, release}.

| h | obs | Enabled |
|---|---|---|
| `[submit]` | Pending | {approve1, approve2, reject} |
| `[submit, approve1]` | Pending | {approve2, reject} |
| `[submit, approve2, approve1]` | Pending | {reject, release} |
| `[submit, approve1, approve1]` | *invalid* | — |

- **Safety properties:**
  - W02-S1: `release ∈ E(h) → approve1 ∈ h ∧ approve2 ∈ h`
  - W02-S2: `#approve1(h) ≤ 1 ∧ #approve2(h) ≤ 1`
  - W02-S3: `O(h) ∈ {Rejected, Released} → E(h) = ∅`
- **Bound:** longest 4, so K = 5.
- **Risks:** low.

#### W03 — Separation of duties (approver ≠ submitter)

- **Purpose:** identity-based dependence; the observation hides who submitted.
- **Alphabet and statuses:**
  - `Σ = {submitP1, submitP2, approveP1, approveP2, release}` (|Σ| = 5).
  - `Q = {Draft, Pending, Approved, Released}`; `q₀ = Draft`.
- **Edges:** Draft –submitX→ Pending; Pending –approveX→ Approved; Approved –release→ Released.
- **Terminal statuses:** Released.
- **Predicate:** `submitter(h)` = the X with `submitX ∈ h`. If no submit occurs it is `⊥`, and `X ≠ ⊥` is false (§1.4).
- **HAdm:** `approveX`: X ≠ submitter(h).
- **Divergent pair:** `[submitP1]` → {approveP2}; `[submitP2]` → {approveP1}.
- **Control pair:** `[submitP1, approveP2]` and `[submitP2, approveP1]`, both {release}.

| h | obs | Enabled |
|---|---|---|
| `[]` | Draft | {submitP1, submitP2} |
| `[submitP1]` | Pending | {approveP2} |
| `[submitP1, approveP2]` | Approved | {release} |
| `[submitP1, approveP1]` | *invalid* | — |

- **Safety properties:**
  - W03-S1: `∀ X, Y ∈ {P1, P2}. submitX ∈ h ∧ approveY ∈ h → X ≠ Y`
  - W03-S2: `release ∈ E(h) → approveP1 ∈ h ∨ approveP2 ∈ h`
  - W03-S3: `#submitP1(h) + #submitP2(h) ≤ 1`
- **Bound:** longest 3, so K = 4.
- **Risks:** low.

#### W04 — Approval revocation and reauthorization

- **Purpose:** recency ("the most recent approval is still in force"). Histories are unbounded.
- **Alphabet and statuses:**
  - `Σ = {submit, approve, revoke, release}` (|Σ| = 4).
  - `Q = {Draft, Pending, Released}`; `q₀ = Draft`.
- **Edges:** Draft –submit→ Pending; Pending –approve/revoke→ Pending; Pending –release→ Released.
- **Terminal statuses:** Released.
- **Predicate:** `active(h) ⇔ last_{approve, revoke}(h) = approve`. It is false if neither event occurs.
- **HAdm:**
  - `approve`: ¬active(h)
  - `revoke`: active(h)
  - `release`: active(h)
- **Divergent pair:** `[submit]` → {approve}; `[submit, approve]` → {revoke, release}.
- **Control pair:** `[submit]` and `[submit, approve, revoke]`, both {approve}.

| h | obs | Enabled |
|---|---|---|
| `[submit, approve, revoke, approve]` | Pending | {revoke, release} |
| `[submit, revoke]` | *invalid* | — |

- **Safety properties:**
  - W04-S1: `release ∈ E(h) → last_{approve, revoke}(h) = approve`
  - W04-S2: `revoke ∈ E(h) → last_{approve, revoke}(h) = approve`
  - W04-S3: `O(h) = Released → E(h) = ∅`
- **Bound:** longest pre-registered witness has length 5 (`submit, approve, revoke, approve, release`), so K = 6.
- **Risks:** unbounded histories (M7 reports retention growth).

#### W05 — Rejection and bounded resubmission

- **Purpose:** count dependence; a pair with equal next-step sets but different continuation sets.
- **Alphabet and statuses:**
  - `Σ = {submit, approve, reject, resubmit, release}` (|Σ| = 5).
  - `Q = {Draft, Pending, Approved, Rejected, Released}`; `q₀ = Draft`.
- **Edges:** Draft –submit→ Pending; Pending –approve→ Approved; Pending –reject→ Rejected; Rejected –resubmit→ Pending; Approved –release→ Released.
- **Terminal statuses:** Released.
- **Conditional terminal:** **Rejected is a terminal configuration iff `#resubmit(h) = 2`.** For `#resubmit(h) < 2`, `Enabled = {resubmit}`.
- **HAdm:** `resubmit`: #resubmit(h) < 2. (`#` is 0 when the event is absent.)
- **Divergent pair:** `[submit, reject]` → {resubmit}; `[submit, reject, resubmit, reject, resubmit, reject]` → ∅. Both are Rejected.
- **Equal next step, different continuations:**
  - `[submit]` and `[submit, reject, resubmit]` both give {approve, reject}.
  - The continuation `[reject, resubmit, reject, resubmit]` is valid after the first and invalid after the second.
- **Control pair:** `[submit, approve]` and `[submit, reject, resubmit, approve]`, both {release}, with equal continuation sets.

| h | obs | Enabled |
|---|---|---|
| `[submit, reject, resubmit, reject]` | Rejected | {resubmit} |
| `[submit, reject, resubmit, reject, resubmit, reject]` | Rejected | ∅ (conditional terminal) |

- **Safety properties:**
  - W05-S1: `#resubmit(h) ≤ 2`
  - W05-S2: `release ∈ E(h) → h ≠ [] ∧ h_{|h|−1} = approve` (an approval is the most recent event)
  - W05-S3: `O(h) = Released → E(h) = ∅`
- **Bound:** longest valid history 7, so K = 8.
- **Risks:** the continuation-only divergence needs depth.

#### W06 — Step-up authentication

- **Purpose:** session-scoped recency. Elevation is consumed by use and reset by a new login.
- **Alphabet and statuses:**
  - `Σ = {login, stepup, view, transfer, logout}` (|Σ| = 5).
  - `Q = {LoggedOut, Active}`; `q₀ = LoggedOut`.
- **Edges:** LoggedOut –login→ Active; Active –logout→ LoggedOut; Active –stepup/view/transfer→ Active.
- **Terminal statuses:** none.
- **Predicate:**
  - If `login ∉ h`: `elevated(h)` = false.
  - Otherwise, with `h′ = after_login(h)`: `elevated(h) ⇔ last_{stepup, transfer}(h′) = stepup`. This is false if neither occurs in `h′`.
- **HAdm:**
  - `stepup`: ¬elevated(h)
  - `transfer`: elevated(h)
- **Divergent pair:** `[login]` → {view, stepup, logout}; `[login, stepup]` → {view, transfer, logout}.
- **Control histories:** `[login]`, `[login, stepup, transfer]` and `[login, stepup, logout, login]` all give {view, stepup, logout}, with equal continuations.

| h | obs | Enabled |
|---|---|---|
| `[]` | LoggedOut | {login} |
| `[login, stepup, logout, login, transfer]` | *invalid* | — |

- **Safety properties:**
  - W06-S1: `transfer ∈ E(h) → elevated(h)`
  - W06-S2: `O(h) = LoggedOut → E(h) ⊆ {login}`
  - W06-S3: `∀ j. h_j = transfer → ∃ i < j. h_i = stepup ∧ ∀ k. i < k < j → h_k ∉ {login, transfer}` (each transfer consumes its own step-up within the same session)
- **Bound:** the longest pre-registered history is the M2 history (length 6), so K = 7 (raised from 6 in v1.0; C12).
- **Risks:** the reset semantics must be exact.

#### W07 — Delegated authorization

- **Purpose:** a toggled authorization fact that the request status does not show.
- **Alphabet and statuses:**
  - `Σ = {submit, delegate, undelegate, approveO, approveD, release}` (|Σ| = 6).
  - `Q = {Draft, Pending, Approved, Released}`; `q₀ = Draft`.
- **Edges:**
  - Draft –submit→ Pending; Pending –approveO/approveD→ Approved; Approved –release→ Released.
  - Draft –delegate/undelegate→ Draft; Pending –delegate/undelegate→ Pending.
- **Terminal statuses:** Released.
- **Predicate:** `delegated(h) ⇔ last_{delegate, undelegate}(h) = delegate`. It is false if neither occurs.
- **HAdm:**
  - `delegate`: ¬delegated(h)
  - `undelegate`: delegated(h)
  - `approveD`: delegated(h)
- **Divergent pair:** `[submit]` → {delegate, approveO}; `[submit, delegate]` → {undelegate, approveO, approveD}.
- **Control pair:** `[submit]` and `[delegate, undelegate, submit]`, with equal enabled sets and equal continuations.

| h | obs | Enabled |
|---|---|---|
| `[delegate]` | Draft | {undelegate, submit} |
| `[submit, approveO]` | Approved | {release} |

- **Safety properties:**
  - W07-S1: `approveD ∈ E(h) → last_{delegate, undelegate}(h) = delegate`
  - W07-S2: `release ∈ E(h) → approveO ∈ h ∨ approveD ∈ h`
  - W07-S3: `O(h) ∈ {Approved, Released} → delegate ∉ E(h) ∧ undelegate ∉ E(h)`
- **Bound:** the longest pre-registered history is the M2 history (length 6), so K = 7.
- **Risks:** largest base alphabet.

#### W08 — Conditional escalation on a hidden attribute

- **Purpose:** dependence on a hidden attribute fixed at submission.
- **Alphabet and statuses:**
  - `Σ = {submitLow, submitHigh, escalate, approve, release}` (|Σ| = 5).
  - `Q = {Draft, Pending, Approved, Released}`; `q₀ = Draft`.
- **Edges:** Draft –submitLow/submitHigh→ Pending; Pending –escalate→ Pending; Pending –approve→ Approved; Approved –release→ Released.
- **Terminal statuses:** Released.
- **Predicate:** `high(h) ⇔ submitHigh ∈ h` (false if absent).
- **HAdm:**
  - `escalate`: high(h) ∧ escalate ∉ h
  - `approve`: ¬high(h) ∨ escalate ∈ h
- **Divergent pair:** `[submitLow]` → {approve}; `[submitHigh]` → {escalate}.
- **Control pair:** `[submitLow]` and `[submitHigh, escalate]`, both {approve}, with equal continuations.
- **Safety properties:**
  - W08-S1: `approve ∈ E(h) ∧ submitHigh ∈ h → escalate ∈ h`
  - W08-S2: `#escalate(h) ≤ 1 ∧ (escalate ∈ h → submitHigh ∈ h)`
  - W08-S3: `release ∈ E(h) → approve ∈ h`
- **Bound:** longest 4, so K = 5.
- **Risks:** low.

#### W09 — Authorization expiry (discrete time)

- **Purpose:** a time window. The observed status stays "Approved" after expiry.
- **Alphabet and statuses:**
  - `Σ = {submit, approve, tick, release}` (|Σ| = 4).
  - `Q = {Draft, Pending, Approved, Released}`; `q₀ = Draft`.
- **Edges:**
  - Draft –submit→ Pending; Pending –approve→ Approved; Approved –approve→ Approved.
  - Pending –tick→ Pending; Approved –tick→ Approved.
  - Approved –release→ Released.
- **Terminal statuses:** Released.
- **Predicates:**
  - `ticksSinceApprove(h)` = the number of `tick` events after the last `approve`. If `approve ∉ h`, it is 0.
  - `expired(h) ⇔ O(h) = Approved ∧ ticksSinceApprove(h) ≥ 2`. It is false if approve is absent, because Approved is then unreachable.
- **HAdm:**
  - `approve`: O(h) = Pending ∨ expired(h)
  - `release`: ¬expired(h)
- **Divergent pair:** `[submit, approve]` → {tick, release}; `[submit, approve, tick, tick]` → {approve, tick}.
- **Equal next step, different continuations:**
  - `[submit, approve]` and `[submit, approve, tick]` both give {tick, release}.
  - The continuation `[tick, release]` is valid only after the first.
- **Control pair:** `[submit, approve]` and `[submit, approve, tick, tick, approve]`, both {tick, release}, with equal continuations.

| h | obs | Enabled |
|---|---|---|
| `[submit, tick]` | Pending | {approve, tick} |
| `[submit, approve, tick, tick]` | Approved | {approve, tick} |

- **Safety properties:**
  - W09-S1: `release ∈ E(h) → approve ∈ h ∧ ticksSinceApprove(h) < 2`
  - W09-S2: `approve ∈ E(h) ∧ O(h) = Approved → ticksSinceApprove(h) ≥ 2`
  - W09-S3: `O(h) = Released → E(h) = ∅`
- **Bound:** the longest pre-registered history is the M2 history (length 7), so K = 8 (raised from 7 in v1.0; C12).
- **Risks:** an unbounded tick count.

#### W10 — Repeated action with quota

- **Purpose:** pure count dependence; a continuation-only divergence.
- **Alphabet and statuses:**
  - `Σ = {open, refund, close}` (|Σ| = 3).
  - `Q = {NotOpen, Open, Closed}`; `q₀ = NotOpen`.
- **Edges:** NotOpen –open→ Open; Open –refund→ Open; Open –close→ Closed.
- **Terminal statuses:** Closed.
- **HAdm:** `refund`: #refund(h) < 2.
- **Divergent pair:** `[open]` → {refund, close}; `[open, refund, refund]` → {close}.
- **Equal next step, different continuations:**
  - `[open]` and `[open, refund]` both give {refund, close}.
  - The continuation `[refund, refund]` is valid only after `[open]`.
- **Control pair:** `[open, close]` and `[open, refund, close]`, both Closed with ∅.
- **Safety properties:**
  - W10-S1: `#refund(h) ≤ 2`
  - W10-S2: `O(h) = Closed → E(h) = ∅`
  - W10-S3: `∀ j. h_j = refund → ∃ i < j. h_i = open`
- **Bound:** longest 4, so K = 5.
- **Risks:** low.

#### W11 — Break-glass override with review-before-re-override

- **Purpose:** an exception permission with a lifetime limit. A review is required *before another override can be invoked*.
- **No liveness claim:**
  - Nothing in this scenario requires, guarantees or measures that a review *eventually* occurs after an override.
  - A history may remain in Emergency indefinitely, for example `[override, access, access, …]`.
  - All three properties are safety properties.
- **Alphabet and statuses:**
  - `Σ = {grant, access, override, review}` (|Σ| = 4).
  - `Q = {Normal, Emergency}`; `q₀ = Normal`.
- **Edges:** Normal –override→ Emergency; Emergency –review→ Normal; Normal –grant→ Normal; Normal –access→ Normal; Emergency –access→ Emergency.
- **Terminal statuses:** none.
- **Predicates:** `granted(h) ⇔ grant ∈ h` (false if absent); `#override(h)`.
- **HAdm:**
  - `grant`: ¬granted(h)
  - `access`: granted(h) ∨ O(h) = Emergency
  - `override`: #override(h) < 2
- **Divergent pairs:**
  - `[]` → {grant, override} versus `[override, review, override, review]` → {grant}. Both are Normal.
  - `[]` versus `[grant]` → {access, override}.
- **Control pair:** `[grant]` and `[grant, access]`, both {access, override}, with equal continuations.

| h | obs | Enabled |
|---|---|---|
| `[override]` | Emergency | {access, review} |
| `[override, review]` | Normal | {grant, override} |
| `[override, access, access]` (new) | Emergency | {access, review} |

- **Safety properties:**
  - W11-S1: `access ∈ E(h) → grant ∈ h ∨ O(h) = Emergency`
  - W11-S2: `#override(h) ≤ 2`
  - W11-S3: `∀ i < j. h_i = override ∧ h_j = override → ∃ k. i < k < j ∧ h_k = review` (review before re-override; safety only)
- **Additional NV history:** `[override, review, override, review, grant, access]` (length 6; valid by hand check).
- **Bound:** the longest pre-registered history is the additional NV history (length 6), so K = 7.
- **Risks:** `access` is repeatable, so histories are unbounded.

#### W12 — Event-order dependency

- **Purpose:** the same *set* of events in a different order gives different admissibility.
- **Alphabet and statuses:**
  - `Σ = {verifyId, linkAccount, relink, enableTransfers}` (|Σ| = 4).
  - `Q = {Setup, Live}`; `q₀ = Setup`.
- **Edges:** Setup –verifyId/linkAccount/relink→ Setup; Setup –enableTransfers→ Live.
- **Terminal statuses:** Live.
- **Predicate:** `linkedAfterVerify(h) ⇔ ∃ i < j. h_i = verifyId ∧ h_j ∈ {linkAccount, relink}`. It is false if `verifyId ∉ h`.
- **HAdm:**
  - `verifyId`: verifyId ∉ h
  - `linkAccount`: linkAccount ∉ h
  - `relink`: verifyId ∈ h ∧ linkAccount ∈ h ∧ ¬linkedAfterVerify(h) ∧ relink ∉ h
  - `enableTransfers`: linkedAfterVerify(h)
- **Divergent pair:** `[verifyId, linkAccount]` → {enableTransfers}; `[linkAccount, verifyId]` → {relink}.
- **Control pair:** `[verifyId, linkAccount]` and `[linkAccount, verifyId, relink]`, both {enableTransfers}, with equal continuations.

| h | obs | Enabled |
|---|---|---|
| `[]` | Setup | {verifyId, linkAccount} |
| `[verifyId]` | Setup | {linkAccount} |
| `[linkAccount]` | Setup | {verifyId} |

- **Safety properties:**
  - W12-S1: `enableTransfers ∈ E(h) → linkedAfterVerify(h)`
  - W12-S2: `#verifyId(h) ≤ 1 ∧ #linkAccount(h) ≤ 1 ∧ #relink(h) ≤ 1`
  - W12-S3: `O(h) = Live → E(h) = ∅`
- **Bound:** longest 4, so K = 5.
- **Risks:** low. It is included because order dependence is a genuine motif.

#### NC1 — Negative control: status-determined ticket lifecycle

- **Purpose:** `HAdm ≡ true`, so R-OBS must be exactly correct. It measures the overhead added where history is unnecessary.
- **Alphabet and statuses:**
  - `Σ = {open, start, resolve, reopen, close}` (|Σ| = 5).
  - `Q = {Draft, New, InProgress, Resolved, Closed}`; `q₀ = Draft`.
- **Edges:** Draft –open→ New; New –start→ InProgress; InProgress –resolve→ Resolved; Resolved –reopen→ InProgress; Resolved –close→ Closed.
- **Terminal statuses:** Closed.
- **Expected outputs:**
  - `[open]` → {start}
  - `[open, start]` → {resolve}
  - `[open, start, resolve]` → {reopen, close}
  - `[open, start, resolve, reopen]` → {resolve}
- **Safety properties:**
  - NC1-S1: `close ∈ E(h) → O(h) = Resolved`
  - NC1-S2: `O(h) = Closed → E(h) = ∅`
  - NC1-S3: `resolve ∈ E(h) → O(h) = InProgress`
- **Bound:** the M2 history has length 6, so K = 7 (raised from 6 in v1.0; C12).

#### NC2 — Negative control: irrelevant history (comments)

- **Purpose:** history grows, but `HAdm ≡ true`.
- **Alphabet and statuses:**
  - `Σ = {submit, comment, approve, release}` (|Σ| = 4).
  - `Q = {Draft, Pending, Approved, Released}`; `q₀ = Draft`.
- **Edges:** Draft –submit→ Pending; Pending –comment→ Pending; Approved –comment→ Approved; Pending –approve→ Approved; Approved –release→ Released.
- **Terminal statuses:** Released.
- **Expected outputs:** `[submit]` and `[submit, comment, comment]` both give {comment, approve}.
- **Safety properties:**
  - NC2-S1: `release ∈ E(h) → approve ∈ h`
  - NC2-S2: `O(h) = Released → E(h) = ∅`
  - NC2-S3: `O(h) = Draft → comment ∉ E(h)`
- **Bound:** the M2 history has length 5, so K = 6 (raised from 5 in v1.0; C12).

---

### 3. Oracle requirements (representation-independent)

**O1 — Source and split.**
- The oracle is a full-history evaluator of `st`, `HAdm`, `Adm`, `obs`, `Stat`, `Enabled` and the predicates in §1.4.
- It is written in a language different from the models (proposed: Python standard library), in a separate oracle session that is given only this document.
- The base module is implemented from §1–§2, §7 and §8 of this brief's source.

**O2 — Acceptance (gate G1).** Before any representation is implemented, the oracle must reproduce all of the following:
- every hand-derived expected output in §2;
- every M2 expected answer in §7;
- every M6 expected verdict in §8;
- validity of every NV history in §5.

Discrepancies are logged as specification findings and resolved by researcher decision.

**O3 — Enumeration.** For each scenario with bound K:
- enumerate all valid histories of length ≤ K by breadth-first extension;
- for each, record `obs`, `Stat`, `Enabled` and the set of invalid one-step extensions (`Σ \ Enabled(h)`).

The correctness contract over this enumeration is defined in BIB §3 (M1).

**O4 — Output format.** One JSON Lines record per (scenario, history), with fields:
- `scenario`, `history`, `obs`, `stat`, `enabled` (sorted), `invalid_extensions` (sorted);
- `oracle_version`, `spec_sha256`.

**O5 — Witness validation.** The oracle hosts the M6 witness validator defined in §8.3. It evaluates explanation facts on the oracle's own copy of the query history.

**O6 — Bounded property sanity check.**
- For every safety property in §2, the oracle checks that the property holds for the **specification** on all valid histories of length ≤ K.
- A violation is a specification finding: the property is mis-stated.
- This check concerns the specification only. It is not evidence about any representation.

**O7 — Independence and provenance.**
- The oracle is frozen, with its hash recorded at G1, **before any model or framework exists**; the hash ordering evidences temporal precedence.
- Models and frameworks may not import, call or copy the oracle or its outputs. This is checked by an import and text scan at the fairness review.
- The oracle may not import any model.
- Comparison happens only in the shared harness.

**O8 — Known limitation.**
- The oracle is a history-predicate evaluator, structurally closer to a trace-based style than to a state-augmented one.
- This affects correctness checking only, never the cost measures, and is disclosed.

---

### 4. Test bounds and coverage

| Scenario | \|Σ\| | Longest valid | K | Divergent pair reached | Continuation-only divergence | Unbounded | Multi-source labels |
|---|---|---|---|---|---|---|---|
| W01 | 5 | 4 | 5 | yes (len 1/2) | — | no | — |
| W02 | 5 | 4 | 5 | yes (len 2) | — | no | — |
| W03 | 5 | 3 | 4 | yes (len 1) | — | no | — |
| W04 | 4 | ∞ | 6 | yes (len 1/2) | — | yes | — |
| W05 | 5 | 7 | 8 | yes (len 2/6) | yes (depth 4 after len 1/3) | no | — |
| W06 | 5 | ∞ | 7 | yes (len 1/2) | — | yes | — |
| W07 | 6 | ∞ | 7 | yes (len 1/2) | — | yes | delegate, undelegate |
| W08 | 5 | 4 | 5 | yes (len 1) | — | no | — |
| W09 | 4 | ∞ | 8 | yes (len 2/4) | yes (after len 2/3) | yes | approve, tick |
| W10 | 3 | 4 | 5 | yes (len 1/3) | yes (after len 1/2) | no | — |
| W11 | 4 | ∞ | 7 | yes (len 0/4) | — | yes | access |
| W12 | 4 | 4 | 5 | yes (len 2) | — | no | — |
| NC1 | 5 | ∞ | 7 | none (HAdm ≡ true) | none | yes | — |
| NC2 | 4 | ∞ | 6 | none (HAdm ≡ true) | none | yes | comment |

**Bound rule.**
- If the longest valid history is finite, K = that length + 1.
- Otherwise, K = the length of the longest pre-registered history (divergent, control, NV, M2 or M6 history) + 1.
- Consequently every pre-registered history has length strictly below its K.
- Every pre-registered history in §2, §5, §7 and §8 has length ≤ its K. This was checked by hand.

Results within K are **bounded computational observations**. Only the Lean safety proofs (BIB §3) are unbounded.

#### 4.1 Coverage matrix

| Dimension | Scenarios |
|---|---|
| Presence of past event | W01, W02, W08, W12 |
| Order of past events | W01, W12 |
| Order-insensitive control | W02 |
| Count / quota | W05, W10, W11 |
| Recency (last-of) | W04, W06, W07 |
| Actor identity | W03 |
| Time window | W09 |
| Hidden attribute fixed at start | W08 |
| Session reset | W06 |
| Continuation-only divergence | W05, W09, W10 |
| Conditional terminal | W05 |
| Multi-source event labels | W07, W09, W11, NC2 |
| Unbounded histories | W04, W06, W07, W09, W11, NC1, NC2 |
| Negative controls (HAdm ≡ true) | NC1, NC2 |

---

### 5. Non-vacuity (NV) sets and property counts

#### 5.1 NV sets

- The **NV set** of a scenario is the union of four groups of histories:
  - its divergent and control histories (§2);
  - its M2 history (§7);
  - its M6 query histories (§8);
  - any additional history listed below.
- Prefixes are implied, because acceptance of `h` by the common harness fold implies acceptance of every prefix (BIB §3).
- **Requirement:** every representation must accept every NV history (bounded check plus one computational NV lemma per scenario per representation, BIB §3).
- **Coverage:** for every safety property with an antecedent, at least one NV history satisfies that antecedent. This was hand-checked; the table below gives one witness per antecedent.

| Property | Antecedent witness (from the NV set; prefixes allowed) |
|---|---|
| W01-S1 / S2 | `[submit, approveM, approveF]` / `[submit, reject]` |
| W02-S1 / S3 | `[submit, approve2, approve1]` / M2 history (Released) |
| W03-S1 / S2 | M2 history `[submitP2, approveP1, release]` / its prefix of length 2 |
| W04-S1, S2 / S3 | `[submit, approve]` / M2 history (Released) |
| W05-S2 / S3 | prefix of the M2 history ending in `approve` / M2 history (Released) |
| W06-S1 / S2 / S3 | `[login, stepup]` / `[]` / M2 history (contains transfer) |
| W07-S1 / S2 / S3 | `[submit, delegate]` / M2 prefix ending in `approveD` / same prefix (Approved) |
| W08-S1 / S2 / S3 | `[submitHigh, escalate]` / M2 history / M2 prefix ending in `approve` |
| W09-S1 / S2 / S3 | `[submit, tick, approve]` / M2 prefix `[submit, tick, approve, tick, tick]` / M2 history |
| W10-S2 / S3 | M2 history (Closed) / M2 history (contains refund) |
| W11-S1 / S3 | `[grant]` / `[override, review, override, review]` |
| W12-S1 / S3 | M2 prefix `[linkAccount, verifyId, relink]` / M2 history (Live) |
| NC1-S1 / S2 / S3 | `[open, start, resolve]` / M2 history (Closed) / `[open, start]` |
| NC2-S1 / S2 / S3 | M2 prefix `[submit, comment, approve]` / M2 history (Released) / `[]` |

Properties without an antecedent (pure count or order bounds: W01-S3, W02-S2, W03-S3, W05-S1, W10-S1, W11-S2, W12-S2) are exercised by NV histories that reach the bound. For example, W10's M2 history contains 2 refunds.

#### 5.2 Counts

| Item | Count |
|---|---|
| Base scenarios | 14 (12 history-sensitive + 2 negative controls) |
| Base safety properties | 42 (3 × 14) |
| Base proof obligations (R-LTS and R-CF) | 84 |
| Base NV lemmas (per representation) | 14 |
| M2 history-preservation queries | 42 |
| M6 explanation queries | 40 |

---

### 7. M2 history-preservation queries (42; pre-registered)

**Protocol.**
- For each scenario, the harness computes `c = run_R(h_M2)` and passes **only `c`** to the representation's query functions. The representation never receives `h_M2` itself.
- Answers must come from the configuration and the representation's authorized stored history (the trace for R-CF, the log for R-LTS-H).
- Three queries per scenario:
  - **QH-a** `EVENTS(c)`: the ordered event list;
  - **QH-b** `STATUSES(c)`: the status sequence `Stat(h)` of length |h|+1;
  - **QH-c**: the scenario-specific query below.
- An answer is correct iff it equals the expected value exactly.
- R-LTS (no log) and R-OBS are recorded as "not supported" by design.

| Scenario | `h_M2` | QH-b expected `Stat(h)` | QH-c query → expected |
|---|---|---|---|
| W01 | `[submit, approveM, approveF, release]` | Draft, Pending, Pending, Pending, Released | Position of approveM → 1 |
| W02 | `[submit, approve2, approve1, release]` | Draft, Pending, Pending, Pending, Released | First approval event and its position → approve2 at 1 |
| W03 | `[submitP2, approveP1, release]` | Draft, Pending, Approved, Released | Submitter identity → P2 |
| W04 | `[submit, approve, revoke, approve, release]` | Draft, Pending, Pending, Pending, Pending, Released | Position of the most recent revoke → 2 |
| W05 | `[submit, reject, resubmit, reject, resubmit, approve, release]` | Draft, Pending, Rejected, Pending, Rejected, Pending, Approved, Released | Count of resubmit → 2 |
| W06 | `[login, stepup, transfer, logout, login, view]` | LoggedOut, Active, Active, Active, LoggedOut, Active, Active | Position of the most recent login → 4 |
| W07 | `[delegate, undelegate, submit, delegate, approveD, release]` | Draft, Draft, Draft, Pending, Pending, Approved, Released | Count of delegate → 2 |
| W08 | `[submitHigh, escalate, approve, release]` | Draft, Pending, Pending, Approved, Released | Which submit event occurred → submitHigh |
| W09 | `[submit, tick, approve, tick, tick, approve, release]` | Draft, Pending, Pending, Approved, Approved, Approved, Approved, Released | Number of ticks strictly between the two approve events → 2 |
| W10 | `[open, refund, refund, close]` | NotOpen, Open, Open, Open, Closed | Count of refund → 2 |
| W11 | `[override, access, review, grant, access]` | Normal, Emergency, Emergency, Normal, Normal, Normal | Positions of access events performed while the status was Emergency (status before the event) → {1} |
| W12 | `[linkAccount, verifyId, relink, enableTransfers]` | Setup, Setup, Setup, Setup, Live | Did linkAccount occur before the first verifyId? → yes |
| NC1 | `[open, start, resolve, reopen, resolve, close]` | Draft, New, InProgress, Resolved, InProgress, Resolved, Closed | Number of times status Resolved was entered → 2 |
| NC2 | `[submit, comment, approve, comment, release]` | Draft, Pending, Pending, Approved, Approved, Released | Count of comment → 2 |

The QH-a expected value is `h_M2` itself in every row. Each `h_M2` was hand-checked to be valid, and its length is ≤ K.

---

### 8. M6 explanation queries (40; pre-registered)

#### 8.1 Fact vocabulary (positions in the query history `h`; ranges are half-open `[a, b)`)

| Fact | True iff |
|---|---|
| `OCC(e, i)` | `h_i = e` |
| `ABS(S, a, b)` | `∀ i ∈ [a, b). h_i ∉ S`. `ABS(S)` abbreviates `ABS(S, 0, \|h\|)` |
| `CNT(e, n, a, b)` | Exactly `n` positions in `[a, b)` hold `e`. `CNT(e, n)` abbreviates the whole history |
| `LAST(S, i)` | `h_i ∈ S ∧ ∀ k. i < k < \|h\| → h_k ∉ S` |
| `FIRST(S, i)` | `h_i ∈ S ∧ ∀ k < i. h_k ∉ S` |
| `STATUS(q)` | `obs(h) = q` |

#### 8.2 Explanation format

- `explain_R(c, e)` returns a verdict (`ENABLED` or `DISABLED`) and a finite **fact set**.
- Positions refer to the history from which `c` was produced. The representation derives them from its own configuration (R-CF trace index, or R-LTS-H log index).

#### 8.3 Representation-independent validation contract

An explanation for query Q with history `h_Q` is **valid** iff all three conditions hold:
1. **(V1)** The verdict equals Q's expected verdict.
2. **(V2)** Every fact is true of `h_Q`, evaluated by the oracle-hosted validator on its own copy of `h_Q`.
3. **(V3)** The fact set contains an instance of **at least one** accepted pattern for Q. A pattern's position variables may take any values satisfying its stated constraints.

**Consequences:**
- **Multiple equivalent witnesses** are accepted (V3: any pattern, any satisfying instance).
- **Extra true facts** are permitted. Witness size is recorded descriptively.
- **False facts** invalidate the explanation (V2).
- **Exact agreement** with one particular position set is **never** required, unless the rule itself pins the position: recency rules (`LAST`) and order rules do.
- **Repeated occurrences:** a pattern containing `OCC(e, i)` is satisfiable by any occurrence of `e` unless constrained. Recency rules require `LAST`, so an earlier occurrence does not qualify (see Q12, Q18, Q27).
- **ENABLED queries:** status conditions need no fact. Facts are required only for history conjuncts.
- **DISABLED queries:** the fact set must establish that **one** conjunct of `Adm` fails. Where the failing conjunct is structural (a status condition), the pattern is `{STATUS(q)}`. Several failing conjuncts are alternatives.
- **Absence, negation, recency, revocation, quotas and ordering** are expressed with `ABS`, `CNT`, `LAST`, `FIRST` and position constraints.

**Correct-witness rate** = valid explanations / 40. It is a **functional requirement** for R-CF and R-LTS-H.

#### 8.4 Query list

| ID | Scen. | History `h` | Event | Expected | Accepted patterns (any one) |
|---|---|---|---|---|---|
| Q01 | W01 | `[submit, approveM]` | approveF | ENABLED | {OCC(approveM,i), ABS({approveF})} |
| Q02 | W01 | `[submit]` | approveF | DISABLED | {ABS({approveM})} |
| Q03 | W01 | `[submit, approveM, reject]` | approveF | DISABLED | {STATUS(Rejected)} |
| Q04 | W02 | `[submit, approve1]` | approve2 | ENABLED | {ABS({approve2})} |
| Q05 | W02 | `[submit, approve1]` | approve1 | DISABLED | {OCC(approve1,i)} |
| Q06 | W02 | `[submit, approve2, approve1]` | release | ENABLED | {OCC(approve1,i), OCC(approve2,j)} |
| Q07 | W03 | `[submitP1]` | approveP2 | ENABLED | {OCC(submitP1,i)} |
| Q08 | W03 | `[submitP1]` | approveP1 | DISABLED | {OCC(submitP1,i)} |
| Q09 | W03 | `[submitP2, approveP1]` | release | ENABLED | {} (no history conjunct) |
| Q10 | W04 | `[submit, approve]` | release | ENABLED | {LAST({approve,revoke},i), OCC(approve,i)} |
| Q11 | W04 | `[submit, approve, revoke]` | release | DISABLED | {LAST({approve,revoke},i), OCC(revoke,i)}; {ABS({approve})} |
| Q12 | W04 | `[submit, approve, revoke, approve]` | release | ENABLED | {LAST({approve,revoke},i), OCC(approve,i)}; only i = 3 satisfies it, so OCC(approve,1) alone is insufficient |
| Q13 | W05 | `[submit, reject]` | resubmit | ENABLED | {CNT(resubmit,n)} with n < 2; {ABS({resubmit})} |
| Q14 | W05 | `[submit, reject, resubmit, reject, resubmit, reject]` | resubmit | DISABLED | {CNT(resubmit,n)} with n ≥ 2; {OCC(resubmit,i), OCC(resubmit,j)} with i ≠ j |
| Q15 | W05 | `[submit, reject, resubmit, approve]` | release | ENABLED | {} |
| Q16 | W06 | `[login, stepup]` | transfer | ENABLED | {LAST({login},i), LAST({stepup,transfer},j), OCC(stepup,j)} with i < j |
| Q17 | W06 | `[login]` | transfer | DISABLED | {LAST({login},i), ABS({stepup}, i+1, \|h\|)}; {ABS({stepup})} |
| Q18 | W06 | `[login, stepup, logout, login]` | transfer | DISABLED | {LAST({login},i), ABS({stepup}, i+1, \|h\|)}. Only i = 3 satisfies it. ABS({stepup}) is false here |
| Q19 | W07 | `[submit, delegate]` | approveD | ENABLED | {LAST({delegate,undelegate},i), OCC(delegate,i)} |
| Q20 | W07 | `[submit]` | approveD | DISABLED | {ABS({delegate})} |
| Q21 | W07 | `[delegate, undelegate, submit]` | approveD | DISABLED | {LAST({delegate,undelegate},i), OCC(undelegate,i)} |
| Q22 | W08 | `[submitHigh]` | escalate | ENABLED | {OCC(submitHigh,i), ABS({escalate})} |
| Q23 | W08 | `[submitHigh]` | approve | DISABLED | {OCC(submitHigh,i), ABS({escalate})}; both disjuncts must be falsified |
| Q24 | W08 | `[submitLow]` | approve | ENABLED | {ABS({submitHigh})}; {OCC(submitLow,i)} (a valid history has exactly one submit) |
| Q25 | W09 | `[submit, approve, tick]` | release | ENABLED | {LAST({approve},i), CNT(tick, n, i+1, \|h\|)} with n < 2 |
| Q26 | W09 | `[submit, approve, tick, tick]` | release | DISABLED | {LAST({approve},i), CNT(tick, n, i+1, \|h\|)} with n ≥ 2; {LAST({approve},i), OCC(tick,j), OCC(tick,k)} with i < j < k |
| Q27 | W09 | `[submit, approve, tick, tick, approve]` | release | ENABLED | {LAST({approve},i), CNT(tick, n, i+1, \|h\|)} with n < 2. Only i = 4 satisfies it |
| Q28 | W10 | `[open]` | refund | ENABLED | {CNT(refund,n)} with n < 2; {ABS({refund})} |
| Q29 | W10 | `[open, refund, refund]` | refund | DISABLED | {CNT(refund,n)} with n ≥ 2; {OCC(refund,i), OCC(refund,j)} with i ≠ j |
| Q30 | W10 | `[open, refund, close]` | refund | DISABLED | {STATUS(Closed)} |
| Q31 | W11 | `[grant]` | access | ENABLED | {OCC(grant,i)} |
| Q32 | W11 | `[override, review, override, review]` | override | DISABLED | {CNT(override,n)} with n ≥ 2; {OCC(override,i), OCC(override,j)} with i ≠ j |
| Q33 | W11 | `[override]` | access | ENABLED | {} (the Emergency disjunct is a status condition) |
| Q34 | W12 | `[verifyId, linkAccount]` | enableTransfers | ENABLED | {OCC(verifyId,i), OCC(x,j)} with x ∈ {linkAccount, relink}, i < j |
| Q35 | W12 | `[linkAccount, verifyId]` | enableTransfers | DISABLED | {FIRST({verifyId},i), ABS({linkAccount,relink}, i+1, \|h\|)}; {ABS({verifyId})} |
| Q36 | W12 | `[linkAccount, verifyId, relink]` | enableTransfers | ENABLED | {OCC(verifyId,i), OCC(x,j)} with x ∈ {linkAccount, relink}, i < j |
| Q37 | NC1 | `[open, start, resolve]` | close | ENABLED | {} |
| Q38 | NC1 | `[open, start, resolve, reopen]` | close | DISABLED | {STATUS(InProgress)} |
| Q39 | NC2 | `[submit, comment, comment]` | approve | ENABLED | {} |
| Q40 | NC2 | `[submit, approve, comment]` | approve | DISABLED | {STATUS(Approved)} |

**Composition:**
- There are 12 × 3 = 36 queries on the history-sensitive scenarios: 20 ENABLED and 16 DISABLED. They cover negation or absence (Q02, Q11, Q17, Q20, Q22–Q24, Q35), recency and revocation (Q10–Q12, Q16–Q21, Q25–Q27), quotas (Q13, Q14, Q28, Q29, Q32), ordering (Q34–Q36) and status-only controls (Q03, Q09, Q15, Q30, Q33).
- There are 4 negative-control queries (Q37–Q40).
- Every expected verdict was hand-checked against §2.

---

### 10. Practice scenario PX (calibration only; excluded from every measure)

- **Purpose:** calibrate the verification budget at G1 without touching the corpus.
- **Specification:**
  - `Σ = {borrow, renew, return}`; `Q = {Available, OnLoan}`; `q₀ = Available`.
  - **Edges:** Available –borrow→ OnLoan; OnLoan –renew→ OnLoan; OnLoan –return→ Available.
  - **HAdm:** `renew`: renew ∉ after_borrow(h). If `borrow ∉ h`, renew is false; it is structurally impossible anyway.
- **Properties:**
  - PX-S1: `renew ∈ E(h) → renew ∉ after_borrow(h)`
  - PX-S2: `O(h) = Available → E(h) ⊆ {borrow}`
  - PX-S3: `return ∈ E(h) → O(h) = OnLoan`
- **Status:** PX results are never reported as comparative evidence.

---

## 2. Representations, harness and shared notions (design §7)

#### 7.1 Common harness interface and external contract

Per scenario or variant W (alphabet Σ, statuses Q, from the corpus), each representation R supplies **only**:
- a configuration type `Config_R`;
- `init_R : Config_R`;
- `step_R : Config_R → Σ → Option Config_R`;
- `observe_R : Config_R → Q`.

**History-aware profile.** R-CF and R-LTS-H additionally supply the query functions `events_R`, `statuses_R`, `queryC_R` (C§7) and `explain_R` (C§8).

The **shared harness** (frozen at G1; identical for every representation; excluded from all measures; implemented as `Research/R02B/Harness.lean`) defines:
- `run_R : List Σ → Option Config_R`, by `run_R [] = some init_R` and `run_R (h·e) = run_R h >>= (fun c => step_R c e)`;
- `enabled_R c = { e ∈ Σ | step_R c e ≠ none }`. Enabledness is **coherent with step by construction**; no representation defines its own `enabled`.
- a generic harness lemma, proved once in P1 for the shared fold: `run_R h = none → run_R (h ++ g) = none` (**prefix-invalidity propagation**). It therefore holds identically for every representation.

**External correctness contract.** For every representation, behaviour is judged only through `run_R`, `observe_R` and `enabled_R` (§8.2), plus, for the history-aware profile, through the query functions applied to `run_R(h)`. The external contract is therefore **identical in form** for R-LTS, R-LTS-H and R-CF.

#### 7.2 Shared notions from the corpus

The corpus defines:
- the structural graph `G = (Q, E)` given by `st`;
- `Struct`, the history conjunct `HAdm`, `Adm = Struct ∧ HAdm`;
- validity, `obs`, `Stat` and `Enabled` (C§1.2–1.5).

These are the **ground truth**, used only by the oracle and by the shared property statements (§8.5.2). Each representation encodes its own version of `st` and of its admissibility logic independently (counted in M3). Models may not import the oracle or the shared statement module.

#### 7.3 R-OBS — observation-only baseline (frozen fibre policy)

- **Configuration and functions:** `Config = Q`; `init = q₀`; `step(q, e) = st_OBS(q, e)` (its own encoding of `st`); `observe(q) = q`.
- **Frozen fibre policy (RD-12): structural permissive.** In every observation fibre, R-OBS enables exactly the structurally possible events, `{e | Struct(q, e)}`, regardless of how the enabled sets of histories in that fibre conflict.
- **Rationale:**
  - It is spec-derived, deterministic and history-blind.
  - It is what an observation-only implementer reads off the status diagram.
  - Alternatives (intersection, majority) were rejected because they would require inspecting histories to construct.
- **Consequences:**
  - On NC1 and NC2 (`HAdm ≡ true`), R-OBS coincides with the specification. It **must** satisfy the contract there (§8.2).
  - On W01–W12 it over-accepts. Its mismatches are counted and reported, but they are not a gate failure.

#### 7.4 R-LTS — idiomatic state-augmented LTS (primary baseline)

- **Configuration:** `Config = Q × M`, where `M` is a model-specific memory record (flags, possibly capped counters, last-of toggles, identities).
- **Step:** `step((q, m), e) = some (st_L(q, e), upd(m, e))` if `guard(q, m, e)`, else `none`.
- **Observation:** `observe = fst`.
- **Permitted idiomatic facilities, which must not be withheld:**
  - records and named fields;
  - reusable guard predicates and helpers;
  - modular sub-machines and product composition;
  - parameterization;
  - generic LTS combinators in an R-LTS framework.
- **Restriction:** no event log. That variant is R-LTS-H.

#### 7.5 R-LTS-H — R-LTS with an event log

- **Configuration:** `Config = Config_LTS × List Σ`, optionally also `× List Q`.
- **Step:** the step of R-LTS, lifted, appending the event to the log.
- **Observation:** via R-LTS.
- **Restrictions:**
  - Guards **must not read the log**; this is checked at FR1.
  - Its core is R-LTS's core and is not re-counted.
- **Added costs:** the log, the M2 query functions and `explain` form its history-aware profile (§7.9).

#### 7.6 R-CF — composition-aware representation: precise semantics

Let `st_CF` be R-CF's own model-specific encoding of the structural status function.

1. **Event alphabet and edges.**
   - `Edge = {(q, e, q′) ∈ Q × Σ × Q | st_CF(q, e) = some q′}`.
   - Maps: `src(q, e, q′) = q`, `lab(q, e, q′) = e`, `tgt(q, e, q′) = q′`.
2. **Multi-source labels.**
   - `lab` is not injective. For example, `tick` labels (Pending, tick, Pending) and (Approved, tick, Approved) in W09. Likewise `delegate` and `undelegate` (W07), `access` (W11), `comment` (NC2).
   - Because `st_CF` is a function of (status, label), the pair (source, label) determines at most one edge, so lifting is unique (C§1.6).
3. **Structural paths with explicit endpoints.**
   - A **structural path** is a triple `p = (u, [ε₁, …, ε_n], v)` with `u, v ∈ Q`:
     - if `n = 0`, then `u = v`. The **empty path is located at a vertex** and is written `⟨u⟩`; there is one empty path per vertex;
     - if `n ≥ 1`, then `u = src(ε₁)`, `v = tgt(ε_n)`, and `tgt(ε_k) = src(ε_{k+1})` for `1 ≤ k < n`.
   - Accessors: `src(p) = u`, `tgt(p) = v`, `edges(p) = [ε₁, …, ε_n]`, `labels(p) = [lab(ε₁), …, lab(ε_n)]`.
   - **Three classes:**
     - **Seg**: all structural paths, with any source vertex (path segments);
     - **Root** ⊆ Seg: paths with `src(p) = q₀`. These are the rooted B2 edge traces of CF-R02-A;
     - **Adm** ⊆ Root: rooted paths that are history-admissible (item 4).
   - Both inclusions are strict in every history-sensitive scenario:
     - W10: `(Open, [Open –refund→ Open], Open)` is in Seg but not in Root;
     - W01: the lift of `[submit, release]` is in Root but not in Adm.
4. **History admissibility.**
   - R-CF supplies its own model-specific predicate `hadm_CF(t, e)` over a rooted path `t`, written from the corpus's `HAdm`.
   - A rooted path `p` is **admissible** iff `hadm_CF(p_{<k}, lab(ε_k))` holds for every k, where `p_{<k} = (q₀, [ε₁, …, ε_{k−1}], src(ε_k))` is the complete preceding prefix. In particular, `p_{<1} = ⟨q₀⟩`.
   - Admissibility of an extension is always relative to the full prefix, never to a segment alone.
5. **Configuration and functions.**
   - `Config_CF` = Root; only Adm is reachable.
   - `init = ⟨q₀⟩`, the empty path located at `q₀`.
   - `observe(t) = tgt(t)`. This is uniform, with no special case for the empty path.
   - `step(t, e) = some (t ⧺ (q, [(q, e, q′)], q′))` with `q = tgt(t)`, if `st_CF(q, e) = some q′ ∧ hadm_CF(t, e)`; otherwise `none`. The appended one-edge path starts at `tgt(t)` by construction, so this concatenation is always endpoint-compatible (§7.7).
6. **Computed quantities.**
   - *Valid histories:* `run_CF(h) ≠ none`.
   - *Observed state:* `observe(run_CF h)`.
   - *Enabled events:* `enabled_CF` from the shared harness (§7.1).
   - *Invalid-history rejection:* the first failing step returns `none`, and the shared fold propagates it to every extension.
   - *Reachability invariant:* `labels(run_CF h) = h` and `src(run_CF h) = q₀` whenever the run succeeds. M2 answers come from the path, not the harness.

#### 7.7 Structural concatenation versus admissible composition

**Structural concatenation.**
- For `p, r ∈ Seg`, `p ⧺ r` is defined **iff `tgt(p) = src(r)`**. This holds without exception, including when either path is empty.
- The result is `(src(p), edges(p) ++ edges(r), tgt(r))`.
- Empty paths are identities only at their own vertex: `⟨u⟩ ⧺ r` is defined (and equals `r`) iff `src(r) = u`, and `p ⧺ ⟨v⟩` is defined (and equals `p`) iff `tgt(p) = v`.
- This is composition in the path category of the structural graph, as in CF-R02-A B2.

**Empty-path counterexample (W10).**
- `⟨NotOpen⟩ ⧺ (Open, [Open –refund→ Open], Open)` is **undefined**, because `NotOpen ≠ Open`.
- v1.1's rule ("defined if either trace is empty") wrongly admitted it.
- In general, `⟨q₀⟩ ⧺ r` is defined only for rooted `r`.

**Segment admissibility in context.** For `t ∈ Adm` and `s ∈ Seg` with `tgt(t) = src(s)`:
`AdmSeg(t, s) ⇔ ∀ k. hadm_CF(t ⧺ s_{<k}, lab(s_k))`, where `s_{<k}` is the length-(k−1) prefix segment of `s`. That prefix is located at `src(s)` when `k = 1`.

**Admissible composition.**
- `t ⊙ s` is defined iff `t ∈ Adm`, `t ⧺ s` is defined (`tgt(t) = src(s)`), and `AdmSeg(t, s)` holds. Then `t ⊙ s = t ⧺ s`.
- It is therefore structural concatenation **followed by** admissibility checks relative to the complete preceding history. It is partial and context-dependent.

**Structural compatibility does not imply admissible composition** (examples preserved from v1.1).
- **W10.** Take `t = lift[open, refund] = (NotOpen, …, Open)` and `s = (Open, [refund, refund], Open)`.
  - `tgt(t) = src(s)`, so `t ⧺ s` is defined.
  - `AdmSeg(lift[open], s)` holds.
  - But `t ⧺ s` contains three refunds, so `AdmSeg(t, s)` fails and `t ⊙ s` is undefined.
- **W05.** Take `s = (Pending, [reject, resubmit, reject, resubmit], Pending)`.
  - `AdmSeg(lift[submit], s)` holds.
  - `AdmSeg(lift[submit, reject, resubmit], s)` fails.

**Operational replay must not reinterpret a segment.** An implementation may compute `t ⊙ s` by replaying `labels(s)` with `step` from `t`, but only together with two guards:
- **(i)** `tgt(t) = src(s)` is checked **first**;
- **(ii)** each edge produced by the replay must equal the corresponding edge of `s` (source, label and target).

If either guard fails, `t ⊙ s` is undefined. Without the guards, label replay could silently change meaning:
- W09's segment `(Approved, [Approved –tick→ Approved], Approved)`, replayed from a path ending at Pending, would yield the different edge `Pending –tick→ Pending`;
- W10's refund segment replayed from `⟨NotOpen⟩` would fail for the wrong reason (a missing edge) instead of endpoint mismatch.

Given guard (i), and since `st_CF` is a function, guard (ii) always holds for `s ∈ Seg`. It is a defensive check, not an extra semantic condition. The harness only ever builds rooted paths from `⟨q₀⟩` by `step`. R-CF is not required to implement `⊙`; if it does (for example as a framework utility), the implementation must meet this definition, which FR1 checks.

**Consequences.**
- R-CF re-checks admissibility of every appended edge against the full prefix.
- Admissible traces are prefix-closed but not closed under `⧺`, so they do **not** form a sub-category. This is an elementary observation about prefix-closed languages, not a new result.

**Other notes.**
- **No new categorical construction or mathematical result is introduced or claimed.**

#### 7.9 Cost profiles and comparator per metric (REV-002)

- **Core profile (CP):** `Config`, `init`, `step`, `observe`, and every model-specific and framework definition reachable from them.
- **History-aware profile (HP):** CP + history storage (R-LTS-H's log; nothing extra for R-CF) + `events`, `statuses`, `queryC` and `explain` + every definition reachable from them.
  - `HP(R-LTS-H) = CP(R-LTS) + log + queries + explain`; CP(R-LTS) is counted once.
  - `HP(R-CF) = CP(R-CF) + queries + explain`.

| Measure | R-OBS | R-LTS | R-LTS-H | R-CF |
|---|---|---|---|---|
| M1 contract (gate) | NC1/NC2: must pass; W: reported | must pass | must pass | must pass |
| M3 SSU, CP (primary) | reported | **comparator** | (= R-LTS) | candidate |
| M3-HP SSU, HP (H3) | — | — | **comparator** | candidate |
| M5a proof NCLOC (primary) | — | **comparator** | — | candidate |
| M5a-aux, M5b, M5c | — | reported | — | reported |
| M2 coverage (functional) | n/a | not supported | **must be 42/42** | guardrail (§11.4) |
| M6 coverage (functional) | n/a | — | **must be 40/40** | required for H3 |
| M7 resources | reported | **comparator** (RES) | reported | candidate |

---

## 3. Metrics and obligations relevant to base work (design §8)

#### 8.1 Common definitions

- **Model-specific code:** definitions used by one scenario (or variant) only.
- **Framework:** definitions used by two or more scenarios of the same representation.
- **Shared infrastructure** (excluded from all measures):
  - corpus event and status types and their instances;
  - the harness (`run`, `enabled`, the prefix-propagation lemma);
  - the shared statement module (§8.5.2) and the unfolding lemmas listed at G1;
  - the oracle and measurement tools.
- **Helper-attribution rule.**
  - A helper used by one scenario is model-specific wherever it lives.
  - A framework definition that names a scenario-specific event or status constructor is reclassified as model-specific.
  - Every definition must appear in the representation's inventory (§9.2). An uninventoried definition is an FR1 FIX item.
- **Framework accounting.**
  - Pooled totals include each framework definition **exactly once**.
  - Per-scenario descriptive values add an equal amortized share (framework total ÷ number of scenarios using the framework).
  - Total framework size is always reported separately.
- **External libraries:** Lean core and Mathlib are excluded; their use is listed.

#### 8.2 M1 — bounded correctness contract (gate; REV-007)

**Setting.**
- Let `V_K` be the set of spec-valid histories of length ≤ K, enumerated by the oracle (C§3, O3).
- R ranges over {R-LTS, R-LTS-H, R-CF} on every base scenario.

| Clause | Requirement |
|---|---|
| **C1 Acceptance** | `∀ h ∈ V_K. run_R h ≠ none` |
| **C2 Agreement** | `∀ h ∈ V_K. observe_R(run_R h) = obs(h) ∧ enabled_R(run_R h) = Enabled(h)` |
| **C3 First-invalid-extension rejection** | `∀ h ∈ V_K, ∀ e ∈ Σ \ Enabled(h). run_R(h·e) = none`. This **includes extensions of length K+1** when `\|h\| = K` |
| **C4 Arbitrary invalid histories** | Any invalid `g` with `\|g\| ≤ K+1` decomposes uniquely as `g = h·e·g′`, with `h·e` its shortest invalid prefix. Then `h ∈ V_K` and `e ∉ Enabled(h)`. C3 gives `run_R(h·e) = none`, and the shared prefix-propagation lemma (§7.1) gives `run_R g = none`. Rejection of all invalid histories of length ≤ K+1 is therefore **implied**; no separate enumeration of `Σ^{≤K+1}` is required. Prefix-invalidity behaviour is identical across representations because the fold is shared |
| **C5 Valid extensions of length K+1** | Accepted by C2 together with coherence by construction. Their observations and enabled sets are **not** checked (beyond the bound) |
| **C6 Non-vacuity** | Every NV history (C§5.1) is accepted. These histories are contained in `V_K`, so C6 is implied by C1; it is listed because it backs the NV lemmas (§8.5.3) |

**Scoring and scope.**
- **Unit:** the number of violated (history, clause) instances.
- **Requirement:** 0 for every gated representation.
- **R-OBS:** must achieve 0 on NC1 and NC2. On W01–W12 its count is descriptive.

**Oracle independence** (C§3, O1, O7):
- The oracle is spec-only and frozen before any model or framework exists.
- No model or framework imports or copies it, or its outputs.
- The oracle imports no model.

**Evidence type.** M1 is a **bounded computational observation**. It is never presented as an unbounded result.

#### 8.3 M3 — specification size, core profile (confirmatory primary)

| Field | Definition |
|---|---|
| Unit | **Primary: SSU** (§9) over the core profile. **Reported per category:** SC, TR, GA, UA, OC. **Secondary:** NCLOC of CP code; framework NCLOC separately |
| Direction | Lower is better |
| Boundary | CP of each base scenario (14), for R-LTS and R-CF |
| Inclusion/exclusion | Included: all CP definitions (model-specific and framework). Excluded: proofs (M5), HP functions (M3-HP), tests, comments, shared infrastructure |
| Instruments | The counting guide (§9), applied in two independent passes with adjudication (§9.8). No counting script is specified in P0 |
| Validity limits | SSU is a construct proxy, and equal weights are a declared assumption (§9.3). NCLOC is style-dependent. Neither measures comprehension |

**M3-HP** (for H3) is the same unit over the history-aware profile, comparing R-CF with R-LTS-H.

#### 8.5.2 Uniform statement schema and validity assumptions

- **Schema.** Each property `P(h, q, E)` from the corpus becomes, for representation R, the obligation:
  `∀ h c. run_R h = some c → P(h, observe_R c, enabled_R c)`.
- **Uniformity.** The statement is **identical across representations** except for `run_R`, `observe_R` and `enabled_R`. The history predicates inside `P` (`#e`, `last_S`, `elevated`, …) are defined once, from C§1.4 and the scenario text, in the **shared statement module**:
  - frozen at G1;
  - excluded from measures;
  - not importable by models.
- **Validity assumption.**
  - The quantification is over histories **accepted by R**.
  - Within K, C1–C3 make acceptance coincide with spec validity.
  - The oracle's bounded sanity check (C§3, O6) establishes that every property holds for the specification within K.
- **Unbounded versus bounded evidence.**
  - A completed proof is an **unbounded machine-checked** safety result about R's accepted behaviour.
  - It is not a correctness result against the specification beyond K, which would require a refinement proof. That is out of scope (§17).
- **Lean rules:**
  - no `sorry`, `admit`, `axiom` or `native_decide`;
  - `#print axioms` for every obligation;
  - permitted axioms are `propext`, `Quot.sound` and `Classical.choice`.

#### 8.5.3 Non-vacuity safeguards

- **The risk.** A representation that rejects histories it should accept would make an acceptance-quantified obligation vacuously easy.
- **Safeguards:**
  - (i) C1 forbids under-acceptance within K.
  - (ii) The NV lemmas prove, in Lean, that every NV history is accepted.
  - (iii) C§5.1 shows that every property antecedent is satisfied by at least one NV history.
- **Residual:** under-acceptance beyond K is not excluded (§17, T5).

#### 8.5.4 Per-obligation outcome categories (REV-003)

Each of the 84 base obligations ends in exactly one category:

| Category | Meaning | Consequence |
|---|---|---|
| PROVED | Compiles; no forbidden tokens; axioms within the permitted set | Counts toward M5a |
| FAILED-CAP | Per-obligation cap reached without proof (§13.3) | Not proved. **Never converted into a size value** |
| TIMEOUT | Elaboration or kernel check exceeds 600 s for the declaration | Not proved |
| NOT-ATTEMPTED | Budget exhausted before the obligation was attempted (§13.5) | Not proved |
| COUNTEREXAMPLE-REP | A concrete history accepted by R violates P | R is incorrect. Handled as a correctness defect (§12.2); unresolved means HOLD |
| COUNTEREXAMPLE-SPEC | A spec-valid history violates P (P mis-stated; necessarily beyond K, given O6) | Specification finding; HOLD pending re-reviewed amendment |
| STATEMENT-DEFECT | The shared statement does not express P | Correctable only before G2A; afterwards HOLD |

#### 8.6 M2 — history preservation (functional requirement and guardrail; REV-005)

| Field | Definition |
|---|---|
| Unit | Correct answers out of the 42 pre-registered queries (C§7) |
| Protocol | The harness computes `c = run_R(h_M2)` and passes **only `c`** to `events_R`, `statuses_R` and `queryC_R`. The representation may use only its configuration and its authorized stored history (R-CF trace; R-LTS-H log), never the harness's copy of the history |
| Requirement | R-LTS-H: 42/42 (comparator functional requirement; checked at G3A). R-CF: guardrail G-c, 42/42 |
| Not applicable | R-LTS and R-OBS: "not supported by design", not penalized |
| Costs | Query functions count in M3-HP |

#### 8.7 M6 — traceability and explanation (secondary; REV-005)

| Field | Definition |
|---|---|
| Unit | (i) Correct-witness rate over the 40 queries (C§8), under the validation contract C§8.3 (V1–V3: correct verdict, all facts true, contains an accepted pattern). (ii) M3-HP SSU |
| Protocol | `explain_R` receives only `c = run_R(h_Q)` and the event. Facts refer to positions derived from the representation's own trace or log |
| Requirement | R-LTS-H: 40/40 (comparator functional requirement). R-CF: 40/40 is a precondition of H3 (§11.5) |
| Validity limits | Fact-set witnesses narrowly operationalize "explanation". No human comprehension is measured |

---

## 4. Language, tooling, shared abstractions and AI-assistance protocol (design §10.4–10.6)

#### 10.4 Language, tooling and style

- R-LTS, R-LTS-H and R-CF are written in Lean 4, in non-exported research modules only, with the pinned toolchain.
- Exported `ComposableFuture` modules, ADRs and pins are untouched (CF-DEC-023).
- The proof style rule is in §9.7.

#### 10.5 Shared abstractions

- The shared infrastructure list is §8.1.
- No representation-specific helper may live in shared infrastructure.

#### 10.6 AI-assistance protocol

- **Session log entry:** date, model identifier, purpose, representation, input hashes, prompt-template identifier, outputs adopted, and researcher edits.
- **Templates:** identical across representations except for names.
- **Claim limit:** no human-productivity claims. M5b is "AI-assisted effort".

---

Counting rules: see the counting-guide candidate (base-safe).
