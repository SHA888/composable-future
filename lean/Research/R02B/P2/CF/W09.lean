import Research.R02B.P2.CF.Framework

/-
R-CF model of scenario W09 — authorization expiry in discrete time (BIB §7.6, corpus W09).
The structural status function `st` and the history conjunct `hadm` are this model's own
encoding; configurations are rooted structural paths, built by the R-CF framework.
-/

namespace CFR02B.P2.CF.W09

open CFR02B.W09

/-- Structural status function `st_CF` of W09. `approve` labels two edges (from Pending and
from Approved) and `tick` labels two self-loops (at Pending and at Approved). -/
def st : St → Ev → Option St
  | .Draft,    .submit  => some .Pending
  | .Pending,  .approve => some .Approved
  | .Approved, .approve => some .Approved
  | .Pending,  .tick    => some .Pending
  | .Approved, .tick    => some .Approved
  | .Approved, .release => some .Released
  | _,         _        => none

/-- Initial status `q₀ = Draft`. -/
def q0 : St := .Draft

/-- `ticksSinceApprove(h)`: the number of `tick` events strictly after the last `approve`;
0 when `approve` does not occur in the history. -/
def ticksSinceApprove (t : Path Ev St) : Nat :=
  match t.after .approve with
  | some suffix => suffix.count .tick
  | none => 0

/-- `expired(h) ⇔ O(h) = Approved ∧ ticksSinceApprove(h) ≥ 2`, where `O(h)` is the target of
the rooted path. False when `approve` is absent (Approved is then unreachable). -/
def expired (t : Path Ev St) : Bool :=
  t.tgt == .Approved && decide (ticksSinceApprove t ≥ 2)

/-- History conjunct `hadm_CF(t, e)`, evaluated on the complete preceding rooted path `t`:
- `approve` requires `O(h) = Pending ∨ expired(h)` (re-approval only after expiry);
- `release` requires `¬expired(h)`;
- every other event is unconstrained. -/
def hadm (t : Path Ev St) : Ev → Bool
  | .approve => t.tgt == .Pending || expired t
  | .release => !expired t
  | _ => true

/-- The W09 scenario model in R-CF. -/
def model : Model Ev St := ⟨q0, st, hadm⟩

/-- `Config_CF = Root`: rooted structural paths with source `q₀`. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- `init = ⟨q₀⟩`, the empty path located at Draft. -/
def init : Config := model.init

/-- `step(t, e)`: append the unique edge `(tgt t, e, q′)` when `st_CF (tgt t) e = some q′` and
`hadm_CF t e` holds; otherwise `none`. -/
def step (t : Config) (e : Ev) : Option Config := model.step t e

/-- `observe(t) = tgt(t)`. -/
def observe (t : Config) : St := Root.observe t

/-- The R-CF representation of W09 for the shared harness. -/
def R : CFR02B.Rep CFR02B.W09.Ev CFR02B.W09.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.W09
