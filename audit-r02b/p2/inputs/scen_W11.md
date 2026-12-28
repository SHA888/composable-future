# Scenario W11 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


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
