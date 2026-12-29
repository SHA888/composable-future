import Research.R02B.P2.CF.Framework
import Research.R02B.HPInterface

/-
R-CF history-aware framework (CF-R02-B, phase P2): reusable, scenario-independent definitions
for the history-aware profile of R-CF (M2 queries QH-a/b/c, M6 explanations). Every answer is
derived from the configuration's trace, the rooted path `t`; the query history itself is never
consulted. Positions are trace indices, counted from 0. Ranges are half-open `[a, b)`.

The core representation (`Model`, `Root`, `step`, `toRep`) comes from `Research.R02B.P2.CF`
and is reused unchanged.
-/

namespace CFR02B.P2.CFHP

open CFR02B.P2.CF
open CFR02B.HP

/-! ## Positional queries over a trace -/

namespace Trace

variable {Ev St : Type}

/-- The labels of the trace paired with their positions: `[(h₀, 0), (h₁, 1), …]`. -/
def indexed (p : Path Ev St) : List (Ev × Nat) := p.labels.zipIdx

/-- The edges of the trace paired with their positions; edge `i` is the step taken by `h_i`. -/
def indexedEdges (p : Path Ev St) : List (Edge Ev St × Nat) := p.edges.zipIdx

/-- Ascending positions `i` whose edge satisfies `P` (source, label and target are all visible,
so this also answers "taken while the status was q" and "entered status q"). -/
def edgePositions (p : Path Ev St) (P : Edge Ev St → Bool) : List Nat :=
  (indexedEdges p).filterMap fun (ε, i) => if P ε then some i else none

/-- The labels at positions `[a, b)` of the trace (clamped to the trace). -/
def window (p : Path Ev St) (a b : Nat) : List Ev := (p.labels.take b).drop a

variable [DecidableEq Ev]

/-- Ascending positions `i` with `h_i ∈ S`. -/
def positions (p : Path Ev St) (S : List Ev) : List Nat :=
  (indexed p).filterMap fun (e, i) => if e ∈ S then some i else none

/-- `first_S(h)` together with its position: the earliest `h_i ∈ S`; `none` (⊥) if absent. -/
def firstAt (p : Path Ev St) (S : List Ev) : Option (Ev × Nat) :=
  (indexed p).find? fun (e, _) => e ∈ S

/-- `last_S(h)` together with its position: the latest `h_i ∈ S`; `none` (⊥) if absent. -/
def lastAt (p : Path Ev St) (S : List Ev) : Option (Ev × Nat) :=
  (indexed p).reverse.find? fun (e, _) => e ∈ S

/-- Number of positions in `[a, b)` holding `e`. -/
def countIn (p : Path Ev St) (e : Ev) (a b : Nat) : Nat := (window p a b).count e

/-- Number of positions in `[a, |h|)` holding `e`; `countFrom p e 0 = #e(h)`. -/
def countFrom (p : Path Ev St) (e : Ev) (a : Nat) : Nat := countIn p e a p.length

/-- `∀ i ∈ [a, b). h_i ∉ S`. -/
def absentIn (p : Path Ev St) (S : List Ev) (a b : Nat) : Bool :=
  (window p a b).all fun e => e ∉ S

end Trace

/-! ## Witness builders (M6 facts)

Each builder reads the trace and emits only facts that are true of it: a builder whose fact
would be false (or whose event is absent) emits nothing. Scenario witnesses are assembled from
these builders by list concatenation. -/

namespace Witness

variable {Ev St : Type}

/-- `{STATUS(q)}` with `q = tgt(t)`, the observed status. -/
def status (p : Path Ev St) : List (Fact Ev St) := [.STATUS p.tgt]

variable [DecidableEq Ev]

/-- `OCC(e, i)` for every occurrence `i` of `e`. -/
def occAll (p : Path Ev St) (e : Ev) : List (Fact Ev St) :=
  (Trace.positions p [e]).map (.OCC e ·)

/-- `OCC(x, i)` for the earliest `h_i = x ∈ S`; empty if no event of `S` occurs. -/
def occFirst (p : Path Ev St) (S : List Ev) : List (Fact Ev St) :=
  match Trace.firstAt p S with
  | some (x, i) => [.OCC x i]
  | none => []

/-- `OCC(x, i)` for the latest `h_i = x ∈ S`; empty if no event of `S` occurs. -/
def occLast (p : Path Ev St) (S : List Ev) : List (Fact Ev St) :=
  match Trace.lastAt p S with
  | some (x, i) => [.OCC x i]
  | none => []

