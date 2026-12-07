#!/usr/bin/env python3
"""Run outputs/domain-heat-stats-cron-job-starrocks.sql on lab StarRocks (synthetic dwb_ti_domain_info)."""

from __future__ import annotations

import re
import sys
from pathlib import Path

import pymysql

sys.path.insert(0, str(Path(__file__).resolve().parent))
import test_dwb_consumers as tc  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SQL_PATH = ROOT / "outputs" / "domain-heat-stats-cron-job-starrocks.sql"
OUT_PATH = ROOT / "outputs" / "domain-heat-stats-cron-job-starrocks-results.tsv"
HEAT_DAY = 20261205


def patch_heat_seed(cur):
    """Re-seed domain-heat rows on HEAT_DAY (test_dwb_consumers uses 20260930)."""
    cur.execute(f"DELETE FROM {tc.DB}.dwb_ti_domain_info WHERE `day` IN (20260930, {HEAT_DAY})")
    dom = []
    d = lambda **kw: dom.append(kw)  # noqa: E731

    d(src_log="network_security_log", day=HEAT_DAY, manage="devA", domain="a.s3.amazonaws.com", log_num=5, attack_count=1)
    d(src_log="network_security_log", day=HEAT_DAY, manage="devB", domain="a.s3.amazonaws.com", log_num=7, attack_count=1)
    d(src_log="domain-proxy-svc", day=HEAT_DAY, manage="devC", domain="a.s3.amazonaws.com", log_num=100, attack_count=1)
    d(src_log="dns_log", day=HEAT_DAY, manage="devA", domain="foo.bar.com.cn", log_num=6, attack_count=1)
    d(src_log="dns_log", day=HEAT_DAY, manage="devB", domain="foo.bar.com.cn", log_num=6, attack_count=1)
    d(src_log="network_security_log", day=HEAT_DAY, manage="devA", domain="www.evil.net", log_num=11, attack_count=1)
    d(src_log="domain-proxy-svc", day=HEAT_DAY, manage="devC", domain="www.evil.net", log_num=50, attack_count=1)
    d(src_log="network_security_log", day=HEAT_DAY, manage="devA", domain="low.test.org", log_num=3, attack_count=1)
    d(src_log="network_security_log", day=HEAT_DAY, manage="devA", domain="10.1.1.1.x", log_num=99, attack_count=1)
    d(src_log="network_security_log", day=HEAT_DAY, manage="devA", domain="has_us.evil2.net", log_num=99, attack_count=1)
    tc.insert(cur, "dwb_ti_domain_info", dom)


def main() -> None:
    cur = tc.conn().cursor()
    tc.make_tables(cur)
    tc.seed(cur)
    patch_heat_seed(cur)

    stmts = tc.split_statements(SQL_PATH.read_text(encoding="utf-8"))
    assert len(stmts) == 3, stmts

    expected = {
        1: [
            ("1.x", 99, 1),
            ("amazonaws.com", 12, 2),
            ("com.cn", 12, 2),
            ("evil.net", 11, 1),
        ],
        2: [("bar.com.cn", 12, 2)],
        3: [("a.s3.amazonaws.com", 12, 2)],
    }
    lines = ["stmt\tsegment\tstatus\trows\tdetail"]
    failures = []
    for label, sql in stmts:
        n = int(label.split()[0])
        seg = label.split("|", 1)[1].strip() if "|" in label else label
        _ = sql % ()
        cur.execute(tc.lab_rewrite(sql))
        rows = cur.fetchall()
        got = sorted((a, int(b), int(c)) for a, b, c in rows)
        want = sorted(expected[n])
        ok = got == want
        status = "ok" if ok else "FAIL"
        if not ok:
            failures.append((label, got, want))
        lines.append(f"{n}\t{seg}\t{status}\t{len(rows)}\t{'match' if ok else got}")
        print(label, len(rows), status)

    OUT_PATH.write_text("\n".join(lines) + "\n", encoding="utf-8")
    cur.execute(f"DROP DATABASE IF EXISTS {tc.DB} FORCE")
    print("wrote", OUT_PATH.relative_to(ROOT))
    raise SystemExit(1 if failures else 0)


if __name__ == "__main__":
    main()