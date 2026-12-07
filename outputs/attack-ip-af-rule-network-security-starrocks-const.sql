-- 评估窗口：2026-12-06（Asia/Shanghai 昨天）；生产请按调度再改。
-- 评估窗口：2026-12-04～2026-12-05（Asia/Shanghai「这两天」）；生产请按调度再改。
-- 评估窗口：2026-12-07（Asia/Shanghai 昨天）；生产请按调度再改。
-- attack-ip 1a NETWORK_SECURITY_LOG_SQL：无 paimon custom_upload 表时用常量替代子查询。
-- 依据：docs/迁移事项进度与决策追踪.md ACT-084（测试设备 B7CF33F1、E6A17B09）。
-- 低可信 / 高可信规则 ID：仓库无用户提供的全量名单；表未同步时等价于 Hive 子查询返回 0 行：
--   - 低可信 NOT IN：不施加（子查询无行时 NOT IN 对所有非 NULL 为真，见下方注释块可改为常量列表）。
--   - 高可信 IN：用不可能命中值，trusted_rule_count 恒为 0（与子查询无行一致）。
-- 生产同步 custom_upload 后改回 outputs/attack-ip-af-rule-network-security-starrocks.sql 子查询写法。
-- insertdate：生产取昨天；示例 2026-12-03。

WITH attack_security_log AS
  (SELECT srcip,
          concat_ws('-',cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) AS attack_type,
          deviceId AS manage,
          reqruleid,
          regexp_extract(rulename, '((cve-\\d+-\\d+)|(CVE-\\d+-\\d+)|(cnnvd-\\d+-\\d+)|(CNNVD-\\d+-\\d+))', 1) AS bug_id,
          producttype,
          severity
   FROM sodl.network_security_log
   WHERE insertdate = '2026-12-03'
     AND concat_ws('-',cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) NOT IN ('30-10-0','30-999-0','90-5-1','90-5-2','90-7-1','90-7-2','90-7-3','90-7-4','90-7-5','90-7-6','90-7-8','90-7-999','90-9-0','94-2-1','94-2-2','94-2-3','94-2-999','94-4-1','94-4-7','94-4-999','94-5-1','212-1-0','212-5-0','212-9-1','212-9-2','212-9-3','216-6-0','216-7-1','216-10-1','216-10-2','216-11-1','216-12-0','216-999-0','204-2-12','204-2-999')
     AND deviceId NOT IN ('B7CF33F1', 'E6A17B09')
     AND regexp_extract(srcip, '^((0\\.0\\.0\\.0)|(127\\.0\\.0\\.1)|(localhost)|(10\\.)|(172\\.1[6-9]\\.)|(172\\.2[0-9]\\.)|(172\\.3[0-1]\\.)|(192\\.168\\.))', 1) = ''
     AND regexp_extract(srcip, '^(\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3})$', 1) != ''
  ),
     trusted_sid_stat AS
  (SELECT srcip,
          count(distinct(reqruleid)) AS trusted_rule_count
   FROM attack_security_log
   WHERE reqruleid IN ('__NO_HIGH_TRUSTED_RULE_YET__')
   GROUP BY srcip),
   bug_id_stat AS
  (SELECT srcip,
          array_agg(concat(bug_id, '@', num)) AS bug_sum
   FROM
     (SELECT srcip,
             cast(bug_id AS string) AS bug_id,
             cast(count(bug_id) AS string) AS num
      FROM attack_security_log
      GROUP BY srcip,
               bug_id) bug_s
   GROUP BY srcip),
   attack_type_stat AS
  (SELECT srcip,
          array_agg(concat(attack_type, '@', num)) AS attack_type_sum
   FROM
     (SELECT srcip,
             cast(attack_type AS string) AS attack_type,
             cast(count(attack_type) AS string) AS num
      FROM attack_security_log
      GROUP BY srcip,
               attack_type) attack_s
   GROUP BY srcip),
     log_stat AS
  (SELECT s.*,
        coalesce(trusted_sid_stat.trusted_rule_count, 0) AS trusted_rule_count,
        std.attack_std,
        bug_id_stat.bug_sum AS bug_sum,
        attack_type_stat.attack_type_sum AS attack_type_sum
   FROM (SELECT srcip,
              count(distinct(reqruleid)) AS rule_count,
              count(1) AS attack_count,
              count(distinct(manage)) AS devid_count,
              array_agg(DISTINCT reqruleid) AS rule_id_list,
              array_agg(DISTINCT producttype) AS source_list,
              avg(severity) as avg_severity
        FROM attack_security_log
        GROUP BY srcip) s
   LEFT JOIN trusted_sid_stat ON s.srcip = trusted_sid_stat.srcip
   LEFT JOIN attack_type_stat ON s.srcip = attack_type_stat.srcip
   LEFT JOIN bug_id_stat ON s.srcip = bug_id_stat.srcip
   LEFT JOIN
      (SELECT srcip,
              array_agg(concat(reqruleid, '@', attack_std)) AS attack_std
       FROM
         (SELECT srcip,
                 reqruleid,
                 cast(stddev_pop(attack_count) AS string) AS attack_std
          FROM
            (SELECT srcip,
                    reqruleid,
                    manage,
                    count(1) AS attack_count
             FROM attack_security_log
             GROUP BY srcip,
                      reqruleid,
                      manage) a
          GROUP BY srcip,
                   reqruleid) b
       GROUP BY srcip)std ON s.srcip = std.srcip)
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */
        'attack_security_log' AS table_name,
        srcip,
        trusted_rule_count,
        rule_count,
        attack_count,
        devid_count,
        rule_id_list,
        attack_std,
        bug_sum,
        attack_type_sum,
        source_list,
        avg_severity
FROM log_stat
;