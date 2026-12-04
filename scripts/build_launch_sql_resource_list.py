#!/usr/bin/env python3
"""Build outputs/待上线服务-SQL与资源清单.md.

For the 19 services the user named on 2026-12-04: old-platform SQL (all.sql first, per DEC-024;
917 sheet / parsed.json for the three services that all.sql lacks), the StarRocks statements that
already exist in the repo, and the old-platform YARN allocation from the 917 sheet.
Nothing here is converted or executed; it only collects what the repo already holds.
"""
from __future__ import annotations

import csv
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
csv.field_size_limit(10**9)
OUT = ROOT / "outputs" / "待上线服务-SQL与资源清单.md"
OUT_CSV = ROOT / "outputs" / "待上线服务-SQL与资源清单.csv"
ALL_SQL = (ROOT / "all.sql").read_text(encoding="utf-8").split("\n")
PARSED = json.loads((ROOT / "outputs/sql-source-audit/parsed.json").read_text(encoding="utf-8"))
ROWS917 = list(csv.reader((ROOT / "大数据平台YARN上的任务梳理-云脑大数据平台-917梳理.csv").open(encoding="utf-8-sig")))
TSV = {r["svc"]: r for r in csv.DictReader((ROOT / "outputs/yarn-resource-by-service.tsv").open(encoding="utf-8"), delimiter="\t")}

SERVICES = [
    "filter-layout-ip-seg-stat-prc", "domain-heat-stats-cron-job", "cert-app-samplesync-country-job",
    "cert-app-samplesync-job", "ati-pdns-cache-job", "ti-hot-data-detection-fusing-prc",
    "domain-hit-devnum-cronjob", "ip-security-log-etl-prc", "active-domain-elt-job",
    "domain-security-log-etl-prc", "black-ti-context-produce-prc", "ctig-report-data-analysis-prc",
    "ti-ip-detection-send-prc", "top-visit-host-produce-job", "attack-ip-analysis-cronjob",
    "topthreat_hot_stat", "dashboard-stats-job", "gnn-domain-hive-query-cronjob", "ati-relations-loader-job",
]

# all.sql line ranges (1-based, inclusive) for the old SQL of each service.
ALL_SQL_RANGES = {
    "filter-layout-ip-seg-stat-prc": (2, 46), "domain-heat-stats-cron-job": (47, 139),
    "cert-app-samplesync-country-job": (140, 178), "cert-app-samplesync-job": (179, 212),
    "ati-pdns-cache-job": (213, 254), "ti-hot-data-detection-fusing-prc": (255, 277),
    "domain-hit-devnum-cronjob": (278, 294), "ip-security-log-etl-prc": (326, 356),
    "active-domain-elt-job": (357, 447), "domain-security-log-etl-prc": (448, 493),
    "black-ti-context-produce-prc": (494, 824), "ctig-report-data-analysis-prc": (825, 924),
    "ti-ip-detection-send-prc": (925, 956), "top-visit-host-produce-job": (957, 1050),
    "attack-ip-analysis-cronjob": (1157, 1982), "topthreat_hot_stat": (1983, len(ALL_SQL)),
}

