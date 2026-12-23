"""CF-R02-B-P1 reference oracle -- BASE module.

Full-history evaluator written directly from the scenario corpus
(CF-R02-B-P0 Scenario Corpus v1.2), sections 1-5, 7, 8 and 10 (PX).
Python 3 standard library only.

Every quantity is recomputed from the complete history on each call;
no state machine, augmentation or incremental trace structure is used.
"""

ORACLE_VERSION = "cfr02b-oracle-1.0"
SPEC_SHA256 = "d0ea92a07cc96dfc1a974f0bd5bb7b6efe894e8e2ca650c500124e1d8447de83"


# ---------------------------------------------------------------------------
# Section 1.4 -- history predicates and absence conventions
# ---------------------------------------------------------------------------

def occurs(h, e):
    """e in h (false if absent)."""
    return e in h


def count(h, e):
    """#e(h); 0 if absent."""
    return sum(1 for x in h if x == e)


def last_pos(h, S):
    """Greatest position i with h_i in S, or None (bottom)."""
    for i in range(len(h) - 1, -1, -1):
        if h[i] in S:
            return i
    return None


def last_S(h, S):
    """Event at the greatest position with h_i in S, or None (bottom)."""
    i = last_pos(h, S)
    return None if i is None else h[i]


def last_S_eq(h, S, x):
    """last_S(h) = x; false when last_S(h) is bottom (section 1.4)."""
    v = last_S(h, S)
    return v is not None and v == x


def first_S(h, S):
    """Least position i with h_i in S, or None (bottom)."""
    for i, x in enumerate(h):
        if x in S:
            return i
    return None


def after(h, e):
    """after_e(h): suffix strictly after the last occurrence of e.
    Undefined (None) when e is absent; callers state the absent case."""
    i = last_pos(h, {e})
    if i is None:
        return None
    return tuple(h[i + 1:])


def exists_chain(h, preds):
    """exists i0 < i1 < ... < ik . preds[0](h_i0) and ... ; false if no positions."""
    def rec(start, k):
        if k == len(preds):
            return True
        for i in range(start, len(h)):
            if preds[k](h[i]) and rec(i + 1, k + 1):
                return True
        return False
    return rec(0, 0)


def is_ev(e):
    return lambda x: x == e


def in_set(S):
    return lambda x: x in S


# ---------------------------------------------------------------------------
# Sections 1.1-1.3 -- scenario semantics
# ---------------------------------------------------------------------------

class Scenario:
    """A scenario: alphabet, statuses, partial st, history conjuncts.

    edges: dict {(q, e): q'} -- the structural status function st.
    hadm_rules: dict {e: fn(scenario, h) -> bool}; events not listed have
    HAdm = true (section 1.1).
    """

    def __init__(self, name, events, statuses, q0, K, edges, hadm_rules):
        self.name = name
        self.events = tuple(events)
        self.statuses = tuple(statuses)
        self.q0 = q0
        self.K = K
        self._edges = dict(edges)
        self._hadm = dict(hadm_rules)
        for (q, e), q2 in self._edges.items():
            assert q in self.statuses and q2 in self.statuses, (name, q, e, q2)
            assert e in self.events, (name, e)
        for e in self._hadm:
            assert e in self.events, (name, e)

    # structural function st : Q x Sigma -> Q (partial)
    def st(self, q, e):
        return self._edges.get((q, e))

    def struct(self, q, e):
        return self.st(q, e) is not None

    # history conjunct
    def hadm(self, h, e):
        h = tuple(h)
        rule = self._hadm.get(e)
        if rule is None:
            return True
        return bool(rule(self, h))

    # obs(h): defined exactly on structurally valid histories
    def obs(self, h):
        q = self.q0
        for e in h:
            q = self.st(q, e)
            if q is None:
                return None
        return q

    def adm(self, h, e):
        h = tuple(h)
        q = self.obs(h)
        if q is None:
            return False
        return self.struct(q, e) and self.hadm(h, e)

    def first_invalid(self, h):
        h = tuple(h)
        for i in range(len(h)):
            if not self.adm(h[:i], h[i]):
                return i
        return None

    def valid(self, h):
        return self.first_invalid(h) is None

    def enabled(self, h):
        h = tuple(h)
        if not self.valid(h):
            raise ValueError("enabled() requires a valid history: %r in %s" % (h, self.name))
        return frozenset(e for e in self.events if self.adm(h, e))

    def stat(self, h):
        h = tuple(h)
        out = []
        for i in range(len(h) + 1):
            q = self.obs(h[:i])
            if q is None:
                raise ValueError("stat() requires a structurally valid history: %r" % (h,))
            out.append(q)
        return out

    def __repr__(self):
        return "Scenario(%s)" % self.name


def make_edges(spec):
    """spec: iterable of (q, events, q')."""
    d = {}
    for q, evs, q2 in spec:
        for e in evs:
            assert (q, e) not in d, (q, e)
            d[(q, e)] = q2
    return d


# ---------------------------------------------------------------------------
# Section 2 -- scenario predicates
# ---------------------------------------------------------------------------

# W03
def submitter(h):
    """X with submitX in h; None (bottom) if no submit occurs."""
    for x in h:
        if x == "submitP1":
            return "P1"
        if x == "submitP2":
            return "P2"
    return None


# W04 / W07 recency
def active_w04(h):
    return last_S_eq(h, {"approve", "revoke"}, "approve")


def delegated(h):
    return last_S_eq(h, {"delegate", "undelegate"}, "delegate")


# W06
def elevated(h):
    if "login" not in h:
        return False
    hp = after(h, "login")
    return last_S_eq(hp, {"stepup", "transfer"}, "stepup")


# W08
def high(h):
    return "submitHigh" in h


# W09
def ticks_since_approve(h):
    if "approve" not in h:
        return 0
    return count(after(h, "approve"), "tick")


