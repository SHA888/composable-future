# Scenario NC2 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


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
