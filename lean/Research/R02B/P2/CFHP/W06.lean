import Research.R02B.P2.CF.W06
import Research.R02B.P2.CFHP.Framework

/-
W06 (step-up authentication) in R-CF: history-aware profile (CF-R02-B, phase P2).

The configuration is the rooted path of the existing R-CF model `CFR02B.P2.CF.W06` (reused
unchanged). Every answer is read off that trace: QH-a/QH-b from its labels and status sequence,
QH-c from the trace's recency query, and M6 witnesses from the trace positions that decide
`elevated`. Positions are trace indices, counted from 0; ranges are half-open `[a, b)`.
-/

namespace CFR02B.P2.CFHP.W06

open CFR02B.W06
open CFR02B.P2.CF
open CFR02B.HP

/-- QH-c: the position of the most recent `login` in the trace (`none` if no login occurred). -/
def lastLoginPos (t : Path Ev St) : Option Nat :=
  (Trace.lastAt t [.login]).map Prod.snd

/-- Facts deciding `elevated(t)`, the history conjunct of `stepup` (¬elevated) and `transfer`
(elevated).

- No `login` in the trace: `elevated` is false; report `ABS({login})` (and `ABS({stepup})` when it
  holds).
- Otherwise, with `i` the most recent login: report `LAST({login}, i)`, `OCC(login, i)`, then about
  the current session `[i + 1, |h|)`: `ABS({stepup}, i + 1, |h|)` when no step-up occurred in it,
  and the latest event `x` of `{stepup, transfer}` at `j` (`LAST({stepup, transfer}, j)`,
  `OCC(x, j)`) when it lies in the session. `x = stepup` means elevated; `x = transfer` means
  the elevation was consumed; neither occurring means not elevated. -/
def sessionWitness (t : Path Ev St) : List (Fact Ev St) :=
  match Trace.lastAt t [.login] with
  | none => Witness.absent t [.login] ++ Witness.absent t [.stepup]
  | some _ =>
    Witness.afterLast t [.login] fun sessionStart =>
      Witness.absentFrom t [.stepup] sessionStart ++
        match Trace.lastAt t [.stepup, .transfer] with
        | some (x, j) =>
          if sessionStart ≤ j then [.LAST [.stepup, .transfer] j, .OCC x j] else []
        | none => []

/-- M6 witness for the history conjunct of `e` at trace `t`: only `stepup` and `transfer` carry
a history conjunct (`elevated`); every other event is unconstrained, so no fact is needed. -/
def witness (t : Path Ev St) : Ev → List (Fact Ev St)
  | .stepup   => sessionWitness t
  | .transfer => sessionWitness t
  | _         => []

/-- The history-aware R-CF model of W06: the core model of `CFR02B.P2.CF.W06`, unchanged, plus
the QH-c query and the M6 witness. -/
def hmodel : HModel Ev St CFR02B.HP.W06.QC where
  toModel := CFR02B.P2.CF.W06.model
  queryC := lastLoginPos
  witness := witness

/-- The history-aware profile of W06 over the R-CF configuration `CFR02B.P2.CF.W06.Config`. -/
def HPR : CFR02B.HP.Profile CFR02B.W06.Ev CFR02B.W06.St CFR02B.P2.CF.W06.Config
    CFR02B.HP.W06.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.W06
