import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B P2: scenario NC1 (status-determined ticket lifecycle) in representation R-OBS.

R-OBS is the observation-only baseline: the configuration is the observed status itself,
`step` is this representation's own encoding of the structural status function `st`, and
`observe` is the identity. Admissibility is structural permissive (frozen fibre policy RD-12):
an event is enabled exactly when it has a structural edge out of the current status. NC1 has
`HAdm ≡ true`, so this coincides with the specification.
-/

namespace CFR02B.P2.OBS.NC1

open CFR02B.NC1

/-- R-OBS configuration: the observed status. -/
abbrev Config : Type := St

/-- Initial configuration: `q₀ = Draft`. -/
def init : Config := St.Draft

/-- Structural status function `st_OBS` for NC1, read off the status diagram:
Draft –open→ New; New –start→ InProgress; InProgress –resolve→ Resolved;
Resolved –reopen→ InProgress; Resolved –close→ Closed. Undefined elsewhere. -/
def st : St → Ev → Option St
  | .Draft,      .«open»  => some .New
  | .New,        .start   => some .InProgress
  | .InProgress, .resolve => some .Resolved
  | .Resolved,   .reopen  => some .InProgress
  | .Resolved,   .close   => some .Closed
  | _,           _        => none

/-- Step: structural permissive, history-blind. -/
def step (q : Config) (e : Ev) : Option Config := st q e

/-- Observation: the configuration is the status. -/
def observe (q : Config) : St := q

def R : CFR02B.Rep CFR02B.NC1.Ev CFR02B.NC1.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.NC1