def expired(scn, h):
    return scn.obs(h) == "Approved" and ticks_since_approve(h) >= 2


# W11
def granted(h):
    return "grant" in h


# W12
def linked_after_verify(h):
    return exists_chain(h, [is_ev("verifyId"), in_set({"linkAccount", "relink"})])


# PX
def px_renew_ok(h):
    if "borrow" not in h:
        return False
    return "renew" not in after(h, "borrow")


# ---------------------------------------------------------------------------
# Scenario definitions (section 2)
# ---------------------------------------------------------------------------

def _w01():
    ev = ("submit", "approveM", "approveF", "reject", "release")
    st = make_edges([
        ("Draft", ["submit"], "Pending"),
        ("Pending", ["approveM", "approveF"], "Pending"),
        ("Pending", ["reject"], "Rejected"),
        ("Pending", ["release"], "Released"),
    ])
    hadm = {
        "approveM": lambda s, h: "approveM" not in h,
        "approveF": lambda s, h: "approveM" in h and "approveF" not in h,
        "release": lambda s, h: "approveM" in h and "approveF" in h,
    }
    return Scenario("W01", ev, ("Draft", "Pending", "Rejected", "Released"), "Draft", 5, st, hadm)


def _w02():
    ev = ("submit", "approve1", "approve2", "reject", "release")
    st = make_edges([
        ("Draft", ["submit"], "Pending"),
        ("Pending", ["approve1", "approve2"], "Pending"),
        ("Pending", ["reject"], "Rejected"),
        ("Pending", ["release"], "Released"),
    ])
    hadm = {
        "approve1": lambda s, h: "approve1" not in h,
        "approve2": lambda s, h: "approve2" not in h,
        "release": lambda s, h: "approve1" in h and "approve2" in h,
    }
    return Scenario("W02", ev, ("Draft", "Pending", "Rejected", "Released"), "Draft", 5, st, hadm)


def _w03():
    ev = ("submitP1", "submitP2", "approveP1", "approveP2", "release")
    st = make_edges([
        ("Draft", ["submitP1", "submitP2"], "Pending"),
        ("Pending", ["approveP1", "approveP2"], "Approved"),
        ("Approved", ["release"], "Released"),
    ])

    def appr(X):
        def f(s, h):
            sub = submitter(h)
            return sub is not None and X != sub
        return f
    hadm = {"approveP1": appr("P1"), "approveP2": appr("P2")}
    return Scenario("W03", ev, ("Draft", "Pending", "Approved", "Released"), "Draft", 4, st, hadm)


def _w04():
    ev = ("submit", "approve", "revoke", "release")
    st = make_edges([
        ("Draft", ["submit"], "Pending"),
        ("Pending", ["approve", "revoke"], "Pending"),
        ("Pending", ["release"], "Released"),
    ])
    hadm = {
        "approve": lambda s, h: not active_w04(h),
        "revoke": lambda s, h: active_w04(h),
        "release": lambda s, h: active_w04(h),
    }
    return Scenario("W04", ev, ("Draft", "Pending", "Released"), "Draft", 6, st, hadm)


def _w05():
    ev = ("submit", "approve", "reject", "resubmit", "release")
    st = make_edges([
        ("Draft", ["submit"], "Pending"),
        ("Pending", ["approve"], "Approved"),
        ("Pending", ["reject"], "Rejected"),
        ("Rejected", ["resubmit"], "Pending"),
        ("Approved", ["release"], "Released"),
    ])
    hadm = {"resubmit": lambda s, h: count(h, "resubmit") < 2}
    return Scenario("W05", ev, ("Draft", "Pending", "Approved", "Rejected", "Released"),
                    "Draft", 8, st, hadm)


def _w06():
    ev = ("login", "stepup", "view", "transfer", "logout")
    st = make_edges([
        ("LoggedOut", ["login"], "Active"),
        ("Active", ["logout"], "LoggedOut"),
        ("Active", ["stepup", "view", "transfer"], "Active"),
    ])
    hadm = {
        "stepup": lambda s, h: not elevated(h),
        "transfer": lambda s, h: elevated(h),
    }
    return Scenario("W06", ev, ("LoggedOut", "Active"), "LoggedOut", 7, st, hadm)


def _w07():
    ev = ("submit", "delegate", "undelegate", "approveO", "approveD", "release")
    st = make_edges([
        ("Draft", ["submit"], "Pending"),
        ("Pending", ["approveO", "approveD"], "Approved"),
        ("Approved", ["release"], "Released"),
        ("Draft", ["delegate", "undelegate"], "Draft"),
        ("Pending", ["delegate", "undelegate"], "Pending"),
    ])
    hadm = {
        "delegate": lambda s, h: not delegated(h),
        "undelegate": lambda s, h: delegated(h),
        "approveD": lambda s, h: delegated(h),
    }
    return Scenario("W07", ev, ("Draft", "Pending", "Approved", "Released"), "Draft", 7, st, hadm)


def _w08():
    ev = ("submitLow", "submitHigh", "escalate", "approve", "release")
    st = make_edges([
        ("Draft", ["submitLow", "submitHigh"], "Pending"),
        ("Pending", ["escalate"], "Pending"),
        ("Pending", ["approve"], "Approved"),
        ("Approved", ["release"], "Released"),
    ])
    hadm = {
        "escalate": lambda s, h: high(h) and "escalate" not in h,
        "approve": lambda s, h: (not high(h)) or "escalate" in h,
    }
    return Scenario("W08", ev, ("Draft", "Pending", "Approved", "Released"), "Draft", 5, st, hadm)


