import Research.R02B.Harness
import Research.R02B.Scenarios

/-
CF-R02-B shared BASE statement module (design v1.2.1 §8.5.2; corpus v1.2 §1.4, §2, §5.1).
Shared infrastructure: frozen at G1 after independent review; excluded from every measure;
NOT importable by models. Contains no sealed material.

* `Obligation R P` is the uniform schema
  `∀ h c, run_R h = some c → P h (observe_R c) (enabled_R c)`;
  it is identical across representations except for `R`.
* `NVStatement R nv` is `∀ h ∈ nv, run_R h ≠ none` (one NV lemma per scenario per representation).
* Properties take `(h : List Ev) (q : St) (E : Set Ev)`: `q` plays `O(h)` and `E` plays `E(h)`.
* Positions are 0-based; `h[i]? = some e` is `h_i = e`, and is false outside the history.
* Absence conventions (corpus §1.4): `lastIn S h = none` when no event of `S` occurs, so
  `lastIn S h = some x` is then false; `afterLast e h = none` when `e ∉ h`; counts are 0.

No representation proofs are contained here. Research module: not a `lean_lib` root.
-/

namespace CFR02B

/-! ## Uniform statement templates -/

/-- Obligation schema (design §8.5.2). -/
def Obligation {Ev St Cfg : Type} (R : Rep Ev St Cfg) (P : List Ev → St → Set Ev → Prop) :
    Prop :=
  ∀ h c, R.run h = some c → P h (R.observe c) (R.enabled c)

/-- Non-vacuity statement (design §8.5.3): every listed NV history is accepted. -/
def NVStatement {Ev St Cfg : Type} (R : Rep Ev St Cfg) (nv : List (List Ev)) : Prop :=
  ∀ h ∈ nv, R.run h ≠ none

/-! ## History predicates (corpus §1.4) -/

namespace Hist

variable {Ev : Type} [DecidableEq Ev]

/-- `last_S(h)`: the event at the greatest position holding an event of `S`; `none` if absent. -/
def lastIn (S : List Ev) (h : List Ev) : Option Ev :=
  (h.filter (fun e => decide (e ∈ S))).getLast?

/-- `after_e(h)`: the suffix strictly after the last occurrence of `e`; `none` if `e ∉ h`. -/
def afterLast (e : Ev) (h : List Ev) : Option (List Ev) :=
  if e ∈ h then some (h.reverse.takeWhile (fun x => decide (x ≠ e))).reverse else none

/-! ### Unfolding lemmas (listed for G1) -/

@[simp] theorem lastIn_nil (S : List Ev) : lastIn S [] = none := rfl

theorem lastIn_snoc (S h : List Ev) (e : Ev) :
    lastIn S (h ++ [e]) = if e ∈ S then some e else lastIn S h := by
  by_cases he : e ∈ S <;> simp [lastIn, List.filter_append, he]

theorem afterLast_of_not_mem {e : Ev} {h : List Ev} (he : e ∉ h) : afterLast e h = none := by
  simp [afterLast, he]

theorem afterLast_snoc_self (e : Ev) (h : List Ev) : afterLast e (h ++ [e]) = some [] := by
  simp [afterLast]

theorem afterLast_snoc_ne {e x : Ev} (hx : x ≠ e) (h : List Ev) :
    afterLast e (h ++ [x]) = (afterLast e h).map (· ++ [x]) := by
  by_cases he : e ∈ h
  · simp [afterLast, he, hx]
  · have : e ∉ h ++ [x] := by simp [he, Ne.symm hx]
    simp [afterLast, he, this]

theorem count_snoc (a e : Ev) (h : List Ev) :
    (h ++ [e]).count a = h.count a + if e = a then 1 else 0 := by
  by_cases hea : e = a <;> simp [List.count_append, hea]

end Hist

open Hist

/-! ## Base properties (corpus §2) and NV histories (corpus §5.1) -/

namespace W01
open Ev St
def S1 (h : List Ev) (_ : St) (E : Set Ev) : Prop :=
  release ∈ E → ∃ i j : Nat, i < j ∧ h[i]? = some approveM ∧ h[j]? = some approveF
def S2 (_ : List Ev) (q : St) (E : Set Ev) : Prop := (q = Rejected ∨ q = Released) → E = ∅
def S3 (h : List Ev) (_ : St) (_ : Set Ev) : Prop :=
  h.count approveM ≤ 1 ∧ h.count approveF ≤ 1
def NV : List (List Ev) :=
  [[submit], [submit, approveM], [submit, reject], [submit, approveM, reject],
   [submit, approveM, approveF, release]]
end W01

namespace W02
open Ev St
def S1 (h : List Ev) (_ : St) (E : Set Ev) : Prop := release ∈ E → approve1 ∈ h ∧ approve2 ∈ h
def S2 (h : List Ev) (_ : St) (_ : Set Ev) : Prop :=
  h.count approve1 ≤ 1 ∧ h.count approve2 ≤ 1
