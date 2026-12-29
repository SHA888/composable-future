import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS, scenario W09 (authorization expiry, discrete time).

The observed status stays `Approved` after the authorization has expired, so expiry is carried
in memory: a saturating counter of `tick` events since the last `approve`, reset by `approve`.
The cap is 2 because the only threshold used by the history conjuncts is
`ticksSinceApprove(h) ≥ 2`, which the capped value decides exactly.
-/

namespace CFR02B.P2.LTS.W09

open CFR02B.W09

/-! ### Structural status function -/

/-- The model's encoding of the partial structural status function `st : Q × Σ ⇀ Q`. -/
def st : St → Ev → Option St
  | .Draft,    .submit  => some .Pending
  | .Pending,  .approve => some .Approved
  | .Approved, .approve => some .Approved
  | .Pending,  .tick    => some .Pending
  | .Approved, .tick    => some .Approved
  | .Approved, .release => some .Released
  | _,         _        => none

/-! ### Memory -/

/-- Expiry threshold: an approval expires after this many ticks. -/
def expiryTicks : Nat := 2

/-- Memory record. `sinceApprove` counts `tick` events after the last `approve`, saturating at
`expiryTicks`. Ticks before the first `approve` are counted too, but the counter is only consulted
in status `Approved`, which is reachable only through `approve`, which resets it; there its value
is therefore `min(ticksSinceApprove(h), expiryTicks)`. -/
structure Mem where
  sinceApprove : Counter expiryTicks := Counter.init
  deriving DecidableEq, Repr, Inhabited

/-- Initial memory: no ticks counted. -/
def Mem.init : Mem := {}

/-- Memory update on an admitted event: `approve` resets the counter, `tick` increments it. -/
def Mem.update (m : Mem) (e : Ev) : Mem :=
  { m with
    sinceApprove :=
      Counter.update (EvClass.just Ev.tick) (EvClass.just Ev.approve) m.sinceApprove e }

/-! ### Guard predicates -/

/-- `expired(h) ⇔ O(h) = Approved ∧ ticksSinceApprove(h) ≥ expiryTicks`. -/
def expired (q : St) (m : Mem) : Bool :=
  decide (q = .Approved) && !(m.sinceApprove.lt expiryTicks)

/-- History conjunct `HAdm`:
* `approve`: `O(h) = Pending ∨ expired(h)`;
* `release`: `¬expired(h)`;
* every other event: `true`. -/
def guard (q : St) (m : Mem) : Ev → Bool
  | .approve => decide (q = .Pending) || expired q m
  | .release => !(expired q m)
  | _        => true

/-! ### The machine and the harness interface -/

/-- The state-augmented LTS for W09. -/
def machine : Machine Ev St Mem where
  q₀ := .Draft
  m₀ := Mem.init
  st := st
  guard := guard
  upd := Mem.update

/-- Configuration type: observed status together with the memory record. -/
abbrev Cfg := Config St Mem

/-- Initial configuration `(Draft, Mem.init)`. -/
def init : Cfg := machine.init

/-- Step: structural edge, guard, memory update. -/
def step : Cfg → Ev → Option Cfg := machine.step

/-- Observation: the status component. -/
def obs : Cfg → St := observe

/-- R-LTS model of W09 for the shared harness. -/
def R : CFR02B.Rep CFR02B.W09.Ev CFR02B.W09.St Cfg := machine.toRep

end CFR02B.P2.LTS.W09
