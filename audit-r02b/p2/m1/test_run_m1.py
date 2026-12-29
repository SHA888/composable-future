"""Regression tests for the M1 runner gate (G2A-REV-001). Stdlib only; no Lean needed.

A synthetic dump that agrees with the frozen oracle is built from audit-r02b/oracle/out, then
perturbed. These tests check that the following cannot pass silently: incomplete, duplicated or
unexpected NV evidence; dump errors; malformed output; failed, timed-out or missing executions.
They also check that R-OBS W01-W12 discrepancies stay descriptive.
Usage (from the repository root): python3 -I -B audit-r02b/p2/m1/test_run_m1.py
"""
import contextlib
import io
import json
import os
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import run_m1 as M  # noqa: E402


def perfect_lines(scen):
    """Dump lines a correct representation would print: every oracle history, then the NV set."""
    lines = []
    for r in M.load_oracle(scen).values():
        lines.append(json.dumps({"h": r["history"], "obs": r["obs"], "enabled": r["enabled"],
                                 "ext": r["enabled"]}))
    for h in M.frozen_nv(scen):
        lines.append(json.dumps({"nv": list(h), "accepted": True}))
    return lines


def judged(rep, scen, lines):
    res = M.check(rep, scen, lines)
    res.setdefault("status", "OK")
    return M.gate(res)