# Existing StarRocks statements: service -> list of (file, marker regex or None for whole file)
MIGRATABLE = "outputs/migratable-tasks-starrocks.sql"
DWB_AFTER = "outputs/dwb-consumers-after-starrocks.sql"
SR_SOURCES = {
    "filter-layout-ip-seg-stat-prc": [("outputs/filter-layout-ip-seg-stat-starrocks-v2.sql", None)],
    "domain-heat-stats-cron-job": [(DWB_AFTER, r"domain-heat-stats-cron-job"), ("outputs/dwb-consumer-domain-heat-cloud-starrocks.sql", None)],
    "domain-hit-devnum-cronjob": [(DWB_AFTER, r"domain-hit-devnum-cronjob")],
    "ip-security-log-etl-prc": [(MIGRATABLE, r"ip-security-log-etl-prc")],
    "active-domain-elt-job": [(DWB_AFTER, r"active-domain-elt-job")],
    "domain-security-log-etl-prc": [(MIGRATABLE, r"domain-security-log-etl-prc")],
    "black-ti-context-produce-prc": [(DWB_AFTER, r"black-ti-context-produce-prc")],
    "top-visit-host-produce-job": [(MIGRATABLE, r"top-visit-host-produce-job")],
    "attack-ip-analysis-cronjob": [
        ("outputs/attack-ip-af-rule-network-security-starrocks.sql", None),
        ("outputs/attack-ip-af-rule-network-security-starrocks-const.sql", None),
        (MIGRATABLE, r"attack-ip-analysis-cronjob"),
    ],
    "topthreat_hot_stat": [(MIGRATABLE, r"topthreat_hot_stat")],
    "dashboard-stats-job": [(MIGRATABLE, r"dashboard-stats-job")],
}

STATUS_NOTE = {
    "filter-layout-ip-seg-stat-prc": "917：保留。用户确认已迁移（DEC-033，含义未说明）；v2 写法用户确认能执行（ACT-068）",
    "domain-heat-stats-cron-job": "917：保留。SQL 已改读合并表（ACT-089），仅本机验证",
    "cert-app-samplesync-country-job": "917：保留。DEC-032 暂缓（依赖 hashinfo 表）。无 StarRocks 语句",
    "cert-app-samplesync-job": "917：待确认。DEC-032 暂缓（依赖 hashinfo 表）。无 StarRocks 语句",
    "ati-pdns-cache-job": "917：保留。读 csc.ods_csc_ioc_vertex（ACT-049，2026-10-19 记录未同步，之后无更新记录）。无 StarRocks 语句",
    "ti-hot-data-detection-fusing-prc": "917：待确认。SQL 是 ClickHouse HTTP 查询（all.sql 注释），不是 Hive/Trino，917 无 YARN 数据。无 StarRocks 语句",
    "domain-hit-devnum-cronjob": "917：保留。SQL 已改读合并表（ACT-089），仅本机验证",
    "ip-security-log-etl-prc": "917：保留。用户确认执行通过（ACT-051）",
    "active-domain-elt-job": "917：保留。SQL 已改读合并表（ACT-089），仅本机验证",
    "domain-security-log-etl-prc": "917：保留。用户确认执行通过（ACT-053）",
    "black-ti-context-produce-prc": "917：保留。DEC-030：ATTACK_IP_ACTIVE_STAT_SQL、MD5_ACTIVE_STAT_SQL 已标可下线（下面旧 SQL 里仍含这两条）；md5 存在性检查暂缓（DEC-032）",
    "ctig-report-data-analysis-prc": "917：保留。用户确认已迁移（DEC-034，含义未说明）。all.sql 里的 STAT_SQL 引擎已是 StarRocks",
    "ti-ip-detection-send-prc": "917：待确认。Go 应用，SQL 是 ClickHouse HTTP 查询（all.sql 注释），不是 Hive/Trino，917 无 YARN 数据。无 StarRocks 语句",
    "top-visit-host-produce-job": "917：保留。3 条非设备语句用户确认跑成功（ACT-055）；3 条 BY_DEVICE 变体未转换",
    "attack-ip-analysis-cronjob": "917：保留。DEC-029：af_skyeye 子任务（SUB-JOB 2/6）已标可下线（下面旧 SQL 里仍含）。已转换 1a（含无 custom_upload 表的常量版）、5b、wiki；1b–1d、3a、3b、4、5a 未转换",
    "topthreat_hot_stat": "917：保留。用户确认执行通过（ACT-054）",
    "dashboard-stats-job": "917：保留。已转换（本机验证），无用户确认记录",
    "gnn-domain-hive-query-cronjob": "917：保留。读 csc.ods_csc_ioc_vertex（ACT-049，2026-10-19 记录未同步，之后无更新记录）。无 StarRocks 语句",
    "ati-relations-loader-job": "917：保留。Spark 加载任务，917 里没有 SQL；输出点表 csc.ods_csc_ioc_vertex、边表 csc.ods_csc_ioc_edge（DEC-007、DEC-008）",
}


