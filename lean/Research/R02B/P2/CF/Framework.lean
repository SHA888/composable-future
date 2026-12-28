import Research.R02B.Harness
import Research.R02B.Scenarios

/-
R-CF framework (CF-R02-B, phase P2): reusable, scenario-independent definitions of the
composition-aware representation (BIB §7.6–§7.7). A scenario supplies its own structural status
function `st_CF`, initial status `q₀` and history conjunct `hadm_CF`; this module turns them into
edges, structural paths with explicit endpoints, rooted configurations, `step`, `observe`, the
history-aware queries and a `CFR02B.Rep`.
-/

namespace CFR02B.P2.CF

/-! ## Edges and structural paths -/

/-- A labelled edge `(q, e, q′)` of the structural graph (§7.6 item 1). -/
structure Edge (Ev St : Type) where
  src : St
  lab : Ev
  tgt : St
  deriving DecidableEq, Repr

/-- A path `(u, [ε₁, …, εₙ], v)` with explicit source and target vertices (§7.6 item 3). Being a
structural path (an element of Seg) is the well-formedness condition checked by `Model.isSeg`;
the constructors below only ever build well-formed paths from well-formed inputs. -/
structure Path (Ev St : Type) where
  src : St
  edges : List (Edge Ev St)
  tgt : St
  deriving DecidableEq, Repr

namespace Path

variable {Ev St : Type}

/-- The empty path `⟨u⟩`, located at the vertex `u`. -/
def empty (u : St) : Path Ev St := ⟨u, [], u⟩

/-- The one-edge path `(src ε, [ε], tgt ε)`. -/
def single (ε : Edge Ev St) : Path Ev St := ⟨ε.src, [ε], ε.tgt⟩

/-- Labels of a path, `labels(p) = [lab ε₁, …, lab εₙ]`: the history it represents. -/
def labels (p : Path Ev St) : List Ev := p.edges.map (·.lab)

/-- Number of edges of the path (the length of its history). -/
def length (p : Path Ev St) : Nat := p.edges.length

/-- Raw concatenation `(src p, edges p ++ edges r, tgt r)`. Meaningful only when
`tgt p = src r`; the guarded operations `append` and `concat?` enforce that condition. -/
def join (p r : Path Ev St) : Path Ev St := ⟨p.src, p.edges ++ r.edges, r.tgt⟩

/-- Structural concatenation `p ⧺ r` with the endpoint condition `tgt p = src r` as evidence
(§7.7). The source of the result is definitionally `src p`. -/
def append (p r : Path Ev St) (_h : p.tgt = r.src) : Path Ev St := p.join r

/-- Structural concatenation `p ⧺ r` as a partial operation: defined iff `tgt p = src r`, without
exception for empty paths (§7.7). -/
def concat? [DecidableEq St] (p r : Path Ev St) : Option (Path Ev St) :=
  if p.tgt = r.src then some (p.join r) else none

/-- The length-`k` prefix segment `s_{<k+1}` of `p`: its first `k` edges, located at `src p`
when `k = 0`. -/
def take (p : Path Ev St) (k : Nat) : Path Ev St :=
  let es := p.edges.take k
  ⟨p.src, es, (es.getLast?.map (·.tgt)).getD p.src⟩

/-- Status sequence `Stat`: the source of the path followed by the target of every edge, so the
`i`-th entry is the status before the `i`-th event (length `|h| + 1`). -/
def statuses (p : Path Ev St) : List St := p.src :: p.edges.map (·.tgt)

end Path

/-! ## History predicates (C§1.4), over label sequences and paths -/

namespace Hist

variable {Ev : Type} [DecidableEq Ev]

/-- `last_S(h)`: the last event of `h` that belongs to `S`; `none` (⊥) if there is none. -/
def lastAmong (S : List Ev) (h : List Ev) : Option Ev :=
  (h.filter (· ∈ S)).getLast?

