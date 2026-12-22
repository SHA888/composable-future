#!/usr/bin/env bash
# CF-R01 reproducible audit runner (CF-REV-003).
#
# Usage:  audit-r01/run-audit.sh            (from any directory inside the repo)
# Output: audit-r01/logs/*.log and audit-r01/logs/run-summary.txt
# Exit:   0 only if every check below passes; non-zero on any unexpected result.
#
# Checks:
#   1. Pinned environment: lean-toolchain and Mathlib rev match the expected pins.
#   2. `lake build` of the exported library succeeds; exactly one real `sorry`
#      token in the exported sources, at Equivalence.lean:230 (parTensor_comm_iso.phi).
#   3. No sorry / admit / axiom tokens in lean/Audit/*.lean (code, not comments).
#   4. Audit/CFR01.lean compiles with exit 0, no errors, no sorryAx in any
#      #print axioms line, and the expected number of results.
#   5. Audit/Axioms.lean: sorryAx appears for parTensor_comm_iso ONLY; only the
#      standard axioms (propext, Classical.choice, Quot.sound) appear otherwise.
#   6. Audit/ProofTerm.lean: seqBind_assoc proof term contains List.append_assoc.
#   7. Audit/PaperNames.lean: fails as EXPECTED — exactly the 11 paper tags
#      are reported as unknown identifiers, and no other error appears.
#   8. Records commit SHA, tree cleanliness, and tool versions.
set -uo pipefail

ROOT="$(git rev-parse --show-toplevel)"
LEAN_DIR="$ROOT/lean"
LOG="$ROOT/audit-r01/logs"
mkdir -p "$LOG"
SUMMARY="$LOG/run-summary.txt"
FAIL=0
pass() { echo "PASS  $*" | tee -a "$SUMMARY"; }
fail() { echo "FAIL  $*" | tee -a "$SUMMARY"; FAIL=1; }

EXPECTED_TOOLCHAIN="leanprover/lean4:v4.30.0-rc1"
EXPECTED_MATHLIB_REV="0c154d67103f74be3a0f2c509f72ccbf5be9f2a7"
EXPECTED_CFR01_RESULTS=24
STD_AXIOMS_RE='^(propext|Classical\.choice|Quot\.sound)$'

: > "$SUMMARY"
{
  echo "CF-R01 audit run"
  echo "date_utc:   $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "commit:     $(git -C "$ROOT" rev-parse HEAD)"
  if [ -z "$(git -C "$ROOT" status --porcelain -- lean audit-r01/run-audit.sh)" ]; then
    echo "tree:       clean (lean/, runner)"
  else
    echo "tree:       DIRTY (lean/ or runner modified; results describe the working tree, not the commit)"
  fi
  echo "lean:       $(cd "$LEAN_DIR" && lean --version)"
  echo "lake:       $(cd "$LEAN_DIR" && lake --version)"
  echo "---"
} | tee -a "$SUMMARY"

# 1. Pins
tc="$(tr -d '[:space:]' < "$LEAN_DIR/lean-toolchain")"
[ "$tc" = "$EXPECTED_TOOLCHAIN" ] && pass "toolchain pin $tc" || fail "toolchain pin: got $tc"
mrev="$(python3 -c "import json,sys;m=json.load(open(sys.argv[1]));print([p['rev'] for p in m['packages'] if p['name']=='mathlib'][0])" "$LEAN_DIR/lake-manifest.json")"
[ "$mrev" = "$EXPECTED_MATHLIB_REV" ] && pass "mathlib pin $mrev" || fail "mathlib pin: got $mrev"

cd "$LEAN_DIR" || exit 2

# 2. Library build (must precede the audit modules, which import it)
lake build > "$LOG/lake-build.log" 2>&1
rc=$?
echo "exit=$rc" >> "$LOG/lake-build.log"
[ $rc -eq 0 ] && pass "lake build exit 0" || fail "lake build exit $rc"
# Real `sorry`/`admit` tokens in the exported sources (comments stripped).
# (Lake does not replay the sorry warning on a cached build, so the source scan
#  plus the sorryAx check in step 5 are the authoritative checks.)
real_sorry="$(python3 - "$LEAN_DIR"/ComposableFuture.lean "$LEAN_DIR"/ComposableFuture/Core/*.lean <<'EOF2'
import re, sys
hits = []
for p in sys.argv[1:]:
    src = open(p, encoding="utf-8").read()
    # blank out comments but keep line structure
    src = re.sub(r"/-.*?-/", lambda m: re.sub(r"[^\n]", " ", m.group(0)), src, flags=re.S)
    src = re.sub(r"--[^\n]*", "", src)
    for n, line in enumerate(src.splitlines(), 1):
        for tok in ("sorry", "admit"):
            if re.search(rf"\b{tok}\b", line):
                hits.append(f"{p.split('/lean/')[-1]}:{n}:{tok}")
