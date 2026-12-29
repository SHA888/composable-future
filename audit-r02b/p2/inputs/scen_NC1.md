# Scenario NC1 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


#### NC1 — Negative control: status-determined ticket lifecycle

- **Purpose:** `HAdm ≡ true`, so R-OBS must be exactly correct. It measures the overhead added where history is unnecessary.
- **Alphabet and statuses:**
  - `Σ = {open, start, resolve, reopen, close}` (|Σ| = 5).
  - `Q = {Draft, New, InProgress, Resolved, Closed}`; `q₀ = Draft`.
- **Edges:** Draft –open→ New; New –start→ InProgress; InProgress –resolve→ Resolved; Resolved –reopen→ InProgress; Resolved –close→ Closed.
- **Terminal statuses:** Closed.
- **Expected outputs:**
  - `[open]` → {start}
  - `[open, start]` → {resolve}
  - `[open, start, resolve]` → {reopen, close}
  - `[open, start, resolve, reopen]` → {resolve}
- **Safety properties:**
  - NC1-S1: `close ∈ E(h) → O(h) = Resolved`
  - NC1-S2: `O(h) = Closed → E(h) = ∅`
  - NC1-S3: `resolve ∈ E(h) → O(h) = InProgress`
- **Bound:** the M2 history has length 6, so K = 7 (raised from 6 in v1.0; C12).
