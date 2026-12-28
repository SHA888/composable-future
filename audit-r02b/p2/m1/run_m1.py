"""CF-R02-B P2 M1 runner (design §8.2, clauses C1-C6), measurement tooling.

For each (representation, scenario) it generates a small Lean driver that calls
`CFR02B.P2.M1.dump` on the representation's `R` (only through the shared harness), runs it with
the pinned toolchain under the pre-registered 600 s timeout, and compares the output with the
frozen oracle enumeration in audit-r02b/oracle/out/<scenario>.jsonl. Models never see the oracle.

Usage (from the repository root): python3 -I -B audit-r02b/p2/m1/run_m1.py [REP ...]
Writes audit-r02b/p2/m1/results/<REP>_<SCEN>.json and prints a summary table.
"""
import json
import os
import re
import subprocess
import sys
import time

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
LEAN = os.path.join(ROOT, "lean")
ORACLE_OUT = os.path.join(ROOT, "audit-r02b", "oracle", "out")
RES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "results")
GEN = os.path.join(LEAN, ".lake", "build", "m1_drivers")
SCENARIOS = ["W01", "W02", "W03", "W04", "W05", "W06", "W07", "W08", "W09", "W10", "W11",
             "W12", "NC1", "NC2"]
K = {"W01": 5, "W02": 5, "W03": 4, "W04": 6, "W05": 8, "W06": 7, "W07": 7, "W08": 5,
     "W09": 8, "W10": 5, "W11": 7, "W12": 5, "NC1": 7, "NC2": 6}   # corpus §4
REPS = ["OBS", "LTS", "LTSH", "CF"]
TIMEOUT = 600


def events(scen):
    src = open(os.path.join(LEAN, "Research", "R02B", "Scenarios.lean"), encoding="utf-8").read()
    block = src.split("namespace " + scen + "\n", 1)[1].split("end " + scen, 1)[0]
    line = re.search(r"inductive Ev (.*)", block).group(1)
    return [c.strip() for c in line.split("|") if c.strip()]


def driver(rep, scen):
    evs = ", ".join("CFR02B.%s.Ev.%s" % (scen, e) for e in events(scen))
    return ("import Research.R02B.P2.M1.Dump\nimport Research.R02B.BaseStatements\n"
            "import Research.R02B.P2.%s.%s\n\n"
            "-- the event list is complete (fails to compile otherwise)\n"
            "example : ∀ e : CFR02B.%s.Ev, e ∈ [%s] := by decide\n\n"
            "#eval CFR02B.P2.M1.dump CFR02B.P2.%s.%s.R [%s] %d CFR02B.%s.NV\n"
            % (rep, scen, scen, evs, rep, scen, evs, K[scen], scen))


def check(rep, scen, lines):
    oracle = {}
    for l in open(os.path.join(ORACLE_OUT, scen + ".jsonl"), encoding="utf-8"):
        r = json.loads(l)
        oracle[tuple(r["history"])] = r
    dump, nv, errors = {}, [], []
    for l in lines:
        r = json.loads(l)
        if "error" in r:
            errors.append(r)
        elif "nv" in r:
            nv.append(r)
        else:
            dump[tuple(r["h"])] = r
    v = {"C1": [], "C2": [], "C3": [], "C5": [], "C6": []}
    for h, o in oracle.items():
        d = dump.get(h)
        if d is None:
            v["C1"].append(list(h))
            continue
        if d["obs"] != o["obs"] or sorted(d["enabled"]) != sorted(o["enabled"]):
            v["C2"].append({"h": list(h), "obs": [d["obs"], o["obs"]],
                            "enabled": [sorted(d["enabled"]), sorted(o["enabled"])]})
        for e in o["invalid_extensions"]:
            if e in d["ext"]:
                v["C3"].append(list(h) + [e])
        if len(h) == K[scen]:
            for e in o["enabled"]:
                if e not in d["ext"]:
                    v["C5"].append(list(h) + [e])
    for r in nv:
        if not r["accepted"]:
            v["C6"].append(r["nv"])
    nv_outside = [r["nv"] for r in nv if tuple(r["nv"]) not in oracle]
    incoherent = [list(h) for h, d in dump.items() if sorted(d["enabled"]) != sorted(d["ext"])]
    extra = [list(h) for h in dump if h not in oracle]
    return {"rep": rep, "scenario": scen, "K": K[scen], "oracle_histories": len(oracle),
            "accepted_histories_le_K": len(dump), "accepted_not_spec_valid_le_K": len(extra),
            "nv_histories": len(nv), "nv_not_in_oracle_enumeration": nv_outside,
            "enabled_vs_run_incoherent": incoherent, "dump_errors": errors,
            "violations": {c: len(x) for c, x in v.items()},
            "C4": "implied by C3 and the shared lemma Rep.run_none_append",
            "examples": {c: x[:5] for c, x in v.items() if x}}


