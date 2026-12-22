#!/usr/bin/env bash
# CF-R01 validator regression tests (CF-REV-003-R1).
#
# Feeds validate_logs.py a known-good fixture set (must PASS) and mutated copies
# (each must FAIL). Exit 0 only if every case behaves as expected.
# Fixtures: audit-r01/tests/fixtures-good/ (logs from a reviewed, passing run).
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VALIDATOR="$HERE/validate_logs.py"
EXPECTED="$HERE/expected"
GOOD="$HERE/tests/fixtures-good"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
BAD=0

# set_exit FILE CODE — replace the trailing exit=… line
set_exit() { sed -i -E "\$s/^exit=-?[0-9]+$/exit=$2/" "$1"; }

case_run() {  # case_run NAME EXPECT(pass|fail) MUTATION...
  local name="$1" expect="$2"; shift 2
  local d="$TMP/$name"; mkdir -p "$d"; cp "$GOOD"/*.log "$d/"
  ( cd "$d" && eval "$@" )
  if python3 "$VALIDATOR" "$d" "$EXPECTED" > "$d/out.txt" 2>&1; then got=pass; else got=fail; fi
  if [ "$got" = "$expect" ]; then
    echo "OK    $name (validator: $got, expected: $expect)"
  else
    echo "WRONG $name (validator: $got, expected: $expect)"; sed 's/^/      /' "$d/out.txt"; BAD=1
  fi
}

# Baseline
case_run baseline-good pass ":"

# Required by CF-REV-003-R1
case_run proofterm-success-output-then-exit1 fail 'set_exit proofterm.log 1'
case_run papernames-expected-diags-then-exit137 fail 'set_exit papernames.log 137'
case_run axioms-missing-declaration fail "sed -i '/parTensor_comm_iso_self_inv/d' axioms.log"

# Additional coverage
case_run axioms-missing-two-declarations fail "sed -i '/kleisli_assoc/d; /detToProb_id/d' axioms.log"
case_run axioms-extra-declaration fail "sed -i '1i '\"'\"'ComposableFuture.extra'\"'\"' does not depend on any axioms' axioms.log"
case_run axioms-sorry-spreads fail "sed -i \"s/^'ComposableFuture.seqBind_assoc' depends on axioms: \\[propext\\]/'ComposableFuture.seqBind_assoc' depends on axioms: [propext, sorryAx]/\" axioms.log"
case_run axioms-nonstandard-axiom fail "sed -i \"s/^'ComposableFuture.left_identity' does not depend on any axioms/'ComposableFuture.left_identity' depends on axioms: [My.axiom]/\" axioms.log"
case_run cfr01-missing-result fail "sed -i '/A02d_visited_state_lost/d' cfr01.log"
case_run cfr01-sorryAx-dependency fail "sed -i \"s/^'CFR01.A02a_seam_witness' does not depend on any axioms/'CFR01.A02a_seam_witness' depends on axioms: [sorryAx]/\" cfr01.log"
case_run cfr01-nonstandard-axiom fail "sed -i \"s/^'CFR01.A01c_universal_construction' does not depend on any axioms/'CFR01.A01c_universal_construction' depends on axioms: [Foo.bar]/\" cfr01.log"
case_run cfr01-error-line-exit0 fail "sed -i '1i Audit/CFR01.lean:10:0: error: unexpected' cfr01.log"
case_run cfr01-exit1 fail 'set_exit cfr01.log 1'
case_run proofterm-error-diag-exit0 fail "sed -i '1a Audit/ProofTerm.lean:3:0: error: boom' proofterm.log"
case_run proofterm-missing-append-assoc fail "sed -i 's/List.append_assoc/List.foo/' proofterm.log"
case_run papernames-exit0 fail 'set_exit papernames.log 0'
case_run papernames-extra-diag fail "sed -i '\$i Audit/PaperNames.lean:17:8: error(lean.unknownIdentifier): Unknown identifier \`Laws.extra\`' papernames.log"
case_run papernames-missing-diag fail "sed -i '/Laws.closure/d' papernames.log"
case_run missing-exit-line fail "sed -i '\$d' axioms.log"
case_run build-exit1 fail 'set_exit lake-build.log 1'
case_run log-file-missing fail 'rm proofterm.log'

echo "---"
if [ $BAD -eq 0 ]; then echo "REGRESSION TESTS: ALL PASSED"; else echo "REGRESSION TESTS: FAILED"; fi
exit $BAD