/-- `ABS(S, a, |h|)`, emitted only if it holds. -/
def absentFrom (p : Path Ev St) (S : List Ev) (a : Nat) : List (Fact Ev St) :=
  if Trace.absentIn p S a p.length then [.ABS S a p.length] else []

/-- `ABS(S)`, i.e. `ABS(S, 0, |h|)`, emitted only if it holds. -/
def absent (p : Path Ev St) (S : List Ev) : List (Fact Ev St) := absentFrom p S 0

/-- `CNT(e, n, a, |h|)` with `n` the actual count in `[a, |h|)` (always true). -/
def countFrom (p : Path Ev St) (e : Ev) (a : Nat) : List (Fact Ev St) :=
  [.CNT e (Trace.countFrom p e a) a p.length]

/-- `CNT(e, n)` over the whole history, with `n = #e(h)` (always true). -/
def count (p : Path Ev St) (e : Ev) : List (Fact Ev St) := countFrom p e 0

/-- Recency witness `{LAST(S, i), OCC(x, i)}` for `x = last_S(h)` at position `i`, followed by
the facts `k (i + 1)` about the suffix after it; empty if no event of `S` occurs. -/
def afterLast (p : Path Ev St) (S : List Ev) (k : Nat → List (Fact Ev St) := fun _ => []) :
    List (Fact Ev St) :=
  match Trace.lastAt p S with
  | some (x, i) => [.LAST S i, .OCC x i] ++ k (i + 1)
  | none => []

/-- `{LAST(S, i), OCC(x, i)}` for the latest event of `S`; empty if none occurs. -/
def last (p : Path Ev St) (S : List Ev) : List (Fact Ev St) := afterLast p S

/-- Order witness `{FIRST(S, i), OCC(x, i)}` for `x = first_S(h)` at position `i`, followed by
the facts `k (i + 1)` about the suffix after it; empty if no event of `S` occurs. -/
def afterFirst (p : Path Ev St) (S : List Ev) (k : Nat → List (Fact Ev St) := fun _ => []) :
    List (Fact Ev St) :=
  match Trace.firstAt p S with
  | some (x, i) => [.FIRST S i, .OCC x i] ++ k (i + 1)
  | none => []

/-- `{FIRST(S, i), OCC(x, i)}` for the earliest event of `S`; empty if none occurs. -/
def first (p : Path Ev St) (S : List Ev) : List (Fact Ev St) := afterFirst p S

end Witness

/-! ## History-aware scenario models and the profile -/

/-- A scenario in R-CF with its history-aware profile: the core `Model` (`q₀`, `st_CF`,
`hadm_CF`), the scenario's QH-c query `queryC` over the trace, and `witness t e`, the facts
justifying the value of the history conjunct `hadm_CF t e` (used only when `e` is structurally
possible at `tgt t`; may be empty where no history conjunct applies). -/
structure HModel (Ev St QC : Type) extends Model Ev St where
  queryC : Path Ev St → QC
  witness : Path Ev St → Ev → List (Fact Ev St)

namespace HModel

variable {Ev St QC : Type} (M : HModel Ev St QC)

/-- The configuration type `Config_CF = Root` of the underlying model. -/
abbrev Cfg : Type := Root (Ev := Ev) M.q0

/-- The R-CF representation for the shared harness, unchanged from the core framework. -/
def toRep : CFR02B.Rep Ev St M.Cfg := M.toModel.toRep

/-- `explain(t, e)`: the verdict is read off `step`, so it is coherent with `enabled`. If
`st_CF(tgt t, e)` is undefined the failing conjunct is structural and the witness is
`{STATUS(tgt t)}`; otherwise the scenario's history witness is reported. -/
def explain (t : M.Cfg) (e : Ev) : Verdict × List (Fact Ev St) :=
  let verdict := if (M.toModel.step t e).isSome then Verdict.ENABLED else Verdict.DISABLED
  match M.st t.val.tgt e with
  | none => (verdict, Witness.status t.val)
  | some _ => (verdict, M.witness t.val e)

/-- The history-aware profile: QH-a and QH-b come from the trace (`labels`, `Stat`), QH-c from
the scenario query on the trace, M6 from `explain`. -/
def toProfile : Profile Ev St M.Cfg QC where
  events := Root.events
  statuses := Root.statuses
  queryC t := M.queryC t.val
  explain := M.explain

end HModel

end CFR02B.P2.CFHP
