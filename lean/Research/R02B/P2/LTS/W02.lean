import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS, scenario W02 (two independent approvers, 2-of-2, any order).

Structure: Draft –submit→ Pending; Pending –approve1/approve2→ Pending; Pending –reject→ Rejected;
Pending –release→ Released.
History conjunct:
* `approve_i` requires `approve_i ∉ h`;
* `release` requires `approve1 ∈ h ∧ approve2 ∈ h`.

Memory: one once-set flag per approver, recording `approve_i ∈ h`. No order information is kept,
since the history conjunct is order-insensitive.
-/

namespace CFR02B.P2.LTS.W02

open CFR02B.W02

/-- Structural status function `st : Q × Σ ⇀ Q` of W02. -/
def st : St → Ev → Option St
  | .Draft, .submit => some .Pending
  | .Pending, .approve1 => some .Pending
  | .Pending, .approve2 => some .Pending
  | .Pending, .reject => some .Rejected
  | .Pending, .release => some .Released
  | _, _ => none

/-- Memory record: whether each approver has approved (`approve_i ∈ h`). -/
structure Mem where
  approved1 : Flag := Flag.init
  approved2 : Flag := Flag.init
  deriving DecidableEq, Repr, Inhabited

/-- Initial memory: no approvals yet. -/
def Mem.init : Mem := {}

/-- Memory update on an admitted event: set the flag of the approver that approved. -/
def Mem.update (m : Mem) (e : Ev) : Mem :=
  { approved1 := m.approved1.update (EvClass.just Ev.approve1) e
    approved2 := m.approved2.update (EvClass.just Ev.approve2) e }

/-- Both approvers have approved (`approve1 ∈ h ∧ approve2 ∈ h`). -/
def Mem.bothApproved (m : Mem) : Bool :=
  m.approved1.seen && m.approved2.seen

/-- History conjunct: each approver approves at most once; release needs both approvals. -/
def guard (_ : St) (m : Mem) : Ev → Bool
  | .approve1 => !m.approved1.seen
  | .approve2 => !m.approved2.seen
  | .release => m.bothApproved
  | .submit => true
  | .reject => true

/-- The R-LTS machine for W02. -/
def machine : Machine Ev St Mem where
  q₀ := .Draft
  m₀ := Mem.init
  st := st
  guard := guard
  upd := Mem.update

/-- R-LTS configuration type for W02: status together with the approval memory. -/
abbrev Cfg := Config St Mem

/-- The harness interface for W02 in R-LTS. -/
def R : CFR02B.Rep Ev St Cfg := machine.toRep

end CFR02B.P2.LTS.W02
