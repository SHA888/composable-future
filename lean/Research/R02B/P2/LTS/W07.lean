import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS: scenario W07 (delegated authorization).

The observed status is the request status; the authorization fact `delegated(h)`, i.e.
`last_{delegate, undelegate}(h) = delegate`, is not visible in it and is carried in the memory
record as a last-of toggle (on: `delegate`, off: `undelegate`; inactive initially).
-/

namespace CFR02B.P2.LTS.W07

open CFR02B.W07

/-- Memory record: the delegation toggle, active iff the most recent delegation event was
`delegate` (false when neither `delegate` nor `undelegate` has occurred). -/
structure Mem where
  delegation : Toggle := Toggle.init
  deriving DecidableEq, Repr

/-- Initial memory: no delegation in force. -/
def Mem.init : Mem := {}

/-- Whether a delegation is currently in force. -/
def Mem.delegated (m : Mem) : Bool :=
  m.delegation.active

/-- Events that switch the delegation on. -/
def delegateClass : EvClass Ev := EvClass.just Ev.delegate

/-- Events that switch the delegation off. -/
def undelegateClass : EvClass Ev := EvClass.just Ev.undelegate

/-- Memory update on an admitted event: only the delegation toggle changes. -/
def upd (m : Mem) (e : Ev) : Mem :=
  { m with delegation := Toggle.update delegateClass undelegateClass m.delegation e }

/-- Structural status function `st : Q × Σ ⇀ Q` of W07. -/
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

/-- History conjunct of W07, decided from memory:
`delegate` needs ¬delegated, `undelegate` and `approveD` need delegated; all other events are
unconstrained. -/
def guard (_q : St) (m : Mem) : Ev → Bool
  | .delegate   => !m.delegated
  | .undelegate => m.delegated
  | .approveD   => m.delegated
  | _           => true

/-- The R-LTS machine for W07. -/
def machine : Machine Ev St Mem where
  q₀ := .Draft
  m₀ := Mem.init
  st := st
  guard := guard
  upd := upd

/-- Configuration type of the W07 model: `Q × M`. -/
abbrev Cfg := Config St Mem

/-- Initial configuration `(Draft, no delegation)`. -/
def init : Cfg := machine.init

/-- Step function of the W07 model. -/
def step : Cfg → Ev → Option Cfg := machine.step

/-- Observation: the request status. -/
def observe : Cfg → St := CFR02B.P2.LTS.observe

/-- The W07 model in the shared harness interface. -/
def R : CFR02B.Rep CFR02B.W07.Ev CFR02B.W07.St Cfg := machine.toRep

end CFR02B.P2.LTS.W07
