#!/usr/bin/env python3
"""Run outputs/domain-hit-devnum-cronjob-starrocks.sql on lab StarRocks."""

from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import test_dwb_consumers as tc  # noqa: E402
import seed_custom_upload as su  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SQL_PATH = ROOT / "outputs" / "domain-hit-devnum-cronjob-starrocks.sql"
OUT_PATH = ROOT / "outputs" / "domain-hit-devnum-cronjob-starrocks-results.tsv"
DAY_LO, DAY_HI = 20261107, 20261207


def main() -> None:
    cur = tc.conn().cursor()
    tc.make_tables(cur)
    tc.seed(cur)
    # Re-align hit-devnum rows to the 30-day window (seed() still has legacy Sep days).
    cur.execute(f"DELETE FROM {tc.DB}.dwb_ti_domain_info WHERE domain IN ('hit.example.org', 'other.example.org')")
    dom = []
    d = lambda **kw: dom.append(kw)  # noqa: E731
    hit_days = [20261201, 20261202, 20261203, 20261204, 20261205]
    test_dev = su.SAMPLES[4][0]
    for i in range(1, 13):
        d(
            src_log="domain-proxy-svc",
            day=hit_days[i % 5],
            manage=f"dev{i:02d}" if i != 12 else test_dev,
            domain="hit.example.org",
            log_num=1,
            attack_count=1,
        )
    d(src_log="domain-proxy-svc", day=20261205, manage="B7CF33F1", domain="hit.example.org", log_num=1, attack_count=1)
    for i in range(1, 6):
        d(src_log="domain-proxy-svc", day=20261205, manage=f"dev{i:02d}", domain="other.example.org", log_num=1, attack_count=1)
    for i in range(20, 30):
        d(src_log="network_security_log", day=20261205, manage=f"dev{i}", domain="hit.example.org", log_num=1, attack_count=1)
    d(src_log="domain-proxy-svc", day=20260801, manage="dev40", domain="hit.example.org", log_num=1, attack_count=1)
    tc.insert(cur, "dwb_ti_domain_info", dom)

    stmts = tc.split_statements(SQL_PATH.read_text(encoding="utf-8"))
    assert len(stmts) == 1
    label, sql = stmts[0]
    _ = sql % ()
    cur.execute(tc.lab_rewrite(sql))
    rows = cur.fetchall()
    ok = rows == (("hit.example.org", 12, 12),)
    status = "ok" if ok else "FAIL"
    lines = [
        "stmt\tsegment\tstatus\trows\tdetail",
        f"1\thive_sql\t{status}\t{len(rows)}\t{rows if ok else 'expected hit.example.org 12/12'}",
    ]
    OUT_PATH.write_text("\n".join(lines) + "\n", encoding="utf-8")
    cur.execute(f"DROP DATABASE IF EXISTS {tc.DB} FORCE")
    print(label, rows, status)
    print("wrote", OUT_PATH.relative_to(ROOT))
    raise SystemExit(0 if ok else 1)


if __name__ == "__main__":
    main()