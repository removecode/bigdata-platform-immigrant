-- SQL-A 用户现网 topthreat（黑域名 / 黑文件 / 黑 URL）
-- 时间窗：2026-12-04 13:00:00 ~ 14:00:00 Asia/Shanghai
-- inserttimestamp: [1796360400, 1796364000)
-- 执行前：SET time_zone = '+08:00';
-- sodl 域名分支用 instr(url, '://')，避免 LIKE 百分号触发 MySQLdb/Python sql % 占位符（DEC-017、ACT-078）。

-- ========== 1 黑域名 ==========
SELECT domain,
       sum(domain_num) AS domain_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT domain,
          devid,
          count(1) AS domain_num
   FROM
     (SELECT lower(get_json_object(f.value, '$.domain')) AS domain,
             str2 AS devid
      FROM paimon.csc.ods_csc_log_audit
      CROSS JOIN json_each(get_json_string(regexp_replace(str10, '\\\\+"', '"'), '$[*]')) f
      WHERE app_id IN ('domain-proxy-svc', 'cloudcheck')
        AND module_id IN ('domain-proxy-svc', 'CloudCheck')
        AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                     'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                     'EDR_CLOUD_IDENTIFY', 'EDR_PK')
        AND long1 = 0
        AND get_json_object(f.value, '$.info.attr') = '0'
        AND year = 2026
        AND month = 202612
        AND day = 20261204
        AND log_time >= '2026-12-04 13:00:00'
        AND log_time < '2026-12-04 14:00:00') a
   WHERE domain IS NOT NULL
     AND domain NOT IN ('', '-')
   GROUP BY domain, devid

   UNION ALL

   SELECT domain,
          devid,
          count(1) AS domain_num
   FROM
     (SELECT CASE
                 WHEN instr(url, '://') > 0 THEN split_part(split_part(url, '//', 2), '/', 1)
                 ELSE split_part(url, '/', 1)
             END AS domain,
             deviceid AS devid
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
          deviceid AS devid,
          sum(record_count) AS domain_num
     FROM paimon.sodl.sip_iocstat_log
     WHERE ioc_type = 'domain'
       AND ioc IS NOT NULL
       AND ioc NOT IN ('', '-')
       AND insertdate = '2026-12-04'
       AND inserttimestamp >= 1796360400
       AND inserttimestamp < 1796364000
     GROUP BY ioc, deviceid) t
GROUP BY domain, devid
ORDER BY domain_num DESC
LIMIT 100000;

-- ========== 2 黑文件 ==========
SELECT md5,
       count(1) AS md5_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT lower(get_json_object(f.value, '$.filemd5')) AS md5,
          get_json_object(f.value, '$.info.attr') AS attr,
          str2 AS devid
   FROM paimon.csc.ods_csc_log_audit
   CROSS JOIN json_each(get_json_string(regexp_replace(str10, '\\\\+"', '"'), '$[*]')) f
   WHERE app_id = 'analysis-proxy-api'
     AND module_id IN ('file_hash', 'file_scan')
     AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                  'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                  'EDR_CLOUD_IDENTIFY', 'EDR_PK')
     AND long1 = 0
     AND year = 2026
     AND month = 202612
     AND day = 20261204
     AND log_time >= '2026-12-04 13:00:00'
     AND log_time < '2026-12-04 14:00:00') a
WHERE md5 IS NOT NULL
  AND md5 NOT IN ('', '-')
  AND attr = '0'
GROUP BY md5, devid
ORDER BY md5_num DESC
LIMIT 100000;

-- ========== 3 黑 URL ==========
SELECT url,
       sum(url_num) AS url_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT url,
          devid,
          count(1) AS url_num
   FROM
     (SELECT lower(get_json_object(f.value, '$.url')) AS url,
             str2 AS devid
      FROM paimon.csc.ods_csc_log_audit
      CROSS JOIN json_each(get_json_string(regexp_replace(str10, '\\\\+"', '"'), '$[*]')) f
      WHERE app_id IN ('url-proxy-svc', 'cloudcheck')
        AND module_id IN ('url-proxy-svc', 'CloudCheck')
        AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                     'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                     'EDR_CLOUD_IDENTIFY', 'EDR_PK')
        AND long1 = 0
        AND get_json_object(f.value, '$.info.attr') = '0'
        AND year = 2026
        AND month = 202612
        AND day = 20261204
        AND log_time >= '2026-12-04 13:00:00'
        AND log_time < '2026-12-04 14:00:00') a
   WHERE url IS NOT NULL
     AND url NOT IN ('', '-')
   GROUP BY url, devid

   UNION ALL

   SELECT url,
          deviceid AS devid,
          count(1) AS url_num
   FROM paimon.sodl.network_security_log
   WHERE url IS NOT NULL
     AND url NOT IN ('', '-')
     AND insertdate = '2026-12-04'
     AND inserttimestamp >= 1796360400
     AND inserttimestamp < 1796364000
   GROUP BY url, deviceid

   UNION ALL

   SELECT ioc AS url,
          deviceid AS devid,
          sum(record_count) AS url_num
   FROM paimon.sodl.sip_iocstat_log
   WHERE ioc_type = 'url'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('', '-')
     AND insertdate = '2026-12-04'
     AND inserttimestamp >= 1796360400
     AND inserttimestamp < 1796364000
   GROUP BY ioc, deviceid) t
GROUP BY url, devid
ORDER BY url_num DESC
LIMIT 100000;