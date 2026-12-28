import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS: scenario NC2 (negative control, irrelevant history).

NC2's history conjunct is `HAdm ≡ true`: comments make the history grow but never affect
admissibility. Validity therefore coincides with structural validity, so the memory record is
`Unit` and the model is the memoryless structural machine over the status function below.
-/

namespace CFR02B.P2.LTS.NC2

open CFR02B.NC2

/-- Structural status function `st : Q × Σ ⇀ Q` of NC2:
Draft –submit→ Pending; Pending –comment→ Pending; Approved –comment→ Approved;
Pending –approve→ Approved; Approved –release→ Released. Released has no outgoing edge. -/
def st : St → Ev → Option St
  | .Draft,    .submit  => some .Pending
  | .Pending,  .comment => some .Pending
  | .Pending,  .approve => some .Approved
  | .Approved, .comment => some .Approved
  | .Approved, .release => some .Released
  | _,         _        => none

/-- Memory record: empty, since no history fact is needed (`HAdm ≡ true`). -/
abbrev Mem := Unit

/-- The R-LTS machine for NC2: initial status Draft, trivially true guard, identity update. -/
def machine : Machine Ev St Mem :=
  Machine.structural .Draft st

/-- Configuration type `Q × M`. -/
abbrev Cfg := Config St Mem

/-- Initial configuration `(Draft, ())`. -/
def init : Cfg := machine.init

/-- Step: follow the structural edge (the guard is always true). -/
def step : Cfg → Ev → Option Cfg := machine.step

/-- Observation: the status component. -/
def obs : Cfg → St := observe

/-- The shared harness interface for NC2 in R-LTS. -/
def R : CFR02B.Rep Ev St Cfg where
  init := init
  step := step
  observe := obs

end CFR02B.P2.LTS.NC2
