import Research.R02B.P2.CF.W11
import Research.R02B.P2.CFHP.Framework

/-
W11 — Break-glass override with review-before-re-override: history-aware profile in R-CF
(CF-R02-B, phase P2; corpus §7 M2 queries, §8 M6 explanations).

The core model `CFR02B.P2.CF.W11.model` (`q₀`, `st_CF`, `hadm_CF`) is reused unchanged; this
module only adds the scenario's QH-c query and its M6 witnesses, both read off the rooted path
`t` held by the configuration. Positions are trace indices, counted from 0.
-/

namespace CFR02B.P2.CFHP.W11

open CFR02B.W11
open CFR02B.P2.CF
open CFR02B.HP

/-- QH-c: ascending positions of `access` events performed while the status was Emergency.
The status before event `h_i` is the source of edge `i`, so this is a filter on the edges. -/
def accessInEmergency (t : Path Ev St) : CFR02B.HP.W11.QC :=
  Trace.edgePositions t fun ε => ε.lab == .access && ε.src == .Emergency

/-- Facts justifying the value of the history conjunct `hadm_CF t e`, for `e` structurally
possible at `tgt t`. Every fact emitted is true of the trace.

- `grant` (`¬granted(h)`): `ABS({grant})` when it holds, otherwise `OCC(grant, i)`.
- `access` (`granted(h) ∨ O(h) = Emergency`): the evidence for the `granted` disjunct
  (`OCC(grant, i)` or `ABS({grant})`) together with `STATUS(O(h))` for the status disjunct.
- `override` (`#override(h) < 2`): `CNT(override, n)` with the actual count `n`.
- `review`: no history conjunct, so no facts. -/
def witness (t : Path Ev St) : Ev → List (Fact Ev St)
  | .grant    => Witness.absent t [.grant] ++ Witness.occFirst t [.grant]
  | .access   => Witness.occFirst t [.grant] ++ Witness.absent t [.grant] ++ Witness.status t
  | .override => Witness.count t .override
  | .review   => []

/-- The W11 model with its history-aware profile; the core model is `CF.W11.model`. -/
def hmodel : HModel Ev St CFR02B.HP.W11.QC where
  toModel := CFR02B.P2.CF.W11.model
  queryC := accessInEmergency
  witness := witness

/-- The history-aware profile of W11 over the R-CF configuration type of `CF.W11.R`. -/
def HPR : CFR02B.HP.Profile CFR02B.W11.Ev CFR02B.W11.St CFR02B.P2.CF.W11.Config
    CFR02B.HP.W11.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.W11
