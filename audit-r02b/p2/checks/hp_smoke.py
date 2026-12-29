"""CF-R02-B P2 history-aware profile smoke test (Stage C readiness; NOT M2/M6 scoring).

For each R-LTS-H and R-CF history-aware module it compiles the module and its dependencies, then
evaluates every profile function at the representation's initial configuration `R.init` only.
That is the empty history, which is not one of the pre-registered M2/M6 queries; the checker
asserts this. At that configuration it checks (G2A-REV-003):
- QH-a `events` is exactly [];
- QH-b `statuses` is exactly [q0], where q0 is the observation the frozen oracle records for the
  empty history (audit-r02b/oracle/out/<S>.jsonl);
- QH-c `queryC` evaluates; its value is recorded, not judged;
- `explain` evaluates for every event, and its verdict agrees with the oracle's enabled set at
  the empty history; fact sets are recorded by size only, not judged.
Usage: python3 -I -B audit-r02b/p2/checks/hp_smoke.py   (exit 1 on any failure)
"""
import json
import os
import subprocess
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "m1"))
import run_m1 as M  # noqa: E402

DRV = r'''import Research.R02B.P2.M1.Dump
import Research.R02B.P2.@REP@.@S@
open CFR02B.P2.M1 in
#eval do
  let c := @INIT@
  let p := CFR02B.P2.@REP@.@S@.HPR
  let evs := @EVS@
  let qc := ((repr (p.queryC c)).pretty.replace "\\" "\\\\").replace "\"" "\\\""
  let ex := ", ".intercalate (evs.map fun e =>
    let r := p.explain c e
    "[" ++ jstr (cname e) ++ ", " ++ jstr (cname r.1) ++ ", " ++ toString r.2.length ++ "]")
  IO.println ("{\"events\": " ++ jlist (p.events c) ++ ", \"statuses\": " ++
    jlist (p.statuses c) ++ ", \"queryC\": \"" ++ qc ++ "\", \"explain\": [" ++ ex ++ "]}")
'''


def preregistered_histories():
    """(scenario, history) pairs used by the pre-registered M2 and M6 queries."""
    sys.path.insert(0, os.path.join(M.ROOT, "audit-r02b", "oracle"))
    try:
        import acceptance_base as A
    finally:
        sys.path.pop(0)
    return {(v[0], v[1]) for v in A.M6.values()} | {(s, v[0]) for s, v in A.M2.items()}


def main():
    os.makedirs(M.GEN, exist_ok=True)
    prereg = preregistered_histories()
    bad = 0
    for rep in ["LTSH", "CFHP"]:
        for s in M.SCENARIOS:
            if (s, "") in prereg:
                sys.exit("empty history is a pre-registered query for %s; refusing" % s)
            o = M.load_oracle(s)[()]
            mods = (["LTS/Framework", "LTSH/Framework", "LTS/" + s] if rep == "LTSH"
                    else ["CF/Framework", "CFHP/Framework", "CF/" + s]) + [rep + "/" + s]
            failed = next((f for f in map(M.compile_module, mods) if f), None)
            if failed:
                print(rep, s, "FAIL", failed)
                bad += 1
                continue
            init = "CFR02B.P2.%s.%s.R.init" % ("LTSH" if rep == "LTSH" else "CF", s)
            evs = "[" + ", ".join("CFR02B.%s.Ev.%s" % (s, e) for e in M.events(s)) + "]"
            src = (DRV.replace("@REP@", rep).replace("@S@", s).replace("@INIT@", init)
                   .replace("@EVS@", evs))
            path = os.path.join(M.GEN, "hp_%s_%s.lean" % (rep, s))
            with open(path, "w", encoding="utf-8") as f:
                f.write(src)
            try:
                p = subprocess.run(["lake", "env", "lean", path], cwd=M.LEAN, capture_output=True,
                                   text=True, timeout=M.TIMEOUT)
            except subprocess.TimeoutExpired:
                print(rep, s, "FAIL TIMEOUT")
                bad += 1
                continue
            lines = [l for l in p.stdout.splitlines() if l.startswith("{")]
            why, r = [], None
            if p.returncode != 0 or len(lines) != 1:
                why.append("execution rc=%d, %d result lines: %s" % (
                    p.returncode, len(lines), (p.stdout + p.stderr).strip()[-300:]))
            else:
                r = json.loads(lines[0])
                if r["events"] != []:
                    why.append("events %r != []" % r["events"])
                if r["statuses"] != [o["obs"]]:
                    why.append("statuses %r != [%r]" % (r["statuses"], o["obs"]))
                names = [e.replace("«", "").replace("»", "") for e in M.events(s)]
                if [x[0] for x in r["explain"]] != names:
                    why.append("explain did not cover every event")
                for e, verdict, _ in r["explain"]:
                    want = "ENABLED" if e in o["enabled"] else "DISABLED"
                    if verdict != want:
                        why.append("explain %s: %s, oracle %s" % (e, verdict, want))
            if why:
                bad += 1
                print(rep, s, "FAIL", "; ".join(why))
            else:
                print(rep, s, "OK events=[] statuses=%s queryC=%s explain_facts=%s" % (
                    r["statuses"], r["queryC"], [x[2] for x in r["explain"]]))
    print("profiles: %d; failures: %d" % (2 * len(M.SCENARIOS), bad))
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
