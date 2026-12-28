"""CF-R02-B P2 dependency-boundary and hygiene check (design §7, §8.1, §8.2, O7).

For every module under lean/Research/R02B/P2/{OBS,LTS,LTSH,CF,CFHP}:
- direct imports must be in the representation's allow-list, and the transitive closure of
  research imports must not reach BaseStatements, the competing representation or the oracle;
- forbidden tokens (sorry, admit, axiom, native_decide, unsafe, implemented_by, extern, IO)
  must not occur outside comments;
- the text must not reference the oracle directory or its outputs.
Usage: python3 -I -B audit-r02b/p2/checks/check_boundaries.py   (exit 1 on any finding)
"""
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
LEAN = os.path.join(ROOT, "lean")
P2 = os.path.join(LEAN, "Research", "R02B", "P2")
SHARED = {"Research.R02B.Harness", "Research.R02B.Scenarios"}
HPI = "Research.R02B.HPInterface"
ALLOW = {
    "OBS": lambda s: SHARED,
    "LTS": lambda s: SHARED | {"Research.R02B.P2.LTS.Framework"},
    "CF": lambda s: SHARED | {"Research.R02B.P2.CF.Framework"},
    "LTSH": lambda s: SHARED | {HPI, "Research.R02B.P2.LTS.Framework", "Research.R02B.P2.LTSH.Framework",
                                "Research.R02B.P2.LTS." + s},
    "CFHP": lambda s: SHARED | {HPI, "Research.R02B.P2.CF.Framework", "Research.R02B.P2.CFHP.Framework",
                                "Research.R02B.P2.CF." + s},
}
FW_ALLOW = {
    "LTS": SHARED, "CF": SHARED,
    "LTSH": SHARED | {HPI, "Research.R02B.P2.LTS.Framework"},
    "CFHP": SHARED | {HPI, "Research.R02B.P2.CF.Framework"},
}
FORBID_REACH = {"OBS": ("BaseStatements", ".P2.LTS", ".P2.CF", ".P2.M1"),
                "LTS": ("BaseStatements", ".P2.CF", ".P2.OBS", ".P2.M1"),
                "LTSH": ("BaseStatements", ".P2.CF", ".P2.OBS", ".P2.M1"),
                "CF": ("BaseStatements", ".P2.LTS", ".P2.OBS", ".P2.M1"),
                "CFHP": ("BaseStatements", ".P2.LTS", ".P2.OBS", ".P2.M1")}
TOKENS = re.compile(r"\b(sorry|admit|axiom|native_decide|unsafe|implemented_by|extern|IO)\b")


def strip_comments(src):
    src = re.sub(r"/-.*?-/", "", src, flags=re.S)
    return re.sub(r"--[^\n]*", "", src)


def imports(path):
    return re.findall(r"^import\s+(\S+)", open(path, encoding="utf-8").read(), flags=re.M)


def module_path(mod):
    return os.path.join(LEAN, *mod.split(".")) + ".lean"


def closure(mod, seen=None):
    seen = set() if seen is None else seen
    for m in imports(module_path(mod)):
        if m.startswith("Research.") and m not in seen:
            seen.add(m)
            closure(m, seen)
    return seen


def main():
    findings, n = [], 0
    for rep in ["OBS", "LTS", "LTSH", "CF", "CFHP"]:
        d = os.path.join(P2, rep)
        if not os.path.isdir(d):
            continue
        for f in sorted(os.listdir(d)):
            if not f.endswith(".lean"):
                continue
            n += 1
            scen = f[:-5]
            path = os.path.join(d, f)
            mod = "Research.R02B.P2.%s.%s" % (rep, scen)
            allow = FW_ALLOW[rep] if scen == "Framework" else ALLOW[rep](scen)
            for m in imports(path):
                if m.startswith("Research.") and m not in allow:
                    findings.append("%s: import %s not allowed" % (mod, m))
                if not m.startswith("Research.") and not m.startswith("Mathlib") and m != "Lean":
                    findings.append("%s: unexpected import %s" % (mod, m))
            for m in closure(mod):
                if any(x in m for x in FORBID_REACH[rep]):
                    findings.append("%s: reaches %s" % (mod, m))
            src = open(path, encoding="utf-8").read()
            code = strip_comments(src)
            for t in sorted(set(TOKENS.findall(code))):
                findings.append("%s: forbidden token %s" % (mod, t))
            if re.search(r"oracle|\.jsonl|audit-r02b", src, flags=re.I):
                findings.append("%s: references oracle/audit material" % mod)
            if not re.search(r"^namespace CFR02B\.P2\.%s(\.%s)?\b" % (rep, scen), src, flags=re.M):
                findings.append("%s: unexpected namespace" % mod)
    print("modules checked: %d; findings: %d" % (n, len(findings)))
    for x in findings:
        print("  " + x)
    sys.exit(1 if findings else 0)


if __name__ == "__main__":
    main()
