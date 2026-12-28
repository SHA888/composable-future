# Scenario W10 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


#### W10 — Repeated action with quota

- **Purpose:** pure count dependence; a continuation-only divergence.
- **Alphabet and statuses:**
  - `Σ = {open, refund, close}` (|Σ| = 3).
  - `Q = {NotOpen, Open, Closed}`; `q₀ = NotOpen`.
- **Edges:** NotOpen –open→ Open; Open –refund→ Open; Open –close→ Closed.
- **Terminal statuses:** Closed.
- **HAdm:** `refund`: #refund(h) < 2.
- **Divergent pair:** `[open]` → {refund, close}; `[open, refund, refund]` → {close}.
- **Equal next step, different continuations:**
  - `[open]` and `[open, refund]` both give {refund, close}.
  - The continuation `[refund, refund]` is valid only after `[open]`.
- **Control pair:** `[open, close]` and `[open, refund, close]`, both Closed with ∅.
- **Safety properties:**
  - W10-S1: `#refund(h) ≤ 2`
  - W10-S2: `O(h) = Closed → E(h) = ∅`
  - W10-S3: `∀ j. h_j = refund → ∃ i < j. h_i = open`
- **Bound:** longest 4, so K = 5.
- **Risks:** low.
