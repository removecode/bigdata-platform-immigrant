#!/usr/bin/env python3
"""Run outputs/attack-ip-af-rule-network-security-starrocks.sql (attack-ip 1a) on the lab StarRocks.

Scratch database `att_lab`; the deliverable keeps real names (sodl.*, paimon.ti.*), this runner
rewrites them to scratch tables only for execution. The scratch table also carries a physical `manage` column with values different from deviceId, as the
uploaded real header does (reference/real-data), to prove the statement reads deviceId. Synthetic VARCHAR data (DEC-009;
inserttimestamp BIGINT). The expected result is computed independently in Python and compared.
Never connects to the user's StarRocks. Not a production result.
"""

from __future__ import annotations

import json
import math
import random
import re
import time
from collections import Counter, defaultdict
from pathlib import Path

import pymysql

ROOT = Path(__file__).resolve().parent.parent
SQL_PATH = ROOT / "outputs" / "attack-ip-af-rule-network-security-starrocks.sql"
DB = "att_lab"
CUSTOM = "paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync"

EXCLUDE = {
    "30-10-0", "30-999-0", "90-5-1", "90-5-2", "90-7-1", "90-7-2", "90-7-3", "90-7-4", "90-7-5", "90-7-6",
    "90-7-8", "90-7-999", "90-9-0", "94-2-1", "94-2-2", "94-2-3", "94-2-999", "94-4-1", "94-4-7", "94-4-999",
    "94-5-1", "212-1-0", "212-5-0", "212-9-1", "212-9-2", "212-9-3", "216-6-0", "216-7-1", "216-10-1",
    "216-10-2", "216-11-1", "216-12-0", "216-999-0", "204-2-12", "204-2-999",
}
PRIVATE = re.compile(r"^((0\.0\.0\.0)|(127\.0\.0\.1)|(localhost)|(10\.)|(172\.1[6-9]\.)|(172\.2[0-9]\.)|(172\.3[0-1]\.)|(192\.168\.))")
IPV4 = re.compile(r"^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})$")
BUG = re.compile(r"((cve-\d+-\d+)|(CVE-\d+-\d+)|(cnnvd-\d+-\d+)|(CNNVD-\d+-\d+))")

TEST_DEVS = {"devT1", "devT2"}
LOW_RULES = {"1001", "1002"}
HIGH_RULES = {"2001", "2002"}
RULES = ["3001", "3002", "3003", "2001", "2002", "1001", "1002"]
TYPES = [("30", "1", "1"), ("30", "10", "0"), ("90", "7", "1"), ("100", "2", "3"), ("204", "2", "12"), ("50", "5", "5")]
RULENAMES = ["plain rule", "CVE-2021-44228 log4j", "cve-2020-1234 x", "CNNVD-202101-001 y", "cnnvd-201901-002", ""]
PRODUCTS = ["AF", "NGAF", "IAG"]
DEVS = [f"dev{i:02d}" for i in range(8)] + sorted(TEST_DEVS)
DAY_LO = "2026-12-04"
DAY_HI = "2026-12-05"


def gen_rows(n: int):
    rng = random.Random(20261201)
    rows = []
    pools = (
        [f"8.8.{i}.{j}" for i in range(1, 4) for j in range(1, 6)]
        + ["10.1.1.1", "192.168.1.5", "172.16.0.1", "127.0.0.1", "localhost", "1.2.3", "1.2.3.4.5", "a.b.c.d", ""]
        + ["101.1.1.1", "172.15.0.1", "172.32.0.1"]
    )
    for _ in range(n):
        t = rng.choice(TYPES)
        rows.append(
            dict(
                srcip=rng.choice(pools), threatclass=t[0], threattype=t[1], threatsubtype=t[2],
                deviceId=rng.choice(DEVS), reqruleid=rng.choice(RULES), rulename=rng.choice(RULENAMES),
                producttype=rng.choice(PRODUCTS), severity=str(rng.choice([10, 30, 50, 60, 80])),
                insertdate=rng.choice([DAY_LO, DAY_HI, DAY_LO, DAY_HI]),
            )
        )
    return rows


def expected(rows):
    kept = []
    for r in rows:
        if r["insertdate"] not in (DAY_LO, DAY_HI):
            continue
        if "-".join((r["threatclass"], r["threattype"], r["threatsubtype"])) in EXCLUDE:
            continue
        if r["deviceId"] in TEST_DEVS or r["reqruleid"] in LOW_RULES:
            continue
        if PRIVATE.match(r["srcip"]) or not IPV4.match(r["srcip"]):
            continue
        kept.append(r)
    by = defaultdict(list)
    for r in kept:
        by[r["srcip"]].append(r)
    out = {}
    for ip, rs in by.items():
        pair = Counter((r["reqruleid"], r["deviceId"]) for r in rs)
        per_rule = defaultdict(list)
        for (rid, _dev), c in pair.items():
            per_rule[rid].append(c)
        std = {}
        for rid, cs in per_rule.items():
            m = sum(cs) / len(cs)
            std[rid] = math.sqrt(sum((c - m) ** 2 for c in cs) / len(cs))
        bug = Counter((BUG.search(r["rulename"]).group(1) if BUG.search(r["rulename"]) else "") for r in rs)
        atk = Counter("-".join((r["threatclass"], r["threattype"], r["threatsubtype"])) for r in rs)
        out[ip] = dict(
            trusted_rule_count=len({r["reqruleid"] for r in rs if r["reqruleid"] in HIGH_RULES}),
            rule_count=len({r["reqruleid"] for r in rs}),
            attack_count=len(rs),
            devid_count=len({r["deviceId"] for r in rs}),
            rule_id_list=sorted({r["reqruleid"] for r in rs}),
            source_list=sorted({r["producttype"] for r in rs}),
            avg_severity=sum(float(r["severity"]) for r in rs) / len(rs),
            attack_std=sorted((rid, round(v, 6)) for rid, v in std.items()),
            bug_sum=sorted(f"{k}@{v}" for k, v in bug.items()),
            attack_type_sum=sorted(f"{k}@{v}" for k, v in atk.items()),
        )
    return out