def S3 (_ : List Ev) (q : St) (E : Set Ev) : Prop := (q = Rejected ∨ q = Released) → E = ∅
def NV : List (List Ev) :=
  [[submit, approve1], [submit, approve2], [submit, approve1, approve2],
   [submit, approve2, approve1], [submit, approve2, approve1, release]]
end W02

namespace W03
open Ev St
/-- Principals named in the event identities of W03. -/
inductive Pr | P1 | P2
  deriving DecidableEq, Repr
def submitOf : Pr → Ev | .P1 => submitP1 | .P2 => submitP2
def approveOf : Pr → Ev | .P1 => approveP1 | .P2 => approveP2
def S1 (h : List Ev) (_ : St) (_ : Set Ev) : Prop :=
  ∀ X Y : Pr, submitOf X ∈ h ∧ approveOf Y ∈ h → X ≠ Y
def S2 (h : List Ev) (_ : St) (E : Set Ev) : Prop :=
  release ∈ E → approveP1 ∈ h ∨ approveP2 ∈ h
def S3 (h : List Ev) (_ : St) (_ : Set Ev) : Prop := h.count submitP1 + h.count submitP2 ≤ 1
def NV : List (List Ev) :=
  [[submitP1], [submitP2], [submitP1, approveP2], [submitP2, approveP1],
   [submitP2, approveP1, release]]
end W03

namespace W04
open Ev St
def S1 (h : List Ev) (_ : St) (E : Set Ev) : Prop :=
  release ∈ E → lastIn [approve, revoke] h = some approve
def S2 (h : List Ev) (_ : St) (E : Set Ev) : Prop :=
  revoke ∈ E → lastIn [approve, revoke] h = some approve
def S3 (_ : List Ev) (q : St) (E : Set Ev) : Prop := q = Released → E = ∅
def NV : List (List Ev) :=
  [[submit], [submit, approve], [submit, approve, revoke],
   [submit, approve, revoke, approve, release], [submit, approve, revoke, approve]]
end W04

namespace W05
open Ev St
def S1 (h : List Ev) (_ : St) (_ : Set Ev) : Prop := h.count resubmit ≤ 2
/-- `h ≠ [] ∧ h_{|h|−1} = approve`. -/
def S2 (h : List Ev) (_ : St) (E : Set Ev) : Prop :=
  release ∈ E → h ≠ [] ∧ h.getLast? = some approve
def S3 (_ : List Ev) (q : St) (E : Set Ev) : Prop := q = Released → E = ∅
def NV : List (List Ev) :=
  [[submit, reject], [submit, reject, resubmit, reject, resubmit, reject],
   [submit], [submit, reject, resubmit],
   [submit, approve], [submit, reject, resubmit, approve],
   [submit, reject, resubmit, reject, resubmit, approve, release]]
end W05

namespace W06
open Ev St
/-- `elevated(h)`: false if `login ∉ h`;
otherwise `last_{stepup,transfer}(after_login h) = stepup`. -/
def elevated (h : List Ev) : Prop :=
  match afterLast login h with
  | none => False
  | some h' => lastIn [stepup, transfer] h' = some stepup
def S1 (h : List Ev) (_ : St) (E : Set Ev) : Prop := transfer ∈ E → elevated h
def S2 (_ : List Ev) (q : St) (E : Set Ev) : Prop := q = LoggedOut → E ⊆ {login}
def S3 (h : List Ev) (_ : St) (_ : Set Ev) : Prop :=
  ∀ j : Nat, h[j]? = some transfer →
    ∃ i : Nat, i < j ∧ h[i]? = some stepup ∧
      ∀ k : Nat, i < k → k < j → h[k]? ≠ some login ∧ h[k]? ≠ some transfer
def NV : List (List Ev) :=
  [[login], [login, stepup], [login, stepup, transfer], [login, stepup, logout, login],
   [login, stepup, transfer, logout, login, view]]
end W06

namespace W07
open Ev St
def S1 (h : List Ev) (_ : St) (E : Set Ev) : Prop :=
  approveD ∈ E → lastIn [delegate, undelegate] h = some delegate
def S2 (h : List Ev) (_ : St) (E : Set Ev) : Prop :=
  release ∈ E → approveO ∈ h ∨ approveD ∈ h
def S3 (_ : List Ev) (q : St) (E : Set Ev) : Prop :=
  (q = Approved ∨ q = Released) → delegate ∉ E ∧ undelegate ∉ E
def NV : List (List Ev) :=
  [[submit], [submit, delegate], [delegate, undelegate, submit],
   [delegate, undelegate, submit, delegate, approveD, release]]
end W07

namespace W08
open Ev St
def S1 (h : List Ev) (_ : St) (E : Set Ev) : Prop :=
  approve ∈ E ∧ submitHigh ∈ h → escalate ∈ h
def S2 (h : List Ev) (_ : St) (_ : Set Ev) : Prop :=
  h.count escalate ≤ 1 ∧ (escalate ∈ h → submitHigh ∈ h)
