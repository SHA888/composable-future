import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.CF.Framework

/-
R-CF encoding of scenario NC1 (negative control: status-determined ticket lifecycle).

The structural status function `st_CF` is the model's own encoding of the five corpus edges.
NC1 is a negative control (`HAdm ≡ true`), so the history conjunct is identically true and the
model is built with `Model.structural`. Configurations are rooted structural paths located at
`Draft`; `step` appends the unique edge `(tgt t, e, q′)` and `observe` reads the path's target.
-/

namespace CFR02B.P2.CF.NC1

open CFR02B.NC1

/-- Initial status `q₀ = Draft`. -/
def q0 : St := .Draft

/-- `st_CF`: the structural status function of NC1, one clause per corpus edge.
Draft –open→ New; New –start→ InProgress; InProgress –resolve→ Resolved;
Resolved –reopen→ InProgress; Resolved –close→ Closed. Undefined elsewhere. -/
def st : St → Ev → Option St
  | .Draft,      .«open»  => some .New
  | .New,        .start   => some .InProgress
  | .InProgress, .resolve => some .Resolved
  | .Resolved,   .reopen  => some .InProgress
  | .Resolved,   .close   => some .Closed
  | _,           _        => none

/-- `hadm_CF`: NC1 has no history conjunct (`HAdm ≡ true`), so every structurally valid
extension of a rooted path is admissible. -/
def hadm (_t : Path Ev St) (_e : Ev) : Bool := true

/-- The NC1 scenario model in R-CF: `q₀`, `st_CF` and the trivially true `hadm_CF`. -/
def model : Model Ev St := ⟨q0, st, hadm⟩

/-- `Config_CF = Root`: structural paths whose source is `Draft`. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- `init = ⟨Draft⟩`, the empty path located at `q₀`. -/
def init : Config := model.init

/-- `step(t, e)`: append `(tgt t, e, q′)` when `st_CF (tgt t) e = some q′` (and `hadm_CF t e`,
which is always true here); otherwise `none`. -/
def step (t : Config) (e : Ev) : Option Config := model.step t e

/-- `observe(t) = tgt(t)`. -/
def observe (t : Config) : St := Root.observe t

/-- History-aware query: the history recorded by the path, `labels(t)`. -/
def events (t : Config) : List Ev := Root.events t

/-- History-aware query: the status sequence `Stat(h)` read off the path. -/
def statuses (t : Config) : List St := Root.statuses t

/-- The R-CF representation of NC1 for the shared harness. -/
def R : CFR02B.Rep CFR02B.NC1.Ev CFR02B.NC1.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.NC1
