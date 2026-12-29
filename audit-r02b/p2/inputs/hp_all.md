# History-aware requirements, all scenarios (extract of Base Implementation Brief v1.1, verbatim)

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
| W01 | `[submit, approveM, approveF, release]` | Draft, Pending, Pending, Pending, Released | Position of approveM → 1 |
| W02 | `[submit, approve2, approve1, release]` | Draft, Pending, Pending, Pending, Released | First approval event and its position → approve2 at 1 |
| W03 | `[submitP2, approveP1, release]` | Draft, Pending, Approved, Released | Submitter identity → P2 |
| W04 | `[submit, approve, revoke, approve, release]` | Draft, Pending, Pending, Pending, Pending, Released | Position of the most recent revoke → 2 |
| W05 | `[submit, reject, resubmit, reject, resubmit, approve, release]` | Draft, Pending, Rejected, Pending, Rejected, Pending, Approved, Released | Count of resubmit → 2 |
| W06 | `[login, stepup, transfer, logout, login, view]` | LoggedOut, Active, Active, Active, LoggedOut, Active, Active | Position of the most recent login → 4 |
| W07 | `[delegate, undelegate, submit, delegate, approveD, release]` | Draft, Draft, Draft, Pending, Pending, Approved, Released | Count of delegate → 2 |
| W08 | `[submitHigh, escalate, approve, release]` | Draft, Pending, Pending, Approved, Released | Which submit event occurred → submitHigh |
| W09 | `[submit, tick, approve, tick, tick, approve, release]` | Draft, Pending, Pending, Approved, Approved, Approved, Approved, Released | Number of ticks strictly between the two approve events → 2 |
| W10 | `[open, refund, refund, close]` | NotOpen, Open, Open, Open, Closed | Count of refund → 2 |
| W11 | `[override, access, review, grant, access]` | Normal, Emergency, Emergency, Normal, Normal, Normal | Positions of access events performed while the status was Emergency (status before the event) → {1} |
| W12 | `[linkAccount, verifyId, relink, enableTransfers]` | Setup, Setup, Setup, Setup, Live | Did linkAccount occur before the first verifyId? → yes |
| NC1 | `[open, start, resolve, reopen, resolve, close]` | Draft, New, InProgress, Resolved, InProgress, Resolved, Closed | Number of times status Resolved was entered → 2 |
| NC2 | `[submit, comment, approve, comment, release]` | Draft, Pending, Pending, Approved, Approved, Released | Count of comment → 2 |

The QH-a expected value is `h_M2` itself in every row. Each `h_M2` was hand-checked to be valid, and its length is ≤ K.

