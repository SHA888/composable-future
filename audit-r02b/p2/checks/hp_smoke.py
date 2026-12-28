"""CF-R02-B P2 history-aware profile smoke test (Stage C readiness; NOT M2/M6 scoring).

For each R-LTS-H and R-CF history-aware module it compiles the module and evaluates the
profile functions at the representation's initial configuration only (`R.init`, the empty
history, which is not a pre-registered M2/M6 query), checking that they execute and that
QH-a/QH-b return [] and [q0]. Confirmatory M2/M6 scoring is a later phase and is not done here.
"""
import os
import subprocess
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "m1"))
import run_m1 as M  # noqa: E402

DRV = """import Research.R02B.P2.{rep}.{s}
open CFR02B.P2 in
#eval do
  let c := {init}
  let p := {rep}.{s}.HPR
  IO.println s!"events={{(p.events c).length}} statuses={{(p.statuses c).length}} explain={{(evs.map (fun e => (p.explain c e).2.length))}}"
"""


def main():
    os.makedirs(M.GEN, exist_ok=True)
    bad = 0
    for rep in ["LTSH", "CFHP"]:
        for s in M.SCENARIOS:
            mods = (["LTS/Framework", "LTSH/Framework", "LTS/" + s] if rep == "LTSH"
                    else ["CF/Framework", "CFHP/Framework", "CF/" + s]) + [rep + "/" + s]
            if not os.path.exists(os.path.join(M.LEAN, "Research", "R02B", "P2", rep, s + ".lean")):
                print(rep, s, "MISSING")
                bad += 1
                continue
            if not all(M.compile_module(m) for m in mods):
                print(rep, s, "COMPILE-ERROR")
                bad += 1
                continue
            init = ("LTSH.%s.R.init" % s) if rep == "LTSH" else ("CF.%s.R.init" % s)
            evs = "[" + ", ".join("CFR02B.%s.Ev.%s" % (s, e) for e in M.events(s)) + "]"
            src = DRV.format(rep=rep, s=s, init=init).replace("evs.map", evs + ".map")
            path = os.path.join(M.GEN, "hp_%s_%s.lean" % (rep, s))
            open(path, "w", encoding="utf-8").write(src)
            p = subprocess.run(["lake", "env", "lean", path], cwd=M.LEAN, capture_output=True,
                               text=True, timeout=M.TIMEOUT)
            out = (p.stdout + p.stderr).strip().splitlines()
            ok = p.returncode == 0 and out and out[-1].startswith("events=0 statuses=1")
            bad += 0 if ok else 1
            print(rep, s, "OK" if ok else "FAIL", out[-1] if out else "")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