def _w09():
    ev = ("submit", "approve", "tick", "release")
    st = make_edges([
        ("Draft", ["submit"], "Pending"),
        ("Pending", ["approve"], "Approved"),
        ("Approved", ["approve"], "Approved"),
        ("Pending", ["tick"], "Pending"),
        ("Approved", ["tick"], "Approved"),
        ("Approved", ["release"], "Released"),
    ])
    hadm = {
        "approve": lambda s, h: s.obs(h) == "Pending" or expired(s, h),
        "release": lambda s, h: not expired(s, h),
    }
    return Scenario("W09", ev, ("Draft", "Pending", "Approved", "Released"), "Draft", 8, st, hadm)


def _w10():
    ev = ("open", "refund", "close")
    st = make_edges([
        ("NotOpen", ["open"], "Open"),
        ("Open", ["refund"], "Open"),
        ("Open", ["close"], "Closed"),
    ])
    hadm = {"refund": lambda s, h: count(h, "refund") < 2}
    return Scenario("W10", ev, ("NotOpen", "Open", "Closed"), "NotOpen", 5, st, hadm)


W11_EDGES = make_edges([
    ("Normal", ["override"], "Emergency"),
    ("Emergency", ["review"], "Normal"),
    ("Normal", ["grant"], "Normal"),
    ("Normal", ["access"], "Normal"),
    ("Emergency", ["access"], "Emergency"),
])


def _w11():
    ev = ("grant", "access", "override", "review")
    hadm = {
        "grant": lambda s, h: not granted(h),
        "access": lambda s, h: granted(h) or s.obs(h) == "Emergency",
        "override": lambda s, h: count(h, "override") < 2,
    }
    return Scenario("W11", ev, ("Normal", "Emergency"), "Normal", 7, W11_EDGES, hadm)


def _w12():
    ev = ("verifyId", "linkAccount", "relink", "enableTransfers")
    st = make_edges([
        ("Setup", ["verifyId", "linkAccount", "relink"], "Setup"),
        ("Setup", ["enableTransfers"], "Live"),
    ])
    hadm = {
        "verifyId": lambda s, h: "verifyId" not in h,
        "linkAccount": lambda s, h: "linkAccount" not in h,
        "relink": lambda s, h: ("verifyId" in h and "linkAccount" in h
                                and not linked_after_verify(h) and "relink" not in h),
        "enableTransfers": lambda s, h: linked_after_verify(h),
    }
    return Scenario("W12", ev, ("Setup", "Live"), "Setup", 5, st, hadm)


def _nc1():
    ev = ("open", "start", "resolve", "reopen", "close")
    st = make_edges([
        ("Draft", ["open"], "New"),
        ("New", ["start"], "InProgress"),
        ("InProgress", ["resolve"], "Resolved"),
        ("Resolved", ["reopen"], "InProgress"),
        ("Resolved", ["close"], "Closed"),
    ])
    return Scenario("NC1", ev, ("Draft", "New", "InProgress", "Resolved", "Closed"),
                    "Draft", 7, st, {})


def _nc2():
    ev = ("submit", "comment", "approve", "release")
    st = make_edges([
        ("Draft", ["submit"], "Pending"),
        ("Pending", ["comment"], "Pending"),
        ("Approved", ["comment"], "Approved"),
        ("Pending", ["approve"], "Approved"),
        ("Approved", ["release"], "Released"),
    ])
    return Scenario("NC2", ev, ("Draft", "Pending", "Approved", "Released"), "Draft", 6, st, {})


def _px():
    ev = ("borrow", "renew", "return")
    st = make_edges([
        ("Available", ["borrow"], "OnLoan"),
        ("OnLoan", ["renew"], "OnLoan"),
        ("OnLoan", ["return"], "Available"),
    ])
    hadm = {"renew": lambda s, h: px_renew_ok(h)}
    return Scenario("PX", ev, ("Available", "OnLoan"), "Available", None, st, hadm)


SCENARIOS = {s.name: s for s in (
    _w01(), _w02(), _w03(), _w04(), _w05(), _w06(), _w07(), _w08(),
    _w09(), _w10(), _w11(), _w12(), _nc1(), _nc2())}
SCENARIO_ORDER = ("W01", "W02", "W03", "W04", "W05", "W06", "W07", "W08",
                  "W09", "W10", "W11", "W12", "NC1", "NC2")
PX_SCENARIO = _px()


# ---------------------------------------------------------------------------
# Section 2 -- safety properties, signature (scenario, h, q, E) -> bool
# ---------------------------------------------------------------------------

def implies(a, b):
    return (not a) or b


P = {}

# W01
P["W01-S1"] = lambda s, h, q, E: implies(
    "release" in E, exists_chain(h, [is_ev("approveM"), is_ev("approveF")]))
P["W01-S2"] = lambda s, h, q, E: implies(q in ("Rejected", "Released"), len(E) == 0)
P["W01-S3"] = lambda s, h, q, E: count(h, "approveM") <= 1 and count(h, "approveF") <= 1
# W02
P["W02-S1"] = lambda s, h, q, E: implies("release" in E, "approve1" in h and "approve2" in h)
P["W02-S2"] = lambda s, h, q, E: count(h, "approve1") <= 1 and count(h, "approve2") <= 1
P["W02-S3"] = lambda s, h, q, E: implies(q in ("Rejected", "Released"), len(E) == 0)
# W03


def _w03_s1(s, h, q, E):
    for X in ("P1", "P2"):
        for Y in ("P1", "P2"):
            if ("submit" + X) in h and ("approve" + Y) in h and not (X != Y):
                return False
    return True


P["W03-S1"] = _w03_s1
P["W03-S2"] = lambda s, h, q, E: implies("release" in E, "approveP1" in h or "approveP2" in h)
P["W03-S3"] = lambda s, h, q, E: count(h, "submitP1") + count(h, "submitP2") <= 1
# W04
P["W04-S1"] = lambda s, h, q, E: implies(
    "release" in E, last_S_eq(h, {"approve", "revoke"}, "approve"))
