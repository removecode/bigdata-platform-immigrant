-- domain-heat-stats-cron-job（深圳产品线）— 三条热度统计 StarRocks SQL
-- 旧来源：all.sql L61–135；sodl.dwb_sodl_domain_info + Hive :day_str
-- 新表：paimon.ti.dwb_ti_domain_info（DEC-026/027）；sodl 类日志加 src_log 过滤（见 outputs/dwb-consumers-after-starrocks.sql @stmt 6–8）
-- 评估分区日：20261205（2026-12-05）。与代码一致：parameters.day=2 → day_str = 调度日减去 2 天（all.sql L52–55）；在 2026-12-07 跑批即用本日。
-- 生产请 SET time_zone = '+08:00'；无 Paimon 前缀时可将 paimon.ti. 改为 ti.
-- 本机：python3 lab/run_domain_heat_stats.py

-- @stmt 1 | second_level_domain.sql | 二级域（SLD）热度
WITH t AS (
  SELECT domain,
         manage,
         sum(log_num) AS log_num
  FROM paimon.ti.dwb_ti_domain_info
  WHERE `day` = 20261205
    AND src_log IN (
      'network_security_log', 'dns_log', 'sip_iocstat_log',
      'endpoint_security_log', 'url_log'
    )
    AND domain != ''
    AND locate(':', domain) = 0
    AND locate('_', domain) = 0
    AND locate('*', domain) = 0
    AND domain NOT REGEXP '[0-9]$'
    AND domain NOT REGEXP '.arpa$'
  GROUP BY domain, manage
),
t2 AS (
  SELECT substring_index(domain, '.', -2) AS sld,
         sum(log_num) AS log_sum,
         count(DISTINCT manage) AS dev_cnt
  FROM t
  GROUP BY substring_index(domain, '.', -2)
)
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
       sld AS domain,
       log_sum AS log_cnt,
       dev_cnt
FROM t2
WHERE log_sum > 10;

-- @stmt 2 | third_level_domain.sql | com.cn / org.cn 三级域
WITH t AS (
  SELECT domain,
         manage,
         sum(log_num) AS log_num
  FROM paimon.ti.dwb_ti_domain_info
  WHERE `day` = 20261205
    AND src_log IN (
      'network_security_log', 'dns_log', 'sip_iocstat_log',
      'endpoint_security_log', 'url_log'
    )
    AND substring_index(domain, '.', -2) IN ('com.cn', 'org.cn')
  GROUP BY domain, manage
),
t2 AS (
  SELECT substring_index(domain, '.', -3) AS parent_domain,
         sum(log_num) AS log_sum,
         count(DISTINCT manage) AS dev_cnt
  FROM t
  GROUP BY substring_index(domain, '.', -3)
)
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
       parent_domain AS domain,
       log_sum AS log_cnt,
       dev_cnt
FROM t2
WHERE log_sum > 10;

-- @stmt 3 | cloud_domain.sql | 云服务后缀域名
WITH t AS (
  SELECT domain,
         manage,
         sum(log_num) AS log_sum
  FROM paimon.ti.dwb_ti_domain_info
  WHERE `day` = 20261205
    AND src_log IN (
      'network_security_log', 'dns_log', 'sip_iocstat_log',
      'endpoint_security_log', 'url_log'
    )
    AND substring_index(domain, '.', -2) IN (
      'amazonaws.com', 'myqcloud.com', 'aliyuncs.com', 'myhuaweicloud.com',
      'vercel.app', 'netlify.app', 'glitch.me', 'edgeone.app'
    )
  GROUP BY domain, manage
)
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
       domain,
       sum(log_sum) AS log_cnt,
       count(DISTINCT manage) AS dev_cnt
FROM t
GROUP BY domain;