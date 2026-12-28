import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS: scenario W01 (sequential two-stage approval).

The status follows the structural graph Draft –submit→ Pending, Pending –approveM/approveF→
Pending, Pending –reject→ Rejected, Pending –release→ Released. Admissibility beyond structure
depends on the presence and order of the two approvals; it is tracked by a memory record of two
once-set flags (has `approveM` occurred, has `approveF` occurred).
-/

namespace CFR02B.P2.LTS.W01

open CFR02B.W01

/-! ### Structural status function -/

/-- The model's encoding of the partial structural status function `st : Q × Σ ⇀ Q`. -/
def st : St → Ev → Option St
  | .Draft,   .submit   => some .Pending
  | .Pending, .approveM => some .Pending
  | .Pending, .approveF => some .Pending
  | .Pending, .reject   => some .Rejected
  | .Pending, .release  => some .Released
  | _,        _         => none

/-! ### Memory -/

/-- Memory record: which of the two approvals have already occurred. -/
structure Mem where
  /-- `approveM ∈ h`. -/
  approvedM : Flag := Flag.init
  /-- `approveF ∈ h`. -/
  approvedF : Flag := Flag.init
  deriving DecidableEq, Repr, Inhabited

/-- Initial memory: no approval has occurred. -/
def Mem.init : Mem := {}

/-- Memory update on an admitted event: set the flag of the approval that occurred. -/
def Mem.upd (m : Mem) (e : Ev) : Mem where
  approvedM := m.approvedM.update (EvClass.just .approveM) e
  approvedF := m.approvedF.update (EvClass.just .approveF) e

/-! ### Guard predicates -/

/-- `approveM` is admissible only once: `approveM ∉ h`. -/
def canApproveM (m : Mem) : Bool :=
  !m.approvedM.seen

/-- `approveF` requires a prior `approveM` and is admissible only once:
`approveM ∈ h ∧ approveF ∉ h`. -/
def canApproveF (m : Mem) : Bool :=
  m.approvedM.seen && !m.approvedF.seen

/-- `release` requires both approvals: `approveM ∈ h ∧ approveF ∈ h`. -/
def canRelease (m : Mem) : Bool :=
  m.approvedM.seen && m.approvedF.seen

/-- Admissibility beyond structure (`HAdm`); `true` for events with no stated conjunct. -/
def guard (_ : St) (m : Mem) : Ev → Bool
  | .approveM => canApproveM m
  | .approveF => canApproveF m
  | .release  => canRelease m
  | .submit   => true
  | .reject   => true

/-! ### The machine and the harness interface -/

/-- The state-augmented LTS for W01. -/
def machine : Machine Ev St Mem where
  q₀ := .Draft
  m₀ := Mem.init
  st := st
  guard := guard
  upd := Mem.upd

/-- R-LTS configuration for W01: status together with the approval memory. -/
abbrev Cfg := LTS.Config St Mem

/-- Initial configuration `(Draft, no approvals)`. -/
def init : Cfg := machine.init

/-- One step of the W01 machine. -/
def step : Cfg → Ev → Option Cfg := machine.step

/-- Observation: the status component. -/
def observe : Cfg → St := LTS.observe

/-- The shared harness interface for W01 in R-LTS. -/
def R : CFR02B.Rep Ev St Cfg where
  init := init
  step := step
  observe := observe

end CFR02B.P2.LTS.W01