def parse_arr(v):
    if v is None:
        return None
    return sorted(json.loads(v)) if isinstance(v, str) else sorted(v)


def main():
    conn = pymysql.connect(host="127.0.0.1", port=9030, user="root", password="", autocommit=True)
    cur = conn.cursor()
    cur.execute(f"DROP DATABASE IF EXISTS {DB}")
    cur.execute(f"CREATE DATABASE {DB}")
    cur.execute(
        f"CREATE TABLE {DB}.sodl_network_security_log (srcip varchar(64), threatclass varchar(16), threattype varchar(16),"
        " threatsubtype varchar(16), deviceId varchar(64), manage varchar(64), reqruleid varchar(32), rulename varchar(512),"
        " producttype varchar(32), severity varchar(16), insertdate varchar(16), inserttimestamp bigint)"
        " DUPLICATE KEY(srcip) DISTRIBUTED BY HASH(srcip) BUCKETS 1 PROPERTIES('replication_num'='1')"
    )
    cur.execute(
        f"CREATE TABLE {DB}.custom_upload (str1 varchar(512), part1 varchar(64), part2 varchar(64))"
        " DUPLICATE KEY(str1) DISTRIBUTED BY HASH(str1) BUCKETS 1 PROPERTIES('replication_num'='1')"
    )
    uploads = (
        [(d, "af_test_device_id", "attack_ip_analysis") for d in sorted(TEST_DEVS)]
        + [("1001", "af_rule_id", "low_trusted_ips_id"), ("1002", "af_rule_id", "low_trusted_waf_id")]
        + [("2001", "af_rule_id", "high_trusted_ips_id"), ("2002", "af_rule_id", "high_trusted_waf_id")]
        + [("9999", "af_rule_id", "webshell"), ("devX", "test_dev", "test_devid")]
    )
    cur.executemany(f"INSERT INTO {DB}.custom_upload VALUES (%s,%s,%s)", uploads)
    rows = gen_rows(6000)
    for i, r in enumerate(rows):
        r["manage"] = f"enc{i % 5}"
    cols = list(rows[0])
    ph = "(" + ",".join(["%s"] * len(cols)) + ", 0)"
    for i in range(0, len(rows), 1000):
        chunk = rows[i : i + 1000]
        cur.execute(
            f"INSERT INTO {DB}.sodl_network_security_log ({','.join(cols)}, inserttimestamp) VALUES " + ",".join([ph] * len(chunk)),
            [r[c] for r in chunk for c in cols],
        )

    text = SQL_PATH.read_text()
    sql = "\n".join(l for l in text.split("\n") if not l.startswith("--"))
    check = sql % ()
    assert check == sql, "sql % () changed the statement"
    run = sql.replace("sodl.network_security_log", f"{DB}.sodl_network_security_log").replace(CUSTOM, f"{DB}.custom_upload")
    t0 = time.time()
    cur.execute(run)
    got = cur.fetchall()
    dt = time.time() - t0
    names = [d[0] for d in cur.description]
    print("columns", names)
    print("rows", len(got), "seconds", round(dt, 2))

    exp = expected(rows)
    idx = {n: i for i, n in enumerate(names)}
    bad = 0
    seen = set()
    for r in got:
        ip = r[idx["srcip"]]
        seen.add(ip)
        e = exp.get(ip)
        if e is None:
            print("UNEXPECTED ip", ip); bad += 1; continue
        std = sorted((s.split("@")[0], round(float(s.split("@")[1]), 6)) for s in parse_arr(r[idx["attack_std"]]))
        checks = {
            "trusted_rule_count": int(r[idx["trusted_rule_count"]]) == e["trusted_rule_count"],
            "rule_count": int(r[idx["rule_count"]]) == e["rule_count"],
            "attack_count": int(r[idx["attack_count"]]) == e["attack_count"],
            "devid_count": int(r[idx["devid_count"]]) == e["devid_count"],
            "rule_id_list": parse_arr(r[idx["rule_id_list"]]) == e["rule_id_list"],
            "source_list": parse_arr(r[idx["source_list"]]) == e["source_list"],
            "avg_severity": abs(float(r[idx["avg_severity"]]) - e["avg_severity"]) < 1e-6,
            "attack_std": std == e["attack_std"],
            "bug_sum": parse_arr(r[idx["bug_sum"]]) == e["bug_sum"],
            "attack_type_sum": parse_arr(r[idx["attack_type_sum"]]) == e["attack_type_sum"],
        }
        for k, ok in checks.items():
            if not ok:
                bad += 1
                print("MISMATCH", ip, k, r[idx[k]], e[k])
    missing = set(exp) - seen
    print("expected ips", len(exp), "missing", sorted(missing))
    print("RESULT", "PASS" if bad == 0 and not missing else "FAIL")
    print("sample", got[0])


if __name__ == "__main__":
    main()