print(" ".join(hits))
EOF2
)"
if [ "$real_sorry" = "ComposableFuture/Core/Equivalence.lean:230:sorry" ]; then
  pass "exactly one real sorry in exported sources (Equivalence.lean:230, parTensor_comm_iso.phi)"
else
  fail "exported sources: expected one sorry at Equivalence.lean:230, got: ${real_sorry:-<none>}"
fi

# 3. Audit sources contain no admitted proofs or axioms (strip -- and /- -/ comments)
if python3 - "$LEAN_DIR"/Audit/*.lean <<'EOF'
import re, sys
bad = []
for p in sys.argv[1:]:
    src = open(p, encoding="utf-8").read()
    src = re.sub(r"/-.*?-/", "", src, flags=re.S)
    src = re.sub(r"--[^\n]*", "", src)
    for tok in ("sorry", "admit"):
        if re.search(rf"\b{tok}\b", src): bad.append(f"{p}: {tok}")
    if re.search(r"^\s*axiom\b", src, flags=re.M): bad.append(f"{p}: axiom")
for b in bad: print(b)
sys.exit(1 if bad else 0)
EOF
then pass "no sorry/admit/axiom in lean/Audit sources"; else fail "admitted proof or axiom in lean/Audit sources"; fi

# 4-7. Audit modules are independent of each other: run them in parallel.
run_mod() { lake env lean "Audit/$1.lean" > "$LOG/$2.log" 2>&1; echo "exit=$?" >> "$LOG/$2.log"; }
run_mod CFR01 cfr01 & run_mod Axioms axioms & run_mod ProofTerm proofterm & run_mod PaperNames papernames &
wait

# 4. Witness module
if grep -q '^exit=0$' "$LOG/cfr01.log" && ! grep -q 'error' "$LOG/cfr01.log"; then
  pass "CFR01.lean compiles, no errors"
else
  fail "CFR01.lean did not compile cleanly"
fi
grep -q 'sorryAx' "$LOG/cfr01.log" && fail "CFR01 result depends on sorryAx" || pass "no CFR01 result depends on sorryAx"
nres="$(grep -c "^'CFR01\." "$LOG/cfr01.log" || true)"
[ "$nres" = "$EXPECTED_CFR01_RESULTS" ] && pass "CFR01 results reported: $nres" || fail "CFR01 results: expected $EXPECTED_CFR01_RESULTS, got $nres"

# 5. Axiom inspection of exported declarations
grep -q '^exit=0$' "$LOG/axioms.log" && pass "Axioms.lean exit 0" || fail "Axioms.lean exit non-zero"
sorry_decls="$(grep 'sorryAx' "$LOG/axioms.log" | sed -E "s/^'([^']+)'.*/\1/" | tr '\n' ' ')"
[ "$sorry_decls" = "ComposableFuture.parTensor_comm_iso " ] \
  && pass "sorryAx only in parTensor_comm_iso" || fail "sorryAx in: ${sorry_decls:-<none>}"
nonstd="$(grep -o '\[[^]]*\]' "$LOG/axioms.log" | tr -d '[]' | tr ',' '\n' | sed 's/ //g' \
          | grep -v -E "$STD_AXIOMS_RE" | grep -v '^sorryAx$' | grep -v '^$' | sort -u | tr '\n' ' ')"
[ -z "$nonstd" ] && pass "only standard axioms (propext, Classical.choice, Quot.sound)" || fail "non-standard axioms: $nonstd"

# 6. Proof term
grep -q 'List.append_assoc' "$LOG/proofterm.log" && pass "seqBind_assoc proof term uses List.append_assoc" \
  || fail "List.append_assoc not in seqBind_assoc proof term"

# 7. Expected failures
expected_names="Laws.left_identity Laws.right_identity Laws.closure Laws.seqBind_well_formed Laws.seqBind_assoc WeakAssoc.weak_assoc_affordance ComposableFuture.well_formed afforded_eq_affordanceSet affordanceSet_nonempty seqBind_Φ_eq seqBind_mem_affordanceSet"
got_names="$(grep -o 'Unknown identifier `[^`]*`' "$LOG/papernames.log" | sed -E 's/.*`([^`]*)`/\1/' | tr '\n' ' ' | sed 's/ $//')"
other_err="$(grep 'error' "$LOG/papernames.log" | grep -v 'Unknown identifier' || true)"
if [ "$got_names" = "$expected_names" ] && [ -z "$other_err" ]; then
  pass "PaperNames.lean: exactly the 11 expected unresolved paper tags"
else
  fail "PaperNames.lean: unexpected result (got: $got_names; other: $other_err)"
fi

echo "---" | tee -a "$SUMMARY"
if [ $FAIL -eq 0 ]; then echo "RESULT: ALL CHECKS PASSED" | tee -a "$SUMMARY"; else echo "RESULT: FAILED" | tee -a "$SUMMARY"; fi
exit $FAIL
