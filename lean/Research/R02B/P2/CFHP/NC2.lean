import Research.R02B.P2.CF.NC2
import Research.R02B.P2.CFHP.Framework

/-
NC2 in R-CF, history-aware profile (CF-R02-B, phase P2): negative control with irrelevant
history (comments). The core model `CFR02B.P2.CF.NC2.model` is reused unchanged; this module
adds only the scenario's QH-c query and its M6 history witness. Every answer is read off the
configuration's trace (the rooted path); positions are trace indices.
-/

namespace CFR02B.P2.CFHP.NC2

open CFR02B.NC2
open CFR02B.P2.CF
open CFR02B.HP

/-- QH-c for NC2: the number of `comment` events, `#comment(h)`, counted on the trace. -/
def queryC (p : Path Ev St) : CFR02B.HP.NC2.QC := Trace.countFrom p .comment 0

/-- History witness for `hadm_CF t e`. NC2 has `HAdm ≡ true`, so no history conjunct applies:
an ENABLED verdict needs no fact, and a DISABLED verdict can only arise from the structural
conjunct, which `HModel.explain` already reports as `{STATUS(tgt t)}`. -/
def witness (_p : Path Ev St) (_e : Ev) : List (Fact Ev St) := []

/-- NC2 as a history-aware R-CF scenario, extending the unchanged core model. -/
def hmodel : HModel Ev St CFR02B.HP.NC2.QC where
  toModel := CFR02B.P2.CF.NC2.model
  queryC := queryC
  witness := witness

/-- The history-aware profile of R-CF for NC2, over the configuration type of the core model
(`CFR02B.P2.CF.NC2.Config`, whose representation is `CFR02B.P2.CF.NC2.R`). -/
def HPR : CFR02B.HP.Profile CFR02B.NC2.Ev CFR02B.NC2.St CFR02B.P2.CF.NC2.Config
    CFR02B.HP.NC2.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.NC2
