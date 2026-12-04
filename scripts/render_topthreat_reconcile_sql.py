#!/usr/bin/env python3
"""Render paired Hive + StarRocks topthreat_hot_stat reconcile SQL for a day/hour.

Source logic: all.sql L1992–2225; StarRocks rules DEC-014~022, ACT-038~043.
"""
from __future__ import annotations

import argparse
from datetime import datetime, timedelta
from pathlib import Path
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "outputs"
TZ = ZoneInfo("Asia/Shanghai")

STR1_LIST = (
    "'VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB', "
    "'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE', "
    "'EDR_CLOUD_IDENTIFY', 'EDR_PK'"
)


def parse_args() -> argparse.Namespace:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--date", required=True, help="Calendar day in Asia/Shanghai, YYYY-MM-DD")
    p.add_argument("--hour", type=int, required=True, help="Hour 0-23, same on Hive and SR")
    p.add_argument(
        "--out-dir",
 type=Path,
        default=OUT_DIR,
        help="Output directory (default: outputs/)",
    )
    p.add_argument(
        "--audit-log-time",
        action="store_true",
        help="Also write SR variant with csc.ods_csc_log_audit filtered by log_time window",
    )
    return p.parse_args()


def day_int(date_s: str) -> int:
    return int(date_s.replace("-", ""))


def hour_window(date_s: str, hour: int) -> tuple[str, str, int, int]:
    y, m, d = (int(x) for x in date_s.split("-"))
    start = datetime(y, m, d, hour, 0, 0, tzinfo=TZ)
    end = start + timedelta(hours=1)
    return (
        start.strftime("%Y-%m-%d %H:%M:%S"),
        end.strftime("%Y-%m-%d %H:%M:%S"),
        int(start.timestamp()),
        int(end.timestamp()),
    )


def hive_header(date_s: str, day: int, hour: int) -> str:
    return f"""-- topthreat_hot_stat 旧平台 Hive（对账用，由 scripts/render_topthreat_reconcile_sql.py 生成）
-- 来源：all.sql L1983–2225。DEC-011 / log/TOPTHREAT_HOT_STAT_DETAIL.md
-- 窗口：day={day}, hour={hour}（日历日 {date_s}，Asia/Shanghai）
-- 调度语义：生产为 nominalTime-2h；若对某 Oozie 批次请用该批次 mday/mhour。

"""


def sr_header(date_s: str, day: int, hour: int, audit_mode: str) -> str:
    extra = ""
    if audit_mode == "log_time":
        extra = "-- audit 分支：log_time 整点窗口（与 day/hour 版二选一，见 ACT-078）\n"
    return f"""-- topthreat_hot_stat StarRocks（对账用，由 scripts/render_topthreat_reconcile_sql.py 生成）
-- 来源：outputs/topthreat-hot-stat-starrocks.sql；DEC-014~022
{extra}-- 窗口：audit day={day} hour={hour}；sodl insertdate='{date_s}' hour(from_unixtime(inserttimestamp))={hour}
-- sodl：无 log_num → count(1)；manage → deviceId

"""


