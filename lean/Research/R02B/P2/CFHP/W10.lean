import Research.R02B.P2.CF.W10
import Research.R02B.P2.CFHP.Framework

/-
W10 — Repeated action with quota: history-aware profile of R-CF (CF-R02-B, phase P2).

The core model (`q₀`, `st_CF`, `hadm_CF`) is the unchanged R-CF model of W10. This module adds
only the history-aware functions, all read off the configuration's trace (the rooted path):
- QH-a `events`: the labels of the path;
- QH-b `statuses`: `Stat(h)`, read off the path's vertices;
- QH-c: the number of `refund` edges on the path;
- M6 `explain`: verdict from `step`; for a structurally impossible event the witness is
  `{STATUS(tgt t)}`, otherwise the facts behind the history conjunct of that event.

The only history conjunct of W10 is the refund quota, `#refund(h) < 2`. Its witness is the
quota count `CNT(refund, n)` over the whole trace together with the counted occurrences
`OCC(refund, i)`; the count alone justifies either verdict (n < 2 enabled, n ≥ 2 disabled).
`open` and `close` carry no history conjunct, so they need no history facts.
-/

namespace CFR02B.P2.CFHP.W10

open CFR02B.W10
open CFR02B.P2.CF
open CFR02B.HP

/-- QH-c: the count of `refund` events on the trace, `#refund(h)`. -/
def refundCount (t : Path Ev St) : Nat := Trace.countFrom t .refund 0

/-- Facts justifying `hadm_CF t e` for an event that is structurally possible at `tgt t`.
For `refund`: `CNT(refund, #refund(h))` and `OCC(refund, i)` for every refund position `i`,
which establishes whether the quota of `CF.W10.refundQuota` refunds is already used up. -/
def witness (t : Path Ev St) : Ev → List (Fact Ev St)
  | .refund => Witness.count t .refund ++ Witness.occAll t .refund
  | .«open» => []
  | .close => []

/-- The history-aware scenario model: the unchanged R-CF model of W10 plus QH-c and M6. -/
def hmodel : HModel Ev St CFR02B.HP.W10.QC where
  toModel := CFR02B.P2.CF.W10.model
  queryC := refundCount
  witness := witness

/-- The history-aware profile of R-CF for W10 over `CF.W10.Config`; its `R` is `CF.W10.R`. -/
def HPR : CFR02B.HP.Profile CFR02B.W10.Ev CFR02B.W10.St CFR02B.P2.CF.W10.Config CFR02B.HP.W10.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.W10