---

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
| Q01 | W01 | `[submit, approveM]` | approveF | ENABLED | {OCC(approveM,i), ABS({approveF})} |
| Q02 | W01 | `[submit]` | approveF | DISABLED | {ABS({approveM})} |
| Q03 | W01 | `[submit, approveM, reject]` | approveF | DISABLED | {STATUS(Rejected)} |
| Q04 | W02 | `[submit, approve1]` | approve2 | ENABLED | {ABS({approve2})} |
| Q05 | W02 | `[submit, approve1]` | approve1 | DISABLED | {OCC(approve1,i)} |
| Q06 | W02 | `[submit, approve2, approve1]` | release | ENABLED | {OCC(approve1,i), OCC(approve2,j)} |
| Q07 | W03 | `[submitP1]` | approveP2 | ENABLED | {OCC(submitP1,i)} |
| Q08 | W03 | `[submitP1]` | approveP1 | DISABLED | {OCC(submitP1,i)} |
| Q09 | W03 | `[submitP2, approveP1]` | release | ENABLED | {} (no history conjunct) |
| Q10 | W04 | `[submit, approve]` | release | ENABLED | {LAST({approve,revoke},i), OCC(approve,i)} |
| Q11 | W04 | `[submit, approve, revoke]` | release | DISABLED | {LAST({approve,revoke},i), OCC(revoke,i)}; {ABS({approve})} |
| Q12 | W04 | `[submit, approve, revoke, approve]` | release | ENABLED | {LAST({approve,revoke},i), OCC(approve,i)}; only i = 3 satisfies it, so OCC(approve,1) alone is insufficient |
| Q13 | W05 | `[submit, reject]` | resubmit | ENABLED | {CNT(resubmit,n)} with n < 2; {ABS({resubmit})} |
| Q14 | W05 | `[submit, reject, resubmit, reject, resubmit, reject]` | resubmit | DISABLED | {CNT(resubmit,n)} with n ≥ 2; {OCC(resubmit,i), OCC(resubmit,j)} with i ≠ j |
| Q15 | W05 | `[submit, reject, resubmit, approve]` | release | ENABLED | {} |
| Q16 | W06 | `[login, stepup]` | transfer | ENABLED | {LAST({login},i), LAST({stepup,transfer},j), OCC(stepup,j)} with i < j |
| Q17 | W06 | `[login]` | transfer | DISABLED | {LAST({login},i), ABS({stepup}, i+1, \|h\|)}; {ABS({stepup})} |
| Q18 | W06 | `[login, stepup, logout, login]` | transfer | DISABLED | {LAST({login},i), ABS({stepup}, i+1, \|h\|)}. Only i = 3 satisfies it. ABS({stepup}) is false here |
| Q19 | W07 | `[submit, delegate]` | approveD | ENABLED | {LAST({delegate,undelegate},i), OCC(delegate,i)} |
| Q20 | W07 | `[submit]` | approveD | DISABLED | {ABS({delegate})} |
| Q21 | W07 | `[delegate, undelegate, submit]` | approveD | DISABLED | {LAST({delegate,undelegate},i), OCC(undelegate,i)} |
| Q22 | W08 | `[submitHigh]` | escalate | ENABLED | {OCC(submitHigh,i), ABS({escalate})} |
| Q23 | W08 | `[submitHigh]` | approve | DISABLED | {OCC(submitHigh,i), ABS({escalate})}; both disjuncts must be falsified |
| Q24 | W08 | `[submitLow]` | approve | ENABLED | {ABS({submitHigh})}; {OCC(submitLow,i)} (a valid history has exactly one submit) |
| Q25 | W09 | `[submit, approve, tick]` | release | ENABLED | {LAST({approve},i), CNT(tick, n, i+1, \|h\|)} with n < 2 |
| Q26 | W09 | `[submit, approve, tick, tick]` | release | DISABLED | {LAST({approve},i), CNT(tick, n, i+1, \|h\|)} with n ≥ 2; {LAST({approve},i), OCC(tick,j), OCC(tick,k)} with i < j < k |
| Q27 | W09 | `[submit, approve, tick, tick, approve]` | release | ENABLED | {LAST({approve},i), CNT(tick, n, i+1, \|h\|)} with n < 2. Only i = 4 satisfies it |
| Q28 | W10 | `[open]` | refund | ENABLED | {CNT(refund,n)} with n < 2; {ABS({refund})} |
| Q29 | W10 | `[open, refund, refund]` | refund | DISABLED | {CNT(refund,n)} with n ≥ 2; {OCC(refund,i), OCC(refund,j)} with i ≠ j |
| Q30 | W10 | `[open, refund, close]` | refund | DISABLED | {STATUS(Closed)} |
| Q31 | W11 | `[grant]` | access | ENABLED | {OCC(grant,i)} |
| Q32 | W11 | `[override, review, override, review]` | override | DISABLED | {CNT(override,n)} with n ≥ 2; {OCC(override,i), OCC(override,j)} with i ≠ j |
| Q33 | W11 | `[override]` | access | ENABLED | {} (the Emergency disjunct is a status condition) |
| Q34 | W12 | `[verifyId, linkAccount]` | enableTransfers | ENABLED | {OCC(verifyId,i), OCC(x,j)} with x ∈ {linkAccount, relink}, i < j |
| Q35 | W12 | `[linkAccount, verifyId]` | enableTransfers | DISABLED | {FIRST({verifyId},i), ABS({linkAccount,relink}, i+1, \|h\|)}; {ABS({verifyId})} |
| Q36 | W12 | `[linkAccount, verifyId, relink]` | enableTransfers | ENABLED | {OCC(verifyId,i), OCC(x,j)} with x ∈ {linkAccount, relink}, i < j |
| Q37 | NC1 | `[open, start, resolve]` | close | ENABLED | {} |
| Q38 | NC1 | `[open, start, resolve, reopen]` | close | DISABLED | {STATUS(InProgress)} |
| Q39 | NC2 | `[submit, comment, comment]` | approve | ENABLED | {} |
| Q40 | NC2 | `[submit, approve, comment]` | approve | DISABLED | {STATUS(Approved)} |

**Composition:**
- There are 12 × 3 = 36 queries on the history-sensitive scenarios: 20 ENABLED and 16 DISABLED. They cover negation or absence (Q02, Q11, Q17, Q20, Q22–Q24, Q35), recency and revocation (Q10–Q12, Q16–Q21, Q25–Q27), quotas (Q13, Q14, Q28, Q29, Q32), ordering (Q34–Q36) and status-only controls (Q03, Q09, Q15, Q30, Q33).
- There are 4 negative-control queries (Q37–Q40).
- Every expected verdict was hand-checked against §2.
