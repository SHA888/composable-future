import Research.R02B.P2.CF.W03
import Research.R02B.P2.CFHP.Framework

/-
R-CF history-aware profile of scenario W03 — separation of duties (approver ≠ submitter).

The R-CF model of W03 (`CFR02B.P2.CF.W03.model`, its `Config` and `R`) is reused unchanged; this
module only adds the scenario's QH-c query and the M6 witness for its history conjunct. Every
answer is read off the configuration's trace, the rooted path from `⟨Draft⟩`.

- QH-c (submitter identity): the submitter recorded on the trace, reported as its submit event
  (`P2 ↔ submitP2`); `none` when no submit has occurred.
- M6: the only history conjunct is `approveX : X ≠ submitter(h)`. Its witness is the submit
  occurrence on the trace, `OCC(submitY, i)`, which fixes the submitter; if no submit occurred,
  the witness is `ABS({submitP1, submitP2})` (the `⊥` case, under which `approveX` fails).
  Structural failures (`{STATUS(q)}`) and the verdict are handled by `HModel.explain`.
-/

namespace CFR02B.P2.CFHP.W03

open CFR02B.W03
open CFR02B.P2.CF
open CFR02B.P2.CF.W03
open CFR02B.HP

/-- The submit events `submitP1`, `submitP2`: the events that determine `submitter(h)`. -/
def submitEvents : List Ev := [submitOf .P1, submitOf .P2]

/-- QH-c: the submitter identity, as its submit event, derived from the trace with the model's
own `submitter`; `none` (⊥) if no submit occurs. -/
def queryC (t : Path Ev St) : CFR02B.HP.W03.QC :=
  (submitter t).map submitOf

/-- The facts justifying `hadm_CF t e`.
For `approveX` the conjunct depends only on who submitted: the latest (structurally the unique)
submit occurrence on the trace, or, if there is none, the absence of every submit event.
Every other event has no history conjunct, so no fact is needed. -/
def witness (t : Path Ev St) (e : Ev) : List (Fact Ev St) :=
  match approveActor? e with
  | none => []
  | some _ => Witness.occLast t submitEvents ++ Witness.absent t submitEvents

/-- The history-aware R-CF scenario model of W03: the unchanged core model plus QH-c and the
M6 witness. -/
def hmodel : HModel Ev St CFR02B.HP.W03.QC :=
  { model with
    queryC := queryC
    witness := witness }

/-- The history-aware profile of R-CF for W03, over the configuration type of the R-CF model. -/
def HPR : CFR02B.HP.Profile CFR02B.W03.Ev CFR02B.W03.St Config CFR02B.HP.W03.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.W03
