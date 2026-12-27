# CF-R02-B-P1 — Reproduction Guide v1.0 (base-safe)

**Scope.** This guide reproduces every **base-safe** P1 artifact on branch `research/cf-r02-b`:
- the shared Lean harness, scenario signatures and base statement module;
- the base oracle, its enumeration and bounded property checks, and its acceptance tests;
- the PX calibration.

Sealed artifacts are reproduced from the restricted package by a separate procedure, available to the independent reviewer only.

## 1. Environment

| Item | Required |
|---|---|
| Lean | `leanprover/lean4:v4.30.0-rc1` (`lean/lean-toolchain`, unchanged) |
| Mathlib | `0c154d67103f74be3a0f2c509f72ccbf5be9f2a7` (`lean/lake-manifest.json`, unchanged) |
| Python | 3.x, standard library only; run as `python3 -I -B` |

Fetch Mathlib build artifacts once with `cd lean && lake exe cache get`. The exported library is not modified, and `lakefile.lean` is unchanged.

## 2. Lean modules (research modules; not `lean_lib` roots)

The research modules import one another. They are compiled with `lake env lean -o` into the root package's build directory, which `lake env` places on `LEAN_PATH`:

```
cd lean
B=.lake/build/lib/lean/Research/R02B; mkdir -p $B/PX
lake env lean -o $B/Harness.olean        Research/R02B/Harness.lean
lake env lean -o $B/Scenarios.olean      Research/R02B/Scenarios.lean
lake env lean -o $B/BaseStatements.olean Research/R02B/BaseStatements.lean
for m in Types Spec LTS CF; do lake env lean -o $B/PX/$m.olean Research/R02B/PX/$m.lean; done
for f in Research/R02B/PX/Proofs/*.lean; do lake env lean "$f"; done
```

**Expected result:**
- exit 0 for every file, with no errors or warnings;
- `#print axioms` output as in `audit-r02b/logs/lean_compile.log`, and a subset of {propext, Quot.sound, Classical.choice};
- forbidden tokens: none (`audit-r02b/logs/forbidden_tokens.log`).

## 3. Base oracle (corpus O1–O7, base module)

```
cd audit-r02b/oracle
python3 -I -B run_base.py           # writes out/<scenario>.jsonl and out/o6_base.json
sha256sum out/*                     # compare with the base manifest (byte-identical on rerun)
python3 -I -B acceptance_base.py    # exit 0; "checks: 706  failures: 0"
```

## 4. PX calibration

See `CF-R02-B-P1_PX-Calibration-Report_v1.0.md` §5. The raw timing events are in `audit-r02b/px/px_events.csv`, and every attempt is in `audit-r02b/px/attempts/`.

## 5. Integrity

`audit-r02b/B_MANIFEST.sha256` lists every base-safe P1 file. Verify it from the repository root with `sha256sum -c audit-r02b/B_MANIFEST.sha256`.