def parse_rt(s: str):
    m = re.findall(r"(\d+)\s*(hrs|mins|sec)", s)
    return sum(int(v) * {"hrs": 3600, "mins": 60, "sec": 1}[u] for v, u in m) if m else None


def fnum(x: str):
    try:
        return float(x)
    except ValueError:
        return None


def stmts(path: str, pattern: str | None):
    text = (ROOT / path).read_text(encoding="utf-8")
    if pattern is None:
        return [(Path(path).name, text.strip())]
    out, cur = [], None
    for line in text.split("\n"):
        if line.startswith("-- @stmt"):
            cur = [line]
            out.append(cur)
        elif cur is not None:
            cur.append(line)
    res = []
    for blk in out:
        if re.search(pattern, blk[0]):
            res.append((blk[0].lstrip("- ").strip(), "\n".join(blk).strip()))
    return res


def service_rows(name: str):
    cur, res = None, []
    for r in ROWS917[2:]:
        r = r + [""] * 40
        if r[0].strip():
            cur = r[0].strip().lstrip("*")
        if cur == name:
            res.append(r)
    return res


def old_sql(name: str):
    if name in ALL_SQL_RANGES:
        a, b = ALL_SQL_RANGES[name]
        return "all.sql L%d–L%d" % (a, b), "\n".join(ALL_SQL[a - 1 : b]).rstrip()
    units = [u for u in PARSED["units"] if u["task"] == name]
    if not units:
        return None, None
    parts = ["-- %s（917 梳理 CSV 第 %d 行）\n%s" % (u["sub"].strip(), u["line"], u["sql"]) for u in units]
    return "917 梳理 CSV（all.sql 不含该任务）", "\n\n".join(parts)


WEEKDAY = {"0": "日", "7": "日", "1": "一", "2": "二", "3": "三", "4": "四", "5": "五", "6": "六"}


def hhmm(h: str, m: str) -> str:
    return "%02d:%02d" % (int(h), int(m))


def cron_text(c: str) -> str:
    c = c.strip()
    if c == "常驻":
        return "常驻进程，持续运行"
    if c in ("", "/"):
        return "917 没有记录调度时间"
    if c == "？":
        return "917 写的是「？」，调度不明"
    p = c.split()
    if len(p) != 5:
        return "917 原文「%s」，无法按 cron 解读" % c
    mi, hr, dom, mon, dow = p
    if mon != "*":
        return "cron `%s`（含月份限制），未转换" % c
    if mi.startswith("*/") and hr == dom == dow == "*":
        return "每 %s 分钟一次" % mi[2:]
    if mi.isdigit() and hr == "*" and dom == "*" and dow == "*":
        return "每小时一次，在每小时的第 %d 分钟" % int(mi)
    times = None
    if mi.isdigit() and re.fullmatch(r"\d+(,\d+)*", hr):
        times = "、".join(hhmm(h, mi) for h in hr.split(","))
    if times and dom == "*" and dow == "*":
        return "每天 %s" % times
    if times and dom == "*" and dow in WEEKDAY:
        return "每周%s %s" % (WEEKDAY[dow], times)
    if times and dow == "*" and dom.isdigit():
        return "每月 %d 日 %s" % (int(dom), times)
    return "cron `%s`，未转换" % c


def dur_text(sec) -> str:
    if sec is None:
        return "917 没有记录"
    sec = int(round(sec))
    h, rem = divmod(sec, 3600)
    m, s = divmod(rem, 60)
    parts = []
    if h:
        parts.append("%d 小时" % h)
    if m:
        parts.append("%d 分" % m)
    if s or not parts:
        parts.append("%d 秒" % s)
    return " ".join(parts)


