"""CF-R02-B-P1-R1 REV-001 regressions: M6 witness input contract.

Separate from acceptance_base.py so the original 706 checks stay countable on
their own. Run: python3 -I -B acceptance_m6_inputs.py
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import cfr02b_oracle_base as O  # noqa: E402

CHECKS = 0
FAILS = []
A = lambda *s: frozenset(s)  # noqa: E731


def check(cond, msg):
    global CHECKS
    CHECKS += 1
    if not cond:
        FAILS.append(msg)
        print("FAIL:", msg)


def run(qid, verdict, facts):
    try:
        return O.validate_explanation(qid, verdict, facts)
    except Exception as exc:  # any uncontrolled exception is a failure
        return {"status": "EXCEPTION", "exc": repr(exc)}


def malformed(qid, verdict, facts, label):
    r = run(qid, verdict, facts)
    check(r["status"] == "MALFORMED" and r["valid"] is False and r["V1"] is None
          and r["V2"] is None and r["V3"] is None and r["errors"],
          "%s -> MALFORMED (got %r)" % (label, r))


def status(qid, verdict, facts, want, label, **vs):
    r = run(qid, verdict, facts)
    ok = r["status"] == want and all(r.get(k) == v for k, v in vs.items())
    check(ok, "%s -> %s %r (got %r)" % (label, want, vs, r))


def main():
    # 1. The five independently reproduced defects (Q09, W03, verdict ENABLED).
    malformed("Q09", "ENABLED", {("CNT", "submitP2", True)}, "D1 CNT count True")
    malformed("Q09", "ENABLED", {("CNT", "submitP2", 1.0)}, "D2 CNT count 1.0")
    malformed("Q09", "ENABLED", {("CNT", "bogus", 0)}, "D3 CNT unknown event")
    malformed("Q09", "ENABLED", [("ABS", ["bogus"])], "D4 ABS unknown event")
    malformed("Q09", "ENABLED", {("ABS", None)}, "D5 ABS None")
    # Their well-formed counterparts are judged on V2, not as malformed.
    status("Q09", "ENABLED", {("CNT", "submitP2", 1)}, "VALID", "D1' CNT count 1", V2=True)
    status("Q09", "ENABLED", {("CNT", "submitP2", 2)}, "INVALID", "D1'' CNT count 2", V2=False)
    status("Q09", "ENABLED", [("ABS", ["release"])], "VALID", "D4' ABS list container")

    # 2. Arity and constructor.
    malformed("Q05", "DISABLED", {("OCC", "approve1")}, "OCC arity 2")
    malformed("Q05", "DISABLED", {("OCC", "approve1", 1, 2)}, "OCC arity 4")
    malformed("Q02", "DISABLED", {("ABS", A("approveM"), 0)}, "ABS arity 3")
    malformed("Q13", "ENABLED", {("CNT", "resubmit", 0, 0)}, "CNT arity 4")
    malformed("Q10", "ENABLED", {("LAST", A("approve"))}, "LAST arity 2")
    malformed("Q03", "DISABLED", {("STATUS",)}, "STATUS arity 1")
    malformed("Q03", "DISABLED", {("STATUS", "Rejected", 0)}, "STATUS arity 3")
    malformed("Q05", "DISABLED", {("NEXT", "approve1", 1)}, "unknown constructor")
    malformed("Q05", "DISABLED", {("occ", "approve1", 1)}, "constructor is case-sensitive")
    malformed("Q05", "DISABLED", {()}, "empty tuple")
    malformed("Q05", "DISABLED", [["OCC", "approve1", 1]], "list instead of fact tuple")
    malformed("Q05", "DISABLED", [None], "None fact")
    malformed("Q05", "DISABLED", [("OCC", None, 1)], "None event")
    malformed("Q05", "DISABLED", [("OCC", "approve1", None)], "None position")

    # 3. Positions.
    malformed("Q05", "DISABLED", {("OCC", "approve1", -1)}, "negative OCC position")
    malformed("Q10", "ENABLED", {("LAST", A("approve", "revoke"), -1)}, "negative LAST position")
    malformed("Q35", "DISABLED", {("FIRST", A("verifyId"), True)}, "bool FIRST position")
    malformed("Q05", "DISABLED", {("OCC", "approve1", 1.0)}, "float OCC position")
    status("Q05", "DISABLED", {("OCC", "approve1", 99)}, "INVALID",
           "out-of-range OCC position is well formed but false", V2=False)
    status("Q10", "ENABLED", {("LAST", A("approve", "revoke"), 7), ("OCC", "approve", 1)},
           "INVALID", "out-of-range LAST position", V2=False)

    # 4. Ranges and counts.
    malformed("Q02", "DISABLED", {("ABS", A("approveM"), 1, 0)}, "ABS range a > b")
    malformed("Q02", "DISABLED", {("ABS", A("approveM"), -1, 1)}, "ABS negative range start")
    malformed("Q13", "ENABLED", {("CNT", "resubmit", 0, 2, 1)}, "CNT range a > b")
    malformed("Q13", "ENABLED", {("CNT", "resubmit", -1)}, "negative count")
    malformed("Q13", "ENABLED", {("CNT", "resubmit", False)}, "bool count False")
    status("Q02", "DISABLED", {("ABS", A("approveM"), 0, 9)}, "INVALID",
           "ABS range end beyond |h| is well formed but false", V2=False)
    status("Q02", "DISABLED", {("ABS", A("approveM"), 1, 1)}, "INVALID",
           "empty half-open range is true but not the accepted pattern", V2=True, V3=False)
    status("Q13", "ENABLED", {("CNT", "resubmit", 5)}, "INVALID",
           "count above |h| is well formed but false", V2=False)

    # 5. Statuses.
    malformed("Q03", "DISABLED", {("STATUS", "Bogus")}, "unknown status")
    malformed("Q03", "DISABLED", {("STATUS", "Open")}, "status of another scenario")
    malformed("Q03", "DISABLED", {("STATUS", None)}, "None status")
    status("Q03", "DISABLED", {("STATUS", "Pending")}, "INVALID",
           "known but untrue status", V2=False)

    # 6. Event-set containers and elements.
    malformed("Q02", "DISABLED", {("ABS", "approveM")}, "str as event set")
    malformed("Q02", "DISABLED", {("ABS", 5)}, "int as event set")
    malformed("Q02", "DISABLED", [("ABS", {"approveM": 1})], "dict as event set")
    # P1-R2 (REV-001-R1): empty event sets are well formed, evaluated by the fact semantics.
    status("Q02", "DISABLED", {("ABS", frozenset())}, "INVALID",
           "ABS(empty) is true but not the accepted pattern", V2=True, V3=False)
    status("Q02", "DISABLED", [("ABS", [])], "INVALID", "ABS([]) list form", V2=True, V3=False)
    status("Q02", "DISABLED", {("ABS", A("approveM")), ("ABS", frozenset(), 0, 1)}, "VALID",
           "witness plus a true ABS(empty, 0, 1)")
    status("Q10", "ENABLED", {("LAST", frozenset(), 1), ("OCC", "approve", 1)}, "INVALID",
           "LAST(empty, i) is false", V2=False)
    status("Q35", "DISABLED", {("FIRST", (), 0)}, "INVALID", "FIRST(empty, i) is false", V2=False)
    malformed("Q02", "DISABLED", {("ABS", frozenset(), 2, 1)}, "ABS(empty) with a > b")
    malformed("Q02", "DISABLED", {("ABS", A("approveM", "bogus"))}, "unknown element")
    malformed("Q02", "DISABLED", {("ABS", (1, 2))}, "non-str elements")
    malformed("Q02", "DISABLED", {("ABS", ("approveM", None))}, "None element")
    status("Q02", "DISABLED", [("ABS", ("approveM",))], "VALID", "tuple event set")
    status("Q02", "DISABLED", [("ABS", {"approveM"})], "VALID", "set event set")

    # 7. Verdict, query id and fact-set container.
    malformed("Q09", True, set(), "bool verdict")
    malformed("Q09", None, set(), "None verdict")
    malformed("Q09", "enabled", set(), "lower-case verdict")
    malformed("Q09", 1, set(), "int verdict")
    malformed("Q99", "ENABLED", set(), "unknown query id")
    malformed(None, "ENABLED", set(), "None query id")
    malformed("Q09", "ENABLED", None, "None fact set")
    malformed("Q09", "ENABLED", "OCC", "str fact set")
    malformed("Q09", "ENABLED", ("OCC", "submitP2", 0), "bare fact as fact set")
    malformed("Q09", "ENABLED", {"k": 1}, "dict fact set")
    r = run("Q09", "ENABLED", [("OCC", "bogus", 0), ("ABS", None)])
    check(r["status"] == "MALFORMED" and len(r["errors"]) == 2, "all errors reported (%r)" % r)
    malformed("Q09", "MAYBE", [("OCC", "submitP2", 0)], "bad verdict with good facts")

    # 8. Well-formed failures stay distinguishable from malformed input.
    status("Q09", "DISABLED", set(), "INVALID", "wrong verdict -> V1 failure",
           V1=False, V2=True, V3=True)
    status("Q05", "DISABLED", {("OCC", "approve1", 0)}, "INVALID", "false fact -> V2 failure",
           V1=True, V2=False)
    status("Q05", "DISABLED", {("OCC", "submit", 0)}, "INVALID", "no pattern -> V3 failure",
           V1=True, V2=True, V3=False)

    # 9. Extra valid facts do not break a witness; containers are interchangeable.
    w10 = [("LAST", A("approve", "revoke"), 1), ("OCC", "approve", 1)]
    status("Q10", "ENABLED", set(w10), "VALID", "Q10 base witness")
    status("Q10", "ENABLED", set(w10) | {("OCC", "submit", 0), ("STATUS", "Pending"),
                                         ("CNT", "revoke", 0), ("ABS", A("revoke"))},
           "VALID", "Q10 witness + extra true facts")
    status("Q10", "ENABLED", w10, "VALID", "Q10 witness as list")
    status("Q10", "ENABLED", tuple(w10), "VALID", "Q10 witness as tuple")
    status("Q10", "ENABLED", frozenset(w10), "VALID", "Q10 witness as frozenset")
    status("Q09", "ENABLED", {("OCC", "submitP2", 0), ("OCC", "approveP1", 1)}, "VALID",
           "Q09 empty pattern + extra true facts")

    # 10. Multiple accepted witness patterns.
    status("Q13", "ENABLED", {("CNT", "resubmit", 0)}, "VALID", "Q13 alt 1 (CNT < 2)")
    status("Q13", "ENABLED", {("ABS", A("resubmit"))}, "VALID", "Q13 alt 2 (ABS)")
    status("Q13", "ENABLED", {("CNT", "resubmit", 0), ("ABS", A("resubmit"))}, "VALID",
           "Q13 both alternatives")
    status("Q14", "DISABLED", {("CNT", "resubmit", 2)}, "VALID", "Q14 alt 1 (CNT >= 2)")
    status("Q14", "DISABLED", {("OCC", "resubmit", 2), ("OCC", "resubmit", 4)}, "VALID",
           "Q14 alt 2 (two OCC)")
    status("Q26", "DISABLED", {("LAST", A("approve"), 1), ("CNT", "tick", 2, 2, 4)}, "VALID",
           "Q26 alt 1 (LAST + CNT)")
    status("Q26", "DISABLED", {("LAST", A("approve"), 1), ("OCC", "tick", 2), ("OCC", "tick", 3)},
           "VALID", "Q26 alt 2 (LAST + ordered OCC)")
    status("Q11", "DISABLED", {("ABS", A("approve"))}, "INVALID",
           "Q11 unsatisfiable alternative stays V2-false (DEV-P1-09)", V2=False)
    status("Q35", "DISABLED", {("ABS", A("verifyId"))}, "INVALID",
           "Q35 unsatisfiable alternative stays V2-false (DEV-P1-09)", V2=False)

    # 11. fact_true is total on malformed input and never raises.
    h = ("submitP2", "approveP1")
    for f in [("CNT", "submitP2", True), ("ABS", None), ("ABS", ["bogus"]), None, (), ["OCC"],
              ("OCC", "submitP2", -1), ("LAST", 3, 0), ("STATUS", 5)]:
        try:
            v = O.fact_true(h, f, O.SCENARIOS["W03"])
        except Exception as exc:
            v = exc
        check(v is False, "fact_true(%r) is False (got %r)" % (f, v))

    # 12. PR #3 review: exception-safe, bounded diagnostics for malformed values.
    big = -(10 ** 5000)  # repr() of this raises ValueError under the default digit limit

    class BadRepr:
        def __repr__(self):
            raise RuntimeError("repr fails")

    for label, qid, verdict, facts in [
            ("huge negative OCC position", "Q09", "ENABLED", [("OCC", "submitP2", big)]),
            ("huge negative CNT count", "Q09", "ENABLED", [("CNT", "submitP2", big)]),
            ("huge range start > end", "Q02", "DISABLED", [("ABS", ["approveM"], 10 ** 5000, 0)]),
            ("huge int as constructor", "Q09", "ENABLED", [(big, 1)]),
            ("huge int as event", "Q09", "ENABLED", [("OCC", big, 0)]),
            ("huge int as status", "Q03", "DISABLED", [("STATUS", big)]),
            ("huge int as query id", big, "ENABLED", []),
            ("huge int as verdict", "Q09", big, []),
            ("unrepresentable constructor", "Q09", "ENABLED", [(BadRepr(), 1)]),
            ("unrepresentable verdict", "Q09", BadRepr(), [])]:
        r = run(qid, verdict, facts)
        check(r["status"] == "MALFORMED" and all(len(x) <= 300 for x in r["errors"]),
              "%s -> MALFORMED with bounded errors (got status %s)" % (label, r["status"]))
    status("Q09", "ENABLED", [("OCC", "submitP2", 10 ** 5000)], "INVALID",
           "huge non-negative position is well formed but false", V2=False)

    # 13. PR #3 review: Q26 ordered-OCC pattern without the cubic search; same semantics.
    import itertools
    import time
    pat = O.M6_PATTERNS["Q26"]["patterns"][1]
    h26 = O.M6_PATTERNS["Q26"]["history"]

    def reference(facts):  # the original triple search, kept here as the oracle for this test
        occs = [p for p in O._occ(h26, facts, "tick") if O._num(p)]
        return any(O._num(i) and i < j < k for i in O._last(h26, facts, {"approve"})
                   for j in occs for k in occs)
    pool = [("LAST", A("approve"), i) for i in range(4)] + [("OCC", "tick", j) for j in range(4)]
    agree = all(pat(h26, list(c)) == reference(list(c))
                for n in range(5) for c in itertools.combinations(pool, n))
    check(agree, "Q26 ordered pattern equals the triple search on all subsets of 8 facts (<=4)")
    many = [("LAST", A("approve"), 1)] * 1000 + [("OCC", "tick", 2)] * 1000
    t0 = time.perf_counter()
    status("Q26", "DISABLED", many, "INVALID", "Q26 1000+1000 duplicate facts, no witness",
           V2=True, V3=False)
    # Elapsed time is diagnostic only (hardware-dependent), not an acceptance criterion.
    print("diagnostic: Q26 duplicate-fact case took %.3f s" % (time.perf_counter() - t0))
    status("Q26", "DISABLED", many + [("OCC", "tick", 3)], "VALID",
           "Q26 duplicates plus OCC(tick, 3) is a witness")

    print("checks: %d  failures: %d" % (CHECKS, len(FAILS)))
    return 1 if FAILS else 0


if __name__ == "__main__":
    sys.exit(main())
