# R-CF (extract, verbatim)
#### 7.6 R-CF — composition-aware representation: precise semantics

Let `st_CF` be R-CF's own model-specific encoding of the structural status function.

1. **Event alphabet and edges.**
   - `Edge = {(q, e, q′) ∈ Q × Σ × Q | st_CF(q, e) = some q′}`.
   - Maps: `src(q, e, q′) = q`, `lab(q, e, q′) = e`, `tgt(q, e, q′) = q′`.
2. **Multi-source labels.**
   - `lab` is not injective. For example, `tick` labels (Pending, tick, Pending) and (Approved, tick, Approved) in W09. Likewise `delegate` and `undelegate` (W07), `access` (W11), `comment` (NC2).
   - Because `st_CF` is a function of (status, label), the pair (source, label) determines at most one edge, so lifting is unique (C§1.6).
3. **Structural paths with explicit endpoints.**
   - A **structural path** is a triple `p = (u, [ε₁, …, ε_n], v)` with `u, v ∈ Q`:
     - if `n = 0`, then `u = v`. The **empty path is located at a vertex** and is written `⟨u⟩`; there is one empty path per vertex;
     - if `n ≥ 1`, then `u = src(ε₁)`, `v = tgt(ε_n)`, and `tgt(ε_k) = src(ε_{k+1})` for `1 ≤ k < n`.
   - Accessors: `src(p) = u`, `tgt(p) = v`, `edges(p) = [ε₁, …, ε_n]`, `labels(p) = [lab(ε₁), …, lab(ε_n)]`.
   - **Three classes:**
     - **Seg**: all structural paths, with any source vertex (path segments);
     - **Root** ⊆ Seg: paths with `src(p) = q₀`. These are the rooted B2 edge traces of CF-R02-A;
     - **Adm** ⊆ Root: rooted paths that are history-admissible (item 4).
   - Both inclusions are strict in every history-sensitive scenario:
     - W10: `(Open, [Open –refund→ Open], Open)` is in Seg but not in Root;
     - W01: the lift of `[submit, release]` is in Root but not in Adm.
4. **History admissibility.**
   - R-CF supplies its own model-specific predicate `hadm_CF(t, e)` over a rooted path `t`, written from the corpus's `HAdm`.
   - A rooted path `p` is **admissible** iff `hadm_CF(p_{<k}, lab(ε_k))` holds for every k, where `p_{<k} = (q₀, [ε₁, …, ε_{k−1}], src(ε_k))` is the complete preceding prefix. In particular, `p_{<1} = ⟨q₀⟩`.
   - Admissibility of an extension is always relative to the full prefix, never to a segment alone.
5. **Configuration and functions.**
   - `Config_CF` = Root; only Adm is reachable.
   - `init = ⟨q₀⟩`, the empty path located at `q₀`.
   - `observe(t) = tgt(t)`. This is uniform, with no special case for the empty path.
   - `step(t, e) = some (t ⧺ (q, [(q, e, q′)], q′))` with `q = tgt(t)`, if `st_CF(q, e) = some q′ ∧ hadm_CF(t, e)`; otherwise `none`. The appended one-edge path starts at `tgt(t)` by construction, so this concatenation is always endpoint-compatible (§7.7).
6. **Computed quantities.**
   - *Valid histories:* `run_CF(h) ≠ none`.
   - *Observed state:* `observe(run_CF h)`.
   - *Enabled events:* `enabled_CF` from the shared harness (§7.1).
   - *Invalid-history rejection:* the first failing step returns `none`, and the shared fold propagates it to every extension.
   - *Reachability invariant:* `labels(run_CF h) = h` and `src(run_CF h) = q₀` whenever the run succeeds. M2 answers come from the path, not the harness.

#### 7.7 Structural concatenation versus admissible composition

**Structural concatenation.**
- For `p, r ∈ Seg`, `p ⧺ r` is defined **iff `tgt(p) = src(r)`**. This holds without exception, including when either path is empty.
- The result is `(src(p), edges(p) ++ edges(r), tgt(r))`.
- Empty paths are identities only at their own vertex: `⟨u⟩ ⧺ r` is defined (and equals `r`) iff `src(r) = u`, and `p ⧺ ⟨v⟩` is defined (and equals `p`) iff `tgt(p) = v`.
- This is composition in the path category of the structural graph, as in CF-R02-A B2.

**Empty-path counterexample (W10).**
- `⟨NotOpen⟩ ⧺ (Open, [Open –refund→ Open], Open)` is **undefined**, because `NotOpen ≠ Open`.
- v1.1's rule ("defined if either trace is empty") wrongly admitted it.
- In general, `⟨q₀⟩ ⧺ r` is defined only for rooted `r`.

**Segment admissibility in context.** For `t ∈ Adm` and `s ∈ Seg` with `tgt(t) = src(s)`:
`AdmSeg(t, s) ⇔ ∀ k. hadm_CF(t ⧺ s_{<k}, lab(s_k))`, where `s_{<k}` is the length-(k−1) prefix segment of `s`. That prefix is located at `src(s)` when `k = 1`.

**Admissible composition.**
- `t ⊙ s` is defined iff `t ∈ Adm`, `t ⧺ s` is defined (`tgt(t) = src(s)`), and `AdmSeg(t, s)` holds. Then `t ⊙ s = t ⧺ s`.
- It is therefore structural concatenation **followed by** admissibility checks relative to the complete preceding history. It is partial and context-dependent.

**Structural compatibility does not imply admissible composition** (examples preserved from v1.1).
- **W10.** Take `t = lift[open, refund] = (NotOpen, …, Open)` and `s = (Open, [refund, refund], Open)`.
  - `tgt(t) = src(s)`, so `t ⧺ s` is defined.
  - `AdmSeg(lift[open], s)` holds.
  - But `t ⧺ s` contains three refunds, so `AdmSeg(t, s)` fails and `t ⊙ s` is undefined.
- **W05.** Take `s = (Pending, [reject, resubmit, reject, resubmit], Pending)`.
  - `AdmSeg(lift[submit], s)` holds.
  - `AdmSeg(lift[submit, reject, resubmit], s)` fails.

**Operational replay must not reinterpret a segment.** An implementation may compute `t ⊙ s` by replaying `labels(s)` with `step` from `t`, but only together with two guards:
- **(i)** `tgt(t) = src(s)` is checked **first**;
- **(ii)** each edge produced by the replay must equal the corresponding edge of `s` (source, label and target).

If either guard fails, `t ⊙ s` is undefined. Without the guards, label replay could silently change meaning:
- W09's segment `(Approved, [Approved –tick→ Approved], Approved)`, replayed from a path ending at Pending, would yield the different edge `Pending –tick→ Pending`;
- W10's refund segment replayed from `⟨NotOpen⟩` would fail for the wrong reason (a missing edge) instead of endpoint mismatch.

Given guard (i), and since `st_CF` is a function, guard (ii) always holds for `s ∈ Seg`. It is a defensive check, not an extra semantic condition. The harness only ever builds rooted paths from `⟨q₀⟩` by `step`. R-CF is not required to implement `⊙`; if it does (for example as a framework utility), the implementation must meet this definition, which FR1 checks.

**Consequences.**
- R-CF re-checks admissibility of every appended edge against the full prefix.
- Admissible traces are prefix-closed but not closed under `⧺`, so they do **not** form a sub-category. This is an elementary observation about prefix-closed languages, not a new result.

**Other notes.**
- **No new categorical construction or mathematical result is introduced or claimed.**
