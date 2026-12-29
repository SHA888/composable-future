# Scenario W01 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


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
