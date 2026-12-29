import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B P2: scenario W04 (approval revocation and reauthorization) in representation R-OBS
(observation-only baseline, design §7.3).

The configuration is the observed status alone (`Config = Q`). Under the frozen fibre policy
(RD-12, structural permissive) a step is admissible exactly when the structural status function
`st_OBS` is defined; the history conjunct `HAdm` (recency of the last approval) is not, and
cannot be, consulted, since no history is retained.
-/

namespace CFR02B.P2.OBS.W04

open CFR02B.W04

/-- R-OBS configuration: the observed status itself. -/
abbrev Config := St

/-- Initial configuration: `q₀ = Draft`. -/
def init : Config := St.Draft

/-- R-OBS's own encoding of the structural status function `st : Q × Σ ⇀ Q` for W04:
Draft –submit→ Pending; Pending –approve/revoke→ Pending; Pending –release→ Released.
Released is terminal. -/
def stOBS : St → Ev → Option St
  | .Draft,   .submit  => some .Pending
  | .Pending, .approve => some .Pending
  | .Pending, .revoke  => some .Pending
  | .Pending, .release => some .Released
  | _,        _        => none

/-- Step: structural permissive, `step(q, e) = st_OBS(q, e)`. -/
def step (q : Config) (e : Ev) : Option Config :=
  stOBS q e

/-- Observation: the configuration is the status. -/
def observe (q : Config) : St := q

/-- R-OBS for W04 as a harness representation. -/
def R : CFR02B.Rep CFR02B.W04.Ev CFR02B.W04.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.W04
