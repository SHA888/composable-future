# Scenario W12 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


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
