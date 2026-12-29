# Scenario W06 (extract of Base Implementation Brief v1.1, verbatim)

Each scenario lists the following items:
- structural edges, the history conjuncts (`HAdm`, where it is not `true`) and predicates;
- divergent pair (same observation, different enabled sets) and control pair (equal continuation sets);
- expected outputs;
- safety properties in formula form;
- NV set (§5.1);
- bound K.


#### W06 — Step-up authentication

- **Purpose:** session-scoped recency. Elevation is consumed by use and reset by a new login.
- **Alphabet and statuses:**
  - `Σ = {login, stepup, view, transfer, logout}` (|Σ| = 5).
  - `Q = {LoggedOut, Active}`; `q₀ = LoggedOut`.
- **Edges:** LoggedOut –login→ Active; Active –logout→ LoggedOut; Active –stepup/view/transfer→ Active.
- **Terminal statuses:** none.
- **Predicate:**
  - If `login ∉ h`: `elevated(h)` = false.
  - Otherwise, with `h′ = after_login(h)`: `elevated(h) ⇔ last_{stepup, transfer}(h′) = stepup`. This is false if neither occurs in `h′`.
- **HAdm:**
  - `stepup`: ¬elevated(h)
  - `transfer`: elevated(h)
- **Divergent pair:** `[login]` → {view, stepup, logout}; `[login, stepup]` → {view, transfer, logout}.
- **Control histories:** `[login]`, `[login, stepup, transfer]` and `[login, stepup, logout, login]` all give {view, stepup, logout}, with equal continuations.

| h | obs | Enabled |
|---|---|---|
| `[]` | LoggedOut | {login} |
| `[login, stepup, logout, login, transfer]` | *invalid* | — |

- **Safety properties:**
  - W06-S1: `transfer ∈ E(h) → elevated(h)`
  - W06-S2: `O(h) = LoggedOut → E(h) ⊆ {login}`
  - W06-S3: `∀ j. h_j = transfer → ∃ i < j. h_i = stepup ∧ ∀ k. i < k < j → h_k ∉ {login, transfer}` (each transfer consumes its own step-up within the same session)
- **Bound:** the longest pre-registered history is the M2 history (length 6), so K = 7 (raised from 6 in v1.0; C12).
- **Risks:** the reset semantics must be exact.
