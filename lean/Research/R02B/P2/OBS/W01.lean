import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B P2: scenario W01 (sequential two-stage approval) in representation R-OBS.

R-OBS is the observation-only baseline: the configuration is the observed status itself.
Under the frozen fibre policy (structural permissive), each status enables exactly the
structurally possible events, read off the status diagram. The history conjuncts of W01
(order and presence of approveM / approveF) are not expressible over the status alone, so
this representation deliberately admits every structural edge.
-/

namespace CFR02B.P2.OBS.W01

open CFR02B.W01

/-- R-OBS configuration: the observed status. -/
abbrev Config := St

/-- Initial configuration: `q₀ = Draft`. -/
def init : Config := St.Draft

/-- R-OBS encoding of the structural status function `st : Q × Σ ⇀ Q` of W01.
Edges: Draft –submit→ Pending; Pending –approveM→ Pending; Pending –approveF→ Pending;
Pending –reject→ Rejected; Pending –release→ Released. Rejected and Released are terminal. -/
def st : St → Ev → Option St
  | .Draft,   .submit   => some .Pending
  | .Pending, .approveM => some .Pending
  | .Pending, .approveF => some .Pending
  | .Pending, .reject   => some .Rejected
  | .Pending, .release  => some .Released
  | _,        _         => none

/-- Step: admissibility is purely structural (frozen fibre policy: structural permissive). -/
def step (q : Config) (e : Ev) : Option Config :=
  st q e

/-- Observation: the configuration is the status. -/
def observe (q : Config) : St := q

/-- W01 in R-OBS. -/
def R : CFR02B.Rep CFR02B.W01.Ev CFR02B.W01.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.W01
