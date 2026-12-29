import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.CF.Framework

/-
R-CF model of scenario W03 — separation of duties (approver ≠ submitter).

The structural graph is Draft –submitX→ Pending –approveX→ Approved –release→ Released. The
observation hides who submitted; the separation-of-duties conjunct is evaluated on the complete
rooted path preceding the event, which records the submitter as the label of its first edge.
-/

namespace CFR02B.P2.CF.W03

open CFR02B.W03

/-- The two actors of the scenario. -/
inductive Actor | P1 | P2
  deriving DecidableEq, Repr

/-- The event `submitX` of actor `X`. -/
def submitOf : Actor → Ev
  | .P1 => .submitP1
  | .P2 => .submitP2

/-- The actor of a submit event, if the event is a submit. -/
def submitActor? : Ev → Option Actor
  | .submitP1 => some .P1
  | .submitP2 => some .P2
  | _ => none

/-- The actor of an approve event, if the event is an approve. -/
def approveActor? : Ev → Option Actor
  | .approveP1 => some .P1
  | .approveP2 => some .P2
  | _ => none

/-- `st_CF`: R-CF's own encoding of the structural status function of W03. -/
def st : St → Ev → Option St
  | .Draft, .submitP1 => some .Pending
  | .Draft, .submitP2 => some .Pending
  | .Pending, .approveP1 => some .Approved
  | .Pending, .approveP2 => some .Approved
  | .Approved, .release => some .Released
  | _, _ => none

/-- `submitter(h)`: the actor `X` with `submitX ∈ h`, read off the path's history; `none` (⊥)
when no submit occurs. Structurally there is at most one submit (Draft is left by it and never
re-entered), so taking the last submit event is the same as taking the unique one. -/
def submitter (t : Path Ev St) : Option Actor :=
  (t.lastAmong [submitOf .P1, submitOf .P2]).bind submitActor?

/-- `hadm_CF t e`: for `approveX`, `X ≠ submitter(h)`, which is false when `submitter(h) = ⊥`
(C§1.4); every other event is unconstrained. -/
def hadm (t : Path Ev St) (e : Ev) : Bool :=
  match approveActor? e with
  | none => true
  | some x =>
    match submitter t with
    | none => false
    | some s => x != s

/-- The R-CF scenario model of W03. -/
def model : Model Ev St where
  q0 := .Draft
  st := st
  hadm := hadm

/-- `Config_CF = Root`: paths whose source is `q₀ = Draft`. -/
abbrev Config : Type := Root (Ev := Ev) (St := St) St.Draft

/-- `init = ⟨Draft⟩`. -/
def init : Config := model.init

/-- `step(t, e)`: append the edge `(tgt t, e, q′)` if it exists and `hadm_CF t e` holds. -/
def step (t : Config) (e : Ev) : Option Config := model.step t e

/-- `observe(t) = tgt(t)`. -/
def observe (t : Config) : St := Root.observe t

/-- The R-CF representation of W03 for the shared harness. -/
def R : CFR02B.Rep CFR02B.W03.Ev CFR02B.W03.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.W03
