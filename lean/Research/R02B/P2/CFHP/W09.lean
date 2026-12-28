import Research.R02B.P2.CF.W09
import Research.R02B.P2.CFHP.Framework

/-
R-CF history-aware profile of scenario W09 — authorization expiry in discrete time
(corpus W09, §7 M2, §8 M6). The core model (`st_CF`, `hadm_CF`, `Config = Root`) is reused
unchanged from `Research.R02B.P2.CF.W09`; this module adds only the QH-c query and the M6
witnesses. Every answer is read off the configuration's trace (the rooted path); positions are
trace indices from 0, ranges are half-open `[a, b)`.
-/

namespace CFR02B.P2.CFHP.W09

open CFR02B.W09
open CFR02B.P2.CF
open CFR02B.HP

/-! ## QH-c: ticks strictly between the two approve events -/

/-- QH-c of W09: the number of `tick` events strictly between the two `approve` events of the
trace. The query presupposes that the history contains exactly two approvals; when it does not
(fewer or more than two `approve` events) the answer is `none`. -/
def ticksBetweenApprovals (t : Path Ev St) : Option Nat :=
  match Trace.positions t [.approve] with
  | [i, j] => some (Trace.countIn t .tick (i + 1) j)
  | _ => none

/-! ## M6 witnesses -/

/-- Facts deciding `expired(h) ⇔ O(h) = Approved ∧ ticksSinceApprove(h) ≥ 2` on the trace:
the observed status, the most recent `approve` at position `i` (`LAST({approve}, i)`,
`OCC(approve, i)`), and the exact number of ticks after it (`CNT(tick, n, i+1, |h|)`). The
recency part is empty when `approve` is absent (then `expired` is false and Approved is
unreachable). -/
def expiryWitness (t : Path Ev St) : List (Fact Ev St) :=
  Witness.status t ++ Witness.afterLast t [.approve] (Witness.countFrom t .tick)

/-- Facts justifying the history conjunct `hadm_CF t e`, used by the framework only when
`e` is structurally possible at `tgt t`:
- `approve` (`O(h) = Pending ∨ expired(h)`): at Pending the status condition alone settles it;
  at Approved it is decided by `expired`, so the expiry witness is reported;
- `release` (`¬expired(h)`): the expiry witness;
- `submit`, `tick`: no history conjunct, so no facts. -/
def witness (t : Path Ev St) : Ev → List (Fact Ev St)
  | .approve => if t.tgt == .Pending then Witness.status t else expiryWitness t
  | .release => expiryWitness t
  | .submit | .tick => []

/-! ## The history-aware profile -/

/-- The W09 scenario with its history-aware extension, over the unchanged R-CF core model. -/
def hmodel : HModel Ev St HP.W09.QC where
  toModel := CF.W09.model
  queryC := ticksBetweenApprovals
  witness := witness

/-- The history-aware profile of R-CF for W09, over the configuration type `Config = Root` of
the R-CF model `CFR02B.P2.CF.W09.R`. -/
def HPR : CFR02B.HP.Profile CFR02B.W09.Ev CFR02B.W09.St CF.W09.Config CFR02B.HP.W09.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.W09
