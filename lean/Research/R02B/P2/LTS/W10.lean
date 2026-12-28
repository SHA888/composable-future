import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS, scenario W10 (repeated action with quota).

Structure: NotOpen –open→ Open; Open –refund→ Open; Open –close→ Closed.
History conjunct: `refund` is admissible only while `#refund(h) < 2`.

The memory record holds a single saturating counter of `refund` events with cap 2, which
decides the guard `#refund(h) < 2` exactly.
-/

namespace CFR02B.P2.LTS.W10

open CFR02B.W10

/-- The refund quota: at most this many refunds may occur in a history. -/
def refundQuota : Nat := 2

/-- Structural status function `st : Q × Σ ⇀ Q` of W10. -/
def st : St → Ev → Option St
  | .NotOpen, .«open» => some .Open
  | .Open, .refund => some .Open
  | .Open, .close => some .Closed
  | _, _ => none

/-- Memory record: the number of refunds so far, capped at the quota. -/
structure Mem where
  refunds : Counter refundQuota := Counter.init
  deriving DecidableEq, Repr

/-- Initial memory: no refunds yet. -/
def Mem.init : Mem := {}

/-- Memory update: count `refund` events. -/
def Mem.update (m : Mem) (e : Ev) : Mem :=
  { m with refunds := Counter.update (EvClass.just Ev.refund) EvClass.empty m.refunds e }

/-- Guard (history conjunct): a `refund` requires that fewer than `refundQuota` refunds have
occurred; every other event is unconstrained beyond structure. -/
def guard (_ : St) (m : Mem) : Ev → Bool
  | .refund => m.refunds.lt refundQuota
  | _ => true

/-- The W10 state-augmented LTS. -/
def machine : Machine Ev St Mem where
  q₀ := .NotOpen
  m₀ := Mem.init
  st := st
  guard := guard
  upd := Mem.update

/-- The R-LTS configuration type for W10. -/
abbrev Cfg := Config St Mem

/-- W10 in the shared harness interface. -/
def R : CFR02B.Rep CFR02B.W10.Ev CFR02B.W10.St Cfg :=
  machine.toRep

end CFR02B.P2.LTS.W10
