# Scenario W09 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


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
