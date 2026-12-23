"""REV-003: transitive Research.* import closure of the PX practice models (source level).
Fails if a model reaches Research.R02B.BaseStatements or Research.R02B.PX.Spec.
Usage: python3 -I -B check_px_deps.py <lean_root>"""
import os
import re
import sys

ROOT = sys.argv[1]
FORBIDDEN = {"Research.R02B.BaseStatements", "Research.R02B.PX.Spec"}


def imports(mod):
    path = os.path.join(ROOT, *mod.split(".")) + ".lean"
    with open(path, encoding="utf-8") as f:
        return [m.group(1) for m in re.finditer(r"^import\s+(\S+)", f.read(), re.M)]


def closure(mod):
    seen, todo = [], [mod]
    while todo:
        m = todo.pop()
        for i in imports(m):
            if i not in seen:
                seen.append(i)
                if i.startswith("Research."):
                    todo.append(i)
    return seen


bad = 0
for model in ("Research.R02B.PX.LTS", "Research.R02B.PX.CF"):
    cl = closure(model)
    research = sorted(i for i in cl if i.startswith("Research."))
    other = sorted(i for i in cl if not i.startswith("Research."))
    hit = sorted(FORBIDDEN & set(cl))
    bad += len(hit)
    print(f"{model}: Research imports {research}; external roots {other}; forbidden {hit}")
print("RESULT:", "PASS" if bad == 0 else "FAIL")
sys.exit(1 if bad else 0)
