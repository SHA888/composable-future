# Scenario W05 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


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
