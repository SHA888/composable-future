"""CF-R02-B P2 full compilation check: rebuild every P2 module in dependency order.

Shared modules (Harness, Scenarios, BaseStatements, HPInterface) are compiled first, then the
measurement tool, frameworks, scenario models and history-aware modules. Each module's return
code and any warning/error lines are recorded. Usage:
  python3 -I -B audit-r02b/p2/checks/build_all.py > audit-r02b/p2/checks/build_all.log
Exit 1 if any module fails or emits a warning.
"""
import os
import subprocess
import sys
import re
import time

# `#print axioms` reports in the shared G1 modules are informational when they list only
# Lean's standard axioms; anything else (sorryAx, custom axioms, warnings, errors) fails.
STD_AXIOMS = re.compile(r"depends on axioms: \[((propext|Classical\.choice|Quot\.sound)(, )?)+\]$")

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
LEAN = os.path.join(ROOT, "lean")
SCEN = ["W01", "W02", "W03", "W04", "W05", "W06", "W07", "W08", "W09", "W10", "W11", "W12",
        "NC1", "NC2"]
ORDER = (["Harness", "Scenarios", "BaseStatements", "HPInterface", "P2/M1/Dump",
          "P2/LTS/Framework", "P2/CF/Framework", "P2/LTSH/Framework", "P2/CFHP/Framework"]
         + ["P2/%s/%s" % (r, s) for r in ["OBS", "LTS", "CF", "LTSH", "CFHP"] for s in SCEN])


def main():
    bad = 0
    for m in ORDER:
        src = os.path.join("Research", "R02B", m + ".lean")
        if not os.path.exists(os.path.join(LEAN, src)):
            print("MISSING  %s" % m)
            bad += 1
            continue
        out = os.path.join(LEAN, ".lake", "build", "lib", "lean", "Research", "R02B", m + ".olean")
        os.makedirs(os.path.dirname(out), exist_ok=True)
        t = time.time()
        p = subprocess.run(["lake", "env", "lean", "-o", out, src], cwd=LEAN,
                           capture_output=True, text=True, timeout=600)
        lines = [x for x in (p.stdout + p.stderr).splitlines() if x.strip()]
        info = [x for x in lines if STD_AXIOMS.search(x)]
        msgs = [x for x in lines if x not in info]
        ok = p.returncode == 0 and not msgs
        bad += 0 if ok else 1
        note = (" | ".join(msgs)[:400] if not ok else
                ("[info: %d standard-axiom report(s)]" % len(info) if info else ""))
        print("%-8s %-22s %5.1fs %s" % ("OK" if ok else "FAIL", m, time.time() - t, note))
    print("modules: %d; failures or warnings: %d" % (len(ORDER), bad))
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
