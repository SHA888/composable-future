# Scenario W02 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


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
