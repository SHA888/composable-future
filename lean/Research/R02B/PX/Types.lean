import Mathlib.Data.Set.Defs

/-
CF-R02-B PX practice scenario (corpus v1.2 §10): event and status types only. Plays the role of
`Scenarios.lean` for PX: shared types that both practice models may import. Contains no property
statements. CALIBRATION ONLY: excluded from every confirmatory and comparative measure.
-/

namespace CFR02B.PX

inductive Ev | borrow | renew | «return»
  deriving DecidableEq, Repr
inductive St | Available | OnLoan
  deriving DecidableEq, Repr

end CFR02B.PX