SCHED_EXTRA = {
    "filter-layout-ip-seg-stat-prc": "用户 2026-10-17 说明每天运行（DEC-024）",
    "ti-ip-detection-send-prc": "all.sql L938 注释写的调度是 `*/10 * * * *`，即每 10 分钟一次，与 917 不一致，未核实哪个对",
    "topthreat_hot_stat": "取数窗口是调度时间往前 2 小时（all.sql 注释：`coord:nominalTime() - 2HOUR`）",
    "cert-app-samplesync-job": "按 917 原文 `0 0 3 * *` 解读，未核实",
}


def schedule_text(name: str) -> str:
    rows = service_rows(name)
    groups = {}
    for r in rows:
        v = r[11].strip()
        if v and v not in ("/",):
            groups.setdefault(v, []).append((r[4] or "").strip().replace("\n", " "))
    if not groups:
        txt = cron_text("")
    elif len(groups) == 1:
        v = next(iter(groups))
        txt = cron_text(v)
    else:
        txt = "；".join("%s：%s" % ("、".join(x for x in subs if x) or "其余子任务", cron_text(v)) for v, subs in groups.items())
    if name in SCHED_EXTRA:
        txt += "。" + SCHED_EXTRA[name]
    return txt


def runtime_text(name: str) -> str:
    t = TSV.get(name)
    if t:
        par, seq = float(t["par_s"]), float(t["seq_s"])
        if abs(par - seq) < 1:
            return dur_text(par)
        return "最长子任务 %s；各子任务合计 %s" % (dur_text(par), dur_text(seq))
    secs = [parse_rt(r[20]) for r in service_rows(name)]
    secs = [x for x in secs if x]
    if not secs:
        return "917 没有记录"
    if len(secs) == 1:
        return dur_text(secs[0])
    return "最长子任务 %s；各子任务合计 %s" % (dur_text(max(secs)), dur_text(sum(secs)))


def split_all_sql(a, b):
    """Split an all.sql line range into (label, sub-job, statement) tuples."""
    out, buf, label, sub = [], [], None, None

    def flush(buf, label, sub):
        res, cur = [], []
        for ln in buf:
            if ln.strip() == ";":
                t = "\n".join(cur).strip()
                if t:
                    res.append(t)
                cur = []
            else:
                cur.append(ln)
        t = "\n".join(cur).strip()
        if t:
            res.append(t)
        return [(label, sub, x) for x in res]

    for ln in ALL_SQL[a - 1 : b]:
        if ln.startswith("--"):
            if buf:
                out.extend(flush(buf, label, sub))
                buf = []
            m = re.match(r"^-- (?:-{4} )?(\d+[a-z]?)\) (.*?)(?: -{4})?\s*$", ln)
            if m:
                label = m.group(1) + ") " + m.group(2).strip()
            m2 = re.match(r"^-- SUB-JOB (\d+/\d+): (.*)$", ln)
            if m2:
                sub = "SUB-JOB %s %s" % (m2.group(1), m2.group(2).strip())
                label = None
        else:
            buf.append(ln)
    if buf:
        out.extend(flush(buf, label, sub))
    return out


def topthreat_statements():
    a, b = ALL_SQL_RANGES["topthreat_hot_stat"]
    lines = ALL_SQL[a - 1 : b]
    res, title, inside, cur = [], None, False, []
    for ln in lines:
        if ln.startswith("# "):
            title = ln[2:].strip()
        elif ln.strip().startswith("```sql"):
            inside, cur = True, []
        elif ln.strip() == "```" and inside:
            inside = False
            res.append((title, None, "\n".join(cur).strip()))
        elif inside:
            cur.append(ln)
    return res


