import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B P2: scenario W02 (two independent approvers, 2-of-2, any order) in representation R-OBS.

R-OBS is the observation-only baseline: the configuration is the observed status itself, and the
step function is this representation's own encoding of the structural status function `st`.
Under the frozen structural-permissive fibre policy, every structurally possible event is
enabled; the history conjuncts (`approve_i ∉ h`, release requires both approvals) are not
representable in a status-only configuration and are therefore not enforced.
-/

namespace CFR02B.P2.OBS.W02

open CFR02B.W02

/-- R-OBS configuration: the observed status. -/
abbrev Config : Type := St

/-- Initial configuration: `q₀ = Draft`. -/
def init : Config := St.Draft

/-- R-OBS encoding of the structural status function `st : Q × Σ ⇀ Q` for W02.
Edges: Draft –submit→ Pending; Pending –approve1/approve2→ Pending;
Pending –reject→ Rejected; Pending –release→ Released. Rejected and Released are terminal. -/
def stOBS : St → Ev → Option St
  | .Draft,   .submit   => some .Pending
  | .Pending, .approve1 => some .Pending
  | .Pending, .approve2 => some .Pending
  | .Pending, .reject   => some .Rejected
  | .Pending, .release  => some .Released
  | _,        _         => none

/-- Step: structural permissive, `step(q, e) = st_OBS(q, e)`. -/
def step (q : Config) (e : Ev) : Option Config := stOBS q e

/-- Observation: `observe(q) = q`. -/
def observe (q : Config) : St := q

/-- W02 in representation R-OBS. -/
def R : CFR02B.Rep CFR02B.W02.Ev CFR02B.W02.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.W02
