import Research.R02B.P2.CF.W12
import Research.R02B.P2.CFHP.Framework

/-
R-CF history-aware profile of scenario W12 (event-order dependency), CF-R02-B phase P2.
The core model (`st_CF`, `hadm_CF`, `Config`) is reused unchanged from `Research.R02B.P2.CF.W12`.
Every answer is read off the configuration's trace (the rooted path); positions are trace
indices, counted from 0.
-/

namespace CFR02B.P2.CFHP.W12

open CFR02B.W12
open CFR02B.P2.CF
open CFR02B.HP

/-- The linking events `{linkAccount, relink}`. -/
def linkEvents : List Ev := [.linkAccount, .relink]

/-- The earliest linking event at a position `≥ a`, with its position. -/
def firstLinkFrom (p : Path Ev St) (a : Nat) : Option (Ev × Nat) :=
  (Trace.indexed p).find? fun (e, j) => a ≤ j && e ∈ linkEvents

/-- QH-c: did `linkAccount` occur before the first `verifyId`? Following the absence
convention (corpus §1.4), a comparison with `first_{verifyId}(h) = ⊥` is false, so the answer
is `false` when `verifyId` does not occur. -/
def linkBeforeFirstVerify (p : Path Ev St) : Bool :=
  match Trace.firstAt p [.verifyId] with
  | some (_, i) => (Trace.positions p [.linkAccount]).any (· < i)
  | none => false

/-- Facts deciding `linkedAfterVerify(h)` (`∃ i < j. h_i = verifyId ∧ h_j ∈ {linkAccount,
relink}`), true of the trace either way:
- if it holds: `{FIRST({verifyId}, i), OCC(verifyId, i), OCC(x, j)}` with the first linking
  event `x` after `i`;
- if `verifyId` occurs but it fails: `{FIRST({verifyId}, i), OCC(verifyId, i),
  ABS({linkAccount, relink}, i+1, |h|)}`;
- if `verifyId` does not occur: `{ABS({verifyId})}`. -/
def linkedAfterVerifyWitness (p : Path Ev St) : List (Fact Ev St) :=
  match Trace.firstAt p [.verifyId] with
  | none => Witness.absent p [.verifyId]
  | some _ =>
    Witness.afterFirst p [.verifyId] fun a =>
      match firstLinkFrom p a with
      | some (x, j) => [.OCC x j]
      | none => Witness.absentFrom p linkEvents a

/-- Facts deciding the presence conjunct `e ∈ h`: the first occurrence if present,
`ABS({e})` otherwise. -/
def presenceWitness (p : Path Ev St) (e : Ev) : List (Fact Ev St) :=
  match Trace.firstAt p [e] with
  | some _ => Witness.occFirst p [e]
  | none => Witness.absent p [e]

/-- Facts deciding the absence conjunct `e ∉ h`: `ABS({e})` if absent; otherwise the
occurrence of `e` and its count. -/
def absenceWitness (p : Path Ev St) (e : Ev) : List (Fact Ev St) :=
  match Trace.firstAt p [e] with
  | some _ => Witness.occFirst p [e] ++ Witness.count p e
  | none => Witness.absent p [e]

/-- `witness t e`: facts justifying the value of `hadm_CF t e`, per conjunct of W12's `HAdm`.
For `relink` all four conjuncts are witnessed, so the failing ones (when disabled) or all of
them (when enabled) are established. -/
def witness (p : Path Ev St) : Ev → List (Fact Ev St)
  | .verifyId => absenceWitness p .verifyId
  | .linkAccount => absenceWitness p .linkAccount
  | .relink =>
    presenceWitness p .verifyId ++ presenceWitness p .linkAccount ++
      linkedAfterVerifyWitness p ++ absenceWitness p .relink
  | .enableTransfers => linkedAfterVerifyWitness p

/-- The history-aware R-CF scenario model: the core W12 model plus QH-c and the witnesses. -/
def hmodel : HModel Ev St HP.W12.QC :=
  { CF.W12.model with
    queryC := linkBeforeFirstVerify
    witness := witness }

/-- The history-aware profile over the R-CF configuration `CF.W12.Config`. -/
def HPR : CFR02B.HP.Profile CFR02B.W12.Ev CFR02B.W12.St CF.W12.Config CFR02B.HP.W12.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.W12
