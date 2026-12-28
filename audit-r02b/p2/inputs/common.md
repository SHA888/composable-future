# Common semantics and harness (extract of Base Implementation Brief v1.1, verbatim)

### 1. Common semantics (representation-independent)

#### 1.1 Ingredients of a scenario

| Item | Definition |
|---|---|
| Event alphabet `Σ` | Finite set of ground events. Actor identity is part of the event name where it matters (e.g. `approveP1`) |
| Status set `Q`, initial status `q₀` | Finite set of observed statuses |
| Structural status function `st : Q × Σ ⇀ Q` | Partial function. It defines the **structural graph** `G = (Q, E)`, with labelled edges `E = {(q, e, q′) \| st(q, e) = q′}` |
| History | A finite sequence `h ∈ Σ*`; positions are numbered from 0; `\|h\|` is its length; `h_i` is the event at position i |
| History conjunct `HAdm(h, e)` | Boolean condition over `h` and `obs(h)`. It is `true` where nothing is stated |
| Observation `obs(h)` | `obs([]) = q₀`; `obs(h·e) = st(obs(h), e)`. Defined exactly on structurally valid histories |

#### 1.2 Validity, enabled sets and status sequence

- `Struct(q, e) ⇔ st(q, e)` is defined.
- `Adm(h, e) ⇔ Struct(obs(h), e) ∧ HAdm(h, e)`.
- `[]` is valid; `h·e` is valid iff `h` is valid and `Adm(h, e)`. Validity is prefix-closed.
- `Enabled(h) = {e ∈ Σ | Adm(h, e)}` for valid `h`.
- **Status sequence:** `Stat(h) = [obs(h₍₀..₀₎), obs(h₍₀..₁₎), …, obs(h)]`. It has length `|h| + 1`, and `Stat(h)_i` is the status *before* event `h_i`.

#### 1.3 Structural versus history admissibility

- A history is **structurally valid** iff every step follows an edge of `G` from `q₀`. Such histories are exactly the rooted paths of `G`, identified by their label sequences (§1.6).
- Every path has explicit source and target vertices. The empty history corresponds to the **empty path located at `q₀`**. Path segments starting elsewhere are composable with a path only when the endpoints coincide (BIB §3, R-CF).
- A history is **valid** (history-admissible) iff it is structurally valid and every step also satisfies `HAdm` *relative to the complete preceding history*.
- Every valid history is structurally valid. The converse fails in every history-sensitive scenario. Example from W01: `[submit, release]` follows edges Draft→Pending→Released but is invalid.
- **Negative controls** (NC1, NC2) are the scenarios where `HAdm ≡ true`, so validity coincides with structural validity.

#### 1.4 History predicates and absence conventions (binding)

| Notation | Meaning | When the relevant events are absent |
|---|---|---|
| `e ∈ h` / `e ∉ h` | `e` occurs / does not occur in `h` | `e ∈ h` is false |
| `#e(h)` | Number of occurrences of `e` | `0` |
| `last_S(h)` | Event at the greatest position i with `h_i ∈ S` | `⊥`; any formula `last_S(h) = x` is **false** |
| `first_S(h)` | Least such position | `⊥`; any comparison involving `⊥` is **false** |
| `after_e(h)` | Suffix of `h` strictly after the last occurrence of `e` | Undefined. Each predicate that uses it states its absent case explicitly |
| `pos` quantifiers | `∃ i < j …` range over positions of `h` | False if no such positions |

Each scenario's predicates below repeat their absent case explicitly.

#### 1.5 Terminal statuses and terminal configurations

- A **terminal status** is a status with no outgoing structural edge.
- A **terminal configuration** is a valid history with `Enabled(h) = ∅`.
- A non-terminal status may still yield a terminal configuration when every history conjunct fails. This is a **conditional terminal**, listed per scenario.

#### 1.6 Uniqueness of lifting (needed by R-CF)

- An event label may label several edges. In this corpus: `approve` and `tick` (W09), `delegate` and `undelegate` (W07), `access` (W11), `comment` (NC2).
- Because `st` is a function of (status, event), the pair (source status, label) determines at most one edge.
- Hence every history has at most one rooted edge path (its **lift**), computed by following `st` from `q₀`.

#### 1.7 Hand derivation and oracle acceptance

- All expected values here are hand-derived.
- In the authorized P1 they become oracle acceptance tests (§3, O2). Any discrepancy is recorded as a **specification finding** and resolved by researcher decision before any representation is implemented. It is never resolved silently.


#### 7.1 Common harness interface and external contract

Per scenario or variant W (alphabet Σ, statuses Q, from the corpus), each representation R supplies **only**:
- a configuration type `Config_R`;
- `init_R : Config_R`;
- `step_R : Config_R → Σ → Option Config_R`;
- `observe_R : Config_R → Q`.

**History-aware profile.** R-CF and R-LTS-H additionally supply the query functions `events_R`, `statuses_R`, `queryC_R` (C§7) and `explain_R` (C§8).

The **shared harness** (frozen at G1; identical for every representation; excluded from all measures; implemented as `Research/R02B/Harness.lean`) defines:
- `run_R : List Σ → Option Config_R`, by `run_R [] = some init_R` and `run_R (h·e) = run_R h >>= (fun c => step_R c e)`;
- `enabled_R c = { e ∈ Σ | step_R c e ≠ none }`. Enabledness is **coherent with step by construction**; no representation defines its own `enabled`.
- a generic harness lemma, proved once in P1 for the shared fold: `run_R h = none → run_R (h ++ g) = none` (**prefix-invalidity propagation**). It therefore holds identically for every representation.

**External correctness contract.** For every representation, behaviour is judged only through `run_R`, `observe_R` and `enabled_R` (§8.2), plus, for the history-aware profile, through the query functions applied to `run_R(h)`. The external contract is therefore **identical in form** for R-LTS, R-LTS-H and R-CF.

#### 7.2 Shared notions from the corpus

The corpus defines:
- the structural graph `G = (Q, E)` given by `st`;
- `Struct`, the history conjunct `HAdm`, `Adm = Struct ∧ HAdm`;
- validity, `obs`, `Stat` and `Enabled` (C§1.2–1.5).

These are the **ground truth**, used only by the oracle and by the shared property statements (§8.5.2). Each representation encodes its own version of `st` and of its admissibility logic independently (counted in M3). Models may not import the oracle or the shared statement module.
