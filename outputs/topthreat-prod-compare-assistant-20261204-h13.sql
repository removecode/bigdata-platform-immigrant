-- SQL-B 助手版 topthreat（黑域名 / 黑文件 / 黑 URL）
-- 时间窗：与 SQL-A 对齐 —— sodl inserttimestamp [1796360400, 1796364000)；insertdate 2026-12-04
-- audit：day=20261204 AND hour=13（13:00–14:00 分区档；与 SQL-A 的 log_time 半开区间等价性未验证，见 README）
-- 执行前：SET time_zone = '+08:00';
-- UDF：DEC-023 default.format_json_list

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
      FROM paimon.csc.ods_csc_log_audit,
           unnest(`default`.format_json_list(regexp_replace(str10, '\\\\+"', '"'))) AS str10_tbl(str10_tmp)
      WHERE app_id IN ('domain-proxy-svc', 'cloudcheck')
        AND module_id IN ('domain-proxy-svc', 'CloudCheck')
        AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                     'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                     'EDR_CLOUD_IDENTIFY', 'EDR_PK')
        AND long1 = 0
        AND get_json_object(str10_tmp, '$.info.attr') = '0'
        AND day = 20261204
        AND hour = 13) a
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
      FROM paimon.sodl.network_security_log
      WHERE url IS NOT NULL
        AND url NOT IN ('', '-')
        AND insertdate = '2026-12-04'
        AND inserttimestamp >= 1796360400
        AND inserttimestamp < 1796364000) t
   WHERE domain IS NOT NULL
     AND domain != ''
   GROUP BY domain, devid

   UNION ALL

   SELECT ioc AS domain,
          deviceId AS devid,
          sum(record_count) AS domain_num
   FROM paimon.sodl.sip_iocstat_log
   WHERE ioc_type = 'domain'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('', '-')
     AND insertdate = '2026-12-04'
     AND inserttimestamp >= 1796360400
     AND inserttimestamp < 1796364000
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
   FROM paimon.csc.ods_csc_log_audit,
        unnest(`default`.format_json_list(regexp_replace(str10, '\\\\+"', '"'))) AS str10_tbl(str10_tmp)
   WHERE app_id = 'analysis-proxy-api'
     AND module_id IN ('file_hash', 'file_scan')
     AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                  'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                  'EDR_CLOUD_IDENTIFY', 'EDR_PK')
     AND long1 = 0
     AND day = 20261204
     AND hour = 13) a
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
      FROM paimon.csc.ods_csc_log_audit,
           unnest(`default`.format_json_list(regexp_replace(str10, '\\\\+"', '"'))) AS str10_tbl(str10_tmp)
      WHERE app_id IN ('url-proxy-svc', 'cloudcheck')
        AND module_id IN ('url-proxy-svc', 'CloudCheck')
        AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                     'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                     'EDR_CLOUD_IDENTIFY', 'EDR_PK')
        AND long1 = 0
        AND get_json_object(str10_tmp, '$.info.attr') = '0'
        AND day = 20261204
        AND hour = 13) a
   WHERE url IS NOT NULL
     AND url NOT IN ('', '-')
   GROUP BY url, devid

   UNION ALL

   SELECT url,
          deviceId AS devid,
          count(1) AS url_num
   FROM paimon.sodl.network_security_log
   WHERE url IS NOT NULL
     AND url NOT IN ('', '-')
     AND insertdate = '2026-12-04'
     AND inserttimestamp >= 1796360400
     AND inserttimestamp < 1796364000
   GROUP BY url, deviceId

   UNION ALL

   SELECT ioc AS url,
          deviceId AS devid,
          sum(record_count) AS url_num
   FROM paimon.sodl.sip_iocstat_log
   WHERE ioc_type = 'url'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('', '-')
     AND insertdate = '2026-12-04'
     AND inserttimestamp >= 1796360400
     AND inserttimestamp < 1796364000
   GROUP BY ioc, deviceId) t
GROUP BY url, devid
ORDER BY url_num DESC
LIMIT 100000;

-- ---------------------------------------------------------------------------
-- 可选 SQL-B'：若 SQL-A vs SQL-B 仅 audit 分支不一致，将上面三处 audit 内层 WHERE 的
--   AND day = 20261204 AND hour = 13
-- 替换为：
--   AND year = 2026 AND month = 202612 AND day = 20261204
--   AND log_time >= '2026-12-04 13:00:00' AND log_time < '2026-12-04 14:00:00'
-- sodl 与域名/url 解析逻辑不变。
-- ---------------------------------------------------------------------------