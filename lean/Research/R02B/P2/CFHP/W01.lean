import Research.R02B.P2.CF.W01
import Research.R02B.P2.CFHP.Framework

/-
W01 — Sequential two-stage approval: history-aware profile of R-CF (CF-R02-B, phase P2).

The core R-CF model of W01 (`q₀`, `st_CF`, `hadm_CF`) is reused unchanged from
`Research.R02B.P2.CF.W01`. This module adds only
- QH-c: the position of `approveM`, read off the configuration's trace;
- the M6 witness for the history conjunct of each event, also read off the trace.

QH-a/QH-b and the verdict and structural witness of `explain` come from the framework.
Positions are trace indices (from 0), i.e. positions in the history that produced the
configuration.
-/

namespace CFR02B.P2.CFHP.W01

open CFR02B.W01
open CFR02B.P2.CF
open CFR02B.HP

/-- The core R-CF model of W01, unchanged. -/
abbrev model : Model Ev St := CFR02B.P2.CF.W01.model

/-- QH-c: the position of `approveM` in the trace, or `none` if it does not occur.
`hadm_CF` admits at most one `approveM`, so its first occurrence is its only one. -/
def approveMPosition (t : Path Ev St) : Option Nat :=
  (Trace.firstAt t [.approveM]).map Prod.snd

/-- Facts settling the atomic condition `e ∈ h` on the trace: `OCC(e, i)` for its occurrence
if it occurs, otherwise `ABS({e})`. Exactly one of the two builders is non-empty. -/
def presence (t : Path Ev St) (e : Ev) : List (Fact Ev St) :=
  Witness.occFirst t [e] ++ Witness.absent t [e]

/-- Witness for a history conjunct that is a conjunction of atomic conditions, each given as
`(e, required)` meaning `e ∈ h` if `required` and `e ∉ h` otherwise. If the conjunction holds,
every atom is witnessed; if it fails, only the failing atoms are (each one alone establishes
the failure). -/
def conjunctWitness (t : Path Ev St) (atoms : List (Ev × Bool)) : List (Fact Ev St) :=
  let holds : Ev × Bool → Bool := fun (e, required) => t.has e == required
  if atoms.all holds then
    atoms.flatMap fun (e, _) => presence t e
  else
    (atoms.filter fun a => !holds a).flatMap fun (e, _) => presence t e

/-- The atoms of W01's history conjunct `HAdm(h, e)`, as in `hadm_CF`:
- `approveM`: approveM ∉ h;
- `approveF`: approveM ∈ h ∧ approveF ∉ h;
- `release`:  approveM ∈ h ∧ approveF ∈ h;
- `submit`, `reject`: no history conjunct (true). -/
def hadmAtoms : Ev → List (Ev × Bool)
  | .approveM => [(.approveM, false)]
  | .approveF => [(.approveM, true), (.approveF, false)]
  | .release  => [(.approveM, true), (.approveF, true)]
  | .submit   => []
  | .reject   => []

/-- M6 witness for the history conjunct of `e` at trace `t` (used by the framework only when
`e` is structurally possible at `tgt t`). Events without a history conjunct need no fact. -/
def witness (t : Path Ev St) (e : Ev) : List (Fact Ev St) :=
  conjunctWitness t (hadmAtoms e)

/-- W01 in R-CF with its history-aware profile. -/
def hmodel : HModel Ev St HP.W01.QC where
  toModel := model
  queryC := approveMPosition
  witness := witness

/-- The history-aware profile of R-CF for W01, over the core model's configuration type. -/
def HPR : CFR02B.HP.Profile CFR02B.W01.Ev CFR02B.W01.St CFR02B.P2.CF.W01.Config
    CFR02B.HP.W01.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.W01