/-- `last_S(h) = x`; false when `last_S(h) = ⊥` (C§1.4). -/
def lastAmongIs (S : List Ev) (x : Ev) (h : List Ev) : Bool :=
  lastAmong S h == some x

/-- `after_e(h)`: the suffix strictly after the last occurrence of `e`; `none` if `e ∉ h`, so
each use must state its absent case explicitly. -/
def after (e : Ev) (h : List Ev) : Option (List Ev) :=
  if e ∈ h then some ((h.reverse.takeWhile (· ≠ e)).reverse) else none

end Hist

namespace Path

variable {Ev St : Type} [DecidableEq Ev]

/-- `e ∈ h` for the history of the path. -/
def has (p : Path Ev St) (e : Ev) : Bool := p.labels.contains e

/-- `#e(h)` for the history of the path (0 when absent). -/
def count (p : Path Ev St) (e : Ev) : Nat := p.labels.count e

/-- `last_S(h)` for the history of the path. -/
def lastAmong (p : Path Ev St) (S : List Ev) : Option Ev := Hist.lastAmong S p.labels

/-- `last_S(h) = x` for the history of the path (false when absent). -/
def lastAmongIs (p : Path Ev St) (S : List Ev) (x : Ev) : Bool := Hist.lastAmongIs S x p.labels

/-- `after_e(h)` for the history of the path (`none` when `e` is absent). -/
def after (p : Path Ev St) (e : Ev) : Option (List Ev) := Hist.after e p.labels

end Path

/-! ## Scenario models -/

/-- The ingredients of a scenario in R-CF: initial status `q₀`, the model's own structural status
function `st_CF`, and the history conjunct `hadm_CF t e`, evaluated on the complete rooted path
`t` preceding `e` (§7.6 items 1 and 4). -/
structure Model (Ev St : Type) where
  q0 : St
  st : St → Ev → Option St
  hadm : Path Ev St → Ev → Bool

namespace Model

variable {Ev St : Type}

/-- A model whose history conjunct is identically true (negative controls, `HAdm ≡ true`). -/
def structural (q0 : St) (st : St → Ev → Option St) : Model Ev St :=
  ⟨q0, st, fun _ _ => true⟩

variable (M : Model Ev St)

/-- The edge `(q, e, q′)` with `st_CF q e = some q′`, if any. Unique because `st_CF` is a
function of (source, label) (§7.6 item 2). -/
def edge? (q : St) (e : Ev) : Option (Edge Ev St) :=
  (M.st q e).map fun q' => ⟨q, e, q'⟩

/-- `ε ∈ Edge`: the triple is an edge of the structural graph. -/
def isEdge [DecidableEq St] (ε : Edge Ev St) : Bool :=
  M.st ε.src ε.lab == some ε.tgt

/-- Endpoint chaining of a list of edges from `u` to `v`: `[]` requires `u = v`, otherwise each
edge starts where the previous one ends. -/
def chains [DecidableEq St] : St → List (Edge Ev St) → St → Bool
  | u, [], v => u == v
  | u, ε :: es, v => ε.src == u && chains ε.tgt es v

/-- `p ∈ Seg`: a structural path with any source vertex (§7.6 item 3). -/
def isSeg [DecidableEq St] (p : Path Ev St) : Bool :=
  p.edges.all M.isEdge && chains p.src p.edges p.tgt

/-- `p ∈ Root`: a structural path whose source is `q₀`. -/
def isRoot [DecidableEq St] (p : Path Ev St) : Bool :=
  p.src == M.q0 && M.isSeg p

/-- `AdmSeg(t, s)`: every edge `s_k` of the segment satisfies `hadm_CF (t ⧺ s_{<k}) (lab s_k)`,
relative to the complete preceding history (§7.7). Assumes `tgt t = src s`. -/
def admSeg (t s : Path Ev St) : Bool :=
  s.edges.zipIdx.all fun (ε, k) => M.hadm (t.join (s.take k)) ε.lab

