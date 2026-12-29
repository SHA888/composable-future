import Research.R02B.P2.CF.W07
import Research.R02B.P2.CFHP.Framework

/-
R-CF history-aware profile of scenario W07 (delegated authorization), CF-R02-B phase P2.

The core model (`st_CF`, `hadm_CF`, `Config = Root`) is reused unchanged from
`Research.R02B.P2.CF.W07`. This module adds, over the configuration's trace only:
- QH-c: the number of `delegate` events in the trace;
- M6 witnesses for the delegation conjunct `delegated(h) ⇔ last_{delegate, undelegate}(h) = delegate`,
  which governs `delegate` (needs ¬delegated), `undelegate` and `approveD` (need delegated).
-/

namespace CFR02B.P2.CFHP.W07

open CFR02B.W07
open CFR02B.HP
open CFR02B.P2.CF

/-- QH-c for W07: `#delegate(h)`, counted on the trace's labels. -/
def countDelegate (t : Path Ev St) : Nat :=
  Trace.countFrom t .delegate 0

/-- Facts settling the value of `delegated(t)`:
- if some toggle occurs, its most recent occurrence `{LAST({delegate, undelegate}, i), OCC(x, i)}`
  (with `x = delegate` iff delegated);
- if `delegate` never occurs, `{ABS({delegate})}`, which already rules out `delegated`.
Each builder emits only facts that hold of the trace. -/
def delegationWitness (t : Path Ev St) : List (Fact Ev St) :=
  Witness.last t CF.W07.toggles ++ Witness.absent t [.delegate]

/-- Witness for the history conjunct `hadm_CF t e`: the delegation facts for the three events
whose admissibility depends on `delegated`; no history conjunct applies to the others. -/
def witness (t : Path Ev St) : Ev → List (Fact Ev St)
  | .delegate   => delegationWitness t
  | .undelegate => delegationWitness t
  | .approveD   => delegationWitness t
  | _           => []

/-- The W07 R-CF model extended with its history-aware queries. -/
def hmodel : HModel Ev St HP.W07.QC :=
  { CF.W07.model with
    queryC := countDelegate
    witness := witness }

/-- The history-aware profile of R-CF for W07, over the configuration type of `CF.W07.R`. -/
def HPR : CFR02B.HP.Profile CFR02B.W07.Ev CFR02B.W07.St CF.W07.Config CFR02B.HP.W07.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.W07
