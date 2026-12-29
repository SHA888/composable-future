import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS, scenario W12 (event-order dependency).

Configuration `(q, m)`: the observed status `q : W12.St` and a memory record `m : Mem` of
once-set flags. No event log is kept; the order dependence of `linkedAfterVerify` is captured
by a flag that is set only when a link event occurs while `verified` is already set.
-/

namespace CFR02B.P2.LTS.W12

open CFR02B.W12

/-! ### Structural status function -/

/-- The model's encoding of `st : Q × Σ ⇀ Q`:
Setup –verifyId/linkAccount/relink→ Setup; Setup –enableTransfers→ Live; Live has no edges. -/
def st : St → Ev → Option St
  | .Setup, .verifyId => some .Setup
  | .Setup, .linkAccount => some .Setup
  | .Setup, .relink => some .Setup
  | .Setup, .enableTransfers => some .Live
  | .Live, _ => none

/-! ### Event classes -/

/-- Link events: those that count as `h_j ∈ {linkAccount, relink}` in `linkedAfterVerify`. -/
def linkEvents : EvClass Ev :=
  EvClass.ofList [.linkAccount, .relink]

/-! ### Memory -/

/-- Memory record for W12.
* `verified`: `verifyId ∈ h`;
* `linked`: `linkAccount ∈ h`;
* `relinked`: `relink ∈ h`;
* `linkedAfterVerify`: `∃ i < j. h_i = verifyId ∧ h_j ∈ {linkAccount, relink}`. -/
structure Mem where
  verified : Flag := Flag.init
  linked : Flag := Flag.init
  relinked : Flag := Flag.init
  linkedAfterVerify : Flag := Flag.init
  deriving DecidableEq, Repr, Inhabited

/-- Initial memory: no event has occurred. -/
def m₀ : Mem := {}

/-- Memory update on an admitted event. `linkedAfterVerify` is set by a link event only if
`verifyId` occurred strictly earlier, i.e. using the flag value *before* this event. -/
def upd (m : Mem) (e : Ev) : Mem where
  verified := m.verified.update (EvClass.just .verifyId) e
  linked := m.linked.update (EvClass.just .linkAccount) e
  relinked := m.relinked.update (EvClass.just .relink) e
  linkedAfterVerify :=
    m.linkedAfterVerify.update (fun e' => m.verified.seen && linkEvents e') e

/-! ### Admissibility (history conjunct) -/

/-- `relink` is admissible once both `verifyId` and `linkAccount` occurred, but in the wrong
order (no link after verify), and `relink` has not yet occurred. -/
def canRelink (m : Mem) : Bool :=
  m.verified.seen && m.linked.seen && !m.linkedAfterVerify.seen && !m.relinked.seen

/-- The model's encoding of `HAdm(h, e)` in terms of the memory. -/
def guard (_ : St) (m : Mem) : Ev → Bool
  | .verifyId => !m.verified.seen
  | .linkAccount => !m.linked.seen
  | .relink => canRelink m
  | .enableTransfers => m.linkedAfterVerify.seen

/-! ### The machine and the harness interface -/

/-- The R-LTS machine for W12. -/
def machine : Machine Ev St Mem where
  q₀ := .Setup
  m₀ := m₀
  st := st
  guard := guard
  upd := upd

/-- Configuration type: `Q × M`. -/
abbrev Cfg := Config St Mem

/-- W12 in R-LTS, through the shared harness interface. -/
def R : CFR02B.Rep CFR02B.W12.Ev CFR02B.W12.St Cfg :=
  machine.toRep

end CFR02B.P2.LTS.W12
