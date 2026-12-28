"""CF-R02-B P2 M1 runner (design §8.2, clauses C1-C6), measurement tooling.

For each (representation, scenario) it generates a small Lean driver that calls
`CFR02B.P2.M1.dump` on the representation's `R` (only through the shared harness), runs it with
the pinned toolchain under the pre-registered 600 s timeout, and compares the output with the
frozen oracle enumeration in audit-r02b/oracle/out/<scenario>.jsonl. Models never see the oracle.

Usage (from the repository root): python3 -I -B audit-r02b/p2/m1/run_m1.py [REP ...]
Writes audit-r02b/p2/m1/results/<REP>_<SCEN>.json and prints a summary table.

Gate (G2A-REV-001). Each pair gets `gate` = PASS, DESCRIPTIVE or FAIL. The process exits 1 if any
pair FAILs. FAIL means at least one of:
- missing mandatory evidence: a model or dependency source, or the oracle output, is absent;
- the compilation or execution fails or times out;
- the dump is malformed or reports errors, or `enabled` and `run` disagree;
- NV coverage is not exactly the frozen G1 NV set (acceptance_base.NV): a record is missing,
  duplicated or unexpected, or an NV history lies outside the oracle enumeration;
- a correctness clause C1, C2, C3, C5 or C6 is violated.
The exception is R-OBS on W01-W12: there, correctness-clause counts are recorded as DESCRIPTIVE and
are not gate failures. Every evidence-integrity condition above still applies to R-OBS.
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
OBS_DESCRIPTIVE = {"W01", "W02", "W03", "W04", "W05", "W06", "W07", "W08", "W09", "W10", "W11",
                   "W12"}
CLAUSES = ["C1", "C2", "C3", "C5", "C6"]


def frozen_nv(scen):
    """The frozen G1 NV set for `scen` (audit-r02b/oracle/acceptance_base.py, corpus §5.1)."""
    sys.path.insert(0, os.path.join(ROOT, "audit-r02b", "oracle"))
    try:
        import acceptance_base
    finally:
        sys.path.pop(0)
    return [tuple(h.split()) if h else () for h in acceptance_base.NV[scen]]


def events(scen):
    with open(os.path.join(LEAN, "Research", "R02B", "Scenarios.lean"), encoding="utf-8") as f:
        src = f.read()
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


def load_oracle(scen):
    path = os.path.join(ORACLE_OUT, scen + ".jsonl")
    if not os.path.exists(path):
        return None
    oracle = {}
    with open(path, encoding="utf-8") as f:
        for l in f:
            if l.strip():
                r = json.loads(l)
                oracle[tuple(r["history"])] = r
    return oracle


def nv_coverage(nv, scen):
    """Compare the dump's NV records with the frozen G1 NV set, as multisets."""
    want = frozen_nv(scen)
    got = [tuple(r["nv"]) for r in nv]
    missing = [list(h) for h in want if h not in got]
    unexpected = [list(h) for h in got if h not in want]
    duplicates = sorted({h for h in got if got.count(h) > 1})
    return {"frozen": len(want), "records": len(got), "missing": missing,
            "unexpected": unexpected, "duplicates": [list(h) for h in duplicates]}


def check(rep, scen, lines):
    oracle = load_oracle(scen)
    if not oracle:
        return {"rep": rep, "scenario": scen, "status": "MISSING-ORACLE"}
    dump, nv, errors = {}, [], []
    for l in lines:
        try:
            r = json.loads(l)
        except ValueError:
            errors.append({"error": "malformed dump line", "line": l[:200]})
            continue
        if "error" in r:
            errors.append(r)
        elif "nv" in r:
            nv.append(r)
        elif "h" in r:
            if tuple(r["h"]) in dump:
                errors.append({"error": "duplicate dump history", "h": r["h"]})
            dump[tuple(r["h"])] = r
        else:
            errors.append({"error": "unrecognised dump record", "line": l[:200]})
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
            "nv_coverage": nv_coverage(nv, scen),
            "enabled_vs_run_incoherent": incoherent, "dump_errors": errors,
            "violations": {c: len(x) for c, x in v.items()},
            "C4": "implied by C3 and the shared lemma Rep.run_none_append",
            "examples": {c: x[:5] for c, x in v.items() if x}}


def compile_module(mod):
    """Compile Research/R02B/P2/<mod>.lean to its .olean (dependencies first, by the caller).

    Returns None on success, otherwise the failure status: MISSING (no source; every listed
    module is mandatory evidence), TIMEOUT or COMPILE-ERROR."""
    src = os.path.join("Research", "R02B", "P2", mod + ".lean")
    if not os.path.exists(os.path.join(LEAN, src)):
        return "MISSING"
    out = os.path.join(LEAN, ".lake", "build", "lib", "lean", "Research", "R02B", "P2", mod + ".olean")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    try:
        p = subprocess.run(["lake", "env", "lean", "-o", out, src], cwd=LEAN, capture_output=True,
                           text=True, timeout=TIMEOUT)
    except subprocess.TimeoutExpired:
        return "TIMEOUT"
    except OSError:
        return "COMPILE-ERROR"
    return None if p.returncode == 0 else "COMPILE-ERROR"


