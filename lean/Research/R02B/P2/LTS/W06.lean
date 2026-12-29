import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS, scenario W06 (step-up authentication).

Memory: a single last-of toggle `elevated` tracking `elevated(h)`, i.e. whether, within the
current session (the suffix after the last `login`), the most recent event among
`{stepup, transfer}` is `stepup`. It is switched on by `stepup` and switched off by `transfer`
(the elevation is consumed by use) and by `login` (a new session starts unelevated). Before any
`login` it is off, matching `elevated(h) = false` when `login ∉ h`.

Guards: `stepup` requires `¬elevated`, `transfer` requires `elevated`; every other event is
constrained by structure only.
-/

namespace CFR02B.P2.LTS.W06

open CFR02B.W06

/-- The model's encoding of the structural status function `st : Q × Σ ⇀ Q`. -/
def st : St → Ev → Option St
  | .LoggedOut, .login => some .Active
  | .Active, .logout => some .LoggedOut
  | .Active, .stepup => some .Active
  | .Active, .view => some .Active
  | .Active, .transfer => some .Active
  | _, _ => none

/-- Memory record: the session-scoped elevation toggle. -/
structure Mem where
  elevated : Toggle := Toggle.init
  deriving DecidableEq, Repr, Inhabited

/-- Events that grant elevation. -/
def grantsElevation : EvClass Ev := EvClass.just .stepup

/-- Events that clear elevation: consumption by `transfer`, reset by a new `login`. -/
def clearsElevation : EvClass Ev := EvClass.ofList [.transfer, .login]

/-- Memory update on an admitted event. -/
def upd (m : Mem) (e : Ev) : Mem :=
  { m with elevated := m.elevated.update grantsElevation clearsElevation e }

/-- Whether the current session is elevated. -/
def isElevated (m : Mem) : Bool :=
  m.elevated.active

/-- History admissibility beyond structure: `stepup` needs ¬elevated, `transfer` needs elevated. -/
def guard (_ : St) (m : Mem) : Ev → Bool
  | .stepup => !isElevated m
  | .transfer => isElevated m
  | _ => true

/-- The R-LTS machine for W06. -/
def machine : Machine Ev St Mem where
  q₀ := .LoggedOut
  m₀ := {}
  st := st
  guard := guard
  upd := upd

/-- Configuration type: observed status × memory. -/
abbrev Cfg := Config St Mem

/-- Initial configuration. -/
def init : Cfg := machine.init

/-- Step function. -/
def step : Cfg → Ev → Option Cfg := machine.step

/-- Observation (`fst`). -/
def obs : Cfg → St := observe

/-- The shared harness interface for W06 in R-LTS. -/
def R : CFR02B.Rep CFR02B.W06.Ev CFR02B.W06.St Cfg where
  init := init
  step := step
  observe := obs

end CFR02B.P2.LTS.W06
