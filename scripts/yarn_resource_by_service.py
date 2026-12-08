#!/usr/bin/env python3
"""Per-service YARN allocation summary from the 917 CSV (old Hive/Tez platform).

Reads ARA-MB-seconds / ARA-vcore-seconds / run time / cron from the 917 sheet.
ARA is allocation, not usage, and is not convertible to StarRocks resources.
Writes outputs/yarn-resource-by-service.tsv and prints a peak-concurrency scan.
"""
import csv
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CSV_PATH = ROOT / "大数据平台YARN上的任务梳理-云脑大数据平台-917梳理.csv"
OUT = ROOT / "outputs" / "yarn-resource-by-service.tsv"
csv.field_size_limit(10**9)

# service -> 0-based list indexes of the 917 rows (file line = index + 1)
SERVICES = {
    "dashboard-stats-job": [27, 28, 29, 30, 31],
    "topthreat_hot_stat": [32, 33, 34],
    "gnn-domain-hive-query-cronjob": [26],
    "ati-relations-loader-job": [17, 18],
    "ati-pdns-cache-job": [45],
    "domain-heat-stats-cron-job": [80, 81, 82],
    "active-domain-elt-job": [93],
    "top-visit-host-produce-job": [58, 60, 62],
    # 917 行号（脚本 index）：46 wiki，48 af_rule，53 seclog；不含 skyeye(52)、low_trusted(55)、low_attack_type(56)
    "attack-ip-analysis-cronjob": [46, 48, 53],
    "domain-hit-devnum-cronjob": [64],
    "filter-layout-ip-seg-stat-prc": [65],
    "ip-security-log-etl-prc": [79],
    "domain-security-log-etl-prc": [68],
    "black-ti-context-produce-prc": [95, 97],
}
# attack-ip ARA is read as sub-job level (ACT-098): run time = sum of the sub-job's statements.
RT_OVERRIDE = {48: 128 + 2363 + 222 + 139, 56: 175 + 214}
RT_UNKNOWN = {53}
NOTES = {
    "attack-ip-analysis-cronjob": "仅 wiki+af_rule+seclog；skyeye(DEC-029)/low_trusted/low_attack_type 不纳入；seclog 运行时间缺失不进并行平均；ARA 按子任务级汇总（ACT-098 推断）",
    "active-domain-elt-job": "只含 INFO_EXIST_CHECK_SQL，ACTIVE_DOMAIN_SQL 无数据，偏低",
    "domain-security-log-etl-prc": "只含 EXTRACT 语句，INFO_EXIST_CHECK 无数据",
    "black-ti-context-produce-prc": "只含 C2_IP、DOMAIN 两条；ATTACK_IP、INFO_EXIST_CHECK 无数据；MD5 已退役",
    "domain-heat-stats-cron-job": "third_level 与 cloud_domain 数值完全相同，疑似抄错",
    "filter-layout-ip-seg-stat-prc": "917 无调度时间",
    "ip-security-log-etl-prc": "917 无调度时间",
}


def parse_rt(s):
    m = re.findall(r"(\d+)\s*(hrs|mins|sec)", s)
    if not m:
        return None
    return sum(int(v) * {"hrs": 3600, "mins": 60, "sec": 1}[u] for v, u in m)


def num(x):
    try:
        return float(x)
    except ValueError:
        return None


def cron_times(c):
    p = c.split()
    mi, hr = p[0], p[1]

    def expand(s, lo, hi):
        return list(range(lo, hi + 1)) if s == "*" else [int(t) for t in s.split(",")]

    return [(h, m) for h in expand(hr, 0, 23) for m in expand(mi, 0, 59)]


