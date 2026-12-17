"""Compare the Lean and Python engines on every possible input.

Run from the repository root:  python3 lean/check_against_python.py
"""
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from pramana.engines import dharmakirti, dignaga  # noqa: E402
from pramana.model import Case  # noqa: E402

LABEL = {True: "valid", False: "invalid", None: "abstain"}
subprocess.run(["lake", "build"], cwd=ROOT / "lean", check=True)
rows = subprocess.run(["lake", "exe", "emit"], cwd=ROOT / "lean", check=True,
                      capture_output=True, text=True).stdout.split("\n")
rows = [r.split() for r in rows if r]
bad = []
for p, e, x, r, s, v, kind, rel, per, lean_dg, lean_dk in rows:
    case = Case(id="x", title="", thesis="", reason="",
                pakshadharmata=p == "true", hetu_established=e == "true",
                contradicted=x == "true", counter_reason=r == "true",
                sapaksa=s, vipaksa=v, hetu_kind=kind, relation=rel,
                perceptible_if_present=per == "true")
    got = (LABEL[dignaga(case).valid], LABEL[dharmakirti(case).valid])
    if got != (lean_dg, lean_dk):
        bad.append((p, e, x, r, s, v, kind, rel, per, got, (lean_dg, lean_dk)))

print(f"{len(rows)} inputs checked, {len(bad)} disagreements")
for row in bad[:10]:
    print(row)
sys.exit(1 if bad or len(rows) != 6144 else 0)
