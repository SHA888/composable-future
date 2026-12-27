import Mathlib.Data.Set.Defs

/-
CF-R02-B shared harness (design v1.2.1 §7.1, §8.1). Shared infrastructure: excluded from every
comparative measure, identical for every representation, frozen at G1 after independent review.

A representation supplies only a configuration type, an initial configuration, a step function
and an observation function. `run` and `enabled` are defined here once; enabledness is derived
exclusively from `step`. No representation-specific logic, hidden state or scenario logic.

Research module: not imported by `ComposableFuture.lean`; not a `lean_lib` root.
-/


namespace CFR02B

/-- The representation-independent interface (design §7.1). `Ev` is the event alphabet Σ and
`St` the status set Q of a scenario; `Cfg` is the representation's own configuration type. -/
structure Rep (Ev St Cfg : Type) where
  init : Cfg
  step : Cfg → Ev → Option Cfg
  observe : Cfg → St

namespace Rep

variable {Ev St Cfg : Type} (R : Rep Ev St Cfg)

/-- One fold step: propagate failure, otherwise apply `step`. -/
def stepOpt (oc : Option Cfg) (e : Ev) : Option Cfg :=
  oc.bind (fun c => R.step c e)

/-- `run [] = some init`, `run (h ++ [e]) = run h >>= (fun c => step c e)` (design §7.1). -/
def run (h : List Ev) : Option Cfg :=
  h.foldl R.stepOpt (some R.init)

/-- Enabled events of a configuration, derived only from `step` (design §7.1). -/
def enabled (c : Cfg) : Set Ev :=
  {e | R.step c e ≠ none}

@[simp] theorem run_nil : R.run [] = some R.init := rfl

theorem run_append (h g : List Ev) : R.run (h ++ g) = g.foldl R.stepOpt (R.run h) := by
  simp [run, List.foldl_append]

@[simp] theorem run_snoc (h : List Ev) (e : Ev) :
    R.run (h ++ [e]) = (R.run h).bind (fun c => R.step c e) := by
  simp [run_append, stepOpt]

theorem foldl_stepOpt_none (g : List Ev) : g.foldl R.stepOpt none = none := by
  induction g with
  | nil => rfl
  | cons e g ih => simpa [List.foldl, stepOpt] using ih

/-- Prefix-invalidity propagation (design §7.1): proved once for the shared fold, hence
identical for every representation. -/
theorem run_none_append {h : List Ev} (hn : R.run h = none) (g : List Ev) :
    R.run (h ++ g) = none := by
  rw [run_append, hn, foldl_stepOpt_none]

theorem mem_enabled {c : Cfg} {e : Ev} : e ∈ R.enabled c ↔ R.step c e ≠ none := Iff.rfl

end Rep

end CFR02B

#print axioms CFR02B.Rep.run_none_append
#print axioms CFR02B.Rep.run_snoc
