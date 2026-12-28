import Research.R02B.Harness
import Research.R02B.Scenarios

/-
R-OBS model of W11 (break-glass override with review-before-re-override).

R-OBS is the observation-only baseline: the configuration is the observed status alone, and
the step function is this representation's own encoding of the structural status function
`st` read off the status diagram. Under the frozen fibre policy (structural permissive) every
structurally possible event is enabled; the history conjuncts `HAdm` are not encoded, because
a configuration consisting only of a status cannot inspect the history.
-/

namespace CFR02B.P2.OBS.W11

open CFR02B.W11

/-- R-OBS configuration: the observed status only. -/
abbrev Config := St

/-- Initial configuration: `q₀ = Normal`. -/
def init : Config := St.Normal

/-- Structural status function `st_OBS : Q × Σ ⇀ Q` (W11 edges):
Normal –override→ Emergency; Emergency –review→ Normal; Normal –grant→ Normal;
Normal –access→ Normal; Emergency –access→ Emergency. -/
def st : St → Ev → Option St
  | .Normal,    .override => some .Emergency
  | .Normal,    .grant    => some .Normal
  | .Normal,    .access   => some .Normal
  | .Emergency, .review   => some .Normal
  | .Emergency, .access   => some .Emergency
  | _,          _         => none

/-- Step: structural permissive, exactly the structurally possible events. -/
def step (q : Config) (e : Ev) : Option Config := st q e

/-- Observation: the configuration is the status. -/
def observe (q : Config) : St := q

def R : CFR02B.Rep CFR02B.W11.Ev CFR02B.W11.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.W11
