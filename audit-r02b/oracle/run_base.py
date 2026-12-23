"""CLI: enumerate base scenarios and run the O6 check. Deterministic output.

Usage: python3 -I run_base.py
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import cfr02b_oracle_base as base  # noqa: E402


def main():
    out_dir = os.path.join(HERE, "out")
    os.makedirs(out_dir, exist_ok=True)
    counts = {}
    for name in base.SCENARIO_ORDER:
        scn = base.SCENARIOS[name]
        hs = base.enumerate_valid(scn)
        counts[name] = len(hs)
        path = os.path.join(out_dir, name + ".jsonl")
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            for h in hs:
                f.write(json.dumps(base.record(scn, h), sort_keys=True, ensure_ascii=False))
                f.write("\n")

    o6 = {}
    for name in base.SCENARIO_ORDER:
        scn = base.SCENARIOS[name]
        props = {k: v for k, v in base.PROPERTIES.items() if base.property_scenario(k) == name}
        o6.update(base.property_check(scn, props))
    total_viol = sum(len(r["violations"]) for r in o6.values())
    doc = {
        "oracle_version": base.ORACLE_VERSION,
        "spec_sha256": base.SPEC_SHA256,
        "property_count": len(o6),
        "total_violations": total_viol,
        "results": o6,
    }
    with open(os.path.join(out_dir, "o6_base.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(doc, sort_keys=True, ensure_ascii=False, indent=1))
        f.write("\n")

    print("oracle %s spec %s" % (base.ORACLE_VERSION, base.SPEC_SHA256))
    for name in base.SCENARIO_ORDER:
        print("%-4s K=%d histories=%d" % (name, base.SCENARIOS[name].K, counts[name]))
    print("properties checked: %d; violations: %d" % (len(o6), total_viol))
    for pid in sorted(o6):
        if o6[pid]["violations"]:
            print("  VIOLATION %s: %d counterexamples, first %r"
                  % (pid, len(o6[pid]["violations"]), o6[pid]["violations"][0]))


if __name__ == "__main__":
    main()
