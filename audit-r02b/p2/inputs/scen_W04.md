# Scenario W04 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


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