P["W04-S2"] = lambda s, h, q, E: implies(
    "revoke" in E, last_S_eq(h, {"approve", "revoke"}, "approve"))
P["W04-S3"] = lambda s, h, q, E: implies(q == "Released", len(E) == 0)
# W05
P["W05-S1"] = lambda s, h, q, E: count(h, "resubmit") <= 2
P["W05-S2"] = lambda s, h, q, E: implies(
    "release" in E, len(h) != 0 and h[len(h) - 1] == "approve")
P["W05-S3"] = lambda s, h, q, E: implies(q == "Released", len(E) == 0)
# W06


def _w06_s3(s, h, q, E):
    for j in range(len(h)):
        if h[j] == "transfer":
            ok = False
            for i in range(j):
                if h[i] == "stepup" and all(h[k] not in ("login", "transfer")
                                            for k in range(i + 1, j)):
                    ok = True
                    break
            if not ok:
                return False
    return True


P["W06-S1"] = lambda s, h, q, E: implies("transfer" in E, elevated(h))
P["W06-S2"] = lambda s, h, q, E: implies(q == "LoggedOut", E <= frozenset({"login"}))
P["W06-S3"] = _w06_s3
# W07
P["W07-S1"] = lambda s, h, q, E: implies(
    "approveD" in E, last_S_eq(h, {"delegate", "undelegate"}, "delegate"))
P["W07-S2"] = lambda s, h, q, E: implies("release" in E, "approveO" in h or "approveD" in h)
P["W07-S3"] = lambda s, h, q, E: implies(
    q in ("Approved", "Released"), "delegate" not in E and "undelegate" not in E)
# W08
P["W08-S1"] = lambda s, h, q, E: implies(
    "approve" in E and "submitHigh" in h, "escalate" in h)
P["W08-S2"] = lambda s, h, q, E: (count(h, "escalate") <= 1
                                  and implies("escalate" in h, "submitHigh" in h))
P["W08-S3"] = lambda s, h, q, E: implies("release" in E, "approve" in h)
# W09
P["W09-S1"] = lambda s, h, q, E: implies(
    "release" in E, "approve" in h and ticks_since_approve(h) < 2)
P["W09-S2"] = lambda s, h, q, E: implies(
    "approve" in E and q == "Approved", ticks_since_approve(h) >= 2)
P["W09-S3"] = lambda s, h, q, E: implies(q == "Released", len(E) == 0)
# W10


def _w10_s3(s, h, q, E):
    for j in range(len(h)):
        if h[j] == "refund" and not any(h[i] == "open" for i in range(j)):
            return False
    return True


P["W10-S1"] = lambda s, h, q, E: count(h, "refund") <= 2
P["W10-S2"] = lambda s, h, q, E: implies(q == "Closed", len(E) == 0)
P["W10-S3"] = _w10_s3
# W11


def w11_s3(s, h, q, E):
    for i in range(len(h)):
        for j in range(i + 1, len(h)):
            if h[i] == "override" and h[j] == "override":
                if not any(h[k] == "review" for k in range(i + 1, j)):
                    return False
    return True


P["W11-S1"] = lambda s, h, q, E: implies("access" in E, "grant" in h or q == "Emergency")
P["W11-S2"] = lambda s, h, q, E: count(h, "override") <= 2
P["W11-S3"] = w11_s3
# W12
P["W12-S1"] = lambda s, h, q, E: implies("enableTransfers" in E, linked_after_verify(h))
P["W12-S2"] = lambda s, h, q, E: (count(h, "verifyId") <= 1 and count(h, "linkAccount") <= 1
                                  and count(h, "relink") <= 1)
P["W12-S3"] = lambda s, h, q, E: implies(q == "Live", len(E) == 0)
# NC1
P["NC1-S1"] = lambda s, h, q, E: implies("close" in E, q == "Resolved")
P["NC1-S2"] = lambda s, h, q, E: implies(q == "Closed", len(E) == 0)
P["NC1-S3"] = lambda s, h, q, E: implies("resolve" in E, q == "InProgress")
# NC2
P["NC2-S1"] = lambda s, h, q, E: implies("release" in E, "approve" in h)
P["NC2-S2"] = lambda s, h, q, E: implies(q == "Released", len(E) == 0)
P["NC2-S3"] = lambda s, h, q, E: implies(q == "Draft", "comment" not in E)

PROPERTIES = dict(P)
del P


def _px_s1(s, h, q, E):
    if "renew" not in E:
        return True
    # after_borrow undefined when borrow is absent; renew cannot then be in E.
    if "borrow" not in h:
        return False
    return "renew" not in after(h, "borrow")


PX_PROPERTIES = {
    "PX-S1": _px_s1,
    "PX-S2": lambda s, h, q, E: implies(q == "Available", E <= frozenset({"borrow"})),
    "PX-S3": lambda s, h, q, E: implies("return" in E, q == "OnLoan"),
}


def property_scenario(prop_id):
    """Base scenario name of a property id such as 'W01-S1'."""
    return prop_id.split("-")[0]


# ---------------------------------------------------------------------------
# Section 3 -- O3 enumeration, O4 records, O6 sanity check
# ---------------------------------------------------------------------------

def enumerate_valid(scenario, K=None):
    """All valid histories of length <= K, breadth-first, ordered by
    (length, lexicographic in the scenario's event order)."""
    if K is None:
        K = scenario.K
    if K is None:
        raise ValueError("scenario %s has no bound K" % scenario.name)
    level = [()]
    out = [()]
    for _ in range(K):
        nxt = []
        for h in level:
            for e in scenario.events:
                if scenario.adm(h, e):
                    nxt.append(h + (e,))
        out.extend(nxt)
        level = nxt
    return out


def _jsonable(x):
    if isinstance(x, tuple):
        return [_jsonable(y) for y in x]
    if isinstance(x, list):
        return [_jsonable(y) for y in x]
    return x


