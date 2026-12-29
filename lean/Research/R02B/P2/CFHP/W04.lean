import Research.R02B.P2.CF.W04
import Research.R02B.P2.CFHP.Framework

/-
W04 — Approval revocation and reauthorization: history-aware profile in R-CF (corpus §7, §8).

The core model (`q₀ = Draft`, `st_CF`, `hadm_CF` with the recency predicate `active`) is reused
unchanged from `Research.R02B.P2.CF.W04`. This module adds the QH-c query and the M6 witnesses,
both read off the configuration's trace (the rooted path); the query history is never consulted.
-/

namespace CFR02B.P2.CFHP.W04

open CFR02B.W04
open CFR02B.P2.CF
open CFR02B.HP

/-- The events whose most recent occurrence decides `active`: `{approve, revoke}`. -/
def approvalEvents : List Ev := [.approve, .revoke]

/-- QH-c: the position of the most recent `revoke` on the trace; `none` if `revoke` never
occurred. -/
def lastRevoke (t : Path Ev St) : HP.W04.QC :=
  (Trace.lastAt t [.revoke]).map Prod.snd

/-- Witness for the recency predicate `active(h) ⇔ last_{approve, revoke}(h) = approve`.
If an event of `{approve, revoke}` occurs, `{LAST({approve, revoke}, i), OCC(x, i)}` for the most
recent one `x` at position `i` decides `active` either way. If neither occurs, `active` is false
and `ABS({approve})` establishes it. Each builder emits only facts that hold of the trace. -/
def activeWitness (t : Path Ev St) : List (Fact Ev St) :=
  Witness.last t approvalEvents ++ Witness.absent t [.approve]

/-- M6 history witness for `hadm_CF t e`: `approve`, `revoke` and `release` are all guarded by
`active` (negated for `approve`); `submit` has no history conjunct. -/
def witness (t : Path Ev St) : Ev → List (Fact Ev St)
  | .approve => activeWitness t
  | .revoke  => activeWitness t
  | .release => activeWitness t
  | .submit  => []

/-- The W04 history-aware model in R-CF: the core model plus QH-c and the M6 witnesses. -/
def hmodel : HModel Ev St HP.W04.QC where
  toModel := CF.W04.model
  queryC := lastRevoke
  witness := witness

/-- The history-aware profile of R-CF for W04, over the configuration type of `CF.W04.R`. -/
def HPR : CFR02B.HP.Profile CFR02B.W04.Ev CFR02B.W04.St CF.W04.Config CFR02B.HP.W04.QC :=
  hmodel.toProfile

end CFR02B.P2.CFHP.W04
