import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.P2.LTS.Framework

/-
CF-R02-B P2, representation R-LTS: scenario W03 (separation of duties, approver ≠ submitter).

The observed status hides who submitted. The memory record therefore remembers the submitter's
identity, and the guard on `approveX` requires that `X` is a known submitter different from `X`.
-/

namespace CFR02B.P2.LTS.W03

open CFR02B.W03

/-! ### Participants -/

/-- The participants whose identity is part of the event names. -/
inductive Person
  | P1
  | P2
  deriving DecidableEq, Repr

/-- The participant performing a submit event, if the event is a submit. -/
def submitterOf : Ev → Option Person
  | .submitP1 => some .P1
  | .submitP2 => some .P2
  | _ => none

/-- The participant performing an approve event, if the event is an approve. -/
def approverOf : Ev → Option Person
  | .approveP1 => some .P1
  | .approveP2 => some .P2
  | _ => none

/-! ### Structure -/

/-- Structural status function: Draft –submitX→ Pending –approveX→ Approved –release→ Released. -/
def st : St → Ev → Option St
  | .Draft, .submitP1 => some .Pending
  | .Draft, .submitP2 => some .Pending
  | .Pending, .approveP1 => some .Approved
  | .Pending, .approveP2 => some .Approved
  | .Approved, .release => some .Released
  | _, _ => none

/-! ### Memory -/

/-- Memory: the identity of the submitter (`submitter(h)`), `none` (⊥) before any submit. -/
structure Mem where
  submitter : Option Person := none
  deriving DecidableEq, Repr

/-- Initial memory: nobody has submitted. -/
def Mem.init : Mem := {}

/-- Record the submitter's identity on a submit event; other events leave memory unchanged. -/
def upd (m : Mem) (e : Ev) : Mem :=
  match submitterOf e with
  | some x => { m with submitter := some x }
  | none => m

/-- Separation of duties: `x` differs from the recorded submitter; false when there is none. -/
def differsFromSubmitter (m : Mem) (x : Person) : Bool :=
  match m.submitter with
  | some s => decide (x ≠ s)
  | none => false

/-- History guard: `approveX` requires `X ≠ submitter(h)`; every other event is unconstrained. -/
def guard (_ : St) (m : Mem) (e : Ev) : Bool :=
  match approverOf e with
  | some x => differsFromSubmitter m x
  | none => true

/-! ### Machine and harness interface -/

/-- The state-augmented LTS for W03. -/
def machine : Machine Ev St Mem where
  q₀ := .Draft
  m₀ := Mem.init
  st := st
  guard := guard
  upd := upd

/-- Configuration type: observed status together with the memory record. -/
abbrev Cfg := Config St Mem

def init : Cfg := machine.init

def step : Cfg → Ev → Option Cfg := machine.step

def observe : Cfg → St := CFR02B.P2.LTS.observe

def R : CFR02B.Rep Ev St Cfg := machine.toRep

end CFR02B.P2.LTS.W03
