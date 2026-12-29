import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.W01
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H: scenario W01 (sequential two-stage approval).

The R-LTS model of W01 (`CFR02B.P2.LTS.W01.machine`: status plus two once-set approval flags) is
used unchanged and lifted by the R-LTS-H framework, which appends every admitted event to an
event log and every reached status to a status log. The guards are those of the R-LTS model and
never see the log.

The history-aware functions read only the logs of the configuration:
* QH-a / QH-b are the event log and the status log;
* QH-c is the position of `approveM` in the event log;
* `explain` justifies the history conjunct of an event by facts computed from the event log.
-/

namespace CFR02B.P2.LTSH.W01

open CFR02B.W01
open CFR02B.HP (Verdict Fact Profile)

/-! ### The logged machine and the harness interface -/

/-- The unchanged R-LTS machine for W01. -/
abbrev machine : LTS.Machine Ev St LTS.W01.Mem := LTS.W01.machine

/-- R-LTS-H configuration for W01: the R-LTS configuration plus the event and status logs. -/
abbrev Cfg := LTSH.Config Ev St LTS.W01.Mem

/-- The shared harness interface for W01 in R-LTS-H. -/
def R : CFR02B.Rep Ev St Cfg :=
  LTSH.toRep machine

/-! ### History conjuncts as literals over the event log

The history conjunct `HAdm(h, e)` of W01 is, for every event, a conjunction of presence and
absence literals over `h`:
* `approveM`: `approveM ∉ h`;
* `approveF`: `approveM ∈ h ∧ approveF ∉ h`;
* `release`:  `approveM ∈ h ∧ approveF ∈ h`;
* `submit`, `reject`: `true` (no literal). -/

/-- A literal of a history conjunct: an event is required to be present in, or absent from,
the history. -/
inductive Literal
  | present (e : Ev)
  | absent (e : Ev)

/-- The literals whose conjunction is the history conjunct of `e`. -/
def conjunct : Ev → List Literal
  | .approveM => [.absent .approveM]
  | .approveF => [.present .approveM, .absent .approveF]
  | .release  => [.present .approveM, .present .approveF]
  | .submit   => []
  | .reject   => []

/-- Whether a literal holds of the history `h`. -/
def Literal.holds (h : List Ev) : Literal → Bool
  | .present e => LTSH.occurs e h
  | .absent e  => !LTSH.occurs e h

/-- Facts, true of `h`, that settle the truth value of the literal's event:
`OCC(e, i)` for each occurrence of `e` when it occurs, `ABS({e})` when it does not. -/
def Literal.facts (h : List Ev) : Literal → List (Fact Ev St)
  | .present e | .absent e =>
    if LTSH.occurs e h then LTSH.occFacts [e] h else [LTSH.absAll [e] h]

/-! ### History-aware functions -/

/-- QH-c: the position of `approveM` in the logged history (`none` if it has not occurred). -/
def approveMPosition (c : Cfg) : Option Nat :=
  LTSH.firstIn [Ev.approveM] c.events

/-- Witness for the history conjunct of `e` (used by `explain` once the structural conjunct
holds). If every literal holds, the facts establish each of them; otherwise the facts establish
each failing literal, any one of which suffices for `DISABLED`. -/
def witness : LTSH.Witness Ev St LTS.W01.Mem := fun c e =>
  let h := c.events
  let lits := conjunct e
  let failing := lits.filter fun l => !l.holds h
  let shown := if failing.isEmpty then lits else failing
  shown.flatMap (Literal.facts h)

/-- The history-aware profile of W01 in R-LTS-H. -/
def HPR : Profile Ev St Cfg CFR02B.HP.W01.QC :=
  LTSH.profile machine approveMPosition witness

end CFR02B.P2.LTSH.W01
