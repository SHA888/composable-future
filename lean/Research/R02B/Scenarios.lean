import Mathlib.Tactic.DeriveFintype

/-
CF-R02-B base scenario signatures: corpus event and status types for the 14 base scenarios
(corpus v1.2 §2). Shared infrastructure (design v1.2.1 §8.1): excluded from every measure.
Models may import this module and `Harness`; they may not import `BaseStatements`.

Constructor names follow the corpus; `open` is a Lean keyword and is written «open».
Research module: not imported by `ComposableFuture.lean`; not a `lean_lib` root.
-/

namespace CFR02B

namespace W01
inductive Ev | submit | approveM | approveF | reject | release
  deriving DecidableEq, Repr, Fintype
inductive St | Draft | Pending | Rejected | Released
  deriving DecidableEq, Repr, Fintype
end W01

namespace W02
inductive Ev | submit | approve1 | approve2 | reject | release
  deriving DecidableEq, Repr, Fintype
inductive St | Draft | Pending | Rejected | Released
  deriving DecidableEq, Repr, Fintype
end W02

namespace W03
inductive Ev | submitP1 | submitP2 | approveP1 | approveP2 | release
  deriving DecidableEq, Repr, Fintype
inductive St | Draft | Pending | Approved | Released
  deriving DecidableEq, Repr, Fintype
end W03

namespace W04
inductive Ev | submit | approve | revoke | release
  deriving DecidableEq, Repr, Fintype
inductive St | Draft | Pending | Released
  deriving DecidableEq, Repr, Fintype
end W04

namespace W05
inductive Ev | submit | approve | reject | resubmit | release
  deriving DecidableEq, Repr, Fintype
inductive St | Draft | Pending | Approved | Rejected | Released
  deriving DecidableEq, Repr, Fintype
end W05

namespace W06
inductive Ev | login | stepup | view | transfer | logout
  deriving DecidableEq, Repr, Fintype
inductive St | LoggedOut | Active
  deriving DecidableEq, Repr, Fintype
end W06

namespace W07
inductive Ev | submit | delegate | undelegate | approveO | approveD | release
  deriving DecidableEq, Repr, Fintype
inductive St | Draft | Pending | Approved | Released
  deriving DecidableEq, Repr, Fintype
end W07

namespace W08
inductive Ev | submitLow | submitHigh | escalate | approve | release
  deriving DecidableEq, Repr, Fintype
inductive St | Draft | Pending | Approved | Released
  deriving DecidableEq, Repr, Fintype
end W08

namespace W09
inductive Ev | submit | approve | tick | release
  deriving DecidableEq, Repr, Fintype
inductive St | Draft | Pending | Approved | Released
  deriving DecidableEq, Repr, Fintype
end W09

namespace W10
inductive Ev | «open» | refund | close
  deriving DecidableEq, Repr, Fintype
inductive St | NotOpen | Open | Closed
  deriving DecidableEq, Repr, Fintype
end W10

namespace W11
inductive Ev | grant | access | override | review
  deriving DecidableEq, Repr, Fintype
inductive St | Normal | Emergency
  deriving DecidableEq, Repr, Fintype
end W11

namespace W12
inductive Ev | verifyId | linkAccount | relink | enableTransfers
  deriving DecidableEq, Repr, Fintype
inductive St | Setup | Live
  deriving DecidableEq, Repr, Fintype
end W12

namespace NC1
inductive Ev | «open» | start | resolve | reopen | close
  deriving DecidableEq, Repr, Fintype
inductive St | Draft | New | InProgress | Resolved | Closed
  deriving DecidableEq, Repr, Fintype
end NC1

namespace NC2
inductive Ev | submit | comment | approve | release
  deriving DecidableEq, Repr, Fintype
inductive St | Draft | Pending | Approved | Released
  deriving DecidableEq, Repr, Fintype
end NC2

end CFR02B
