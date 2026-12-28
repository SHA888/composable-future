import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B P2: scenario NC2 (negative control, irrelevant comment history) in representation
R-OBS (observation-only baseline). `Config = Q`, `init = q₀`, `step = st_OBS`, `observe = id`.
Frozen fibre policy: structural permissive (every structurally possible event is enabled).
-/

namespace CFR02B.P2.OBS.NC2

open CFR02B.NC2

/-- R-OBS configuration: the observed status itself. -/
abbrev Cfg := St

/-- Initial configuration `q₀ = Draft`. -/
def init : Cfg := St.Draft

/-- Structural status function `st_OBS` for NC2 (the five structural edges). -/
def step : Cfg → Ev → Option Cfg
  | St.Draft,    Ev.submit  => some St.Pending
  | St.Pending,  Ev.comment => some St.Pending
  | St.Approved, Ev.comment => some St.Approved
  | St.Pending,  Ev.approve => some St.Approved
  | St.Approved, Ev.release => some St.Released
  | _,           _          => none

/-- Observation is the identity. -/
def observe (q : Cfg) : St := q

def R : CFR02B.Rep CFR02B.NC2.Ev CFR02B.NC2.St Cfg where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.NC2
