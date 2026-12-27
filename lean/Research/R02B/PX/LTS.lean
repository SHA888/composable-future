import Research.R02B.Harness
import Research.R02B.PX.Types

/-
PX practice model, R-LTS style (state-augmented LTS: status plus a memory flag).
CALIBRATION ONLY. Standalone; not a reusable framework; never used in P2.
-/

namespace CFR02B.PX.LTS

open CFR02B.PX.Ev CFR02B.PX.St

structure Cfg where
  status : St
  renewed : Bool

def step (c : Cfg) : Ev → Option Cfg
  | borrow => if c.status = Available then some ⟨OnLoan, false⟩ else none
  | renew => if c.status = OnLoan ∧ c.renewed = false then some { c with renewed := true }
             else none
  | «return» => if c.status = OnLoan then some { c with status := Available } else none

def R : CFR02B.Rep Ev St Cfg where
  init := ⟨Available, false⟩
  step := step
  observe := fun c => c.status

end CFR02B.PX.LTS