/-- `p ∈ Adm`: a rooted path every edge of which is admissible relative to its full preceding
prefix `p_{<k}`, starting from `⟨q₀⟩` (§7.6 item 4). -/
def isAdm [DecidableEq St] (p : Path Ev St) : Bool :=
  M.isRoot p && M.admSeg (Path.empty M.q0) p

/-- The unique rooted edge path following `st_CF` from `q₀` (C§1.6), ignoring `hadm_CF`;
`none` iff the history is not structurally valid. -/
def lift (h : List Ev) : Option (Path Ev St) :=
  h.foldlM (fun p e => (M.edge? p.tgt e).map fun ε => p.join (Path.single ε)) (Path.empty M.q0)

end Model

/-! ## Configurations, step and the harness interface -/

/-- `Config_CF = Root`: paths located at `q₀` at their source. Structural well-formedness is
maintained by `step`, which only appends edges of the graph at the current target. -/
def Root {Ev St : Type} (q0 : St) : Type := { p : Path Ev St // p.src = q0 }

namespace Root

variable {Ev St : Type} {q0 : St}

instance [DecidableEq Ev] [DecidableEq St] : DecidableEq (Root (Ev := Ev) q0) :=
  inferInstanceAs (DecidableEq { p : Path Ev St // p.src = q0 })

instance [Repr Ev] [Repr St] : Repr (Root (Ev := Ev) q0) := ⟨fun r n => reprPrec r.val n⟩

/-- The underlying path. -/
def path (r : Root (Ev := Ev) q0) : Path Ev St := r.val

/-- `observe(t) = tgt(t)`, uniformly, including for the empty path. -/
def observe (r : Root (Ev := Ev) q0) : St := r.val.tgt

/-- History-aware query `events`: the history recorded by the path, `labels(t)`. -/
def events (r : Root (Ev := Ev) q0) : List Ev := r.val.labels

/-- History-aware query `statuses`: the status sequence `Stat(h)` read off the path. -/
def statuses (r : Root (Ev := Ev) q0) : List St := r.val.statuses

end Root

namespace Model

variable {Ev St : Type} (M : Model Ev St)

/-- `init = ⟨q₀⟩`, the empty path located at `q₀`. -/
def init : Root (Ev := Ev) M.q0 := ⟨Path.empty M.q0, rfl⟩

/-- `step(t, e)`: with `q = tgt t`, append the one-edge path `(q, [(q, e, q′)], q′)` if
`st_CF q e = some q′` and `hadm_CF t e`; otherwise `none` (§7.6 item 5). The appended path
starts at `tgt t` by construction, so the concatenation is always endpoint-compatible. -/
def step (t : Root (Ev := Ev) M.q0) (e : Ev) : Option (Root (Ev := Ev) M.q0) :=
  match M.st t.val.tgt e with
  | none => none
  | some q' =>
    if M.hadm t.val e then
      some ⟨t.val.append (Path.single ⟨t.val.tgt, e, q'⟩) rfl, t.property⟩
    else none

/-- The R-CF representation of the scenario, for the shared harness (`run`, `enabled`). -/
def toRep : CFR02B.Rep Ev St (Root (Ev := Ev) M.q0) where
  init := M.init
  step := M.step
  observe := Root.observe

/-- Admissible composition `t ⊙ s` (§7.7), computed by replay with both guards: (i) the
endpoint check `tgt t = src s` comes first; (ii) every edge produced by `step` must equal the
corresponding edge of `s`, and the replay must end at `tgt s`. Defined only for `t ∈ Adm`. -/
def compose? [DecidableEq Ev] [DecidableEq St] (t : Root (Ev := Ev) M.q0) (s : Path Ev St) :
    Option (Root (Ev := Ev) M.q0) := do
  guard (t.val.tgt = s.src)
  guard (M.isAdm t.val)
  let r ← s.edges.foldlM (init := t) fun cur ε => do
    let next ← M.step cur ε.lab
    guard (next.val.edges.getLast? = some ε)
    pure next
  guard (r.val.tgt = s.tgt)
  pure r

end Model

end CFR02B.P2.CF
