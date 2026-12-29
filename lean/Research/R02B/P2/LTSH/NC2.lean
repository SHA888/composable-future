import Research.R02B.Harness
import Research.R02B.Scenarios
import Research.R02B.HPInterface
import Research.R02B.P2.LTS.NC2
import Research.R02B.P2.LTSH.Framework

/-
CF-R02-B P2, representation R-LTS-H: scenario NC2 (negative control, irrelevant history).

The core is the unchanged R-LTS model of NC2 (`CFR02B.P2.LTS.NC2.machine`): the memoryless
structural machine, since `HAdm ≡ true`. The R-LTS-H framework lifts it with an event log and a
status log; the guard (trivially true) never reads the log.

History-aware profile:
* QH-a / QH-b: the event log and the status log of the configuration;
* QH-c: the number of `comment` events, counted on the event log;
* M6: the verdict comes from the lifted step. A structural failure is explained by
  `STATUS(obs(h))`; since no history conjunct exists, an admissible event needs no fact.
-/

namespace CFR02B.P2.LTSH.NC2

open CFR02B.NC2
open CFR02B.HP (Profile)

/-- The R-LTS core machine of NC2, taken unchanged from the R-LTS model. -/
abbrev machine : LTS.Machine Ev St LTS.NC2.Mem :=
  LTS.NC2.machine

/-- R-LTS-H configuration: the R-LTS configuration `(q, ())` plus the event and status logs. -/
abbrev Cfg := Config Ev St LTS.NC2.Mem

/-- The shared harness interface: the R-LTS step lifted with log appends. -/
def R : CFR02B.Rep Ev St Cfg :=
  toRep machine

/-- QH-c: count of `comment` in the logged history (`0` when absent). -/
def commentCount (c : Cfg) : CFR02B.HP.NC2.QC :=
  count .comment c.events

/-- Witness for the history conjunct: NC2 has `HAdm ≡ true`, so no fact is ever required. -/
def witness : Witness Ev St LTS.NC2.Mem :=
  Witness.none

/-- The history-aware profile of NC2 in R-LTS-H. -/
def HPR : Profile Ev St Cfg CFR02B.HP.NC2.QC :=
  profile machine commentCount witness

end CFR02B.P2.LTSH.NC2
