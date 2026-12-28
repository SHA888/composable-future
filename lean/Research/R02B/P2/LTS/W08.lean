import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS: scenario W08 (conditional escalation on a hidden attribute).

The hidden attribute "high" is fixed at submission (`high(h) ⇔ submitHigh ∈ h`) and is not
visible in the observed status. The memory record therefore holds two once-set flags:
* `high`      — `submitHigh ∈ h`;
* `escalated` — `escalate ∈ h`.

History conjuncts:
* `escalate`: `high(h) ∧ escalate ∉ h`;
* `approve` : `¬high(h) ∨ escalate ∈ h`;
* every other event: `true`.
-/

namespace CFR02B.P2.LTS.W08

open CFR02B.W08

/-! ### Structural status function -/

/-- The model's encoding of the partial structural status function `st : Q × Σ ⇀ Q`. -/
def st : St → Ev → Option St
  | .Draft,    .submitLow  => some .Pending
  | .Draft,    .submitHigh => some .Pending
  | .Pending,  .escalate   => some .Pending
  | .Pending,  .approve    => some .Approved
  | .Approved, .release    => some .Released
  | _,         _           => none

/-! ### Memory record -/

/-- Memory: the hidden submission attribute and whether escalation has happened. -/
structure Mem where
  /-- `submitHigh ∈ h`. -/
  high : Flag := Flag.init
  /-- `escalate ∈ h`. -/
  escalated : Flag := Flag.init
  deriving DecidableEq, Repr, Inhabited

/-- Initial memory: nothing submitted, nothing escalated. -/
def Mem.init : Mem := {}

/-- Memory update on an admitted event. -/
def Mem.update (m : Mem) (e : Ev) : Mem where
  high := m.high.update (EvClass.just Ev.submitHigh) e
  escalated := m.escalated.update (EvClass.just Ev.escalate) e

/-! ### Guards -/

/-- `escalate` is admissible only for a high submission that has not been escalated yet. -/
def canEscalate (m : Mem) : Bool :=
  m.high.seen && !m.escalated.seen

/-- `approve` is admissible for a low submission, or for a high one after escalation. -/
def canApprove (m : Mem) : Bool :=
  !m.high.seen || m.escalated.seen

/-- History conjunct `HAdm`, decided from the memory record. -/
def guard (_q : St) (m : Mem) : Ev → Bool
  | .escalate => canEscalate m
  | .approve  => canApprove m
  | _         => true

/-! ### Machine and harness interface -/

/-- The R-LTS machine for W08. -/
def machine : Machine Ev St Mem where
  q₀ := .Draft
  m₀ := Mem.init
  st := st
  guard := guard
  upd := Mem.update

/-- Configuration type: `Q × M`. -/
abbrev Cfg := Config St Mem

/-- Initial configuration. -/
def init : Cfg := machine.init

/-- Step function. -/
def step : Cfg → Ev → Option Cfg := machine.step

/-- Observation (`fst`). -/
def obs : Cfg → St := observe

/-- The shared harness interface for W08 in R-LTS. -/
def R : CFR02B.Rep Ev St Cfg := machine.toRep

end CFR02B.P2.LTS.W08
