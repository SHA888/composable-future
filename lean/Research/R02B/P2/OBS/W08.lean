import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B P2 — scenario W08 (conditional escalation on a hidden attribute) in R-OBS.

R-OBS is the observation-only baseline: the configuration is the observed status itself,
`step` is this module's own encoding of the structural status function `st`, and `observe`
is the identity. Under the frozen fibre policy (structural permissive) every structurally
possible event is enabled; the history conjuncts of W08 (escalate only after a high
submission and at most once; approve only after low submission or escalation) are not
representable from the status alone and are therefore not enforced.
-/

namespace CFR02B.P2.OBS.W08

open CFR02B.W08

/-- R-OBS configuration: the observed status. -/
abbrev Config : Type := St

/-- Initial configuration: `q₀ = Draft`. -/
def init : Config := St.Draft

/-- Structural status function `st_OBS : Q × Σ ⇀ Q` for W08.
Edges: Draft –submitLow/submitHigh→ Pending; Pending –escalate→ Pending;
Pending –approve→ Approved; Approved –release→ Released. -/
def st : St → Ev → Option St
  | .Draft,    .submitLow  => some .Pending
  | .Draft,    .submitHigh => some .Pending
  | .Pending,  .escalate   => some .Pending
  | .Pending,  .approve    => some .Approved
  | .Approved, .release    => some .Released
  | _,         _           => none

/-- Step: structural permissive (RD-12), i.e. exactly the structural status function. -/
def step (q : Config) (e : Ev) : Option Config := st q e

/-- Observation: the configuration is the status. -/
def observe (q : Config) : St := q

def R : CFR02B.Rep CFR02B.W08.Ev CFR02B.W08.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.W08