def record(scenario, h):
    h = tuple(h)
    E = scenario.enabled(h)
    return {
        "scenario": scenario.name,
        "history": list(h),
        "obs": _jsonable(scenario.obs(h)),
        "stat": [_jsonable(q) for q in scenario.stat(h)],
        "enabled": sorted(E),
        "invalid_extensions": sorted(set(scenario.events) - set(E)),
        "oracle_version": ORACLE_VERSION,
        "spec_sha256": SPEC_SHA256,
    }


def property_check(scenario, props):
    """O6: evaluate each property on every valid history of length <= K."""
    hs = enumerate_valid(scenario)
    results = {}
    for pid in sorted(props):
        fn = props[pid]
        viol = []
        for h in hs:
            q = scenario.obs(h)
            E = scenario.enabled(h)
            if not fn(scenario, h, q, E):
                viol.append(list(h))
        results[pid] = {
            "scenario": scenario.name,
            "K": scenario.K,
            "histories_checked": len(hs),
            "violations": viol,
        }
    return results


# ---------------------------------------------------------------------------
# Section 7 -- M2 history-preservation queries (answers computed from h)
# ---------------------------------------------------------------------------

def _first_index(h, e):
    i = first_S(h, {e})
    return i


def _qh_c(name, scn, h):
    st_seq = scn.stat(h)
    if name == "W01":      # Position of approveM
        return first_S(h, {"approveM"})
    if name == "W02":      # First approval event and its position
        i = first_S(h, {"approve1", "approve2"})
        return None if i is None else (h[i], i)
    if name == "W03":      # Submitter identity
        return submitter(h)
    if name == "W04":      # Position of the most recent revoke
        return last_pos(h, {"revoke"})
    if name == "W05":      # Count of resubmit
        return count(h, "resubmit")
    if name == "W06":      # Position of the most recent login
        return last_pos(h, {"login"})
    if name == "W07":      # Count of delegate
        return count(h, "delegate")
    if name == "W08":      # Which submit event occurred
        i = first_S(h, {"submitLow", "submitHigh"})
        return None if i is None else h[i]
    if name == "W09":      # Number of ticks strictly between the two approve events
        pos = [i for i, x in enumerate(h) if x == "approve"]
        if len(pos) != 2:
            return None
        return count(h[pos[0] + 1:pos[1]], "tick")
    if name == "W10":      # Count of refund
        return count(h, "refund")
    if name == "W11":      # Positions of access events while status (before event) was Emergency
        return sorted(i for i, x in enumerate(h) if x == "access" and st_seq[i] == "Emergency")
    if name == "W12":      # Did linkAccount occur before the first verifyId?
        fv = first_S(h, {"verifyId"})
        fl = first_S(h, {"linkAccount"})
        if fv is None or fl is None:
            return False
        return fl < fv
    if name == "NC1":      # Number of times status Resolved was entered
        return sum(1 for i in range(1, len(st_seq))
                   if st_seq[i] == "Resolved" and st_seq[i - 1] != "Resolved")
    if name == "NC2":      # Count of comment
        return count(h, "comment")
    raise KeyError(name)


def m2_answers(scenario_name, h):
    scn = SCENARIOS[scenario_name]
    h = tuple(h)
    if not scn.valid(h):
        raise ValueError("M2 query on invalid history")
    return {
        "QH-a": list(h),
        "QH-b": [_jsonable(q) for q in scn.stat(h)],
        "QH-c": _qh_c(scenario_name, scn, h),
    }


# ---------------------------------------------------------------------------
# Section 8 -- M6 explanation queries
# ---------------------------------------------------------------------------

# ---- M6 input contract (REV-001) ----
#
# Supported input boundary: Python objects only. A fact is a non-empty tuple
# whose first element is one of the constructors in FACT_ARITY, with exactly
# one of the listed arities:
#   ("OCC", e, i)            e in the scenario alphabet, i a position
#   ("ABS", S) / ("ABS", S, a, b)
#   ("CNT", e, n) / ("CNT", e, n, a, b)
#   ("LAST", S, i) / ("FIRST", S, i)
#   ("STATUS", q)            q in the scenario's status set
# S is a set, frozenset, list or tuple of alphabet events, possibly empty (a str
# is not accepted as a container). Per the fact semantics, ABS(∅, …) is true and
# LAST/FIRST(∅, i) is false; both are well formed (P1-R2, REV-001-R1). Positions, counts and range bounds are exact
# non-negative Python ints (bool is rejected). A range (a, b) is half-open and
# needs a <= b. Non-negative positions or range ends beyond |h| are well formed
# but false of h (rejected by V2, not as malformed). The fact-set container is
# a set, frozenset, list or tuple; the verdict is the str "ENABLED" or
# "DISABLED". No serialized (e.g. JSON) form is accepted: callers must convert
# arrays to tuples first, and a list where a fact tuple is expected is
# malformed. Malformed input yields status MALFORMED, never a V1/V2/V3 result.

VERDICTS = ("ENABLED", "DISABLED")
FACT_ARITY = {"OCC": (3,), "ABS": (2, 4), "CNT": (3, 5), "LAST": (3,), "FIRST": (3,),
              "STATUS": (2,)}
EVENT_SET_TYPES = (set, frozenset, list, tuple)


def _show(x, limit=80):
    """Bounded, exception-safe rendering of a rejected value for diagnostics."""
    try:
        if isinstance(x, int) and not isinstance(x, bool) and x.bit_length() > 256:
            return "<int of %d bits>" % x.bit_length()
        r = repr(x)
    except Exception:
        return "<unrepresentable %s>" % type(x).__name__
    return r if len(r) <= limit else r[:limit] + "..."


def _nat(x):
    return isinstance(x, int) and not isinstance(x, bool) and x >= 0