class Gate(unittest.TestCase):
    def test_perfect_dump_passes(self):
        for scen in M.SCENARIOS:
            self.assertEqual(judged("LTS", scen, perfect_lines(scen)), ("PASS", []), scen)

    def test_frozen_nv_matches_g1_counts(self):
        self.assertEqual(sum(len(M.frozen_nv(s)) for s in M.SCENARIOS), 68)
        self.assertIn((), M.frozen_nv("W11"))

    def test_missing_nv_record_fails(self):
        lines = perfect_lines("W01")
        lines.remove(next(l for l in lines if '"nv"' in l))
        g, why = judged("LTS", "W01", lines)
        self.assertEqual(g, "FAIL")
        self.assertTrue(any("NV missing" in w for w in why))

    def test_no_nv_records_fails(self):
        lines = [l for l in perfect_lines("W05") if '"nv"' not in l]
        self.assertEqual(judged("CF", "W05", lines)[0], "FAIL")

    def test_duplicate_nv_record_fails(self):
        lines = perfect_lines("W02")
        lines.append(next(l for l in lines if '"nv"' in l))
        g, why = judged("LTSH", "W02", lines)
        self.assertEqual(g, "FAIL")
        self.assertTrue(any("NV duplicates" in w for w in why))

    def test_unexpected_nv_record_fails(self):
        lines = perfect_lines("NC1") + [json.dumps({"nv": ["open"] * 3, "accepted": True})]
        g, why = judged("LTS", "NC1", lines)
        self.assertEqual(g, "FAIL")
        self.assertTrue(any("NV unexpected" in w for w in why))

    def test_substituted_nv_record_fails(self):
        lines = perfect_lines("W03")
        i = next(i for i, l in enumerate(lines) if '"nv"' in l)
        lines[i] = json.dumps({"nv": [], "accepted": True})
        self.assertEqual(judged("CF", "W03", lines)[0], "FAIL")

    def test_rejected_nv_fails_c6(self):
        lines = [l.replace('"accepted": true', '"accepted": false', 1) if '"nv"' in l else l
                 for l in perfect_lines("W04")]
        g, why = judged("CF", "W04", lines)
        self.assertEqual(g, "FAIL")
        self.assertIn("violations: C6", why)

    def test_dump_error_fails(self):
        lines = perfect_lines("W10") + [json.dumps({"error": "frontier history rejected",
                                                    "h": ["open"]})]
        self.assertEqual(judged("LTS", "W10", lines)[0], "FAIL")

    def test_malformed_line_fails(self):
        self.assertEqual(judged("LTS", "W10", perfect_lines("W10") + ['{"h": [']) [0], "FAIL")

    def test_truncated_dump_fails(self):
        lines = perfect_lines("W06")
        self.assertEqual(judged("CF", "W06", lines[:len(lines) // 2])[0], "FAIL")

    def test_empty_output_fails(self):
        self.assertEqual(judged("LTS", "W01", [])[0], "FAIL")

    def test_incoherent_enabled_fails(self):
        lines = perfect_lines("W01")
        r = json.loads(lines[0])
        r["ext"] = []
        lines[0] = json.dumps(r)
        self.assertEqual(judged("LTS", "W01", lines)[0], "FAIL")

    def test_obs_w_discrepancy_is_descriptive(self):
        lines = perfect_lines("W01")
        r = json.loads(lines[0])
        r["obs"] = "Released"
        lines[0] = json.dumps(r)
        self.assertEqual(judged("OBS", "W01", lines), ("DESCRIPTIVE", []))
        self.assertEqual(judged("LTS", "W01", lines)[0], "FAIL")

    def test_obs_nc_discrepancy_fails(self):
        lines = perfect_lines("NC1")
        r = json.loads(lines[0])
        r["obs"] = "Closed"
        lines[0] = json.dumps(r)
        self.assertEqual(judged("OBS", "NC1", lines)[0], "FAIL")

    def test_obs_w_incomplete_nv_still_fails(self):
        lines = [l for l in perfect_lines("W07") if '"nv"' not in l]
        self.assertEqual(judged("OBS", "W07", lines)[0], "FAIL")

    def test_non_ok_statuses_fail(self):
        for st in ["ERROR", "TIMEOUT", "COMPILE-ERROR", "MISSING", "MISSING-ORACLE"]:
            self.assertEqual(M.gate({"status": st})[0], "FAIL", st)

    def test_missing_oracle_fails(self):
        lines = perfect_lines("W01")
        with mock.patch.object(M, "ORACLE_OUT", tempfile.mkdtemp()):
            res = M.check("LTS", "W01", lines)
        self.assertEqual(M.gate(res)[0], "FAIL")


class Execution(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        self.patches = [mock.patch.object(M, "RES", os.path.join(self.tmp, "res")),
                        mock.patch.object(M, "GEN", os.path.join(self.tmp, "gen"))]
        for p in self.patches:
            p.start()

    def tearDown(self):
        for p in self.patches:
            p.stop()

    def test_missing_model_source_fails(self):
        with mock.patch.object(M, "LEAN", self.tmp):
            r = M.run("LTS", "W01")
        self.assertEqual((r["status"], r["gate"]), ("MISSING", "FAIL"))

    def test_compile_timeout_fails(self):
        def boom(*a, **k):
            raise subprocess.TimeoutExpired(a[0], M.TIMEOUT)
        with mock.patch.object(M.subprocess, "run", boom):
            r = M.run("CF", "W01")
        self.assertEqual((r["status"], r["gate"]), ("TIMEOUT", "FAIL"))

    def test_compile_error_fails(self):
        fake = subprocess.CompletedProcess([], 1, "", "error")
        with mock.patch.object(M.subprocess, "run", return_value=fake):
            r = M.run("CF", "W01")
        self.assertEqual((r["status"], r["gate"]), ("COMPILE-ERROR", "FAIL"))

    def test_execution_timeout_fails(self):
        calls = []

        def fake(cmd, **k):
            calls.append(cmd)
            if "-o" in cmd:
                return subprocess.CompletedProcess(cmd, 0, "", "")
            raise subprocess.TimeoutExpired(cmd, M.TIMEOUT)
        with mock.patch.object(M.subprocess, "run", fake):
            r = M.run("LTS", "W01")
        self.assertEqual((r["status"], r["gate"]), ("TIMEOUT", "FAIL"))
        self.assertTrue(any("-o" not in c for c in calls))

    def test_execution_error_fails(self):
        def fake(cmd, **k):
            return subprocess.CompletedProcess(cmd, 0 if "-o" in cmd else 1, "", "boom")
        with mock.patch.object(M.subprocess, "run", fake):
            r = M.run("LTS", "W01")
        self.assertEqual((r["status"], r["gate"]), ("ERROR", "FAIL"))

    def test_execution_output_without_nv_fails(self):
        out = "\n".join(l for l in perfect_lines("W01") if '"nv"' not in l)

        def fake(cmd, **k):
            return subprocess.CompletedProcess(cmd, 0, "" if "-o" in cmd else out, "")
        with mock.patch.object(M.subprocess, "run", fake):
            r = M.run("LTS", "W01")
        self.assertEqual((r["status"], r["gate"]), ("OK", "FAIL"))

    def test_execution_perfect_output_passes(self):
        out = "\n".join(perfect_lines("W01"))

        def fake(cmd, **k):
            return subprocess.CompletedProcess(cmd, 0, "" if "-o" in cmd else out, "")
        with mock.patch.object(M.subprocess, "run", fake):
            r = M.run("LTS", "W01")
        self.assertEqual((r["status"], r["gate"]), ("OK", "PASS"))


class ExitCode(unittest.TestCase):
    def _main(self, results):
        it = iter(results)
        with mock.patch.object(M, "run", lambda rep, scen: next(it)), \
                contextlib.redirect_stdout(io.StringIO()):
            with self.assertRaises(SystemExit) as e:
                M.main(["LTS"])
        return e.exception.code

    def _ok(self, scen, gate="PASS"):
        return {"rep": "LTS", "scenario": scen, "status": "OK", "seconds": 0, "gate": gate,
                "gate_reasons": [], "oracle_histories": 1, "accepted_not_spec_valid_le_K": 0,
                "nv_histories": 1, "violations": {c: 0 for c in M.CLAUSES}}

    def test_all_pass_exits_zero(self):
        self.assertEqual(self._main([self._ok(s) for s in M.SCENARIOS]), 0)

    def test_one_timeout_exits_nonzero(self):
        rs = [self._ok(s) for s in M.SCENARIOS]
        rs[3] = {"rep": "LTS", "scenario": "W04", "status": "TIMEOUT", "seconds": 600,
                 "gate": "FAIL", "gate_reasons": ["status TIMEOUT"]}
        self.assertEqual(self._main(rs), 1)

    def test_one_gate_fail_exits_nonzero(self):
        rs = [self._ok(s) for s in M.SCENARIOS]
        rs[0]["gate"], rs[0]["gate_reasons"] = "FAIL", ["NV missing: 1"]
        self.assertEqual(self._main(rs), 1)

    def test_unknown_rep_exits_nonzero(self):
        with contextlib.redirect_stdout(io.StringIO()), self.assertRaises(SystemExit) as e:
            M.main(["XYZ"])
        self.assertEqual(e.exception.code, 2)


if __name__ == "__main__":
    unittest.main(verbosity=1)
