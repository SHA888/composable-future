"""Render a P2 session prompt from a fixed template (design §10.6: identical across
representations except names). Usage: mkprompt.py KIND REP SCEN > prompt.txt"""
import sys

REPO = "~/composable-future-r02b-p2"
SCRATCH = "/tmp/claude-1000/s/657785301384/scratchpad/p2"
DIR = {"OBS": "OBS", "LTS": "LTS", "LTSH": "LTSH", "CF": "CF", "CFHP": "CFHP"}
NAME = {"OBS": "R-OBS", "LTS": "R-LTS", "LTSH": "R-LTS-H", "CF": "R-CF", "CFHP": "R-CF"}
REPDOC = {"OBS": "OBS", "LTS": "LTS", "LTSH": "LTSH", "CF": "CF", "CFHP": "CF"}
FW = {"LTS": "LTS/Framework", "CF": "CF/Framework", "LTSH": "LTSH/Framework", "CFHP": "CFHP/Framework"}
CORE = {"LTSH": "LTS", "CFHP": "CF"}

COMMON_RULES = """Isolation rules (procedural; you are trusted to follow them):
- Read the inputs in full. If any tool output looks truncated, compressed or summarized, re-read
  that part in smaller pieces (for example `sed -n 1,60p FILE`) until you have the exact text.
- Read only the inputs listed above. Do not open, search or list any other file in the repository
  or elsewhere: in particular not lean/Research/R02B/BaseStatements.lean, nothing under
  audit-r02b/oracle, audit-r02b/docs or audit-r02b/px, no other file under lean/Research/R02B/P2/
  (other scenarios or representations), no git history or other branches/worktrees.
- No web access. Do not read or write persistent memory.
- Do not modify any existing file. Write only your output file and scratch files under
  {scratch}.

Coding rules:
- Lean 4 with the pinned toolchain (do not touch lakefile, manifest or toolchain).
- Idiomatic and faithful: write it as a competent practitioner of this representation would.
  Do not optimize for brevity or for any size metric. Clarity and correctness come first.
- Everything computable (it will be executed); no sorry, admit, axiom, native_decide, IO or
  unsafe code. No proofs are required.
- Implement the semantics. Do not hard-code lists of histories, example tables or expected
  outputs in the model.
- Compile from {repo}/lean with
    mkdir -p .lake/build/lib/lean/Research/R02B/P2/{dir}
    lake env lean -o .lake/build/lib/lean/Research/R02B/P2/{dir}/{base}.olean Research/R02B/P2/{dir}/{base}.lean
  It must compile without errors or warnings.
- You may sanity-check against the hand-derived examples in your inputs with #eval in a scratch
  file under {scratch} (run it with `lake env lean <file>` from {repo}/lean). Do not leave test
  code in the output file.

Final reply (concise, under 250 words): output path; a short description of your design; any
specification ambiguity and how you resolved it; checks you ran."""


def core(rep, scen):
    fw = f"5. lean/Research/R02B/P2/{FW[rep]}.lean — your representation's framework (import it as\n   Research.R02B.P2.{FW[rep].replace('/', '.')}; do not modify it)\n" if rep in FW else ""
    imp = f", Research.R02B.P2.{FW[rep].replace('/', '.')}" if rep in FW else ""
    return f"""You are a fresh implementation session in a pre-registered research comparison of workflow
representations (CF-R02-B, phase P2). The purpose is a fair comparison, not to favour any
representation. Task: implement scenario {scen} in representation {NAME[rep]} as one Lean 4 module.

Repository: {REPO} (Lean project in lean/). Inputs (read all of them, and nothing else):
1. audit-r02b/p2/inputs/common.md — common semantics and the shared harness contract
2. audit-r02b/p2/inputs/rep_{REPDOC[rep]}.md — the definition of {NAME[rep]}
3. audit-r02b/p2/inputs/scen_{scen}.md — the specification of {scen}
4. lean/Research/R02B/Harness.lean and lean/Research/R02B/Scenarios.lean — shared harness and
   the {scen}.Ev / {scen}.St types (import them; do not modify)
{fw}
Output: write exactly one new file, lean/Research/R02B/P2/{DIR[rep]}/{scen}.lean, with everything in
namespace CFR02B.P2.{DIR[rep]}.{scen}. It must define the configuration type, initial
configuration, step and observation of {NAME[rep]} for {scen} (your own encoding of the status
function and of the admissibility logic, as the representation definition prescribes), and
  def R : CFR02B.Rep CFR02B.{scen}.Ev CFR02B.{scen}.St <your configuration type>
Allowed imports: Research.R02B.Harness, Research.R02B.Scenarios{imp}, and Lean core or Mathlib
only where genuinely needed.

""" + COMMON_RULES.format(repo=REPO, scratch=f"{SCRATCH}/{rep}_{scen}", dir=DIR[rep], base=scen)


