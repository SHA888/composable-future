"""CF-R02-B P2 Stage C structural checks (no M2/M6 scoring).

1. Every R-LTS-H scenario module defines `R` as the LTSH framework's `toRep` applied to the
   corresponding R-LTS machine (directly or through a plain alias), and overrides no guard or
   update. Guards therefore see only the R-LTS core (q, m), never the log (LTSH/Framework.step
   delegates to the core step and only appends to the logs afterwards).
2. No R-CF history-aware module redefines `R` or `step`: its profile reads the R-CF model's own
   configuration (rooted path).
3. No R-LTS scenario model declares a List/Array-typed field (R-LTS keeps no log).
Usage: python3 -I -B audit-r02b/p2/checks/check_stageC.py   (exit 1 on any finding)
"""
import os
import re
import sys

P2 = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "lean",
                  "Research", "R02B", "P2")
SCEN = ["W01", "W02", "W03", "W04", "W05", "W06", "W07", "W08", "W09", "W10", "W11", "W12",
        "NC1", "NC2"]


def src(rep, s):
    return open(os.path.join(P2, rep, s + ".lean"), encoding="utf-8").read()


def main():
    bad = []
    for s in SCEN:
        t = src("LTSH", s)
        mach = "LTS.%s.machine" % s
        alias = re.findall(r"^abbrev (\w+)[^\n]*:=\s*(?:CFR02B\.P2\.)?" + re.escape(mach) + r"\s*$",
                           t, flags=re.M)
        m = re.search(r"^def R\b[^\n]*:=\s*((?:CFR02B\.P2\.)?(?:LTSH\.)?toRep\s+(\S+))", t, flags=re.M)
        arg = m.group(2) if m else None
        if not m or not (arg in alias or arg.endswith(mach)):
            bad.append("LTSH/%s: R is not toRep of %s" % (s, mach))
        if re.search(r"\bguard\s*:=|\bupd\s*:=", t):
            bad.append("LTSH/%s: overrides guard/upd" % s)
        if re.search(r"^def (R|step)\b", src("CFHP", s), flags=re.M):
            bad.append("CFHP/%s: redefines R or step" % s)
        if re.search(r"(:|→)\s*(List|Array)\b", src("LTS", s)):
            bad.append("LTS/%s: List/Array-typed field (possible log)" % s)
    print("scenarios: %d; findings: %d" % (len(SCEN), len(bad)))
    for b in bad:
        print("  " + b)
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