def hive_domain(day: int, hour: int) -> str:
    return f"""
-- ========== 1 黑域名 black_domain_stat ==========
SELECT domain,
       sum(domain_num) AS domain_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT domain,
          devid,
          count(1) AS domain_num
   FROM
     (SELECT lower(get_json_object(str10_tmp, "$.domain")) AS domain,
             str2 AS devid
      FROM default.log_audit_source LATERAL VIEW explode(default.format_json_list(regexp_replace(str10, '[\\\\]+"', '"'))) str10_tbl AS str10_tmp
      WHERE log_app_id IN ('domain-proxy-svc', 'cloudcheck')
        AND module_id IN ('domain-proxy-svc', 'CloudCheck')
        AND str1 IN ({STR1_LIST})
        AND long1 = 0
        AND get_json_object(str10_tmp, "$.info.attr") = '0'
        AND day = {day}
        AND hour = {hour}) a
   WHERE domain IS NOT NULL
     AND domain NOT IN ('', '-')
   GROUP BY domain, devid

   UNION ALL

   SELECT domain,
          devid,
          sum(log_num) AS domain_num
   FROM
     (SELECT split(split(url, '//')[size(split(url, '//')) - 1], '/')[0] AS domain,
              MANAGE AS devid,
              log_num
       FROM sodl.network_security_log
       WHERE url IS NOT NULL
         AND url NOT IN ('', '-')
         AND day = {day}
         AND hour = {hour}) t
   WHERE domain IS NOT NULL
     AND domain != ''
   GROUP BY domain, devid

   UNION ALL

   SELECT ioc AS domain,
          manage AS devid,
          sum(record_count) AS domain_num
   FROM sodl.sip_iocstat_log
   WHERE ioc_type = 'domain'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('', '-')
     AND day = {day}
     AND hour = {hour}
   GROUP BY ioc, manage) t
GROUP BY domain, devid
ORDER BY domain_num DESC
LIMIT 100000;
"""


def hive_file(day: int, hour: int) -> str:
    return f"""
-- ========== 2 黑文件 black_file_stat ==========
SELECT md5,
       count(1) AS md5_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT lower(get_json_object(str10_tmp, "$.filemd5")) AS md5,
          get_json_object(str10_tmp, "$.info.attr") AS attr,
          str2 AS devid
   FROM default.log_audit_source LATERAL VIEW explode(default.format_json_list(regexp_replace(str10, '[\\\\]+"', '"'))) str10_tbl AS str10_tmp
   WHERE log_app_id = 'analysis-proxy-api'
     AND module_id IN ('file_hash', 'file_scan')
     AND str1 IN ({STR1_LIST})
     AND long1 = 0
     AND day = {day}
     AND hour = {hour}) a
WHERE md5 IS NOT NULL
  AND md5 NOT IN ('', '-')
  AND attr = '0'
GROUP BY md5, devid
ORDER BY md5_num DESC
LIMIT 100000;
"""


def hive_url(day: int, hour: int) -> str:
    return f"""
-- ========== 3 黑 URL blcak_url_stat ==========
SELECT url,
       sum(url_num) AS url_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT url,
          devid,
          count(1) AS url_num
   FROM
     (SELECT lower(get_json_object(str10_tmp, "$.url")) AS url,
             str2 AS devid
      FROM default.log_audit_source LATERAL VIEW explode(default.format_json_list(regexp_replace(str10, '[\\\\]+"', '"'))) str10_tbl AS str10_tmp
      WHERE log_app_id IN ('url-proxy-svc', 'cloudcheck')
        AND module_id IN ('url-proxy-svc', 'CloudCheck')
        AND str1 IN ({STR1_LIST})
        AND long1 = 0
        AND get_json_object(str10_tmp, "$.info.attr") = '0'
        AND day = {day}
        AND hour = {hour}) a
   WHERE url IS NOT NULL
     AND url NOT IN ('', '-')
   GROUP BY url, devid

   UNION ALL

   SELECT url,
          manage AS devid,
          sum(log_num) AS url_num
   FROM sodl.network_security_log
   WHERE url IS NOT NULL
     AND url NOT IN ('', '-')
     AND day = {day}
     AND hour = {hour}
   GROUP BY url, manage

   UNION ALL

   SELECT ioc AS url,
          manage AS devid,
          sum(record_count) AS url_num
   FROM sodl.sip_iocstat_log
   WHERE ioc_type = 'url'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('', '-')
     AND day = {day}
     AND hour = {hour}
   GROUP BY ioc, manage) t
GROUP BY url, devid
ORDER BY url_num DESC
LIMIT 100000;
"""


def audit_filter_partition(day: int, hour: int) -> str:
    return f"        AND day = {day}\n        AND hour = {hour}"


def audit_filter_log_time(log_start: str, log_end: str) -> str:
    return (
        f"        AND log_time >= '{log_start}'\n"
        f"        AND log_time < '{log_end}'"
    )