DEFAULT_LABEL = {
    "filter-layout-ip-seg-stat-prc": "hive_sql", "cert-app-samplesync-country-job": "SQL（hive_manager.py）",
    "cert-app-samplesync-job": "SQL（hive_manager.py）", "ati-pdns-cache-job": "SQL",
    "ti-hot-data-detection-fusing-prc": "SQL（ClickHouse）", "domain-hit-devnum-cronjob": "hive_sql",
    "ip-security-log-etl-prc": "C2_IP_SECURITY_LOG_SQL", "ctig-report-data-analysis-prc": "STAT_SQL",
    "ti-ip-detection-send-prc": "ip_sql_with_limit（ClickHouse）",
}
RETIRED = {
    ("black-ti-context-produce-prc", "ATTACK_IP_ACTIVE_STAT_SQL"): "DEC-030 已标可下线",
    ("black-ti-context-produce-prc", "MD5_ACTIVE_STAT_SQL"): "DEC-030 已标可下线",
}


def statements_of(name: str):
    """Return [(label, remark, sql)] for one service."""
    if name == "topthreat_hot_stat":
        return [(t.replace("topthreat_hot_stat — ", ""), "", q) for t, _, q in topthreat_statements()]
    if name in ALL_SQL_RANGES:
        a, b = ALL_SQL_RANGES[name]
        items = split_all_sql(a, b)
        res = []
        for lab, sub, q in items:
            short_sub = re.sub(r"^SUB-JOB \d+/\d+ (\S+).*$", r"\1", sub) if sub else None
            core = re.sub(r"\s*(\(|  |--).*$", "", lab) if lab else None
            core = re.sub(r"^(\d+)\) ", "", core) if (core and not re.match(r"^\d+[a-z]\)", core)) else core
            if short_sub and core:
                label = short_sub + " " + core
            elif short_sub:
                label = short_sub + " 唯一语句"
            else:
                label = core or DEFAULT_LABEL.get(name, "SQL")
            remark = ""
            for (svc, key), r in RETIRED.items():
                if svc == name and key in label:
                    remark = r
            if sub and "af_skyeye" in sub:
                remark = "DEC-029 已标可下线"
            res.append([label, remark, q])
        seen = {}
        for r in res:
            seen.setdefault(r[0], []).append(r)
        for k, v in seen.items():
            if len(v) > 1:
                for r in v:
                    m = re.search(r"FROM\s+(\S+)", r[2])
                    r[0] += "（表 %s）" % (m.group(1) if m else "?")
        return [tuple(r) for r in res]
    units = [u for u in PARSED["units"] if u["task"] == name]
    return [((u["sub"] or "").strip().replace("(未命名)", "SQL"), "", u["sql"].strip()) for u in units]