def fact_error(fact, scenario=None):
    """None if `fact` meets the input contract, else a reason string.
    Alphabet and status membership are checked only when a scenario is given."""
    if not isinstance(fact, tuple) or not fact:
        return "fact must be a non-empty tuple"
    k = fact[0]
    if not isinstance(k, str) or k not in FACT_ARITY:
        return "unknown fact constructor %s" % _show(k)
    if len(fact) not in FACT_ARITY[k]:
        return "%s takes %s fields, got %d" % (k, " or ".join(map(str, FACT_ARITY[k])), len(fact))

    def ev_err(e):
        if not isinstance(e, str):
            return "event %s is not a str" % _show(e)
        if scenario is not None and e not in scenario.events:
            return "event %s not in the %s alphabet" % (_show(e), scenario.name)
        return None

    def set_err(S):
        if not isinstance(S, EVENT_SET_TYPES):
            return "event set must be a set, frozenset, list or tuple, got %s" % type(S).__name__
        for e in S:
            err = ev_err(e)
            if err:
                return err
        return None

    def nat_err(x, what):
        return None if _nat(x) else "%s %s must be a non-negative int" % (what, _show(x))

    def range_err(a, b):
        return nat_err(a, "range start") or nat_err(b, "range end") or (
            None if a <= b else "range start %s exceeds end %s" % (_show(a), _show(b)))

    if k == "OCC":
        return ev_err(fact[1]) or nat_err(fact[2], "position")
    if k == "ABS":
        return set_err(fact[1]) or (range_err(fact[2], fact[3]) if len(fact) == 4 else None)
    if k == "CNT":
        return ev_err(fact[1]) or nat_err(fact[2], "count") or (
            range_err(fact[3], fact[4]) if len(fact) == 5 else None)
    if k in ("LAST", "FIRST"):
        return set_err(fact[1]) or nat_err(fact[2], "position")
    # STATUS
    q = fact[1]
    if not isinstance(q, str):
        return "status %s is not a str" % _show(q)
    if scenario is not None and q not in scenario.statuses:
        return "status %s not in the %s status set" % (_show(q), scenario.name)
    return None


def _norm_fact(h, fact):
    """Expand abbreviations: ABS(S) = ABS(S, 0, |h|); CNT(e, n) = CNT(e, n, 0, |h|).
    Returns None for any fact that violates the input contract."""
    if fact_error(fact) is not None:
        return None
    k = fact[0]
    if k == "ABS" and len(fact) == 2:
        return ("ABS", frozenset(fact[1]), 0, len(h))
    if k == "ABS":
        return ("ABS", frozenset(fact[1]), fact[2], fact[3])
    if k == "CNT" and len(fact) == 3:
        return ("CNT", fact[1], fact[2], 0, len(h))
    if k in ("LAST", "FIRST"):
        return (k, frozenset(fact[1]), fact[2])
    return fact


def _is_pos(h, i):
    return isinstance(i, int) and not isinstance(i, bool) and 0 <= i < len(h)


def _is_range(h, a, b):
    ok = all(isinstance(x, int) and not isinstance(x, bool) for x in (a, b))
    return ok and 0 <= a <= b <= len(h)


def fact_true(h, fact, scenario=None):
    """Section 8.1 vocabulary. STATUS(q) needs the scenario to compute obs(h).
    Facts that violate the input contract are never true; validate_explanation
    reports them as MALFORMED before evaluating anything."""
    h = tuple(h)
    if fact_error(fact, scenario) is not None:
        return False
    f = _norm_fact(h, fact)
    k = f[0]
    if k == "OCC":
        _, e, i = f
        return _is_pos(h, i) and h[i] == e
    if k == "ABS":
        _, S, a, b = f
        return _is_range(h, a, b) and all(h[i] not in S for i in range(a, b))
    if k == "CNT":
        _, e, n, a, b = f
        return _is_range(h, a, b) and sum(1 for i in range(a, b) if h[i] == e) == n
    if k == "LAST":
        _, S, i = f
        return _is_pos(h, i) and h[i] in S and all(h[j] not in S for j in range(i + 1, len(h)))
    if k == "FIRST":
        _, S, i = f
        return _is_pos(h, i) and h[i] in S and all(h[j] not in S for j in range(i))
    if k == "STATUS":
        if scenario is None:
            raise ValueError("STATUS fact needs a scenario")
        return scenario.obs(h) == f[1]
    return False


def m6_verdict(scenario_name, h, event):
    scn = SCENARIOS[scenario_name]
    return "ENABLED" if event in scn.enabled(tuple(h)) else "DISABLED"


# ---- pattern matching helpers (syntactic instance search over the fact set) ----

def _facts_of(h, facts, kind):
    out = []
    for f in facts:
        nf = _norm_fact(h, f)
        if nf is not None and nf[0] == kind:
            out.append(nf)
    return out


def _occ(h, facts, e):
    """Positions i with OCC(e, i) in the fact set."""
    return [f[2] for f in _facts_of(h, facts, "OCC") if f[1] == e]


def _has_abs(h, facts, S, a=None, b=None):
    a = 0 if a is None else a
    b = len(h) if b is None else b
    S = frozenset(S)
    return any(f[1] == S and f[2] == a and f[3] == b for f in _facts_of(h, facts, "ABS"))


def _abs_from(h, facts, S, a):
    """ABS(S, a, |h|) present."""
    return _has_abs(h, facts, S, a, len(h))


def _cnt(h, facts, e, a=None, b=None):
    """Values n with CNT(e, n, a, b) in the fact set."""
    a = 0 if a is None else a
    b = len(h) if b is None else b
    return [f[2] for f in _facts_of(h, facts, "CNT") if f[1] == e and f[3] == a and f[4] == b]


def _last(h, facts, S):
    S = frozenset(S)
    return [f[2] for f in _facts_of(h, facts, "LAST") if f[1] == S]


