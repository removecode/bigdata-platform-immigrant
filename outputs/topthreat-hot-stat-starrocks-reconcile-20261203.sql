-- topthreat_hot_stat 新平台 StarRocks（对账用）
-- 来源：outputs/topthreat-hot-stat-starrocks.sql + DEC-014~022、ACT-038~043。
-- 对账参数（与 Hive 文件 outputs/topthreat-hot-stat-hive-reconcile-20261203.sql 成对）：
--   csc.ods_csc_log_audit：day=20261203 AND hour=0（与旧 audit 同分区；缺列时再改用 log_time 窗口，见 ACT-078 讨论）
--   sodl.*：insertdate='2026-12-03' AND hour(from_unixtime(inserttimestamp))=0
--   hour 字面量三处须与 Hive 同时改；若对账整天需按小时循环 0~23 各跑一遍。
-- sodl 无 log_num：sum(log_num)→count(1)（DEC-019）；manage→deviceId AS devid（DEC-021）。
-- 语句正文无百分号占位符；大查询保留规划超时 hint（DEC-022）。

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
           unnest(`default`.format_json_list(regexp_replace(str10, '\\\\+"', '"'))) AS str10_tbl(str10_tmp)
      WHERE app_id IN ('domain-proxy-svc', 'cloudcheck')
        AND module_id IN ('domain-proxy-svc', 'CloudCheck')
        AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                     'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                     'EDR_CLOUD_IDENTIFY', 'EDR_PK')
        AND long1 = 0
        AND get_json_object(str10_tmp, '$.info.attr') = '0'
        AND day = 20261203
        AND hour = 0) a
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
        AND insertdate = '2026-12-03'
        AND hour(from_unixtime(inserttimestamp)) = 0) t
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
     AND insertdate = '2026-12-03'
     AND hour(from_unixtime(inserttimestamp)) = 0
   GROUP BY ioc, deviceId) t
GROUP BY domain, devid
ORDER BY domain_num DESC
LIMIT 100000;

-- ========== 2 黑文件 ==========
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */ md5,
       count(1) AS md5_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT lower(get_json_object(str10_tmp, '$.filemd5')) AS md5,
          get_json_object(str10_tmp, '$.info.attr') AS attr,
          str2 AS devid
   FROM csc.ods_csc_log_audit,
        unnest(`default`.format_json_list(regexp_replace(str10, '\\\\+"', '"'))) AS str10_tbl(str10_tmp)
   WHERE app_id = 'analysis-proxy-api'
     AND module_id IN ('file_hash', 'file_scan')
     AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                  'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                  'EDR_CLOUD_IDENTIFY', 'EDR_PK')
     AND long1 = 0
     AND day = 20261203
     AND hour = 0) a
WHERE md5 IS NOT NULL
  AND md5 NOT IN ('', '-')
  AND attr = '0'
GROUP BY md5, devid
ORDER BY md5_num DESC
LIMIT 100000;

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
           unnest(`default`.format_json_list(regexp_replace(str10, '\\\\+"', '"'))) AS str10_tbl(str10_tmp)
      WHERE app_id IN ('url-proxy-svc', 'cloudcheck')
        AND module_id IN ('url-proxy-svc', 'CloudCheck')
        AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                     'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                     'EDR_CLOUD_IDENTIFY', 'EDR_PK')
        AND long1 = 0
        AND get_json_object(str10_tmp, '$.info.attr') = '0'
        AND day = 20261203
        AND hour = 0) a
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
     AND insertdate = '2026-12-03'
     AND hour(from_unixtime(inserttimestamp)) = 0
   GROUP BY url, deviceId

   UNION ALL

   SELECT ioc AS url,
          deviceId AS devid,
          sum(record_count) AS url_num
   FROM sodl.sip_iocstat_log
   WHERE ioc_type = 'url'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('', '-')
     AND insertdate = '2026-12-03'
     AND hour(from_unixtime(inserttimestamp)) = 0
   GROUP BY ioc, deviceId) t
GROUP BY url, devid
ORDER BY url_num DESC
LIMIT 100000;