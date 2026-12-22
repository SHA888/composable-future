#!/usr/bin/env python3
"""CF-R01 audit log validator (CF-REV-003, CF-REV-003-R1).

Usage: validate_logs.py LOG_DIR EXPECTED_DIR

Validates the four audit-module logs and the build log produced by
run-audit.sh. Each module log must end with a line `exit=<code>` written by
the runner. Exits 0 only if every check passes; prints PASS/FAIL per check.

Checks
  build      lake-build.log: exit=0 and "Build completed successfully".
  cfr01      exit=0; every other line is an axiom-report line; the report equals
             expected/cfr01.expected exactly (24 declarations, exact per-result
             axiom sets); no result depends on sorryAx or a non-standard axiom.
  axioms     exit=0; same line discipline; equals expected/axioms.expected
             exactly (31 declarations); sorryAx only in parTensor_comm_iso;
             otherwise only standard axioms.
  proofterm  exit=0; no error/warning diagnostics; prints the theorem
             ComposableFuture.seqBind_assoc and its term uses List.append_assoc.
  papernames exit=1 exactly (expected failure); diagnostics equal
             expected/papernames.expected exactly (the 11 unresolved paper tags).
"""
import re
import sys
from pathlib import Path

STD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
EXPECTED_COUNTS = {"cfr01": 24, "axioms": 31}
SORRY_ALLOWED = {"ComposableFuture.parTensor_comm_iso"}
REPORT_RE = re.compile(
    r"^'(?P<name>[^']+)' (?:depends on axioms: \[(?P<ax>[^\]]*)\]|does not depend on any axioms)$"
)
DIAG_RE = re.compile(r":\d+:\d+: (error|warning)")

failures = 0


def result(ok, msg):
    global failures
    print(("PASS  " if ok else "FAIL  ") + msg)
    if not ok:
        failures += 1


def read_log(path):
    """Return (body_lines, exit_code or None)."""
    if not path.exists():
        return None, None
    lines = path.read_text(encoding="utf-8").splitlines()
    while lines and not lines[-1].strip():
        lines.pop()
    code = None
    if lines and re.fullmatch(r"exit=-?\d+", lines[-1]):
        code = int(lines[-1].split("=", 1)[1])
        lines = lines[:-1]
    return lines, code


def check_exit(tag, code, expected):
    if code is None:
        result(False, f"{tag}: missing exit-code line")
    else:
        result(code == expected, f"{tag}: exit code {code} (expected {expected})")


def check_report(tag, path, expected_path):
    body, code = read_log(path)
    if body is None:
        result(False, f"{tag}: log missing ({path})")
        return
    check_exit(tag, code, 0)
    stray = [l for l in body if not REPORT_RE.match(l)]
    result(not stray, f"{tag}: no lines other than axiom reports"
           + (f" (unexpected: {stray[:3]})" if stray else ""))
    expected = expected_path.read_text(encoding="utf-8").splitlines()
    reports = [l for l in body if REPORT_RE.match(l)]
    names = [REPORT_RE.match(l)["name"] for l in reports]
    exp_names = [REPORT_RE.match(l)["name"] for l in expected]
    result(len(names) == EXPECTED_COUNTS[tag] and len(set(names)) == len(names),
           f"{tag}: {len(names)} distinct declarations (expected {EXPECTED_COUNTS[tag]})")
    missing = [n for n in exp_names if n not in names]
    extra = [n for n in names if n not in exp_names]
    result(not missing and not extra, f"{tag}: declaration inventory matches expected"
           + (f" (missing: {missing}; extra: {extra})" if missing or extra else ""))
    result(reports == expected, f"{tag}: per-declaration axiom report equals expected exactly")
    bad = []
    for l in reports:
        m = REPORT_RE.match(l)
        axs = {a.strip() for a in (m["ax"] or "").split(",") if a.strip()}
        allowed = STD_AXIOMS | ({"sorryAx"} if (tag == "axioms" and m["name"] in SORRY_ALLOWED) else set())
        if axs - allowed:
            bad.append(f"{m['name']}: {sorted(axs - allowed)}")
    result(not bad, f"{tag}: no unexpected axiom dependencies" + (f" ({bad})" if bad else ""))
    if tag == "axioms":
        with_sorry = sorted(REPORT_RE.match(l)["name"] for l in reports if "sorryAx" in l)
        result(with_sorry == sorted(SORRY_ALLOWED), f"axioms: sorryAx exactly in {sorted(SORRY_ALLOWED)} (got {with_sorry})")


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        return 2
    logs, exp = Path(sys.argv[1]), Path(sys.argv[2])

    body, code = read_log(logs / "lake-build.log")
    if body is None:
        result(False, "build: log missing")
    else:
        check_exit("build", code, 0)
        result(any("Build completed successfully" in l for l in body), "build: completed successfully")

    check_report("cfr01", logs / "cfr01.log", exp / "cfr01.expected")
    check_report("axioms", logs / "axioms.log", exp / "axioms.expected")

    body, code = read_log(logs / "proofterm.log")
    if body is None:
        result(False, "proofterm: log missing")
    else:
        check_exit("proofterm", code, 0)
        diags = [l for l in body if DIAG_RE.search(l)]
        result(not diags, "proofterm: no error/warning diagnostics" + (f" ({diags[:2]})" if diags else ""))
        result(bool(body) and body[0].startswith("theorem ComposableFuture.seqBind_assoc :"),
               "proofterm: prints theorem ComposableFuture.seqBind_assoc")
        result(any("List.append_assoc" in l for l in body), "proofterm: term uses List.append_assoc")

    body, code = read_log(logs / "papernames.log")
    if body is None:
        result(False, "papernames: log missing")
    else:
        check_exit("papernames", code, 1)
        expected = (exp / "papernames.expected").read_text(encoding="utf-8").splitlines()
        result(body == expected, f"papernames: diagnostics equal the {len(expected)} expected unresolved tags exactly")

    print("VALIDATION: " + ("PASSED" if failures == 0 else f"FAILED ({failures} check(s))"))
    return 0 if failures == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