def resource_block(name: str) -> str:
    rows = service_rows(name)
    lines = []
    t = TSV.get(name)
    if t:
        lines.append(
            "- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 %s vcore / %s GB，顺序口径 %s vcore / %s GB；每天累计 %s vcore·小时、%s GB·小时；调度 `%s`，每天 %s 次。%s"
            % (t["par_vc"], t["par_gb"], t["seq_vc"], t["seq_gb"], t["vch"], t["gbh"], t["cron"] or "917 无调度时间", t["runs"], ("备注：" + t["note"]) if t["note"] else "")
        )
    else:
        lines.append("- 汇总表没有该服务：917 里没有可用的 ARA 或运行时间（见下表）。")
    tbl = ["| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |", "| --- | --- | --- | --- | --- | --- | --- | --- | --- |"]
    for r in rows:
        sub = (r[4] or "（未命名）").strip().replace("\n", " ")
        rt = r[20].strip()
        sec = parse_rt(rt)
        mb, vc = fnum(r[17]), fnum(r[19])
        avg_vc = "%.1f" % (vc / sec) if (vc is not None and sec) else "/"
        avg_gb = "%.1f" % (mb / sec / 1024) if (mb is not None and sec) else "/"
        resident = " / ".join(x.strip() or "-" for x in (r[13], r[14], r[15], r[16])) if r[11].strip() == "常驻" else "-"
        tbl.append("| %s | %s | %s | %s | %s | %s | %s | %s | %s |" % (sub, r[9].strip(), r[11].strip() or "-", dur_text(sec) if sec else "/", r[17].strip() or "/", r[19].strip() or "/", avg_vc, avg_gb, resident))
    lines.append("")
    lines.extend(tbl)
    if name == "active-domain-elt-job":
        lines.append("")
        lines.append("- 注意：917 第 94 行子任务名写 INFO_EXIST_CHECK_SQL，但它的语句列是 ACTIVE_DOMAIN 主查询（`WITH black_dns AS ...`）；第 95 行子任务名写 ACTIVE_DOMAIN_SQL，语句列却是存在性检查。ARA 在第 94 行，推断属于主查询。917 的 Application 列为空，无法核实。见 ACT-104。")
    if name == "attack-ip-analysis-cronjob":
        lines.append("")
        lines.append("- 注意：上表「平均」列是按本行运行时间直接相除，af_rule 一行（571.5 vcore）因此偏高。917 的 ARA 更可能是子任务级汇总（ACT-098，推断），汇总表按子任务下全部语句的运行时间之和计算（af_rule 为 2 分 8 秒 + 39 分 23 秒 + 3 分 42 秒 + 2 分 19 秒），所以上面的 234.8 vcore 和 944.6 GB 用的是汇总口径。seclog 运行时间缺失，不进平均。")
    if name == "filter-layout-ip-seg-stat-prc":
        lines.append("")
        lines.append("- 新平台（StarRocks）实测：7 天后台任务 99.7 分钟跑完，约 42.1 CPU 小时，约 4.2 GiB，返回 0 行（v1 写法）。来源 ACT-065；v2 写法没有同口径的耗时记录。")
    return "\n".join(lines)


def fence(text: str) -> str:
    return "````sql\n" + text + "\n````"


def joined_sql(name):
    items = statements_of(name)
    if not items:
        return "无 SQL：Spark 加载任务，917 和 all.sql 里都没有该任务的 SQL"
    parts = []
    for k, (label, remark, q) in enumerate(items, 1):
        tag = "-- [%d/%d] %s%s" % (k, len(items), label, "（%s）" % remark if remark else "")
        parts.append(tag + "\n" + q.rstrip().rstrip(";") + ";")
    return "\n\n".join(parts)


