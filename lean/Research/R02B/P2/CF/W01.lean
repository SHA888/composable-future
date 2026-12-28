import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.CF.Framework

/-
W01 — Sequential two-stage approval, in R-CF (BIB §7.6).

The scenario supplies its own structural status function `st_CF`, initial status `q₀ = Draft`
and history conjunct `hadm_CF`, evaluated on the complete rooted path preceding the event. The
framework turns these into rooted paths (configurations), `step`, `observe` and a `CFR02B.Rep`.
-/

namespace CFR02B.P2.CF.W01

open CFR02B.W01

/-- Initial status `q₀ = Draft`. -/
def q0 : St := .Draft

/-- `st_CF`: the structural status function of W01 (its edges).
Draft –submit→ Pending; Pending –approveM→ Pending; Pending –approveF→ Pending;
Pending –reject→ Rejected; Pending –release→ Released. Rejected and Released are terminal. -/
def st : St → Ev → Option St
  | .Draft,   .submit   => some .Pending
  | .Pending, .approveM => some .Pending
  | .Pending, .approveF => some .Pending
  | .Pending, .reject   => some .Rejected
  | .Pending, .release  => some .Released
  | _,        _         => none

/-- `hadm_CF t e`: the history conjunct of W01 over the complete rooted path `t` preceding `e`.
- `approveM`: approveM ∉ h (at most one manager approval);
- `approveF`: approveM ∈ h ∧ approveF ∉ h (finance approves once, only after the manager);
- `release`:  approveM ∈ h ∧ approveF ∈ h (both approvals given);
- every other event: true. -/
def hadm (t : Path Ev St) : Ev → Bool
  | .approveM => !t.has .approveM
  | .approveF => t.has .approveM && !t.has .approveF
  | .release  => t.has .approveM && t.has .approveF
  | .submit   => true
  | .reject   => true

/-- The R-CF model of W01: `q₀`, `st_CF` and `hadm_CF`. -/
def model : Model Ev St := ⟨q0, st, hadm⟩

/-- `Config_CF = Root`: structural paths located at `q₀ = Draft` at their source. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- `init = ⟨Draft⟩`, the empty path located at `q₀`. -/
def init : Config := model.init

/-- `step(t, e)`: append the edge `(tgt t, e, q′)` iff `st_CF (tgt t) e = some q′` and
`hadm_CF t e`; otherwise `none`. -/
def step (t : Config) (e : Ev) : Option Config := model.step t e

/-- `observe(t) = tgt(t)`. -/
def observe (t : Config) : St := Root.observe t

/-- History-aware query: the history recorded by the path, `labels(t)`. -/
def events (t : Config) : List Ev := Root.events t

/-- History-aware query: the status sequence `Stat(h)` read off the path. -/
def statuses (t : Config) : List St := Root.statuses t

/-- The R-CF representation of W01 for the shared harness. -/
def R : CFR02B.Rep Ev St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.W01
