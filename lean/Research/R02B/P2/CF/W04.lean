import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.CF.Framework

/-
W04 — Approval revocation and reauthorization, in R-CF (BIB §7.6–§7.7).

Structural graph: Draft –submit→ Pending; Pending –approve→ Pending; Pending –revoke→ Pending;
Pending –release→ Released. History conjunct (recency): an approval is in force iff the last of
{approve, revoke} on the complete preceding rooted path is `approve`; `approve` requires it not
in force, `revoke` and `release` require it in force.
-/

namespace CFR02B.P2.CF.W04

open CFR02B.W04

/-- R-CF's own encoding `st_CF` of the structural status function of W04. -/
def stCF : St → Ev → Option St
  | .Draft,   .submit  => some .Pending
  | .Pending, .approve => some .Pending
  | .Pending, .revoke  => some .Pending
  | .Pending, .release => some .Released
  | _,        _        => none

/-- `active(h) ⇔ last_{approve, revoke}(h) = approve`, read off the rooted path `t`; false when
neither event occurs. -/
def active (t : Path Ev St) : Bool :=
  t.lastAmongIs [.approve, .revoke] .approve

/-- `hadm_CF(t, e)`: the W04 history conjunct, evaluated on the complete preceding path `t`. -/
def hadmCF (t : Path Ev St) : Ev → Bool
  | .approve => !active t
  | .revoke  => active t
  | .release => active t
  | .submit  => true

/-- The W04 scenario model in R-CF: `q₀ = Draft`, `st_CF`, `hadm_CF`. -/
def model : Model Ev St where
  q0 := .Draft
  st := stCF
  hadm := hadmCF

/-- `Config_CF = Root`: structural paths located at `q₀ = Draft` at their source. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- `init = ⟨Draft⟩`. -/
def init : Config := model.init

/-- `step(t, e)`: append the edge `(tgt t, e, q′)` if `st_CF (tgt t) e = some q′` and
`hadm_CF t e`; otherwise `none`. -/
def step (t : Config) (e : Ev) : Option Config := model.step t e

/-- `observe(t) = tgt(t)`. -/
def observe (t : Config) : St := Root.observe t

/-- The R-CF representation of W04 for the shared harness. -/
def R : CFR02B.Rep CFR02B.W04.Ev CFR02B.W04.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.W04
