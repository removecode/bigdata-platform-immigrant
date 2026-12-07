-- 业务：domain-heat-stats-cron-job / cloud_domain.sql（云服务域名热度，深圳产品线）
-- 与 outputs/domain-heat-stats-cron-job-starrocks.sql @stmt 3 相同语义；旧表 sodl.dwb_sodl_domain_info
-- 分区日：20261205（2026-12-07 调度下 T-2）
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