def _first(h, facts, S):
    S = frozenset(S)
    return [f[2] for f in _facts_of(h, facts, "FIRST") if f[1] == S]


def _status(h, facts, q):
    return any(f[1] == q for f in _facts_of(h, facts, "STATUS"))


def _num(n):
    return isinstance(n, int) and not isinstance(n, bool)


# ---- pattern constructors ----

def pat_empty():
    return lambda h, facts: True


def pat_occ(e):
    return lambda h, facts: len(_occ(h, facts, e)) > 0


def pat_abs(S):
    return lambda h, facts: _has_abs(h, facts, S)


def pat_status(q):
    return lambda h, facts: _status(h, facts, q)


def pat_occ_abs(e, S):
    return lambda h, facts: len(_occ(h, facts, e)) > 0 and _has_abs(h, facts, S)


def pat_occ_occ(e1, e2):
    return lambda h, facts: len(_occ(h, facts, e1)) > 0 and len(_occ(h, facts, e2)) > 0


def pat_occ_twice_distinct(e):
    def f(h, facts):
        ps = _occ(h, facts, e)
        return any(i != j for i in ps for j in ps)
    return f


def pat_cnt(e, cond):
    return lambda h, facts: any(_num(n) and cond(n) for n in _cnt(h, facts, e))


def pat_last_occ(S, e, only_i=None):
    def f(h, facts):
        for i in _last(h, facts, S):
            if only_i is not None and i != only_i:
                continue
            if i in _occ(h, facts, e):
                return True
        return False
    return f


def pat_last_abs_after(S_last, S_abs, only_i=None):
    """{LAST(S_last, i), ABS(S_abs, i+1, |h|)}."""
    def f(h, facts):
        for i in _last(h, facts, S_last):
            if only_i is not None and i != only_i:
                continue
            if _num(i) and _abs_from(h, facts, S_abs, i + 1):
                return True
        return False
    return f


def pat_first_abs_after(S_first, S_abs):
    def f(h, facts):
        for i in _first(h, facts, S_first):
            if _num(i) and _abs_from(h, facts, S_abs, i + 1):
                return True
        return False
    return f


def pat_last_cnt_after(S, e, cond, only_i=None):
    """{LAST(S, i), CNT(e, n, i+1, |h|)} with cond(n)."""
    def f(h, facts):
        for i in _last(h, facts, S):
            if only_i is not None and i != only_i:
                continue
            if not _num(i):
                continue
            for n in _cnt(h, facts, e, i + 1, len(h)):
                if _num(n) and cond(n):
                    return True
        return False
    return f


def pat_last_occ_occ_ordered(S, e):
    """{LAST(S, i), OCC(e, j), OCC(e, k)} with i < j < k."""
    def f(h, facts):
        # Same witness semantics as the triple search over i < j < k, in linear time:
        # j < k needs two distinct OCC positions, and i < j holds for some such pair
        # exactly when i is below the second-largest distinct OCC position.
        occs = sorted({p for p in _occ(h, facts, e) if _num(p)})
        if len(occs) < 2:
            return False
        return any(_num(i) and i < occs[-2] for i in _last(h, facts, S))
    return f


def pat_w06_q16(h, facts):
    """{LAST({login}, i), LAST({stepup, transfer}, j), OCC(stepup, j)} with i < j."""
    occ_s = _occ(h, facts, "stepup")
    for i in _last(h, facts, {"login"}):
        for j in _last(h, facts, {"stepup", "transfer"}):
            if _num(i) and _num(j) and i < j and j in occ_s:
                return True
    return False


def pat_occ_then_any(e1, xs):
    """{OCC(e1, i), OCC(x, j)} with x in xs, i < j."""
    def f(h, facts):
        for i in _occ(h, facts, e1):
            for x in xs:
                for j in _occ(h, facts, x):
                    if _num(i) and _num(j) and i < j:
                        return True
        return False
    return f


def _q(scn, hist, ev, patterns):
    return {"scenario": scn, "history": tuple(hist), "event": ev, "patterns": patterns}


LT2 = lambda n: n < 2     # noqa: E731
GE2 = lambda n: n >= 2    # noqa: E731