def hp(rep, scen):
    c = CORE[rep]
    extra = {
        "LTSH": f"""Define in this file:
- the {NAME[rep]} representation `R : CFR02B.Rep CFR02B.{scen}.Ev CFR02B.{scen}.St <cfg>`: the R-LTS
  model of input 6 lifted with an event log via your framework (its guards must never read the
  log; the R-LTS model itself is not changed); and
- `HPR : CFR02B.HP.Profile CFR02B.{scen}.Ev CFR02B.{scen}.St <cfg> CFR02B.HP.{scen}.QC` over that
  configuration.""",
        "CFHP": f"""Define in this file:
- `HPR : CFR02B.HP.Profile CFR02B.{scen}.Ev CFR02B.{scen}.St <cfg> CFR02B.HP.{scen}.QC` over the
  configuration type of the {NAME[rep]} model of input 6, whose `R` is the {NAME[rep]}
  representation (the model itself is not changed or redefined).""",
    }[rep]
    return f"""You are a fresh implementation session in a pre-registered research comparison of workflow
representations (CF-R02-B, phase P2). The purpose is a fair comparison, not to favour any
representation. Task: implement the history-aware functions (history preservation queries and
explanations) of scenario {scen} for representation {NAME[rep]} as one Lean 4 module.

Repository: {REPO} (Lean project in lean/). Inputs (read all of them, and nothing else):
1. audit-r02b/p2/inputs/common.md — common semantics and the shared harness contract
2. audit-r02b/p2/inputs/rep_{REPDOC[rep]}.md — the definition of {NAME[rep]}
3. audit-r02b/p2/inputs/scen_{scen}.md — the specification of {scen}
4. audit-r02b/p2/inputs/hp_{scen}.md — the history-aware requirements (M2 queries, M6 explanations)
5. lean/Research/R02B/Harness.lean, lean/Research/R02B/Scenarios.lean and
   lean/Research/R02B/HPInterface.lean — shared harness, types and the required output types
6. lean/Research/R02B/P2/{c}/{scen}.lean — the existing {NAME[c]} model of {scen} (import as
   Research.R02B.P2.{c}.{scen}; do not modify)
7. lean/Research/R02B/P2/{FW[rep]}.lean — your representation's history-aware framework (import as
   Research.R02B.P2.{FW[rep].replace('/', '.')}; do not modify)

Output: write exactly one new file, lean/Research/R02B/P2/{DIR[rep]}/{scen}.lean, everything in
namespace CFR02B.P2.{DIR[rep]}.{scen}.
{extra}
Requirements on the history-aware functions: they receive only a configuration (and, for
`explain`, an event). Answers must be derived from that configuration and the representation's
own stored history, never from any other copy of the history. `explain c e` returns the verdict
for e at c and facts whose positions refer to the history that produced c. Facts must be true
and must justify the verdict as the explanation requirements describe. They will be used for a
later measurement; do not try to score them now.
Allowed imports: the modules of inputs 5–7, and Lean core or Mathlib only where genuinely needed.

""" + COMMON_RULES.format(repo=REPO, scratch=f"{SCRATCH}/{rep}_{scen}", dir=DIR[rep], base=scen)


def fw(rep):
    hpin = ""
    if rep in CORE:
        c = CORE[rep]
        hpin = f"""5. audit-r02b/p2/inputs/hp_all.md — the history-aware requirements (M2 and M6, all scenarios)
6. lean/Research/R02B/HPInterface.lean — the required output types of the history-aware profile
7. lean/Research/R02B/P2/{FW[c]}.lean — the core framework of this representation (import it if
   useful; do not modify)
"""
    role = ("the history-aware framework (event-log wrapper and history helpers, as the definition of R-LTS-H requires)"
            if rep == "LTSH" else
            "the history-aware framework (helpers that derive history information from the trace)"
            if rep == "CFHP" else "the core framework")
    return f"""You are a fresh framework session in a pre-registered research comparison of workflow
representations (CF-R02-B, phase P2). The purpose is a fair comparison, not to favour any
representation. Task: write {role} of representation {NAME[rep]}: reusable, scenario-independent
Lean 4 definitions that later per-scenario sessions will import to model the scenarios.

Repository: {REPO} (Lean project in lean/). Inputs (read all of them, and nothing else):
1. audit-r02b/p2/inputs/common.md — common semantics and the shared harness contract
2. audit-r02b/p2/inputs/rep_{REPDOC[rep]}.md — the definition of {NAME[rep]}
3. audit-r02b/p2/inputs/scenarios_all.md — all 14 scenario specifications (to see what is needed)
4. lean/Research/R02B/Harness.lean and lean/Research/R02B/Scenarios.lean — shared harness and types
{hpin}
Output: write exactly one new file, lean/Research/R02B/P2/{FW[rep]}.lean, everything in namespace
CFR02B.P2.{DIR[rep]}. Requirements:
- Generic: parameterized over event and status types; it must not mention any scenario-specific
  event or status constructor or scenario name. Include only what at least two scenarios would use.
- Use the idiomatic facilities of {NAME[rep]} freely (records, reusable helpers, combinators,
  parameterization). {'Provide a way to build a CFR02B.Rep from a scenario' + chr(39) + 's ingredients.' if rep != 'CFHP' else 'The R-CF configuration and Rep come from the core framework; do not redefine them.'}
- Short doc comments stating what each definition is for.
Allowed imports: Research.R02B.Harness, Research.R02B.Scenarios{(', Research.R02B.HPInterface, Research.R02B.P2.' + FW[CORE[rep]].replace('/', '.')) if rep in CORE else ''}, and Lean core or Mathlib only where
genuinely needed.

""" + COMMON_RULES.format(repo=REPO, scratch=f"{SCRATCH}/{rep}_FW", dir=DIR[rep], base="Framework")


kind, rep = sys.argv[1], sys.argv[2]
scen = sys.argv[3] if len(sys.argv) > 3 else None
print({"core": lambda: core(rep, scen), "hp": lambda: hp(rep, scen), "fw": lambda: fw(rep)}[kind]())
