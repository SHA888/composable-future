import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS, scenario NC1 (negative control: status-determined ticket
lifecycle).

The history conjunct of NC1 is `true`, so validity coincides with structural validity. The
model therefore needs no memory: it is the memoryless machine `Machine.structural` over the
structural status function below, with `Mem = Unit`, the trivially true guard and the identity
update. A configuration is `(q, ())` and the observation is its status component.
-/

namespace CFR02B.P2.LTS.NC1

open CFR02B.NC1

/-- Initial status `q₀ = Draft`. -/
def q₀ : St := .Draft

/-- The structural status function `st : Q × Σ ⇀ Q` of NC1:
Draft –open→ New; New –start→ InProgress; InProgress –resolve→ Resolved;
Resolved –reopen→ InProgress; Resolved –close→ Closed. Closed has no outgoing edge. -/
def st : St → Ev → Option St
  | .Draft,      .«open»  => some .New
  | .New,        .start   => some .InProgress
  | .InProgress, .resolve => some .Resolved
  | .Resolved,   .reopen  => some .InProgress
  | .Resolved,   .close   => some .Closed
  | _,           _        => none

/-- The R-LTS machine: no memory and no guard beyond structure, since `HAdm ≡ true`. -/
def machine : Machine Ev St Unit :=
  Machine.structural q₀ st

/-- Configuration type `Q × Unit`. -/
abbrev Cfg : Type := Config St Unit

/-- Initial configuration `(Draft, ())`. -/
def init : Cfg := machine.init

/-- Step: follow the structural edge, if any. -/
def step : Cfg → Ev → Option Cfg := machine.step

/-- Observation: the status component. -/
def obs : Cfg → St := CFR02B.P2.LTS.observe

/-- The shared harness interface for NC1 in R-LTS. -/
def R : CFR02B.Rep CFR02B.NC1.Ev CFR02B.NC1.St Cfg := machine.toRep

end CFR02B.P2.LTS.NC1