def sr_domain(
    date_s: str, hour: int, audit_where: str, ts_lo: int | None = None, ts_hi: int | None = None
) -> str:
    sodl_time = (
        f"        AND insertdate = '{date_s}'\n"
        f"        AND hour(from_unixtime(inserttimestamp)) = {hour}"
    )
    if ts_lo is not None and ts_hi is not None:
        sodl_time = (
            f"        AND inserttimestamp >= {ts_lo}\n"
            f"        AND inserttimestamp < {ts_hi}"
        )
    return f"""
-- ========== 1 黑域名 ==========
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */ domain,
       sum(domain_num) AS domain_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT domain,
          devid,
          count(1) AS domain_num
   FROM
     (SELECT lower(get_json_object(str10_tmp, '$.domain')) AS domain,
             str2 AS devid
      FROM csc.ods_csc_log_audit,
           unnest(`default`.format_json_list(regexp_replace(str10, '\\\\\\\\+"', '"'))) AS str10_tbl(str10_tmp)
      WHERE app_id IN ('domain-proxy-svc', 'cloudcheck')
        AND module_id IN ('domain-proxy-svc', 'CloudCheck')
        AND str1 IN ({STR1_LIST})
        AND long1 = 0
        AND get_json_object(str10_tmp, '$.info.attr') = '0'
{audit_where}) a
   WHERE domain IS NOT NULL
     AND domain NOT IN ('', '-')
   GROUP BY domain, devid

   UNION ALL

   SELECT domain,
          devid,
          count(1) AS domain_num
   FROM
     (SELECT split(split(url, '//')[cardinality(split(url, '//'))], '/')[1] AS domain,
             deviceId AS devid
      FROM sodl.network_security_log
      WHERE url IS NOT NULL
        AND url NOT IN ('', '-')
{sodl_time}) t
   WHERE domain IS NOT NULL
     AND domain != ''
   GROUP BY domain, devid

   UNION ALL

   SELECT ioc AS domain,
          deviceId AS devid,
          sum(record_count) AS domain_num
   FROM sodl.sip_iocstat_log
   WHERE ioc_type = 'domain'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('', '-')
{sodl_time}
   GROUP BY ioc, deviceId) t
GROUP BY domain, devid
ORDER BY domain_num DESC
LIMIT 100000;
"""


def sr_file(date_s: str, hour: int, audit_where: str) -> str:
    return f"""
-- ========== 2 黑文件 ==========
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */ md5,
       count(1) AS md5_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT lower(get_json_object(str10_tmp, '$.filemd5')) AS md5,
          get_json_object(str10_tmp, '$.info.attr') AS attr,
          str2 AS devid
   FROM csc.ods_csc_log_audit,
        unnest(`default`.format_json_list(regexp_replace(str10, '\\\\\\\\+"', '"'))) AS str10_tbl(str10_tmp)
   WHERE app_id = 'analysis-proxy-api'
     AND module_id IN ('file_hash', 'file_scan')
     AND str1 IN ({STR1_LIST})
     AND long1 = 0
{audit_where}) a
WHERE md5 IS NOT NULL
  AND md5 NOT IN ('', '-')
  AND attr = '0'
GROUP BY md5, devid
ORDER BY md5_num DESC
LIMIT 100000;
"""


