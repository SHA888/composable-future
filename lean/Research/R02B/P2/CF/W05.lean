import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.CF.Framework

/-
R-CF model of scenario W05 — rejection and bounded resubmission (CF-R02-B, phase P2).

The structural status function `st` encodes the five corpus edges; the history conjunct
`hadm` bounds `resubmit` by the number of earlier resubmissions recorded on the complete
preceding rooted path. Configurations are rooted structural paths (`Config_CF = Root`).
-/

namespace CFR02B.P2.CF.W05

open CFR02B.W05

/-- Maximum number of resubmissions permitted in a history (W05 `HAdm`). -/
def maxResubmits : Nat := 2

/-- `st_CF`: the structural status function of W05.
Draft –submit→ Pending; Pending –approve→ Approved; Pending –reject→ Rejected;
Rejected –resubmit→ Pending; Approved –release→ Released. -/
def st : St → Ev → Option St
  | .Draft,    .submit   => some .Pending
  | .Pending,  .approve  => some .Approved
  | .Pending,  .reject   => some .Rejected
  | .Rejected, .resubmit => some .Pending
  | .Approved, .release  => some .Released
  | _,         _         => none

/-- `hadm_CF t e`, evaluated on the complete rooted path `t` preceding `e`:
`resubmit` requires `#resubmit(h) < 2` (count is 0 when absent); every other event is
unconstrained (`HAdm` is `true` where nothing is stated). -/
def hadm (t : Path Ev St) : Ev → Bool
  | .resubmit => decide (t.count .resubmit < maxResubmits)
  | _         => true

/-- The R-CF scenario model: `q₀ = Draft`, `st_CF`, `hadm_CF`. -/
def model : Model Ev St := ⟨.Draft, st, hadm⟩

/-- `Config_CF`: rooted structural paths located at `Draft`. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- `init = ⟨Draft⟩`, the empty path located at `q₀`. -/
def init : Config := model.init

/-- `step(t, e)`: append the edge `(tgt t, e, q′)` if `st_CF (tgt t) e = some q′` and
`hadm_CF t e`; otherwise `none`. -/
def step (t : Config) (e : Ev) : Option Config := model.step t e

/-- `observe(t) = tgt(t)`. -/
def observe (t : Config) : St := Root.observe t

/-- The R-CF representation of W05 for the shared harness. -/
def R : CFR02B.Rep Ev St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.W05
