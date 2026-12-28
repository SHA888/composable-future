# Scenario W08 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


#### W08 — Conditional escalation on a hidden attribute

- **Purpose:** dependence on a hidden attribute fixed at submission.
- **Alphabet and statuses:**
  - `Σ = {submitLow, submitHigh, escalate, approve, release}` (|Σ| = 5).
  - `Q = {Draft, Pending, Approved, Released}`; `q₀ = Draft`.
- **Edges:** Draft –submitLow/submitHigh→ Pending; Pending –escalate→ Pending; Pending –approve→ Approved; Approved –release→ Released.
- **Terminal statuses:** Released.
- **Predicate:** `high(h) ⇔ submitHigh ∈ h` (false if absent).
- **HAdm:**
  - `escalate`: high(h) ∧ escalate ∉ h
  - `approve`: ¬high(h) ∨ escalate ∈ h
- **Divergent pair:** `[submitLow]` → {approve}; `[submitHigh]` → {escalate}.
- **Control pair:** `[submitLow]` and `[submitHigh, escalate]`, both {approve}, with equal continuations.
- **Safety properties:**
  - W08-S1: `approve ∈ E(h) ∧ submitHigh ∈ h → escalate ∈ h`
  - W08-S2: `#escalate(h) ≤ 1 ∧ (escalate ∈ h → submitHigh ∈ h)`
  - W08-S3: `release ∈ E(h) → approve ∈ h`
- **Bound:** longest 4, so K = 5.
- **Risks:** low.
