#!/usr/bin/env python3
"""Run all retained-business StarRocks SQL on lab (migratable 17 + attack-ip 1a)."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "outputs" / "business-all-starrocks-execution.tsv"
MIG_RES = ROOT / "outputs" / "migratable-tasks-starrocks-results.tsv"
ATT_LOG = ROOT / "outputs" / "attack-ip-1a-lab-run.log"


def main() -> int:
    r1 = subprocess.run([sys.executable, str(ROOT / "lab/run_migratable.py")], capture_output=True, text=True)
    print(r1.stdout)
    if r1.returncode != 0:
        print(r1.stderr, file=sys.stderr)
        return r1.returncode

    r2 = subprocess.run(
        [sys.executable, str(ROOT / "lab/run_attack_ip_1a.py")],
        capture_output=True,
        text=True,
    )
    print(r2.stdout)
    ATT_LOG.write_text(r2.stdout + r2.stderr, encoding="utf-8")
    if r2.returncode != 0:
        print(r2.stderr, file=sys.stderr)
        return r2.returncode

    lines = ["section\tid\tstatus\trows\tdetail"]
    if MIG_RES.is_file():
        for row in MIG_RES.read_text(encoding="utf-8").strip().split("\n")[1:]:
            lines.append("migratable\t" + row.replace("\t", "\t", 1))
    att_ok = "RESULT PASS" in r2.stdout
    lines.append(f"attack-ip-1a\t18\t{'ok' if att_ok else 'error'}\t18\tNETWORK_SECURITY_LOG_SQL")
    OUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("wrote", OUT.relative_to(ROOT))
    mig_failed = any(
        line.split("\t")[1] == "error"
        for line in r1.stdout.strip().split("\n")[1:]
        if line.strip()
    )
    return 0 if att_ok and not mig_failed else 1


if __name__ == "__main__":
    raise SystemExit(main())