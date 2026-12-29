import Research.R02B.P2.CF.W02
import Research.R02B.P2.CFHP.Framework

/-
R-CF history-aware profile for scenario W02 (two independent approvers, 2-of-2, any order).

The core R-CF model (`st_CF`, `q₀`, `hadm_CF`, `Config`, `R`) is reused unchanged from
`Research.R02B.P2.CF.W02`. This module adds only the scenario's QH-c query and the M6 history
witnesses; every answer is read off the configuration's own rooted path.
-/

namespace CFR02B.P2.CFHP.W02

open CFR02B.W02
open CFR02B.HP
open CFR02B.P2.CF
open CFR02B.P2.CFHP

/-- The approval events of W02. -/
def approvals : List Ev := [.approve1, .approve2]

/-- QH-c: the first approval event and its trace position (`first_{approve1, approve2}(h)`);
`none` if no approval occurs. -/
def queryC (t : Path Ev St) : CFR02B.HP.W02.QC := Trace.firstAt t approvals

/-- Facts for the conjunct `approve_i ∉ h`: `ABS({approve_i})` when it holds, otherwise the
occurrence `OCC(approve_i, i)` that violates it. -/
def approveWitness (t : Path Ev St) (a : Ev) : List (Fact Ev St) :=
  Witness.absent t [a] ++ Witness.occAll t a

/-- M6 witness for the history conjunct of `e` at the trace `t`:
- `approve_i`: absence of `approve_i` (enabled) or its occurrence (disabled);
- `release`: occurrences of both approvals (enabled); for each missing approval, its absence
  (disabled);
- `submit`, `reject`: no history conjunct, so no facts. -/
def witness (t : Path Ev St) : Ev → List (Fact Ev St)
  | .approve1 => approveWitness t .approve1
  | .approve2 => approveWitness t .approve2
  | .release  =>
      Witness.occAll t .approve1 ++ Witness.occAll t .approve2 ++
        Witness.absent t [.approve1] ++ Witness.absent t [.approve2]
  | _         => []

/-- The W02 history-aware R-CF model: the core model of `Research.R02B.P2.CF.W02` with the
QH-c query and the M6 witnesses. -/
def hmodel : HModel Ev St CFR02B.HP.W02.QC where
  toModel := CFR02B.P2.CF.W02.model
  queryC := queryC
  witness := witness

/-- The history-aware profile over the R-CF configuration type of W02. -/
def HPR : CFR02B.HP.Profile CFR02B.W02.Ev CFR02B.W02.St CFR02B.P2.CF.W02.Config
    CFR02B.HP.W02.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.W02
