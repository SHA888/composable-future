# Scenario corpus (extract, verbatim)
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

