# History-aware requirements for W09 (extract of Base Implementation Brief v1.1, verbatim rows)

### 7. M2 history-preservation queries (42; pre-registered)

**Protocol.**
- For each scenario, the harness computes `c = run_R(h_M2)` and passes **only `c`** to the representation's query functions. The representation never receives `h_M2` itself.
- Answers must come from the configuration and the representation's authorized stored history (the trace for R-CF, the log for R-LTS-H).
- Three queries per scenario:
  - **QH-a** `EVENTS(c)`: the ordered event list;
  - **QH-b** `STATUSES(c)`: the status sequence `Stat(h)` of length |h|+1;
  - **QH-c**: the scenario-specific query below.
- An answer is correct iff it equals the expected value exactly.
- R-LTS (no log) and R-OBS are recorded as "not supported" by design.


| Scenario | `h_M2` | QH-b expected `Stat(h)` | QH-c query → expected |
|---|---|---|---|
| W09 | `[submit, tick, approve, tick, tick, approve, release]` | Draft, Pending, Pending, Approved, Approved, Approved, Approved, Released | Number of ticks strictly between the two approve events → 2 |

### 8. M6 explanation queries (40; pre-registered)

#### 8.1 Fact vocabulary (positions in the query history `h`; ranges are half-open `[a, b)`)

| Fact | True iff |
|---|---|
| `OCC(e, i)` | `h_i = e` |
| `ABS(S, a, b)` | `∀ i ∈ [a, b). h_i ∉ S`. `ABS(S)` abbreviates `ABS(S, 0, \|h\|)` |
| `CNT(e, n, a, b)` | Exactly `n` positions in `[a, b)` hold `e`. `CNT(e, n)` abbreviates the whole history |
| `LAST(S, i)` | `h_i ∈ S ∧ ∀ k. i < k < \|h\| → h_k ∉ S` |
| `FIRST(S, i)` | `h_i ∈ S ∧ ∀ k < i. h_k ∉ S` |
| `STATUS(q)` | `obs(h) = q` |

#### 8.2 Explanation format

- `explain_R(c, e)` returns a verdict (`ENABLED` or `DISABLED`) and a finite **fact set**.
- Positions refer to the history from which `c` was produced. The representation derives them from its own configuration (R-CF trace index, or R-LTS-H log index).

#### 8.3 Representation-independent validation contract

An explanation for query Q with history `h_Q` is **valid** iff all three conditions hold:
1. **(V1)** The verdict equals Q's expected verdict.
2. **(V2)** Every fact is true of `h_Q`, evaluated by the oracle-hosted validator on its own copy of `h_Q`.
3. **(V3)** The fact set contains an instance of **at least one** accepted pattern for Q. A pattern's position variables may take any values satisfying its stated constraints.

**Consequences:**
- **Multiple equivalent witnesses** are accepted (V3: any pattern, any satisfying instance).
- **Extra true facts** are permitted. Witness size is recorded descriptively.
- **False facts** invalidate the explanation (V2).
- **Exact agreement** with one particular position set is **never** required, unless the rule itself pins the position: recency rules (`LAST`) and order rules do.
- **Repeated occurrences:** a pattern containing `OCC(e, i)` is satisfiable by any occurrence of `e` unless constrained. Recency rules require `LAST`, so an earlier occurrence does not qualify (see Q12, Q18, Q27).
- **ENABLED queries:** status conditions need no fact. Facts are required only for history conjuncts.
- **DISABLED queries:** the fact set must establish that **one** conjunct of `Adm` fails. Where the failing conjunct is structural (a status condition), the pattern is `{STATUS(q)}`. Several failing conjuncts are alternatives.
- **Absence, negation, recency, revocation, quotas and ordering** are expressed with `ABS`, `CNT`, `LAST`, `FIRST` and position constraints.

**Correct-witness rate** = valid explanations / 40. It is a **functional requirement** for R-CF and R-LTS-H.

#### 8.4 Query list

| ID | Scen. | History `h` | Event | Expected | Accepted patterns (any one) |
|---|---|---|---|---|---|
| Q25 | W09 | `[submit, approve, tick]` | release | ENABLED | {LAST({approve},i), CNT(tick, n, i+1, \|h\|)} with n < 2 |
| Q26 | W09 | `[submit, approve, tick, tick]` | release | DISABLED | {LAST({approve},i), CNT(tick, n, i+1, \|h\|)} with n ≥ 2; {LAST({approve},i), OCC(tick,j), OCC(tick,k)} with i < j < k |
| Q27 | W09 | `[submit, approve, tick, tick, approve]` | release | ENABLED | {LAST({approve},i), CNT(tick, n, i+1, \|h\|)} with n < 2. Only i = 4 satisfies it |
