import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B P2: scenario W09 (authorization expiry, discrete time) in representation R-OBS.
R-OBS is the observation-only baseline: the configuration is the observed status, `step` is
the structural status function `st`, and `observe` is the identity. Frozen fibre policy (RD-12,
structural permissive): every structurally possible event is enabled; the history conjuncts
(`HAdm` for `approve` and `release`) are not encoded, since they need the history.
-/

namespace CFR02B.P2.OBS.W09

open CFR02B.W09

/-- Configuration: the observed status only. -/
abbrev Cfg := St

/-- Initial configuration `q₀ = Draft`. -/
def init : Cfg := .Draft

/-- Structural status function `st` of W09 (edges only). -/
def step : Cfg → Ev → Option Cfg
  | .Draft,    .submit  => some .Pending
  | .Pending,  .approve => some .Approved
  | .Approved, .approve => some .Approved
  | .Pending,  .tick    => some .Pending
  | .Approved, .tick    => some .Approved
  | .Approved, .release => some .Released
  | _,         _        => none

/-- Observation: identity. -/
def observe (q : Cfg) : St := q

def R : CFR02B.Rep CFR02B.W09.Ev CFR02B.W09.St Cfg where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.W09
