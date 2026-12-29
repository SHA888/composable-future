import Research.R02B.Harness
import Research.R02B.Scenarios

/-!
CF-R02-B P2 — scenario W06 (step-up authentication) in representation R-OBS.

R-OBS (design §7.3): `Config = Q`, `init = q₀`, `step = st_OBS` (own encoding
of the structural status function), `observe = id`. Frozen fibre policy
(RD-12): structural permissive, so no history conjunct (`HAdm`) is encoded.
-/

namespace CFR02B.P2.OBS.W06

open CFR02B.W06

/-- Configuration: the observed status itself. -/
abbrev Cfg := St

/-- Initial configuration `q₀ = LoggedOut`. -/
def init : Cfg := St.LoggedOut

/-- Structural status function `st_OBS` for W06. -/
def step : Cfg → Ev → Option Cfg
  | St.LoggedOut, Ev.login    => some St.Active
  | St.Active,    Ev.logout   => some St.LoggedOut
  | St.Active,    Ev.stepup   => some St.Active
  | St.Active,    Ev.view     => some St.Active
  | St.Active,    Ev.transfer => some St.Active
  | _,            _           => none

/-- Observation is the identity. -/
def observe (c : Cfg) : St := c

def R : CFR02B.Rep CFR02B.W06.Ev CFR02B.W06.St Cfg where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.W06