def sr_url(date_s: str, hour: int, audit_where: str, ts_lo: int | None = None, ts_hi: int | None = None) -> str:
    sodl_time = (
        f"        AND insertdate = '{date_s}'\n"
        f"        AND hour(from_unixtime(inserttimestamp)) = {hour}"
    )
    if ts_lo is not None:
        sodl_time = (
            f"        AND inserttimestamp >= {ts_lo}\n"
            f"        AND inserttimestamp < {ts_hi}"
        )
    return f"""
-- ========== 3 黑 URL ==========
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */ url,
       sum(url_num) AS url_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT url,
          devid,
          count(1) AS url_num
   FROM
     (SELECT lower(get_json_object(str10_tmp, '$.url')) AS url,
             str2 AS devid
      FROM csc.ods_csc_log_audit,
           unnest(`default`.format_json_list(regexp_replace(str10, '\\\\\\\\+"', '"'))) AS str10_tbl(str10_tmp)
      WHERE app_id IN ('url-proxy-svc', 'cloudcheck')
        AND module_id IN ('url-proxy-svc', 'CloudCheck')
        AND str1 IN ({STR1_LIST})
        AND long1 = 0
        AND get_json_object(str10_tmp, '$.info.attr') = '0'
{audit_where}) a
   WHERE url IS NOT NULL
     AND url NOT IN ('', '-')
   GROUP BY url, devid

   UNION ALL

   SELECT url,
          deviceId AS devid,
          count(1) AS url_num
   FROM sodl.network_security_log
   WHERE url IS NOT NULL
     AND url NOT IN ('', '-')
{sodl_time}
   GROUP BY url, deviceId

   UNION ALL

   SELECT ioc AS url,
          deviceId AS devid,
          sum(record_count) AS url_num
   FROM sodl.sip_iocstat_log
   WHERE ioc_type = 'url'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('', '-')
{sodl_time}
   GROUP BY ioc, deviceId) t
GROUP BY url, devid
ORDER BY url_num DESC
LIMIT 100000;
"""


def suffix(day: int, hour: int) -> str:
    return f"{day:08d}-h{hour:02d}"


def main() -> None:
    args = parse_args()
    if not 0 <= args.hour <= 23:
        raise SystemExit("--hour must be 0..23")
    day = day_int(args.date)
    log_start, log_end, ts_lo, ts_hi = hour_window(args.date, args.hour)
    suf = suffix(day, args.hour)
    out_dir: Path = args.out_dir.resolve()
    out_dir.mkdir(parents=True, exist_ok=True)

    hive_path = out_dir / f"topthreat-hot-stat-hive-reconcile-{suf}.sql"
    sr_path = out_dir / f"topthreat-hot-stat-starrocks-reconcile-{suf}.sql"

    hive_body = hive_header(args.date, day, args.hour) + hive_domain(day, args.hour) + hive_file(
        day, args.hour
    ) + hive_url(day, args.hour)
    hive_path.write_text(hive_body, encoding="utf-8")

    audit_p = audit_filter_partition(day, args.hour)
    sr_body = (
        sr_header(args.date, day, args.hour, "partition")
        + sr_domain(args.date, args.hour, audit_p)
        + sr_file(args.date, args.hour, audit_p)
        + sr_url(args.date, args.hour, audit_p)
    )
    sr_path.write_text(sr_body, encoding="utf-8")

    for path in (hive_path, sr_path):
        path.read_text(encoding="utf-8") % ()

    print(f"wrote {hive_path.relative_to(ROOT)}")
    print(f"wrote {sr_path.relative_to(ROOT)}")
    print(f"log_time window (+08): [{log_start}, {log_end})")
    print(f"inserttimestamp unix (+08): [{ts_lo}, {ts_hi})")

    if args.audit_log_time:
        audit_lt = audit_filter_log_time(log_start, log_end)
        sr_lt_path = out_dir / f"topthreat-hot-stat-starrocks-reconcile-{suf}-audit-logtime.sql"
        sr_lt = (
            sr_header(args.date, day, args.hour, "log_time")
            + sr_domain(args.date, args.hour, audit_lt, ts_lo, ts_hi)
            + sr_file(args.date, args.hour, audit_lt)
            + sr_url(args.date, args.hour, audit_lt, ts_lo, ts_hi)
        )
        sr_lt_path.write_text(sr_lt, encoding="utf-8")
        sr_lt_path.read_text(encoding="utf-8") % ()
        print(f"wrote {sr_lt_path.relative_to(ROOT)}")


if __name__ == "__main__":
    main()