"""CF-R02-B-P1 base oracle acceptance (corpus v1.2 §3 O2), BASE vectors only.

Expected values were transcribed by hand from corpus §1.3, §2, §4, §5.1, §7 and §8 by the
acceptance author, separately from the oracle author (who implemented the oracle in a fresh
session from the corpus alone). This file contains no sealed material.

Usage:  python3 -I acceptance_base.py  >  logs/acceptance_base.log
Exit status 0 iff every check passes. Discrepancies are reported, never silently fixed.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import cfr02b_oracle_base as O  # noqa: E402

FAILS = []
CHECKS = 0


def check(cond, label):
    global CHECKS
    CHECKS += 1
    if not cond:
        FAILS.append(label)
        print("FAIL", label)


def S(*xs):
    return frozenset(xs)


def H(s):
    return tuple(s.split()) if s else ()


# ---------------------------------------------------------------- §2 expected outputs
# (scenario, history, obs, enabled) ; obs None means "invalid"
OUTPUTS = [
    ("W01", "", "Draft", S("submit")),
    ("W01", "submit", "Pending", S("approveM", "reject")),
    ("W01", "submit approveM", "Pending", S("approveF", "reject")),
    ("W01", "submit approveM approveF", "Pending", S("reject", "release")),
    ("W01", "submit approveM approveF release", "Released", S()),
    ("W01", "submit approveF", None, None),
    ("W01", "submit release", None, None),
    ("W01", "submit reject", "Rejected", S()),
    ("W01", "submit approveM reject", "Rejected", S()),
    ("W02", "submit", "Pending", S("approve1", "approve2", "reject")),
    ("W02", "submit approve1", "Pending", S("approve2", "reject")),
    ("W02", "submit approve2", "Pending", S("approve1", "reject")),
    ("W02", "submit approve2 approve1", "Pending", S("reject", "release")),
    ("W02", "submit approve1 approve2", "Pending", S("reject", "release")),
    ("W02", "submit approve1 approve1", None, None),
    ("W03", "", "Draft", S("submitP1", "submitP2")),
    ("W03", "submitP1", "Pending", S("approveP2")),
    ("W03", "submitP2", "Pending", S("approveP1")),
    ("W03", "submitP1 approveP2", "Approved", S("release")),
    ("W03", "submitP2 approveP1", "Approved", S("release")),
    ("W03", "submitP1 approveP1", None, None),
    ("W04", "submit", "Pending", S("approve")),
    ("W04", "submit approve", "Pending", S("revoke", "release")),
    ("W04", "submit approve revoke", "Pending", S("approve")),
    ("W04", "submit approve revoke approve", "Pending", S("revoke", "release")),
    ("W04", "submit revoke", None, None),
    ("W05", "submit reject", "Rejected", S("resubmit")),
    ("W05", "submit reject resubmit reject", "Rejected", S("resubmit")),
    ("W05", "submit reject resubmit reject resubmit reject", "Rejected", S()),
    ("W05", "submit", "Pending", S("approve", "reject")),
    ("W05", "submit reject resubmit", "Pending", S("approve", "reject")),
    ("W05", "submit reject resubmit reject resubmit", "Pending", S("approve", "reject")),
    ("W05", "submit reject resubmit reject resubmit reject resubmit", None, None),
    ("W05", "submit approve", "Approved", S("release")),
    ("W05", "submit reject resubmit approve", "Approved", S("release")),
    ("W06", "", "LoggedOut", S("login")),
    ("W06", "login", "Active", S("view", "stepup", "logout")),
    ("W06", "login stepup", "Active", S("view", "transfer", "logout")),
    ("W06", "login stepup transfer", "Active", S("view", "stepup", "logout")),
    ("W06", "login stepup logout login", "Active", S("view", "stepup", "logout")),
    ("W06", "login stepup logout login transfer", None, None),
    ("W07", "delegate", "Draft", S("undelegate", "submit")),
    ("W07", "submit approveO", "Approved", S("release")),
    ("W07", "submit", "Pending", S("delegate", "approveO")),
    ("W07", "submit delegate", "Pending", S("undelegate", "approveO", "approveD")),
    ("W07", "delegate undelegate submit", "Pending", S("delegate", "approveO")),
    ("W08", "submitLow", "Pending", S("approve")),
    ("W08", "submitHigh", "Pending", S("escalate")),
    ("W08", "submitHigh escalate", "Pending", S("approve")),
    ("W09", "submit tick", "Pending", S("approve", "tick")),
    ("W09", "submit approve", "Approved", S("tick", "release")),
    ("W09", "submit approve tick", "Approved", S("tick", "release")),
    ("W09", "submit approve tick tick", "Approved", S("approve", "tick")),
    ("W09", "submit approve tick release", "Released", S()),
    ("W09", "submit approve tick tick release", None, None),
    ("W09", "submit approve tick tick approve", "Approved", S("tick", "release")),
    ("W10", "open", "Open", S("refund", "close")),
    ("W10", "open refund", "Open", S("refund", "close")),
    ("W10", "open refund refund", "Open", S("close")),
    ("W10", "open refund refund refund", None, None),
    ("W10", "open close", "Closed", S()),
    ("W10", "open refund close", "Closed", S()),
    ("W11", "", "Normal", S("grant", "override")),
    ("W11", "override", "Emergency", S("access", "review")),
    ("W11", "override review", "Normal", S("grant", "override")),
    ("W11", "override access access", "Emergency", S("access", "review")),
    ("W11", "override review override review", "Normal", S("grant")),
    ("W11", "grant", "Normal", S("access", "override")),
    ("W11", "grant access", "Normal", S("access", "override")),
    ("W12", "", "Setup", S("verifyId", "linkAccount")),
    ("W12", "verifyId", "Setup", S("linkAccount")),
    ("W12", "linkAccount", "Setup", S("verifyId")),
    ("W12", "verifyId linkAccount", "Setup", S("enableTransfers")),
    ("W12", "linkAccount verifyId", "Setup", S("relink")),
    ("W12", "linkAccount verifyId relink", "Setup", S("enableTransfers")),
    ("NC1", "open", "New", S("start")),
    ("NC1", "open start", "InProgress", S("resolve")),
    ("NC1", "open start resolve", "Resolved", S("reopen", "close")),
    ("NC1", "open start resolve reopen", "InProgress", S("resolve")),
    ("NC2", "submit", "Pending", S("comment", "approve")),
    ("NC2", "submit comment comment", "Pending", S("comment", "approve")),
]

# §1.3: structurally valid but history-invalid
STRUCT_ONLY = [("W01", "submit release", "Released")]

# §2 / §4 bounds and finite longest valid lengths
BOUNDS = {"W01": (5, 4), "W02": (5, 4), "W03": (4, 3), "W04": (6, None), "W05": (8, 7),
          "W06": (7, None), "W07": (7, None), "W08": (5, 4), "W09": (8, None),
          "W10": (5, 4), "W11": (7, None), "W12": (5, 4), "NC1": (7, None), "NC2": (6, None)}
ALPHABET_SIZE = {"W01": 5, "W02": 5, "W03": 5, "W04": 4, "W05": 5, "W06": 5, "W07": 6,
                 "W08": 5, "W09": 4, "W10": 3, "W11": 4, "W12": 4, "NC1": 5, "NC2": 4}

# §5.1 NV sets (divergent, control and equal-next-step histories; M2; M6; additional)
NV = {
    "W01": ["submit", "submit approveM", "submit reject", "submit approveM reject",
            "submit approveM approveF release"],
    "W02": ["submit approve1", "submit approve2", "submit approve1 approve2",
            "submit approve2 approve1", "submit approve2 approve1 release"],
    "W03": ["submitP1", "submitP2", "submitP1 approveP2", "submitP2 approveP1",
            "submitP2 approveP1 release"],
    "W04": ["submit", "submit approve", "submit approve revoke",
            "submit approve revoke approve release", "submit approve revoke approve"],
    "W05": ["submit reject", "submit reject resubmit reject resubmit reject", "submit",
            "submit reject resubmit", "submit approve", "submit reject resubmit approve",
            "submit reject resubmit reject resubmit approve release"],
    "W06": ["login", "login stepup", "login stepup transfer", "login stepup logout login",
            "login stepup transfer logout login view"],
    "W07": ["submit", "submit delegate", "delegate undelegate submit",
            "delegate undelegate submit delegate approveD release"],
    "W08": ["submitLow", "submitHigh", "submitHigh escalate",
            "submitHigh escalate approve release"],
    "W09": ["submit approve", "submit approve tick tick", "submit approve tick",
            "submit approve tick tick approve", "submit tick approve tick tick approve release"],
    "W10": ["open", "open refund refund", "open refund", "open close", "open refund close",
            "open refund refund close"],
    "W11": ["", "override review override review", "grant", "grant access",
            "override access review grant access", "override",
            "override review override review grant access"],
    "W12": ["verifyId linkAccount", "linkAccount verifyId", "linkAccount verifyId relink",
            "linkAccount verifyId relink enableTransfers"],
    "NC1": ["open start resolve", "open start resolve reopen",
            "open start resolve reopen resolve close"],
    "NC2": ["submit comment comment", "submit approve comment",
            "submit comment approve comment release"],
}

# §7 M2 (QH-a is h itself)
M2 = {
    "W01": ("submit approveM approveF release", "Draft Pending Pending Pending Released", 1),
    "W02": ("submit approve2 approve1 release", "Draft Pending Pending Pending Released",
            ("approve2", 1)),
    "W03": ("submitP2 approveP1 release", "Draft Pending Approved Released", "P2"),
    "W04": ("submit approve revoke approve release",
            "Draft Pending Pending Pending Pending Released", 2),
    "W05": ("submit reject resubmit reject resubmit approve release",
            "Draft Pending Rejected Pending Rejected Pending Approved Released", 2),
    "W06": ("login stepup transfer logout login view",
            "LoggedOut Active Active Active LoggedOut Active Active", 4),
    "W07": ("delegate undelegate submit delegate approveD release",
            "Draft Draft Draft Pending Pending Approved Released", 2),
    "W08": ("submitHigh escalate approve release", "Draft Pending Pending Approved Released",
            "submitHigh"),
    "W09": ("submit tick approve tick tick approve release",
            "Draft Pending Pending Approved Approved Approved Approved Released", 2),
    "W10": ("open refund refund close", "NotOpen Open Open Open Closed", 2),
    "W11": ("override access review grant access",
            "Normal Emergency Emergency Normal Normal Normal", [1]),
    "W12": ("linkAccount verifyId relink enableTransfers", "Setup Setup Setup Setup Live", True),
    "NC1": ("open start resolve reopen resolve close",
            "Draft New InProgress Resolved InProgress Resolved Closed", 2),
    "NC2": ("submit comment approve comment release",
            "Draft Pending Pending Approved Approved Released", 2),
}

# §8 M6: (scenario, history, event, expected verdict, [(witness facts, expected valid)])
A = lambda *s: frozenset(s)  # noqa: E731
M6 = {
    "Q01": ("W01", "submit approveM", "approveF", "ENABLED",
            [({("OCC", "approveM", 1), ("ABS", A("approveF"))}, True)]),
    "Q02": ("W01", "submit", "approveF", "DISABLED", [({("ABS", A("approveM"))}, True)]),
    "Q03": ("W01", "submit approveM reject", "approveF", "DISABLED",
            [({("STATUS", "Rejected")}, True)]),
    "Q04": ("W02", "submit approve1", "approve2", "ENABLED", [({("ABS", A("approve2"))}, True)]),
    "Q05": ("W02", "submit approve1", "approve1", "DISABLED", [({("OCC", "approve1", 1)}, True)]),
    "Q06": ("W02", "submit approve2 approve1", "release", "ENABLED",
            [({("OCC", "approve1", 2), ("OCC", "approve2", 1)}, True)]),
    "Q07": ("W03", "submitP1", "approveP2", "ENABLED", [({("OCC", "submitP1", 0)}, True)]),
    "Q08": ("W03", "submitP1", "approveP1", "DISABLED", [({("OCC", "submitP1", 0)}, True)]),
    "Q09": ("W03", "submitP2 approveP1", "release", "ENABLED", [(set(), True)]),
    "Q10": ("W04", "submit approve", "release", "ENABLED",
            [({("LAST", A("approve", "revoke"), 1), ("OCC", "approve", 1)}, True)]),
    "Q11": ("W04", "submit approve revoke", "release", "DISABLED",
            [({("LAST", A("approve", "revoke"), 2), ("OCC", "revoke", 2)}, True),
             ({("ABS", A("approve"))}, False)]),  # 2nd alternative is false on this history
    "Q12": ("W04", "submit approve revoke approve", "release", "ENABLED",
            [({("LAST", A("approve", "revoke"), 3), ("OCC", "approve", 3)}, True),
             ({("OCC", "approve", 1)}, False),
             ({("LAST", A("approve", "revoke"), 1), ("OCC", "approve", 1)}, False)]),
    "Q13": ("W05", "submit reject", "resubmit", "ENABLED",
            [({("CNT", "resubmit", 0)}, True), ({("ABS", A("resubmit"))}, True)]),
    "Q14": ("W05", "submit reject resubmit reject resubmit reject", "resubmit", "DISABLED",
            [({("CNT", "resubmit", 2)}, True),
             ({("OCC", "resubmit", 2), ("OCC", "resubmit", 4)}, True)]),
    "Q15": ("W05", "submit reject resubmit approve", "release", "ENABLED", [(set(), True)]),
    "Q16": ("W06", "login stepup", "transfer", "ENABLED",
            [({("LAST", A("login"), 0), ("LAST", A("stepup", "transfer"), 1),
               ("OCC", "stepup", 1)}, True)]),
    "Q17": ("W06", "login", "transfer", "DISABLED",
            [({("LAST", A("login"), 0), ("ABS", A("stepup"), 1, 1)}, True),
             ({("ABS", A("stepup"))}, True)]),
    "Q18": ("W06", "login stepup logout login", "transfer", "DISABLED",
            [({("LAST", A("login"), 3), ("ABS", A("stepup"), 4, 4)}, True),
             ({("ABS", A("stepup"))}, False)]),
    "Q19": ("W07", "submit delegate", "approveD", "ENABLED",
            [({("LAST", A("delegate", "undelegate"), 1), ("OCC", "delegate", 1)}, True)]),
    "Q20": ("W07", "submit", "approveD", "DISABLED", [({("ABS", A("delegate"))}, True)]),
    "Q21": ("W07", "delegate undelegate submit", "approveD", "DISABLED",
            [({("LAST", A("delegate", "undelegate"), 1), ("OCC", "undelegate", 1)}, True)]),
    "Q22": ("W08", "submitHigh", "escalate", "ENABLED",
            [({("OCC", "submitHigh", 0), ("ABS", A("escalate"))}, True)]),
    "Q23": ("W08", "submitHigh", "approve", "DISABLED",
            [({("OCC", "submitHigh", 0), ("ABS", A("escalate"))}, True)]),
    "Q24": ("W08", "submitLow", "approve", "ENABLED",
            [({("ABS", A("submitHigh"))}, True), ({("OCC", "submitLow", 0)}, True)]),
    "Q25": ("W09", "submit approve tick", "release", "ENABLED",
            [({("LAST", A("approve"), 1), ("CNT", "tick", 1, 2, 3)}, True)]),
    "Q26": ("W09", "submit approve tick tick", "release", "DISABLED",
            [({("LAST", A("approve"), 1), ("CNT", "tick", 2, 2, 4)}, True),
             ({("LAST", A("approve"), 1), ("OCC", "tick", 2), ("OCC", "tick", 3)}, True)]),
    "Q27": ("W09", "submit approve tick tick approve", "release", "ENABLED",
            [({("LAST", A("approve"), 4), ("CNT", "tick", 0, 5, 5)}, True),
             ({("LAST", A("approve"), 1), ("CNT", "tick", 2, 2, 5)}, False)]),
    "Q28": ("W10", "open", "refund", "ENABLED",
            [({("CNT", "refund", 0)}, True), ({("ABS", A("refund"))}, True)]),
    "Q29": ("W10", "open refund refund", "refund", "DISABLED",
            [({("CNT", "refund", 2)}, True),
             ({("OCC", "refund", 1), ("OCC", "refund", 2)}, True)]),
    "Q30": ("W10", "open refund close", "refund", "DISABLED", [({("STATUS", "Closed")}, True)]),
    "Q31": ("W11", "grant", "access", "ENABLED", [({("OCC", "grant", 0)}, True)]),
    "Q32": ("W11", "override review override review", "override", "DISABLED",
            [({("CNT", "override", 2)}, True),
             ({("OCC", "override", 0), ("OCC", "override", 2)}, True)]),
    "Q33": ("W11", "override", "access", "ENABLED", [(set(), True)]),
    "Q34": ("W12", "verifyId linkAccount", "enableTransfers", "ENABLED",
            [({("OCC", "verifyId", 0), ("OCC", "linkAccount", 1)}, True)]),
    "Q35": ("W12", "linkAccount verifyId", "enableTransfers", "DISABLED",
            [({("FIRST", A("verifyId"), 1), ("ABS", A("linkAccount", "relink"), 2, 2)}, True),
             ({("ABS", A("verifyId"))}, False)]),
    "Q36": ("W12", "linkAccount verifyId relink", "enableTransfers", "ENABLED",
            [({("OCC", "verifyId", 1), ("OCC", "relink", 2)}, True)]),
    "Q37": ("NC1", "open start resolve", "close", "ENABLED", [(set(), True)]),
    "Q38": ("NC1", "open start resolve reopen", "close", "DISABLED",
            [({("STATUS", "InProgress")}, True)]),
    "Q39": ("NC2", "submit comment comment", "approve", "ENABLED", [(set(), True)]),
    "Q40": ("NC2", "submit approve comment", "approve", "DISABLED",
            [({("STATUS", "Approved")}, True)]),
}


def main():
    sc = O.SCENARIOS
    check(sorted(sc) == sorted(BOUNDS), "14 base scenarios present")
    check(O.SPEC_SHA256 == "d0ea92a07cc96dfc1a974f0bd5bb7b6efe894e8e2ca650c500124e1d8447de83",
          "spec hash")
    for n, s in sc.items():
        check(len(s.events) == ALPHABET_SIZE[n], f"{n} |Σ|")
    # expected outputs
    for n, h, q, en in OUTPUTS:
        s, h = sc[n], H(h)
        if q is None:
            check(not s.valid(h), f"{n} {list(h)} invalid")
        else:
            check(s.valid(h), f"{n} {list(h)} valid")
            if s.valid(h):
                check(s.obs(h) == q, f"{n} {list(h)} obs={s.obs(h)} expected {q}")
                check(s.enabled(h) == en, f"{n} {list(h)} enabled={sorted(s.enabled(h))}"
                      f" expected {sorted(en)}")
    for n, h, q in STRUCT_ONLY:
        s, h = sc[n], H(h)
        check(s.obs(h) == q and not s.valid(h), f"{n} {list(h)} structurally valid, invalid")
    # bounds
    for n, (K, longest) in BOUNDS.items():
        s = sc[n]
        check(s.K == K, f"{n} K={s.K} expected {K}")
        hs = O.enumerate_valid(s)
        mx = max(len(h) for h in hs)
        if longest is not None:
            check(mx == longest, f"{n} longest valid={mx} expected {longest}")
        else:
            check(mx == K, f"{n} unbounded: valid histories reach K ({mx})")
        check(len(set(hs)) == len(hs), f"{n} enumeration has no duplicates")
        check(all(s.valid(h) for h in hs), f"{n} enumeration only valid histories")
    # NV
    nv_total = 0
    for n, hs in NV.items():
        for h in hs:
            nv_total += 1
            check(sc[n].valid(H(h)), f"NV {n} {h!r} valid")
            check(len(H(h)) < sc[n].K, f"NV {n} {h!r} length < K")
    # M2
    for n, (h, stat, qc) in M2.items():
        h = H(h)
        check(sc[n].valid(h) and len(h) < sc[n].K, f"M2 {n} history valid and < K")
        ans = O.m2_answers(n, h)
        check(list(ans["QH-a"]) == list(h), f"M2 {n} QH-a")
        check(list(ans["QH-b"]) == stat.split(), f"M2 {n} QH-b {ans['QH-b']}")
        got = ans["QH-c"]
        if isinstance(qc, tuple):
            got = tuple(got) if isinstance(got, (list, tuple)) else got
        if isinstance(qc, list):
            got = sorted(got) if isinstance(got, (list, set, frozenset, tuple)) else got
        check(got == qc, f"M2 {n} QH-c={ans['QH-c']!r} expected {qc!r}")
    # M6
    en = dis = 0
    for qid, (n, h, e, verdict, wits) in M6.items():
        h = H(h)
        check(sc[n].valid(h), f"{qid} history valid")
        v = O.m6_verdict(n, h, e)
        check(v == verdict, f"{qid} verdict={v} expected {verdict}")
        en += verdict == "ENABLED"
        dis += verdict == "DISABLED"
        for facts, ok in wits:
            r = O.validate_explanation(qid, verdict, facts)
            check(bool(r["valid"]) == ok, f"{qid} witness {sorted(map(str, facts))} "
                  f"valid={r['valid']} expected {ok} ({r})")
        # a false fact must invalidate (V2)
        bad = set(wits[0][0]) | {("OCC", e, len(h) + 5)}
        r = O.validate_explanation(qid, verdict, bad)
        check(not r["valid"] and not r["V2"], f"{qid} false fact rejected by V2")
        # a wrong verdict must invalidate (V1)
        other = "DISABLED" if verdict == "ENABLED" else "ENABLED"
        r = O.validate_explanation(qid, other, set(wits[0][0]))
        check(not r["valid"] and not r["V1"], f"{qid} wrong verdict rejected by V1")
    check(len(M6) == 40 and en == 22 and dis == 18, f"M6 40 queries, 22/18 ({en}/{dis})")
    check(len(M2) * 3 == 42, "M2 42 queries")
    print(f"NV histories checked: {nv_total}")
    print(f"checks: {CHECKS}  failures: {len(FAILS)}")
    return 1 if FAILS else 0


if __name__ == "__main__":
    sys.exit(main())
