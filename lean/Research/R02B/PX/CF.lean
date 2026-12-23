import Research.R02B.Harness
import Research.R02B.PX.Types

/-
PX practice model, R-CF style (rooted edge trace; admissibility re-checked against the full
prefix; observe = target of the trace). CALIBRATION ONLY. Standalone; not a reusable framework;
never used in P2.
-/

namespace CFR02B.PX.CF

open CFR02B.PX.Ev CFR02B.PX.St

/-- Structural edges of PX. -/
def edge : St → Ev → Option St
  | Available, borrow => some OnLoan
  | OnLoan, renew => some OnLoan
  | OnLoan, «return» => some Available
  | _, _ => none

/-- A rooted path: explicit target and its edges `(src, label, tgt)`, source `Available`. -/
structure Cfg where
  tgt : St
  edges : List (St × Ev × St)

def labels (t : Cfg) : List Ev := t.edges.map (fun x => x.2.1)

/-- Model-specific helper over labels in reverse order (most recent first): `true` iff a `borrow`
is reached before any `renew`, i.e. a borrow occurred and no renew followed the last one. -/
def renewFreeRev : List Ev → Bool
  | [] => false
  | borrow :: _ => true
  | renew :: _ => false
  | «return» :: r => renewFreeRev r

/-- History conjunct over the complete preceding trace. -/
def hadm (t : Cfg) : Ev → Bool
  | renew => renewFreeRev (labels t).reverse
  | _ => true

def step (t : Cfg) (e : Ev) : Option Cfg :=
  match edge t.tgt e with
  | some q' => if hadm t e then some ⟨q', t.edges ++ [(t.tgt, e, q')]⟩ else none
  | none => none

def R : CFR02B.Rep Ev St Cfg where
  init := ⟨Available, []⟩
  step := step
  observe := fun t => t.tgt

end CFR02B.PX.CF
