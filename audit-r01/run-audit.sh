#!/usr/bin/env bash
# CF-R01 reproducible audit runner (CF-REV-003, CF-REV-003-R1).
#
# Usage:  audit-r01/run-audit.sh            (from any directory inside the repo)
# Output: audit-r01/logs/*.log and audit-r01/logs/run-summary.txt
# Exit:   0 only if every check passes; non-zero on any unexpected result.
#
# Steps
#   0. Provenance: commit SHA, tree cleanliness, tool versions, sha256 of the
#      audit tooling and expected outputs.
#   1. Validator self-test: test_validate.sh (mutated logs must be rejected).
#   2. Pins: lean-toolchain and Mathlib rev.
#   3. `lake build` of the exported library.
#   4. Source scans: exactly one real `sorry` in exported sources
#      (Equivalence.lean:230); no sorry/admit/axiom in lean/Audit/*.lean.
#   5. Run the four audit modules (in parallel), recording each exit code.
#   6. validate_logs.py against audit-r01/expected/: exact 24 CFR01 results and
#      31 axiom-audit declarations with exact axiom sets; ProofTerm exit 0 with
#      no diagnostics; PaperNames exit 1 with exactly the 11 expected diagnostics.
set -uo pipefail

ROOT="$(git rev-parse --show-toplevel)"
AUD="$ROOT/audit-r01"
LEAN_DIR="$ROOT/lean"
LOG="$AUD/logs"
mkdir -p "$LOG"
SUMMARY="$LOG/run-summary.txt"
FAIL=0
pass() { echo "PASS  $*" | tee -a "$SUMMARY"; }
fail() { echo "FAIL  $*" | tee -a "$SUMMARY"; FAIL=1; }

EXPECTED_TOOLCHAIN="leanprover/lean4:v4.30.0-rc1"
EXPECTED_MATHLIB_REV="0c154d67103f74be3a0f2c509f72ccbf5be9f2a7"
TRACKED_SCOPE=(lean audit-r01/run-audit.sh audit-r01/validate_logs.py audit-r01/test_validate.sh audit-r01/expected audit-r01/tests)

# 0. Provenance
: > "$SUMMARY"
{
  echo "CF-R01 audit run"
  echo "date_utc:   $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "commit:     $(git -C "$ROOT" rev-parse HEAD)"
  echo "lean_tree:  $(git -C "$ROOT" rev-parse HEAD:lean)"
  if [ -z "$(git -C "$ROOT" status --porcelain --untracked-files=all -- "${TRACKED_SCOPE[@]}")" ]; then
    echo "tree:       clean (lean/, audit tooling, expected outputs, fixtures)"
  else
    echo "tree:       DIRTY (results describe the working tree, not the commit)"
  fi
  echo "lean:       $(cd "$LEAN_DIR" && lean --version)"
  echo "lake:       $(cd "$LEAN_DIR" && lake --version)"
  echo "tooling sha256:"
  (cd "$AUD" && sha256sum run-audit.sh validate_logs.py test_validate.sh expected/* | sed 's/^/  /')
  echo "---"
} | tee -a "$SUMMARY"

# 1. Validator self-test
if "$AUD/test_validate.sh" > "$LOG/regression-tests.log" 2>&1; then
  pass "validator regression tests ($(grep -c '^OK ' "$LOG/regression-tests.log") cases)"
else
  fail "validator regression tests (see logs/regression-tests.log)"
fi

# 2. Pins
tc="$(tr -d '[:space:]' < "$LEAN_DIR/lean-toolchain")"
[ "$tc" = "$EXPECTED_TOOLCHAIN" ] && pass "toolchain pin $tc" || fail "toolchain pin: got $tc"
mrev="$(python3 -c "import json,sys;m=json.load(open(sys.argv[1]));print([p['rev'] for p in m['packages'] if p['name']=='mathlib'][0])" "$LEAN_DIR/lake-manifest.json")"
[ "$mrev" = "$EXPECTED_MATHLIB_REV" ] && pass "mathlib pin $mrev" || fail "mathlib pin: got $mrev"

cd "$LEAN_DIR" || exit 2

# 3. Library build (must precede the audit modules, which import it)
lake build > "$LOG/lake-build.log" 2>&1
echo "exit=$?" >> "$LOG/lake-build.log"
# (exit code and success line are checked by the validator in step 6)

# 4. Source scans (comments stripped). Lake does not replay the sorry warning
#    on cached builds, so the source scan plus the sorryAx check are authoritative.
scan() {  # scan MODE FILES... ; MODE=exported|audit
python3 - "$@" <<'EOF'
import re, sys
mode, files = sys.argv[1], sys.argv[2:]
hits = []
for p in files:
    src = open(p, encoding="utf-8").read()
    src = re.sub(r"/-.*?-/", lambda m: re.sub(r"[^\n]", " ", m.group(0)), src, flags=re.S)
    src = re.sub(r"--[^\n]*", "", src)
    rel = p.split("/lean/")[-1]
    for n, line in enumerate(src.splitlines(), 1):
        for tok in ("sorry", "admit"):
            if re.search(rf"\b{tok}\b", line): hits.append(f"{rel}:{n}:{tok}")
        if mode == "audit" and re.match(r"\s*axiom\b", line): hits.append(f"{rel}:{n}:axiom")
print(" ".join(hits))
EOF
}
real_sorry="$(scan exported "$LEAN_DIR"/ComposableFuture.lean "$LEAN_DIR"/ComposableFuture/Core/*.lean)"
[ "$real_sorry" = "ComposableFuture/Core/Equivalence.lean:230:sorry" ] \
  && pass "exactly one real sorry in exported sources (Equivalence.lean:230, parTensor_comm_iso.phi)" \
  || fail "exported sources: expected one sorry at Equivalence.lean:230, got: ${real_sorry:-<none>}"
audit_hits="$(scan audit "$LEAN_DIR"/Audit/*.lean)"
[ -z "$audit_hits" ] && pass "no sorry/admit/axiom in lean/Audit sources" || fail "lean/Audit sources: $audit_hits"

# 5. Audit modules (independent of each other: run in parallel)
run_mod() { lake env lean "Audit/$1.lean" > "$LOG/$2.log" 2>&1; echo "exit=$?" >> "$LOG/$2.log"; }
run_mod CFR01 cfr01 & run_mod Axioms axioms & run_mod ProofTerm proofterm & run_mod PaperNames papernames &
wait

# 6. Validate all logs against the pinned expected outputs
if python3 "$AUD/validate_logs.py" "$LOG" "$AUD/expected" > "$LOG/validation.log" 2>&1; then
  pass "log validation ($(grep -c '^PASS' "$LOG/validation.log") checks; see logs/validation.log)"
else
  fail "log validation:"; grep '^FAIL' "$LOG/validation.log" | sed 's/^/      /' | tee -a "$SUMMARY"
fi

echo "---" | tee -a "$SUMMARY"
if [ $FAIL -eq 0 ]; then echo "RESULT: ALL CHECKS PASSED" | tee -a "$SUMMARY"; else echo "RESULT: FAILED" | tee -a "$SUMMARY"; fi
exit $FAIL