def gate(res):
    """Classify one result: (PASS | DESCRIPTIVE | FAIL, reasons)."""
    if res.get("status") != "OK":
        return "FAIL", ["status %s" % res.get("status")]
    reasons = []
    if res["dump_errors"]:
        reasons.append("dump errors: %d" % len(res["dump_errors"]))
    if res["enabled_vs_run_incoherent"]:
        reasons.append("enabled/run incoherent: %d" % len(res["enabled_vs_run_incoherent"]))
    cov = res["nv_coverage"]
    for k in ["missing", "unexpected", "duplicates"]:
        if cov[k]:
            reasons.append("NV %s: %d" % (k, len(cov[k])))
    if cov["frozen"] == 0 or cov["records"] != cov["frozen"]:
        reasons.append("NV records %d != frozen %d" % (cov["records"], cov["frozen"]))
    if res["nv_not_in_oracle_enumeration"]:
        reasons.append("NV outside oracle enumeration: %d" % len(res["nv_not_in_oracle_enumeration"]))
    bad = [c for c in CLAUSES if res["violations"][c]]
    descriptive = res["rep"] == "OBS" and res["scenario"] in OBS_DESCRIPTIVE
    if bad and not descriptive:
        reasons.append("violations: " + ", ".join(bad))
    if reasons:
        return "FAIL", reasons
    return ("DESCRIPTIVE" if descriptive and bad else "PASS"), []


DEPS = {"OBS": [], "LTS": ["LTS/Framework"], "CF": ["CF/Framework"],
        "LTSH": ["LTS/Framework", "LTSH/Framework"]}


def save(res, rep, scen):
    with open(os.path.join(RES, "%s_%s.json" % (rep, scen)), "w") as f:
        json.dump(res, f, indent=1, sort_keys=True)


def run(rep, scen):
    os.makedirs(GEN, exist_ok=True)
    mods = DEPS[rep] + (["LTS/" + scen] if rep == "LTSH" else []) + [rep + "/" + scen]
    for m in mods:
        failed = compile_module(m)
        if failed:
            res = {"rep": rep, "scenario": scen, "status": failed, "module": m, "seconds": 0}
            res["gate"], res["gate_reasons"] = gate(res)
            os.makedirs(RES, exist_ok=True)
            save(res, rep, scen)
            return res
    path = os.path.join(GEN, "%s_%s.lean" % (rep, scen))
    with open(path, "w", encoding="utf-8") as f:
        f.write(driver(rep, scen))
    t0 = time.time()
    try:
        p = subprocess.run(["lake", "env", "lean", path], cwd=LEAN, capture_output=True,
                           text=True, timeout=TIMEOUT)
        status = "OK" if p.returncode == 0 else "ERROR"
        out, err = p.stdout, p.stderr
    except subprocess.TimeoutExpired:
        status, out, err = "TIMEOUT", "", ""
    except OSError as x:
        status, out, err = "ERROR", "", str(x)
    secs = round(time.time() - t0, 1)
    if status != "OK":
        res = {"rep": rep, "scenario": scen, "status": status, "seconds": secs,
               "stderr": (out + err)[-2000:]}
    else:
        res = check(rep, scen, [l for l in out.splitlines() if l.startswith("{")])
        res.setdefault("status", status)
        res["seconds"] = secs
    res["gate"], res["gate_reasons"] = gate(res)
    os.makedirs(RES, exist_ok=True)
    save(res, rep, scen)
    return res


def main(argv=None):
    reps = (sys.argv[1:] if argv is None else argv) or REPS
    unknown = [r for r in reps if r not in DEPS]
    if unknown:
        print("unknown representation(s): %s" % ", ".join(unknown))
        sys.exit(2)
    print("%-5s %-4s %-14s %6s %5s  C1  C2  C3  C5  C6  extra  NV  gate" % (
        "rep", "scen", "status", "secs", "V_K"))
    fails = []
    for rep in reps:
        for scen in SCENARIOS:
            r = run(rep, scen)
            if r["status"] != "OK":
                print("%-5s %-4s %-14s %6s %s" % (rep, scen, r["status"], r["seconds"], r["gate"]))
            else:
                vv = r["violations"]
                print("%-5s %-4s %-14s %6s %5d %3d %3d %3d %3d %3d %6d %3d  %s" % (
                    rep, scen, r["status"], r["seconds"], r["oracle_histories"], vv["C1"],
                    vv["C2"], vv["C3"], vv["C5"], vv["C6"], r["accepted_not_spec_valid_le_K"],
                    r["nv_histories"], r["gate"]))
            if r["gate"] == "FAIL":
                fails.append("%s %s: %s" % (rep, scen, "; ".join(r["gate_reasons"])))
            sys.stdout.flush()
    print("pairs: %d; gate failures: %d" % (len(reps) * len(SCENARIOS), len(fails)))
    for f in fails:
        print("  FAIL " + f)
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