def load():
    rows = list(csv.reader(CSV_PATH.open(encoding="utf-8-sig")))
    by = {}
    sched = None
    for i, r in enumerate(rows[2:109], 2):
        if r[0].strip():
            sched = None
        if r[11].strip() not in ("", "/", "？", "常驻"):
            sched = r[11].strip()
        rt = parse_rt(r[20])
        if i in RT_OVERRIDE:
            rt = RT_OVERRIDE[i]
        if i in RT_UNKNOWN:
            rt = None
        by[i] = dict(mb=num(r[17]), vc=num(r[19]), rt=rt, cron=sched)
    return by


def summarize(by):
    out = []
    for svc, rs in SERVICES.items():
        cron = by[rs[0]]["cron"]
        runs = len(cron_times(cron)) if cron else 1
        known = [r for r in rs if by[r]["rt"]]
        par_vc = sum(by[r]["vc"] / by[r]["rt"] for r in known)
        par_gb = sum(by[r]["mb"] / by[r]["rt"] / 1024 for r in known)
        srt = sum(by[r]["rt"] for r in known)
        seq_vc = sum(by[r]["vc"] for r in known) / srt
        seq_gb = sum(by[r]["mb"] for r in known) / srt / 1024
        vch = sum(by[r]["vc"] for r in rs) * runs / 3600
        gbh = sum(by[r]["mb"] for r in rs) * runs / 3600 / 1024
        out.append(dict(svc=svc, cron=cron or "", runs=runs, par_vc=par_vc, par_gb=par_gb,
                        seq_vc=seq_vc, seq_gb=seq_gb, par_s=max(by[r]["rt"] for r in known),
                        seq_s=srt, vch=vch, gbh=gbh, note=NOTES.get(svc, "")))
    out.sort(key=lambda d: -d["par_vc"])
    return out


def timeline(by, mode, unknown_start):
    cpu = [0.0] * 1440
    mem = [0.0] * 1440
    for svc, rs in SERVICES.items():
        cron = by[rs[0]]["cron"]
        if cron is None:
            if svc not in unknown_start:
                continue
            times = [unknown_start[svc]]
        else:
            times = cron_times(cron)
        for h, m in times:
            t0 = h * 60 + m
            cur = t0 * 60
            for r in rs:
                x = by[r]
                if not x["rt"]:
                    continue
                d = x["rt"]
                s = cur if mode == "seq" else t0 * 60
                if mode == "seq":
                    cur = s + d
                for sec in range(int(s), int(s + d), 60):
                    k = (sec // 60) % 1440
                    cpu[k] += x["vc"] / d
                    mem[k] += x["mb"] / d / 1024
    return cpu, mem


def main():
    by = load()
    res = summarize(by)
    cols = ["svc", "cron", "runs", "par_vc", "par_gb", "seq_vc", "seq_gb", "par_s", "seq_s", "vch", "gbh", "note"]
    with OUT.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow(cols)
        for d in res:
            w.writerow([round(d[c], 1) if isinstance(d[c], float) else d[c] for c in cols])
    print("daily vcore-h %.1f GB-h %.1f" % (sum(d["vch"] for d in res), sum(d["gbh"] for d in res)))
    unk = ("filter-layout-ip-seg-stat-prc", "ip-security-log-etl-prc",
           "domain-security-log-etl-prc", "black-ti-context-produce-prc")
    scenes = {"调度已知": {}, "未知调度放 01:00": {k: (1, 0) for k in unk},
              "未知调度放 03:30": {k: (3, 30) for k in unk}}
    for mode in ("par", "seq"):
        for lab, u in scenes.items():
            c, m = timeline(by, mode, u)
            pk = max(range(1440), key=lambda k: c[k])
            pm = max(range(1440), key=lambda k: m[k])
            print(mode, lab, "peak vcore %.0f @%02d:%02d, mem %.0f GB @%02d:%02d, avg vcore %.1f, avg GB %.0f"
                  % (c[pk], pk // 60, pk % 60, m[pm], pm // 60, pm % 60, sum(c) / 1440, sum(m) / 1440))
    print("wrote", OUT)
    return 0


if __name__ == "__main__":
    sys.exit(main())