def write_csv():
    header = ["序号", "服务", "调度时间", "单次运行时间", "语句条数", "旧SQL", "StarRocks语句",
              "并行口径平均vcore", "并行口径平均GB", "顺序口径平均vcore", "顺序口径平均GB", "每天累计vcore小时", "每天累计GB小时",
              "每天运行次数", "资源备注", "状态与依据"]
    with OUT_CSV.open("w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f)
        w.writerow(header)
        for i, name in enumerate(SERVICES, 1):
            sr = [x for fl, p in SR_SOURCES.get(name, []) for x in stmts(fl, p)]
            sr_label = "all.sql 内已是 StarRocks" if name == "ctig-report-data-analysis-prc" else (("%d 段" % len(sr)) if sr else "未转换")
            t = TSV.get(name)
            res = [t["par_vc"], t["par_gb"], t["seq_vc"], t["seq_gb"], t["vch"], t["gbh"], t["runs"], t["note"]] if t else ["无"] * 7 + [""]
            sql = joined_sql(name)
            assert len(sql) < 32000, (name, len(sql))
            n = len(statements_of(name))
            w.writerow([i, name, schedule_text(name), runtime_text(name), n, sql, sr_label] + res + [STATUS_NOTE[name]])

def main():
    out = []
    out.append("# 待上线服务：每个服务的 SQL 与旧平台资源\n")
    out.append("生成日期：2026-12-04。范围：用户 2026-12-04 给出的 19 项（先给 17 项，去掉 `black-file-clean-cronjob`、`cipd-product-resource-monitor-prc`，加上 `topthreat_hot_stat`、`dashboard-stats-job`、`gnn-domain-hive-query-cronjob`、`ati-relations-loader-job`）。生成脚本：`scripts/build_launch_sql_resource_list.py`。\n")
    out.append("## 读法\n")
    out.append("- 旧 SQL 是旧平台（Hive/Trino）语句，取 `all.sql`（DEC-024 以 all.sql 为准）；`all.sql` 没有的三个服务取 917 梳理 CSV。里面的 `{DAY}` 等占位符是 `all.sql` 注释里解出的实验日期，不是生产调度参数。")
    out.append("- StarRocks 语句是仓库里已有的版本，原样收录，没有重新转换或执行。没有的标「未转换」。已有的版本都只在本机合成数据上验证，除非下表另有用户确认记录。")
    out.append("- 调度时间取 917 的「调度时间」列，转成自然语言；917 没写时区，按旧平台调度机时区理解，时区材料未提供。917 的调度写在服务级，同一服务的子任务共用。运行时间取 917 的单次示例。\n- 资源是旧平台 YARN 分配量（ARA），不是实际使用量，也不能换算成 StarRocks 资源。平均占用 = ARA ÷ 运行时间。917 的运行时间和 ARA 是单次示例，多语句任务只含 917 里列出的那几行。\n")
    out.append("## 总览\n")
    out.append("| # | 服务 | 调度时间 | 单次运行时间 | 旧 SQL | StarRocks 语句 | 运行期间平均占用（并行口径 vcore / GB） | 状态 |")
    out.append("| --- | --- | --- | --- | --- | --- | --- | --- |")
    body = []
    for i, name in enumerate(SERVICES, 1):
        src, sql = old_sql(name)
        sr = [s for f, p in SR_SOURCES.get(name, []) for s in stmts(f, p)]
        if name == "ctig-report-data-analysis-prc":
            sr_label = "all.sql 内已是 StarRocks"
        else:
            sr_label = ("%d 段" % len(sr)) if sr else "未转换"
        t = TSV.get(name)
        res = "%s / %s" % (t["par_vc"], t["par_gb"]) if t else "无"
        out.append("| %02d | `%s` | %s | %s | %s | %s | %s | %s |" % (i, name, schedule_text(name), runtime_text(name), ("有（" + src + "）") if sql else "无 SQL", sr_label, res, STATUS_NOTE[name]))
        sec = ["\n---\n", "## %02d. `%s`\n" % (i, name), "状态：%s\n" % STATUS_NOTE[name], "调度时间：%s\n" % schedule_text(name), "单次运行时间：%s\n" % runtime_text(name), "### 旧平台资源\n", resource_block(name) + "\n"]
        sec.append("### 旧 SQL（%s）\n" % (src or "无"))
        sec.append(fence(sql) if sql else "917 梳理 CSV 和 `all.sql` 里都没有该任务的 SQL。\n")
        sec.append("\n### StarRocks 语句\n")
        if name == "ctig-report-data-analysis-prc":
            sec.append("`all.sql` 里的 STAT_SQL 引擎标注为 StarRocks，已在上面的旧 SQL 中，不另有转换版本。用户确认已迁移，但迁移后实际使用的语句仓库里没有（DEC-034）。\n")
        elif sr:
            for label, text in sr:
                sec.append("**%s**\n" % label)
                sec.append(fence(text) + "\n")
        else:
            sec.append("未转换。\n")
        body.extend(sec)
    out.extend(body)
    OUT.write_text("\n".join(out) + "\n", encoding="utf-8")
    write_csv()
    print("wrote", OUT, len(out))


if __name__ == "__main__":
    main()
