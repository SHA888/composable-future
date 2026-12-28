import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.CF.Framework

/-
W08 — Conditional escalation on a hidden attribute, in representation R-CF (CF-R02-B, P2).

The configuration is a rooted structural path (`Config_CF = Root`). The hidden attribute
(low/high) is not stored separately: it is read off the complete preceding path, as is whether an
escalation has already occurred.
-/

namespace CFR02B.P2.CF.W08

open CFR02B.W08 (Ev St)

/-- R-CF's own encoding of the structural status function `st_CF` for W08:
Draft –submitLow/submitHigh→ Pending; Pending –escalate→ Pending; Pending –approve→ Approved;
Approved –release→ Released. Every other (status, event) pair has no edge. -/
def stCF : St → Ev → Option St
  | .Draft, .submitLow => some .Pending
  | .Draft, .submitHigh => some .Pending
  | .Pending, .escalate => some .Pending
  | .Pending, .approve => some .Approved
  | .Approved, .release => some .Released
  | _, _ => none

/-- `high(h) ⇔ submitHigh ∈ h` (false when `submitHigh` is absent), evaluated on the history
recorded by the rooted path. -/
def high (t : Path Ev St) : Bool := t.has .submitHigh

/-- History conjunct `hadm_CF(t, e)` over the complete preceding rooted path `t`:
- `escalate`: `high(h) ∧ escalate ∉ h`;
- `approve`: `¬high(h) ∨ escalate ∈ h`;
- every other event: `true`. -/
def hadmCF (t : Path Ev St) : Ev → Bool
  | .escalate => high t && !t.has .escalate
  | .approve => !high t || t.has .escalate
  | _ => true

/-- The W08 scenario model: `q₀ = Draft`, `st_CF`, `hadm_CF`. -/
def model : Model Ev St where
  q0 := .Draft
  st := stCF
  hadm := hadmCF

/-- Configuration type: rooted paths located at `Draft` at their source. -/
abbrev Config : Type := Root (Ev := Ev) model.q0

/-- Initial configuration `⟨Draft⟩`, the empty path located at `q₀`. -/
def init : Config := model.init

/-- Step: append the unique edge out of `tgt t` labelled `e`, if it exists and `hadm_CF` holds
relative to the complete preceding path. -/
def step (t : Config) (e : Ev) : Option Config := model.step t e

/-- Observation `observe(t) = tgt(t)`. -/
def observe (t : Config) : St := Root.observe t

/-- History-aware query `events`: `labels(t)`. -/
def events (t : Config) : List Ev := Root.events t

/-- History-aware query `statuses`: the status sequence `Stat(h)`. -/
def statuses (t : Config) : List St := Root.statuses t

/-- The R-CF representation of W08 for the shared harness. -/
def R : CFR02B.Rep CFR02B.W08.Ev CFR02B.W08.St Config where
  init := init
  step := step
  observe := observe

end CFR02B.P2.CF.W08
