import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.CF.Framework

/-
NC2 in R-CF (CF-R02-B, phase P2): negative control with irrelevant history (comments).
The history grows through `comment` self-loops, but `HAdm ≡ true`, so admissibility coincides
with structural validity. `comment` is a multi-source label: it labels both
`(Pending, comment, Pending)` and `(Approved, comment, Approved)`.
-/

namespace CFR02B.P2.CF.NC2

open CFR02B.NC2

/-- Initial status `q₀ = Draft`. -/
def q0 : St := .Draft

/-- The model's own structural status function `st_CF` (edges of NC2):
Draft –submit→ Pending; Pending –comment→ Pending; Approved –comment→ Approved;
Pending –approve→ Approved; Approved –release→ Released. Released is terminal. -/
def stCF : St → Ev → Option St
  | .Draft,    .submit  => some .Pending
  | .Pending,  .comment => some .Pending
  | .Approved, .comment => some .Approved
  | .Pending,  .approve => some .Approved
  | .Approved, .release => some .Released
  | _,         _        => none

/-- The history conjunct `hadm_CF`: NC2 states no history condition, so `HAdm ≡ true`. -/
def hadmCF (_t : Path Ev St) (_e : Ev) : Bool := true

/-- The R-CF scenario model for NC2. -/
def model : Model Ev St := ⟨q0, stCF, hadmCF⟩

/-- `Config_CF = Root`: rooted structural paths with source `Draft`. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- `init = ⟨Draft⟩`, the empty path located at `q₀`. -/
def init : Config := model.init

/-- `step(t, e)`: append the unique edge `(tgt t, e, q′)` when `st_CF (tgt t) e = some q′`
and `hadm_CF t e` (always true here). -/
def step (t : Config) (e : Ev) : Option Config := model.step t e

/-- `observe(t) = tgt(t)`. -/
def observe (t : Config) : St := Root.observe t

/-- History-aware query `events`: `labels(t)`. -/
def events (t : Config) : List Ev := Root.events t

/-- History-aware query `statuses`: the status sequence `Stat(h)`. -/
def statuses (t : Config) : List St := Root.statuses t

/-- The R-CF representation of NC2 for the shared harness. -/
def R : CFR02B.Rep CFR02B.NC2.Ev CFR02B.NC2.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.NC2
