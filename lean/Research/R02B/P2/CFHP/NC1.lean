import Research.R02B.P2.CF.NC1
import Research.R02B.P2.CFHP.Framework

/-
R-CF history-aware profile for scenario NC1 (negative control: status-determined ticket
lifecycle). The core model `CFR02B.P2.CF.NC1.model` (`q₀ = Draft`, `st_CF`, `hadm_CF ≡ true`) is
reused unchanged; this module adds only the scenario's QH-c query and its M6 history witness.

- QH-a / QH-b come from the framework: `labels(t)` and the status sequence read off the trace.
- QH-c: the number of times status `Resolved` was entered, i.e. the number of trace edges whose
  target is `Resolved`. The initial status `Draft` is not `Resolved`, so every entry is an edge.
- M6: NC1 has no history conjunct, so the history witness is empty. A structurally impossible
  event is explained by the framework with `{STATUS(tgt t)}`.
-/

namespace CFR02B.P2.CFHP.NC1

open CFR02B.NC1
open CFR02B.P2.CF
open CFR02B.HP

/-- QH-c: number of times status `Resolved` was entered along the trace, counted as the trace
positions whose edge has target `Resolved`. -/
def resolvedEntries (t : Path Ev St) : Nat :=
  (Trace.edgePositions t fun ε => ε.tgt == St.Resolved).length

/-- M6 history witness: `hadm_CF ≡ true` in NC1, so no history conjunct needs justification and
no facts are reported (status conditions need no fact for ENABLED verdicts). -/
def witness (_t : Path Ev St) (_e : Ev) : List (Fact Ev St) := []

/-- The NC1 history-aware scenario model: the unchanged core R-CF model plus QH-c and witness. -/
def hmodel : HModel Ev St NC1.QC :=
  { CFR02B.P2.CF.NC1.model with
    queryC := resolvedEntries
    witness := witness }

/-- The history-aware profile of R-CF for NC1, over the core model's configuration type. -/
def HPR : CFR02B.HP.Profile CFR02B.NC1.Ev CFR02B.NC1.St CFR02B.P2.CF.NC1.Config
    CFR02B.HP.NC1.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.NC1
