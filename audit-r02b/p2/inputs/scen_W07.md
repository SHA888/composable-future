# Scenario W07 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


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
