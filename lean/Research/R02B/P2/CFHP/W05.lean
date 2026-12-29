import Research.R02B.P2.CF.W05
import Research.R02B.P2.CFHP.Framework

/-
R-CF history-aware profile of scenario W05 — rejection and bounded resubmission (CF-R02-B,
phase P2).

The core R-CF model `CFR02B.P2.CF.W05.model` (`q₀ = Draft`, `st_CF`, `hadm_CF`) is reused
unchanged; this module only adds the scenario's QH-c query and its M6 history witness. Every
answer is read off the configuration's trace, the rooted path produced by `step`; positions are
trace indices counted from 0.

W05's only history conjunct is `HAdm(h, resubmit) ⇔ #resubmit(h) < 2`. Its value is therefore
justified by the number of earlier resubmissions, reported as `CNT(resubmit, n)` together with
the positions `OCC(resubmit, i)` of those resubmissions. All other events carry no history
conjunct, so their witness is empty; a structural failure is reported by the framework as
`{STATUS(tgt t)}`.
-/

namespace CFR02B.P2.CFHP.W05

open CFR02B.W05
open CFR02B.HP
open CFR02B.P2.CF

/-- QH-c: the number of `resubmit` events on the trace, `#resubmit(h)`. -/
def resubmitCount (p : Path Ev St) : Nat :=
  Trace.countFrom p .resubmit 0

/-- Facts justifying the value of `hadm_CF t e` on the complete preceding trace `t`.

For `resubmit` the conjunct is the quota `#resubmit(h) < 2`: the witness is the exact count
`CNT(resubmit, n)` over the whole history, followed by `OCC(resubmit, i)` for each earlier
resubmission. Either establishes the verdict: `n < 2` (no or one occurrence) for ENABLED, and
`n ≥ 2` (two distinct occurrences) for DISABLED. Every other event has no history conjunct
(`HAdm` is `true`), so no fact is needed. -/
def witness (p : Path Ev St) : Ev → List (Fact Ev St)
  | .resubmit => Witness.count p .resubmit ++ Witness.occAll p .resubmit
  | _         => []

/-- The history-aware R-CF model of W05: the core model plus QH-c and the M6 witness. -/
def hmodel : HModel Ev St W05.QC where
  toModel := CF.W05.model
  queryC := resubmitCount
  witness := witness

/-- The history-aware profile of W05 over the R-CF configuration type `Config_CF = Root`. -/
def HPR : Profile Ev St CF.W05.Config W05.QC := hmodel.toProfile

end CFR02B.P2.CFHP.W05
