import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B P2: scenario W03 (separation of duties) in representation R-OBS.

R-OBS is the observation-only baseline (design §7.3): the configuration is the observed status
itself, `step` is this representation's own encoding of the structural status function `st`,
and `observe` is the identity. Under the frozen fibre policy RD-12 (structural permissive) every
structurally possible event is enabled, so the history conjunct of W03 (`approveX` requires
X ≠ submitter) is deliberately not encoded: the status `Pending` does not record who submitted.
-/

namespace CFR02B.P2.OBS.W03

open CFR02B.W03

/-- Configuration of R-OBS: the observed status only. -/
abbrev Config := St

/-- Initial configuration: `q₀ = Draft`. -/
def init : Config := St.Draft

/-- Structural status function `st_OBS : Q × Σ ⇀ Q` of W03, read off the status diagram:
Draft –submitX→ Pending; Pending –approveX→ Approved; Approved –release→ Released.
Released is terminal. -/
def stOBS : St → Ev → Option St
  | .Draft,    .submitP1  => some .Pending
  | .Draft,    .submitP2  => some .Pending
  | .Pending,  .approveP1 => some .Approved
  | .Pending,  .approveP2 => some .Approved
  | .Approved, .release   => some .Released
  | _,         _          => none

/-- Step: structural permissive (RD-12), i.e. exactly `st_OBS`. -/
def step (q : Config) (e : Ev) : Option Config := stOBS q e

/-- Observation: the configuration is the status. -/
def observe (q : Config) : St := q

/-- R-OBS for W03 as a harness representation. -/
def R : CFR02B.Rep CFR02B.W03.Ev CFR02B.W03.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.OBS.W03
