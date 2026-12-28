import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B P2, scenario W05 (rejection and bounded resubmission), representation R-OBS.
Observation-only baseline: the configuration is the observed status; `step` is this
representation's own encoding of the structural status function `st`. Frozen fibre policy
(RD-12, structural permissive): the history conjunct on `resubmit` is not encoded.
-/

namespace CFR02B.P2.OBS.W05

open CFR02B.W05

/-- Configuration of R-OBS: the observed status. -/
abbrev Cfg := St

/-- Initial configuration `q₀ = Draft`. -/
def init : Cfg := St.Draft

/-- Structural status function `st_OBS : Q × Σ ⇀ Q` for W05. -/
def step : Cfg → Ev → Option Cfg
  | .Draft,    .submit   => some .Pending
  | .Pending,  .approve  => some .Approved
  | .Pending,  .reject   => some .Rejected
  | .Rejected, .resubmit => some .Pending
  | .Approved, .release  => some .Released
  | _,         _         => none

/-- Observation is the identity on statuses. -/
def observe (q : Cfg) : St := q

def R : CFR02B.Rep CFR02B.W05.Ev CFR02B.W05.St Cfg where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.W05
