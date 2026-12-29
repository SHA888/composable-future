import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS, scenario W04 (approval revocation and reauthorization).

The history conjunct depends only on `active(h) ⇔ last_{approve, revoke}(h) = approve`, so the
memory record holds a single last-of toggle, switched on by `approve` and off by `revoke`. The
toggle is bounded state: histories are unbounded, but the memory does not grow with them.
-/

namespace CFR02B.P2.LTS.W04

open CFR02B.W04

/-! ### Structural status function -/

/-- The model's encoding of the structural status function `st : Q × Σ ⇀ Q`:
Draft –submit→ Pending; Pending –approve/revoke→ Pending; Pending –release→ Released. -/
def st : St → Ev → Option St
  | .Draft,   .submit  => some .Pending
  | .Pending, .approve => some .Pending
  | .Pending, .revoke  => some .Pending
  | .Pending, .release => some .Released
  | _,        _        => none

/-! ### Memory -/

/-- Memory record: whether the most recent approval is still in force. -/
structure Mem where
  /-- `last_{approve, revoke}(h) = approve`; false when neither event has occurred. -/
  approval : Toggle := Toggle.init
  deriving DecidableEq, Repr, Inhabited

/-- Initial memory: no approval in force. -/
def Mem.init : Mem := {}

/-- Whether an approval is currently in force (`active(h)`). -/
def Mem.active (m : Mem) : Bool :=
  m.approval.active

/-- Memory update on an admitted event: `approve` switches the toggle on, `revoke` off. -/
def upd (m : Mem) (e : Ev) : Mem :=
  { m with approval := Toggle.update (EvClass.just .approve) (EvClass.just .revoke) m.approval e }

/-! ### Admissibility -/

/-- The history conjunct `HAdm`, decided from the memory:
`approve` requires ¬active, `revoke` and `release` require active, `submit` is unconstrained. -/
def guard (_ : St) (m : Mem) : Ev → Bool
  | .approve => !m.active
  | .revoke  => m.active
  | .release => m.active
  | .submit  => true

/-! ### Machine and harness interface -/

/-- The state-augmented LTS for W04. -/
def machine : Machine Ev St Mem where
  q₀ := .Draft
  m₀ := Mem.init
  st := st
  guard := guard
  upd := upd

/-- Configuration type: observed status together with the memory record. -/
abbrev Cfg := Config St Mem

/-- The R-LTS model of W04 for the shared harness. -/
def R : CFR02B.Rep CFR02B.W04.Ev CFR02B.W04.St Cfg :=
  machine.toRep

end CFR02B.P2.LTS.W04
