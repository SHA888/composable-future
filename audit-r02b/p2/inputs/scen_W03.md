# Scenario W03 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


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
