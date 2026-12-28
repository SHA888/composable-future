import Research.R02B.Harness
import Research.R02B.Scenarios

/-!
CF-R02-B P2 — scenario W10 (repeated action with quota) in representation R-OBS.

R-OBS: `Config = Q`, `init = q₀`, `step = st_OBS`, `observe = id`.
Frozen fibre policy (RD-12, structural permissive): the history conjunct
`HAdm(refund) : #refund(h) < 2` is not representable and is not encoded;
every structurally possible event is enabled.
-/

namespace CFR02B.P2.OBS.W10

open CFR02B.W10

/-- Configuration: the observed status only. -/
abbrev Cfg := St

/-- Initial configuration `q₀ = NotOpen`. -/
def init : Cfg := St.NotOpen

/-- Structural status function `st_OBS` (own encoding of the W10 edges). -/
def step : Cfg → Ev → Option Cfg
  | St.NotOpen, Ev.«open» => some St.Open
  | St.Open,    Ev.refund => some St.Open
  | St.Open,    Ev.close  => some St.Closed
  | _,          _         => none

/-- Observation is the identity on statuses. -/
def observe (q : Cfg) : St := q

def R : CFR02B.Rep CFR02B.W10.Ev CFR02B.W10.St Cfg where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.W10
