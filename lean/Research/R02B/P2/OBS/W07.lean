import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B P2: scenario W07 (delegated authorization) in representation R-OBS.

R-OBS is the observation-only baseline: the configuration is the observed status itself,
`step` is this module's own encoding of the structural status function `st`, and
`observe` is the identity. Under the frozen fibre policy (structural permissive) every
structurally possible event is enabled; the history conjuncts of W07 (`delegated(h)`)
are not representable in a status-only configuration and are therefore not enforced.
-/

namespace CFR02B.P2.OBS.W07

open CFR02B.W07

/-- R-OBS configuration: exactly the observed status `Q`. -/
abbrev Config := St

/-- Initial configuration: `q₀ = Draft`. -/
def init : Config := St.Draft

/-- Structural status function `st : Q × Σ ⇀ Q` of W07.
Draft –submit→ Pending; Pending –approveO/approveD→ Approved; Approved –release→ Released;
Draft and Pending have delegate/undelegate self-loops. Released is terminal. -/
def st : St → Ev → Option St
  | .Draft,    .submit     => some .Pending
  | .Draft,    .delegate   => some .Draft
  | .Draft,    .undelegate => some .Draft
  | .Pending,  .delegate   => some .Pending
  | .Pending,  .undelegate => some .Pending
  | .Pending,  .approveO   => some .Approved
  | .Pending,  .approveD   => some .Approved
  | .Approved, .release    => some .Released
  | _,         _           => none

/-- Step: structural permissive (RD-12), i.e. exactly `st`. -/
def step (q : Config) (e : Ev) : Option Config := st q e

/-- Observation: the configuration is the status. -/
def observe (q : Config) : St := q

def R : CFR02B.Rep CFR02B.W07.Ev CFR02B.W07.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.W07
