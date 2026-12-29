import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS, scenario W11: break-glass override with
review-before-re-override.

Configuration `(q, m)`: `q` is the observed status (`Normal` / `Emergency`); `m` is a memory
record with
* `granted` — once-set flag, whether `grant` has occurred (`granted(h) ⇔ grant ∈ h`);
* `overrides` — counter of `override` events, saturating at 2 (exact for the guard
  `#override(h) < 2`).

History conjuncts, as guards over `(q, m)`:
* `grant`    : ¬granted(h)
* `access`   : granted(h) ∨ obs(h) = Emergency
* `override` : #override(h) < 2
* `review`   : true

Review-before-re-override (W11-S3) is not a guard: it follows from the structure, since
`override` leaves `Normal` only towards `Emergency`, and `Emergency` returns to `Normal` only via
`review`.
-/

namespace CFR02B.P2.LTS.W11

open CFR02B.W11

/-- Lifetime limit on break-glass overrides. -/
def overrideLimit : Nat := 2

/-- Structural status function `st : Q × Σ ⇀ Q` of W11. -/
def st : St → Ev → Option St
  | .Normal,    .override => some .Emergency
  | .Emergency, .review   => some .Normal
  | .Normal,    .grant    => some .Normal
  | .Normal,    .access   => some .Normal
  | .Emergency, .access   => some .Emergency
  | _,          _         => none

/-- Memory record: the history facts the guards depend on. -/
structure Mem where
  granted : Flag := Flag.init
  overrides : Counter overrideLimit := Counter.init
  deriving DecidableEq, Repr

/-- Initial memory: nothing granted, no override yet. -/
def m₀ : Mem := {}

/-- Memory update on an admitted event. -/
def upd (m : Mem) (e : Ev) : Mem :=
  { granted := m.granted.update (EvClass.just Ev.grant) e
    overrides := m.overrides.update (EvClass.just Ev.override) EvClass.empty e }

/-- Admissibility beyond structure (the history conjunct `HAdm`). -/
def guard (q : St) (m : Mem) (e : Ev) : Bool :=
  match e with
  | .grant    => !m.granted.seen
  | .access   => m.granted.seen || decide (q = .Emergency)
  | .override => m.overrides.lt overrideLimit
  | .review   => true

/-- The R-LTS machine for W11. -/
def machine : Machine Ev St Mem where
  q₀ := .Normal
  m₀ := m₀
  st := st
  guard := guard
  upd := upd

/-- Configuration type: status together with memory. -/
abbrev Cfg := Config St Mem

/-- Initial configuration. -/
def init : Cfg := machine.init

/-- Step function. -/
def step : Cfg → Ev → Option Cfg := machine.step

/-- Observation (`fst`). -/
def obs : Cfg → St := observe

/-- W11 in the shared harness interface. -/
def R : CFR02B.Rep CFR02B.W11.Ev CFR02B.W11.St Cfg where
  init := init
  step := step
  observe := obs

end CFR02B.P2.LTS.W11
