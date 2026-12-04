-- topthreat_hot_stat 旧平台 Hive 原文（对账用）
-- 来源：all.sql L1983–2225；yaml 占位符 ${day}/${hour} 已固化为字面量。
-- 对账参数（DEC-011，log/TOPTHREAT_HOT_STAT_DETAIL.md L5–8）：
--   业务按「单日单小时」分区取数，不是自然日 24 小时一条 SQL 扫完。
--   固定日期：昨天 Asia/Shanghai → day=20261203。
--   hour 必须与 StarRocks 对账脚本一致（默认 0）；若对某一调度批次，用 nominalTime-2h 的 hour。
-- 旧表：default.log_audit_source；sodl.network_security_log、sodl.sip_iocstat_log（MANAGE/manage 列名以现网 DDL 为准）。
-- 三条 SQL 分别对应 black_domain_stat / black_file_stat / blcak_url_stat。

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
      FROM default.log_audit_source LATERAL VIEW explode(default.format_json_list(regexp_replace(str10, '[\\]+"', '"'))) str10_tbl AS str10_tmp
      WHERE log_app_id IN ('domain-proxy-svc', 'cloudcheck')
        AND module_id IN ('domain-proxy-svc', 'CloudCheck')
        AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                     'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                     'EDR_CLOUD_IDENTIFY', 'EDR_PK')
        AND long1 = 0
        AND get_json_object(str10_tmp, "$.info.attr") = '0'
        AND day = 20261203
        AND hour = 0) a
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
         AND day = 20261203
         AND hour = 0) t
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
     AND day = 20261203
     AND hour = 0
   GROUP BY ioc, manage) t
GROUP BY domain, devid
ORDER BY domain_num DESC
LIMIT 100000;

-- ========== 2 黑文件 black_file_stat（无 sodl）==========
SELECT md5,
       count(1) AS md5_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT lower(get_json_object(str10_tmp, "$.filemd5")) AS md5,
          get_json_object(str10_tmp, "$.info.attr") AS attr,
          str2 AS devid
   FROM default.log_audit_source LATERAL VIEW explode(default.format_json_list(regexp_replace(str10, '[\\]+"', '"'))) str10_tbl AS str10_tmp
   WHERE log_app_id = 'analysis-proxy-api'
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
      FROM default.log_audit_source LATERAL VIEW explode(default.format_json_list(regexp_replace(str10, '[\\]+"', '"'))) str10_tbl AS str10_tmp
      WHERE log_app_id IN ('url-proxy-svc', 'cloudcheck')
        AND module_id IN ('url-proxy-svc', 'CloudCheck')
        AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                     'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                     'EDR_CLOUD_IDENTIFY', 'EDR_PK')
        AND long1 = 0
        AND get_json_object(str10_tmp, "$.info.attr") = '0'
        AND day = 20261203
        AND hour = 0) a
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
     AND day = 20261203
     AND hour = 0
   GROUP BY url, manage

   UNION ALL

   SELECT ioc AS url,
          manage AS devid,
          sum(record_count) AS url_num
   FROM sodl.sip_iocstat_log
   WHERE ioc_type = 'url'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('', '-')
     AND day = 20261203
     AND hour = 0
   GROUP BY ioc, manage) t
GROUP BY url, devid
ORDER BY url_num DESC
LIMIT 100000;