M6_PATTERNS = {
    "Q01": _q("W01", ["submit", "approveM"], "approveF",
              [pat_occ_abs("approveM", {"approveF"})]),
    "Q02": _q("W01", ["submit"], "approveF", [pat_abs({"approveM"})]),
    "Q03": _q("W01", ["submit", "approveM", "reject"], "approveF", [pat_status("Rejected")]),
    "Q04": _q("W02", ["submit", "approve1"], "approve2", [pat_abs({"approve2"})]),
    "Q05": _q("W02", ["submit", "approve1"], "approve1", [pat_occ("approve1")]),
    "Q06": _q("W02", ["submit", "approve2", "approve1"], "release",
              [pat_occ_occ("approve1", "approve2")]),
    "Q07": _q("W03", ["submitP1"], "approveP2", [pat_occ("submitP1")]),
    "Q08": _q("W03", ["submitP1"], "approveP1", [pat_occ("submitP1")]),
    "Q09": _q("W03", ["submitP2", "approveP1"], "release", [pat_empty()]),
    "Q10": _q("W04", ["submit", "approve"], "release",
              [pat_last_occ({"approve", "revoke"}, "approve")]),
    "Q11": _q("W04", ["submit", "approve", "revoke"], "release",
              [pat_last_occ({"approve", "revoke"}, "revoke"), pat_abs({"approve"})]),
    "Q12": _q("W04", ["submit", "approve", "revoke", "approve"], "release",
              [pat_last_occ({"approve", "revoke"}, "approve", only_i=3)]),
    "Q13": _q("W05", ["submit", "reject"], "resubmit",
              [pat_cnt("resubmit", LT2), pat_abs({"resubmit"})]),
    "Q14": _q("W05", ["submit", "reject", "resubmit", "reject", "resubmit", "reject"], "resubmit",
              [pat_cnt("resubmit", GE2), pat_occ_twice_distinct("resubmit")]),
    "Q15": _q("W05", ["submit", "reject", "resubmit", "approve"], "release", [pat_empty()]),
    "Q16": _q("W06", ["login", "stepup"], "transfer", [pat_w06_q16]),
    "Q17": _q("W06", ["login"], "transfer",
              [pat_last_abs_after({"login"}, {"stepup"}), pat_abs({"stepup"})]),
    "Q18": _q("W06", ["login", "stepup", "logout", "login"], "transfer",
              [pat_last_abs_after({"login"}, {"stepup"}, only_i=3)]),
    "Q19": _q("W07", ["submit", "delegate"], "approveD",
              [pat_last_occ({"delegate", "undelegate"}, "delegate")]),
    "Q20": _q("W07", ["submit"], "approveD", [pat_abs({"delegate"})]),
    "Q21": _q("W07", ["delegate", "undelegate", "submit"], "approveD",
              [pat_last_occ({"delegate", "undelegate"}, "undelegate")]),
    "Q22": _q("W08", ["submitHigh"], "escalate", [pat_occ_abs("submitHigh", {"escalate"})]),
    "Q23": _q("W08", ["submitHigh"], "approve", [pat_occ_abs("submitHigh", {"escalate"})]),
    "Q24": _q("W08", ["submitLow"], "approve", [pat_abs({"submitHigh"}), pat_occ("submitLow")]),
    "Q25": _q("W09", ["submit", "approve", "tick"], "release",
              [pat_last_cnt_after({"approve"}, "tick", LT2)]),
    "Q26": _q("W09", ["submit", "approve", "tick", "tick"], "release",
              [pat_last_cnt_after({"approve"}, "tick", GE2),
               pat_last_occ_occ_ordered({"approve"}, "tick")]),
    "Q27": _q("W09", ["submit", "approve", "tick", "tick", "approve"], "release",
              [pat_last_cnt_after({"approve"}, "tick", LT2, only_i=4)]),
    "Q28": _q("W10", ["open"], "refund", [pat_cnt("refund", LT2), pat_abs({"refund"})]),
    "Q29": _q("W10", ["open", "refund", "refund"], "refund",
              [pat_cnt("refund", GE2), pat_occ_twice_distinct("refund")]),
    "Q30": _q("W10", ["open", "refund", "close"], "refund", [pat_status("Closed")]),
    "Q31": _q("W11", ["grant"], "access", [pat_occ("grant")]),
    "Q32": _q("W11", ["override", "review", "override", "review"], "override",
              [pat_cnt("override", GE2), pat_occ_twice_distinct("override")]),
    "Q33": _q("W11", ["override"], "access", [pat_empty()]),
    "Q34": _q("W12", ["verifyId", "linkAccount"], "enableTransfers",
              [pat_occ_then_any("verifyId", ("linkAccount", "relink"))]),
    "Q35": _q("W12", ["linkAccount", "verifyId"], "enableTransfers",
              [pat_first_abs_after({"verifyId"}, {"linkAccount", "relink"}),
               pat_abs({"verifyId"})]),
    "Q36": _q("W12", ["linkAccount", "verifyId", "relink"], "enableTransfers",
              [pat_occ_then_any("verifyId", ("linkAccount", "relink"))]),
    "Q37": _q("NC1", ["open", "start", "resolve"], "close", [pat_empty()]),
    "Q38": _q("NC1", ["open", "start", "resolve", "reopen"], "close", [pat_status("InProgress")]),
    "Q39": _q("NC2", ["submit", "comment", "comment"], "approve", [pat_empty()]),
    "Q40": _q("NC2", ["submit", "approve", "comment"], "approve", [pat_status("Approved")]),
}


def _malformed(errors):
    return {"status": "MALFORMED", "errors": errors,
            "V1": None, "V2": None, "V3": None, "valid": False}


def validate_explanation(qid, verdict, facts):
    """Section 8.3 validation contract.
    Input contract first (REV-001): an unknown query id, a verdict other than
    "ENABLED"/"DISABLED", a fact-set container of the wrong type, or any fact
    violating fact_error() gives status MALFORMED with V1/V2/V3 = None.
    Otherwise, for well-formed input:
    V1: verdict equals the query's verdict, computed by m6_verdict from the
        semantics (not a hard-coded table).
    V2: every fact is true of the oracle's own copy of h_Q.
    V3: the fact set contains an instance of at least one accepted pattern.
    status is VALID when V1, V2 and V3 all hold, else INVALID."""
    if not isinstance(qid, str) or qid not in M6_PATTERNS:
        return _malformed(["unknown query id %s" % _show(qid)])
    Q = M6_PATTERNS[qid]
    h = tuple(Q["history"])
    scn = SCENARIOS[Q["scenario"]]
    errors = []
    if not isinstance(verdict, str) or verdict not in VERDICTS:
        errors.append("verdict %s must be 'ENABLED' or 'DISABLED'" % _show(verdict))
    if not isinstance(facts, (set, frozenset, list, tuple)):
        errors.append("fact set must be a set, frozenset, list or tuple, got %s"
                      % type(facts).__name__)
        facts = ()
    for f in facts:
        err = fact_error(f, scn)
        if err:
            errors.append("%s: %s" % (_show(f), err))
    if errors:
        return _malformed(errors)
    facts = list(dict.fromkeys(_norm_fact(h, f) for f in facts))
    v1 = verdict == m6_verdict(Q["scenario"], h, Q["event"])
    v2 = all(fact_true(h, f, scn) for f in facts)
    v3 = any(p(h, facts) for p in Q["patterns"])
    valid = v1 and v2 and v3
    return {"status": "VALID" if valid else "INVALID", "errors": [],
            "V1": v1, "V2": v2, "V3": v3, "valid": valid}
