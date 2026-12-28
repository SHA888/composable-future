import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS, scenario W05 (rejection and bounded resubmission).

Configuration `(q, m)`: the observed status and a memory record holding a saturating counter of
`resubmit` events. The only history conjunct is `HAdm(h, resubmit) ⇔ #resubmit(h) < 2`, which
the counter (capped at 2) decides exactly.
-/

namespace CFR02B.P2.LTS.W05

open CFR02B.W05

/-- The resubmission bound: at most this many `resubmit` events are admitted. -/
def maxResubmits : Nat := 2

/-- Structural status function `st : Q × Σ ⇀ Q` of W05. -/
def st : St → Ev → Option St
  | .Draft,    .submit   => some .Pending
  | .Pending,  .approve  => some .Approved
  | .Pending,  .reject   => some .Rejected
  | .Rejected, .resubmit => some .Pending
  | .Approved, .release  => some .Released
  | _,         _         => none

/-- Memory record: number of `resubmit` events so far, saturating at the bound. -/
structure Mem where
  resubmits : Counter maxResubmits := Counter.init
  deriving DecidableEq, Repr, Inhabited

/-- Initial memory: no resubmission yet. -/
def Mem.init : Mem := {}

/-- Memory update on an admitted event: count `resubmit`. -/
def upd (m : Mem) (e : Ev) : Mem :=
  { m with resubmits := Counter.update (EvClass.just Ev.resubmit) EvClass.empty m.resubmits e }

/-- History conjunct: `resubmit` is admitted only while `#resubmit(h) < 2`; other events are
unconstrained beyond structure. -/
def guard (_ : St) (m : Mem) : Ev → Bool
  | .resubmit => m.resubmits.lt maxResubmits
  | _         => true

/-- The W05 state-augmented LTS. -/
def machine : Machine Ev St Mem where
  q₀ := .Draft
  m₀ := Mem.init
  st := st
  guard := guard
  upd := upd

/-- Configuration type of the W05 R-LTS model. -/
abbrev Cfg := Config St Mem

/-- The W05 model in the shared harness interface. -/
def R : CFR02B.Rep CFR02B.W05.Ev CFR02B.W05.St Cfg :=
  machine.toRep

end CFR02B.P2.LTS.W05
