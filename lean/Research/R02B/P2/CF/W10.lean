import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.CF.Framework

/-
W10 — Repeated action with quota, in R-CF (CF-R02-B, phase P2).

Σ = {open, refund, close}; Q = {NotOpen, Open, Closed}; q₀ = NotOpen.
Structural edges: NotOpen –open→ Open; Open –refund→ Open; Open –close→ Closed.
History conjunct: `refund` requires #refund(h) < 2; every other event is unconstrained.

The configuration is a rooted structural path (Config_CF = Root); `step` appends the unique
edge at the current target when `st_CF` defines it and `hadm_CF` holds on the full preceding
path; `observe` is the path's target.
-/

namespace CFR02B.P2.CF.W10

open CFR02B.W10

/-- The quota on refunds: at most two refunds over the whole history. -/
def refundQuota : Nat := 2

/-- Initial status `q₀`. -/
def q0 : St := .NotOpen

/-- The model's own structural status function `st_CF : Q × Σ ⇀ Q`. -/
def stCF : St → Ev → Option St
  | .NotOpen, .«open» => some .Open
  | .Open, .refund => some .Open
  | .Open, .close => some .Closed
  | _, _ => none

/-- The history conjunct `hadm_CF t e`, evaluated on the complete rooted path `t` preceding
`e`: a refund is admissible only while fewer than `refundQuota` refunds occur in `t`. -/
def hadmCF (t : Path Ev St) : Ev → Bool
  | .refund => t.count .refund < refundQuota
  | .«open» => true
  | .close => true

/-- The scenario model: `q₀`, `st_CF` and `hadm_CF`. -/
def model : Model Ev St := ⟨q0, stCF, hadmCF⟩

/-- `Config_CF = Root`: structural paths located at `q₀` at their source. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- `init = ⟨q₀⟩`, the empty path located at `NotOpen`. -/
def init : Config := model.init

/-- `step(t, e)`: append `(q, [(q, e, q′)], q′)` with `q = tgt t` if `st_CF q e = some q′` and
`hadm_CF t e`; otherwise `none`. -/
def step : Config → Ev → Option Config := model.step

/-- `observe(t) = tgt(t)`. -/
def observe : Config → St := Root.observe

/-- History-aware query: the history recorded by the path. -/
def events : Config → List Ev := Root.events

/-- History-aware query: the status sequence `Stat(h)` read off the path. -/
def statuses : Config → List St := Root.statuses

/-- The R-CF representation of W10 for the shared harness. -/
def R : CFR02B.Rep CFR02B.W10.Ev CFR02B.W10.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.W10