def compile_module(mod):
    """Compile Research/R02B/P2/<mod>.lean to its .olean (dependencies first, by the caller)."""
    src = os.path.join("Research", "R02B", "P2", mod + ".lean")
    if not os.path.exists(os.path.join(LEAN, src)):
        return True
    out = os.path.join(LEAN, ".lake", "build", "lib", "lean", "Research", "R02B", "P2", mod + ".olean")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    p = subprocess.run(["lake", "env", "lean", "-o", out, src], cwd=LEAN, capture_output=True,
                       text=True, timeout=TIMEOUT)
    return p.returncode == 0


DEPS = {"OBS": [], "LTS": ["LTS/Framework"], "CF": ["CF/Framework"],
        "LTSH": ["LTS/Framework", "LTSH/Framework"]}


def run(rep, scen):
    os.makedirs(GEN, exist_ok=True)
    mods = DEPS[rep] + (["LTS/" + scen] if rep == "LTSH" else []) + [rep + "/" + scen]
    for m in mods:
        if not compile_module(m):
            res = {"rep": rep, "scenario": scen, "status": "COMPILE-ERROR", "module": m,
                   "seconds": 0}
            os.makedirs(RES, exist_ok=True)
            json.dump(res, open(os.path.join(RES, "%s_%s.json" % (rep, scen)), "w"), indent=1)
            return res
    path = os.path.join(GEN, "%s_%s.lean" % (rep, scen))
    open(path, "w", encoding="utf-8").write(driver(rep, scen))
    t0 = time.time()
    try:
        p = subprocess.run(["lake", "env", "lean", path], cwd=LEAN, capture_output=True,
                           text=True, timeout=TIMEOUT)
        status = "OK" if p.returncode == 0 else "ERROR"
        out, err = p.stdout, p.stderr
    except subprocess.TimeoutExpired:
        status, out, err = "TIMEOUT", "", ""
    secs = round(time.time() - t0, 1)
    if status != "OK":
        res = {"rep": rep, "scenario": scen, "status": status, "seconds": secs,
               "stderr": (out + err)[-2000:]}
    else:
        res = check(rep, scen, [l for l in out.splitlines() if l.startswith("{")])
        res["status"], res["seconds"] = status, secs
    os.makedirs(RES, exist_ok=True)
    json.dump(res, open(os.path.join(RES, "%s_%s.json" % (rep, scen)), "w"), indent=1,
              sort_keys=True)
    return res


def main():
    reps = sys.argv[1:] or REPS
    print("%-5s %-4s %-7s %6s %5s  C1  C2  C3  C5  C6  extra  NV" % ("rep", "scen", "status",
                                                                     "secs", "V_K"))
    for rep in reps:
        for scen in SCENARIOS:
            r = run(rep, scen)
            if r["status"] != "OK":
                print("%-5s %-4s %-7s %6s" % (rep, scen, r["status"], r["seconds"]))
                continue
            vv = r["violations"]
            print("%-5s %-4s %-7s %6s %5d %3d %3d %3d %3d %3d %6d %3d" % (
                rep, scen, r["status"], r["seconds"], r["oracle_histories"], vv["C1"], vv["C2"],
                vv["C3"], vv["C5"], vv["C6"], r["accepted_not_spec_valid_le_K"],
                r["nv_histories"]))
            sys.stdout.flush()


if __name__ == "__main__":
    main()
