import Research.R02B.Harness

/-
CF-R02-B P2 M1 measurement tool (design §8.2). Not a model; excluded from every measure.
Explores the histories accepted by a representation through the shared harness only
(`Rep.run`, and `Rep.step` exactly as `Rep.enabled` is defined) and prints JSON lines that
`audit-r02b/p2/m1/m1_check.py` compares with the frozen oracle outputs.

For every accepted history `h` with `|h| ≤ K` (breadth-first from `[]`, extending by events `e`
with `run (h ++ [e]) ≠ none`) it prints `obs`, `enabled` (events with `step c e ≠ none`) and
`ext` (events with `run (h ++ [e]) ≠ none`, evaluated by the shared fold). Accepted histories of
length K+1 are exactly the `ext` extensions of length-K lines. For every NV history it prints
whether `run` accepts it.
-/

namespace CFR02B.P2.M1

/-- Constructor name without namespace or guillemets (`CFR02B.W10.Ev.«open»` ↦ `open`). -/
def cname {α : Type} [Repr α] (a : α) : String :=
  let s := ((repr a).pretty.splitOn ".").getLast!
  (s.replace "«" "").replace "»" ""

def jstr (s : String) : String := "\"" ++ s ++ "\""

def jlist {α : Type} [Repr α] (xs : List α) : String :=
  "[" ++ ", ".intercalate (xs.map (jstr ∘ cname)) ++ "]"

def dump {Ev St Cfg : Type} [Repr Ev] [Repr St] (R : CFR02B.Rep Ev St Cfg) (evs : List Ev)
    (K : Nat) (nv : List (List Ev)) : IO Unit := do
  let mut frontier : List (List Ev) := [[]]
  for _ in [0:K+1] do
    let mut next : List (List Ev) := []
    for h in frontier do
      match R.run h with
      | none => IO.println ("{\"error\": \"frontier history rejected\", \"h\": " ++ jlist h ++ "}")
      | some c =>
        let en := evs.filter (fun e => (R.step c e).isSome)
        let ext := evs.filter (fun e => (R.run (h ++ [e])).isSome)
        IO.println ("{\"h\": " ++ jlist h ++ ", \"obs\": " ++ jstr (cname (R.observe c)) ++
          ", \"enabled\": " ++ jlist en ++ ", \"ext\": " ++ jlist ext ++ "}")
        next := next ++ ext.map (fun e => h ++ [e])
    frontier := next
  for h in nv do
    IO.println ("{\"nv\": " ++ jlist h ++ ", \"accepted\": " ++
      (if (R.run h).isSome then "true" else "false") ++ "}")

end CFR02B.P2.M1
