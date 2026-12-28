import Research.R02B.P2.CF.W08
import Research.R02B.P2.CFHP.Framework

/-
W08 — Conditional escalation on a hidden attribute: history-aware profile of R-CF
(CF-R02-B, phase P2; corpus §7 M2 queries, §8 M6 explanations).

The core R-CF model `CFR02B.P2.CF.W08.model` is reused unchanged. Every answer is read off the
configuration's trace (the rooted path); positions are trace indices counted from 0.

- QH-a / QH-b: `labels(t)` and `Stat(h)`, from the framework.
- QH-c: which submit event occurred, i.e. the label of the (unique) submit edge of the trace.
- M6: the two history conjuncts of W08 both depend on the same two facts about the trace:
  the hidden attribute (which submit occurred) and whether an escalation has occurred.
  `escalate` needs `high ∧ escalate ∉ h`, `approve` needs `¬high ∨ escalate ∈ h`.
-/

namespace CFR02B.P2.CFHP.W08

open CFR02B.P2.CF
open CFR02B.HP
open CFR02B.W08 (Ev St)

/-- The submit events; a valid history contains exactly one of them. -/
def submits : List Ev := [.submitLow, .submitHigh]

/-- QH-c: which submit event occurred, read off the trace; `none` if no submit has occurred. -/
def whichSubmit (t : Path Ev St) : Option Ev :=
  (Trace.firstAt t submits).map Prod.fst

/-- Facts about the hidden attribute `high(h) ⇔ submitHigh ∈ h`: the submit occurrence
`OCC(submitX, i)`, and, when the submission was low, `ABS({submitHigh})`. -/
def attributeFacts (t : Path Ev St) : List (Fact Ev St) :=
  Witness.occFirst t submits ++ Witness.absent t [.submitHigh]

/-- Facts about `escalate ∈ h`: `OCC(escalate, i)` if it occurred, otherwise `ABS({escalate})`. -/
def escalationFacts (t : Path Ev St) : List (Fact Ev St) :=
  Witness.occFirst t [.escalate] ++ Witness.absent t [.escalate]

/-- Witness for the history conjunct of `e` at trace `t`.
- `escalate` (`high ∧ escalate ∉ h`) and `approve` (`¬high ∨ escalate ∈ h`): the attribute
  and escalation facts. These establish every conjunct/disjunct when enabled, and the failing
  conjunct (resp. both falsified disjuncts) when disabled.
- `submitLow`, `submitHigh`, `release`: no history conjunct, so no facts. -/
def witness (t : Path Ev St) : Ev → List (Fact Ev St)
  | .escalate | .approve => attributeFacts t ++ escalationFacts t
  | .submitLow | .submitHigh | .release => []

/-- The history-aware W08 model: the core R-CF model with its QH-c query and M6 witness. -/
def hmodel : HModel Ev St (CFR02B.HP.W08.QC) where
  toModel := CFR02B.P2.CF.W08.model
  queryC := whichSubmit
  witness := witness

/-- The history-aware profile of R-CF for W08, over the configuration type of the core model. -/
def HPR : CFR02B.HP.Profile CFR02B.W08.Ev CFR02B.W08.St CFR02B.P2.CF.W08.Config
    CFR02B.HP.W08.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.W08
