-- active-domain-elt-job（活跃域名回扫）— StarRocks 完整 SQL
-- 旧来源：all.sql L372–445；configs/sql.py INFO_EXIST_CHECK_SQL + ACTIVE_DOMAIN_SQL
-- 日期：day / :mday / :start_day = T-1 昨天 → 示例 20261207（2026-12-08 调度）
-- 信誉表：ti.ods_ti_db_domain_intelligence_tb_domain_reputation_sync（DEC-014）
-- Mongo 同步 VARCHAR 形态：ACT-092 — deleted_time 为 '{"$numberLong":"0"}'；labels/label_details 为 JSON 数组
-- DWB：paimon.ti.dwb_ti_domain_info；devid → manage；自定义上传 DEC-031
-- JOIN：新平台 row_key 常为 NULL（ACT-1722），本文件用 a.domain = b.domain（与 black-ti DOMAIN_ACTIVE_STAT 一致）
-- 生产：SET time_zone = '+08:00'；无 Paimon 时 paimon.ti. → ti.
-- 本文件未在你生产集群执行；不构成切流授权。

-- @stmt 1 | INFO_EXIST_CHECK_SQL | 原 default.dwb_domain_info 门禁（audit）
SELECT 1
FROM paimon.ti.dwb_ti_domain_info
WHERE `day` = 20261207
  AND src_log = 'domain-proxy-svc'
LIMIT 1;

-- @stmt 2 | INFO_EXIST_CHECK_SQL | 原 sodl.dwb_sodl_domain_info 门禁
SELECT 1
FROM paimon.ti.dwb_ti_domain_info
WHERE `day` = 20261207
  AND src_log IN (
    'network_security_log', 'dns_log', 'sip_iocstat_log',
    'endpoint_security_log', 'url_log'
  )
LIMIT 1;

-- @stmt 3 | ACTIVE_DOMAIN_SQL
WITH black_dns AS (
  SELECT domain,
         regexp_extract(labels, '"category":"([^"]+)"', 1) AS category,
         regexp_extract(labels, '"family":"([^"]+)"', 1) AS family,
         coalesce(
           regexp_extract(labels, '"source":"([^"]+)"', 1),
           regexp_extract(label_details, '"source":"([^"]+)"', 1)
         ) AS source,
         regexp_extract(label_details, '"rule":"([^"]+)"', 1) AS rule,
         coalesce(
           regexp_extract(add_time, '\\$numberLong":"([0-9]+)"', 1),
           add_time
         ) AS addtime
  FROM ti.ods_ti_db_domain_intelligence_tb_domain_reputation_sync
  WHERE (deleted_time = '{"$numberLong":"0"}' OR deleted_time = '0')
    AND reputation = '0'
),
test_dev AS (
  SELECT str1 AS dev1
  FROM paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync
  WHERE part1 = 'test_dev'
    AND part2 = 'test_devid'
)
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
       blackdns,
       addtime,
       category,
       family,
       source,
       rule,
       count(DISTINCT dev) AS devcn
FROM (
  SELECT a.domain AS blackdns,
         b.addtime,
         b.category,
         b.family,
         b.source,
         b.rule,
         a.manage AS dev
  FROM paimon.ti.dwb_ti_domain_info a
  INNER JOIN black_dns b ON a.domain = b.domain
  WHERE a.`day` = 20261207
    AND a.domain IS NOT NULL
    AND a.domain != ''
    AND a.manage NOT IN (SELECT dev1 FROM test_dev)
) t
GROUP BY blackdns, addtime, category, family, source, rule;