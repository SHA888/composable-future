import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B P2: scenario W12 (event-order dependency) in representation R-OBS.

R-OBS is the observation-only baseline: the configuration is the observed status itself,
and `step` is this representation's own encoding of the structural status function `st`.
Under the frozen fibre policy (structural permissive), every structurally possible event is
enabled; the history conjuncts of W12 are not (and cannot be) consulted.
-/

namespace CFR02B.P2.OBS.W12

open CFR02B.W12

/-- R-OBS configuration: the observed status. -/
abbrev Config : Type := St

/-- Initial configuration: `q₀ = Setup`. -/
def init : Config := St.Setup

/-- Structural status function of W12:
Setup –verifyId/linkAccount/relink→ Setup; Setup –enableTransfers→ Live.
Live is terminal (no outgoing edge). -/
def stOBS : St → Ev → Option St
  | St.Setup, Ev.verifyId        => some St.Setup
  | St.Setup, Ev.linkAccount     => some St.Setup
  | St.Setup, Ev.relink          => some St.Setup
  | St.Setup, Ev.enableTransfers => some St.Live
  | St.Live,  _                  => none

/-- Step: follow the structural edge, if any (structural permissive policy). -/
def step (q : Config) (e : Ev) : Option Config :=
  stOBS q e

/-- Observation: the configuration is the status. -/
def observe (q : Config) : St := q

/-- W12 in R-OBS. -/
def R : CFR02B.Rep Ev St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.W12
