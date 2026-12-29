import Research.R02B.Scenarios

/-
CF-R02-B history-aware interface types (design v1.2.1 §7.1 "history-aware profile"; corpus §7, §8).
Representation-neutral output types only: the M6 verdict and fact vocabulary (corpus §8.1) and the
per-scenario QH-c answer types (corpus §7), so that R-LTS-H and R-CF return identical types.
Type-only: no logic. Shared infrastructure introduced in P2; it carries no exclusion from any
measure. Its declarations are counted symmetrically for both representations under the frozen
counting rules, and their attribution is adjudicated before any comparative measurement
(G2A-REV-002).

Conventions: positions index the history from which a configuration was produced (from 0).
Ranges are half-open `[a, b)` and always explicit (`ABS(S)` is written `ABS S 0 |h|`).
Research module: not imported by `ComposableFuture.lean`; not a `lean_lib` root.
-/

namespace CFR02B.HP

inductive Verdict | ENABLED | DISABLED
  deriving DecidableEq, Repr

/-- Corpus §8.1 facts over the query history `h`. -/
inductive Fact (Ev St : Type) where
  | OCC (e : Ev) (i : Nat)
  | ABS (S : List Ev) (a b : Nat)
  | CNT (e : Ev) (n a b : Nat)
  | LAST (S : List Ev) (i : Nat)
  | FIRST (S : List Ev) (i : Nat)
  | STATUS (q : St)
  deriving Repr

/-- History-aware profile of a representation with configuration `Cfg` (corpus §7.1, §8.2).
`events`: QH-a; `statuses`: QH-b (length |h| + 1); `queryC`: QH-c; `explain`: M6. -/
structure Profile (Ev St Cfg QC : Type) where
  events : Cfg → List Ev
  statuses : Cfg → List St
  queryC : Cfg → QC
  explain : Cfg → Ev → Verdict × List (Fact Ev St)

/-! QH-c answer types (corpus §7). -/
abbrev W01.QC := Option Nat          -- position of approveM
abbrev W02.QC := Option (W02.Ev × Nat) -- first approval event and its position
abbrev W03.QC := Option W03.Ev       -- submitter identity, as its submit event (P2 ↔ submitP2)
abbrev W04.QC := Option Nat          -- position of the most recent revoke
abbrev W05.QC := Nat                 -- count of resubmit
abbrev W06.QC := Option Nat          -- position of the most recent login
abbrev W07.QC := Nat                 -- count of delegate
abbrev W08.QC := Option W08.Ev       -- which submit event occurred
abbrev W09.QC := Option Nat          -- number of ticks strictly between the two approve events
abbrev W10.QC := Nat                 -- count of refund
abbrev W11.QC := List Nat            -- positions (ascending) of access events taken in Emergency
abbrev W12.QC := Bool                -- did linkAccount occur before the first verifyId?
abbrev NC1.QC := Nat                 -- number of times status Resolved was entered
abbrev NC2.QC := Nat                 -- count of comment

end CFR02B.HP