def S3 (h : List Ev) (_ : St) (E : Set Ev) : Prop := release ∈ E → approve ∈ h
def NV : List (List Ev) :=
  [[submitLow], [submitHigh], [submitHigh, escalate],
   [submitHigh, escalate, approve, release]]
end W08

namespace W09
open Ev St
/-- Number of `tick` events after the last `approve`; 0 if `approve ∉ h`. -/
def ticksSinceApprove (h : List Ev) : Nat :=
  match afterLast approve h with
  | none => 0
  | some s => s.count tick
def S1 (h : List Ev) (_ : St) (E : Set Ev) : Prop :=
  release ∈ E → approve ∈ h ∧ ticksSinceApprove h < 2
def S2 (h : List Ev) (q : St) (E : Set Ev) : Prop :=
  approve ∈ E ∧ q = Approved → ticksSinceApprove h ≥ 2
def S3 (_ : List Ev) (q : St) (E : Set Ev) : Prop := q = Released → E = ∅
def NV : List (List Ev) :=
  [[submit, approve], [submit, approve, tick, tick], [submit, approve, tick],
   [submit, approve, tick, tick, approve],
   [submit, tick, approve, tick, tick, approve, release]]
end W09

namespace W10
open Ev St
def S1 (h : List Ev) (_ : St) (_ : Set Ev) : Prop := h.count refund ≤ 2
def S2 (_ : List Ev) (q : St) (E : Set Ev) : Prop := q = Closed → E = ∅
def S3 (h : List Ev) (_ : St) (_ : Set Ev) : Prop :=
  ∀ j : Nat, h[j]? = some refund → ∃ i : Nat, i < j ∧ h[i]? = some «open»
def NV : List (List Ev) :=
  [[«open»], [«open», refund, refund], [«open», refund], [«open», close],
   [«open», refund, close], [«open», refund, refund, close]]
end W10

namespace W11
open Ev St
def S1 (h : List Ev) (q : St) (E : Set Ev) : Prop := access ∈ E → grant ∈ h ∨ q = Emergency
def S2 (h : List Ev) (_ : St) (_ : Set Ev) : Prop := h.count override ≤ 2
def S3 (h : List Ev) (_ : St) (_ : Set Ev) : Prop :=
  ∀ i j : Nat, i < j → h[i]? = some override → h[j]? = some override →
    ∃ k : Nat, i < k ∧ k < j ∧ h[k]? = some review
def NV : List (List Ev) :=
  [[], [override, review, override, review], [grant], [grant, access],
   [override, access, review, grant, access], [override],
   [override, review, override, review, grant, access]]
end W11

namespace W12
open Ev St
/-- `∃ i < j. h_i = verifyId ∧ h_j ∈ {linkAccount, relink}` (false if `verifyId ∉ h`). -/
def linkedAfterVerify (h : List Ev) : Prop :=
  ∃ i j : Nat, i < j ∧ h[i]? = some verifyId ∧ (h[j]? = some linkAccount ∨ h[j]? = some relink)
def S1 (h : List Ev) (_ : St) (E : Set Ev) : Prop := enableTransfers ∈ E → linkedAfterVerify h
def S2 (h : List Ev) (_ : St) (_ : Set Ev) : Prop :=
  h.count verifyId ≤ 1 ∧ h.count linkAccount ≤ 1 ∧ h.count relink ≤ 1
def S3 (_ : List Ev) (q : St) (E : Set Ev) : Prop := q = Live → E = ∅
def NV : List (List Ev) :=
  [[verifyId, linkAccount], [linkAccount, verifyId], [linkAccount, verifyId, relink],
   [linkAccount, verifyId, relink, enableTransfers]]
end W12

namespace NC1
open Ev St
def S1 (_ : List Ev) (q : St) (E : Set Ev) : Prop := close ∈ E → q = Resolved
def S2 (_ : List Ev) (q : St) (E : Set Ev) : Prop := q = Closed → E = ∅
def S3 (_ : List Ev) (q : St) (E : Set Ev) : Prop := resolve ∈ E → q = InProgress
def NV : List (List Ev) :=
  [[«open», start, resolve], [«open», start, resolve, reopen],
   [«open», start, resolve, reopen, resolve, close]]
end NC1

namespace NC2
open Ev St
def S1 (h : List Ev) (_ : St) (E : Set Ev) : Prop := release ∈ E → approve ∈ h
def S2 (_ : List Ev) (q : St) (E : Set Ev) : Prop := q = Released → E = ∅
def S3 (_ : List Ev) (q : St) (E : Set Ev) : Prop := q = Draft → comment ∉ E
def NV : List (List Ev) :=
  [[submit, comment, comment], [submit, approve, comment],
   [submit, comment, approve, comment, release]]
end NC2

end CFR02B

#print axioms CFR02B.Hist.lastIn_snoc
#print axioms CFR02B.Hist.afterLast_snoc_ne
#print axioms CFR02B.Hist.count_snoc
