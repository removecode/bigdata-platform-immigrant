-- 评估窗口：2026-12-04～2026-12-05（Asia/Shanghai「这两天」）；生产请按调度再改。
-- attack-ip-analysis-cronjob / af_rule / 1a NETWORK_SECURITY_LOG_SQL 的 StarRocks 语句。
-- 旧语句：all.sql L1183–L1294（Hive）。转换依据：docs/StarRocks语句转换规则.md。
-- 窗口：insertdate >= '2026-12-04' AND insertdate <= '2026-12-05' 是 all.sql 的实验日期（旧 DAY=20261204），不是生产调度参数；生产取昨天。
--
-- 表（旧 -> 新）：
--   sodl.network_security_log                  -> sodl.network_security_log（截图未列出 sodl 表）
--   default.ods_custom_upload_data             -> paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync（DEC-031）
--                                                 列 part1、part2、str1 与旧表一致（用户 2026-12-02 确认，DEC-035）
-- sodl.network_security_log 的列（依据 reference/real-data/sodl.network_security_log，用户上传的新平台表头与样例）：
--   已在新表头中出现：srcip、threatclass、threattype、threatsubtype、producttype、severity、deviceid、insertdate
--   rulename：用户 2026-12-02 的 DESC 第 349 行确认存在（VARCHAR）
--   reqruleid：缺少新平台字段名，保留旧名。该 DESC 粘贴的第 1–344 行没有字段名，不能判断它是否存在或已改名
--   新表头同时有 manage 和 deviceid 两列，样例里两列取值不同；按 DEC-021 用 deviceId AS manage，
--     未使用物理列 manage。custom_upload 的 str1 对应哪一列未验证
-- 字段：
--   DAY=20261204                -> insertdate >= '2026-12-04' AND insertdate <= '2026-12-05'（DEC-016）
--   log_num、sum(if(log_num=0,1,log_num)) -> 去掉 log_num，count(1)（DEC-019）
--   manage                      -> deviceId AS manage（DEC-021）；WHERE 里直接用 deviceId
-- 方言：
--   collect_list -> array_agg；collect_set -> array_agg(DISTINCT ...)；
--   字符串 || -> concat（StarRocks 的 || 不是拼接）；regexp_extract 两参数补组号 1；
--   规划超时提示（DEC-022）。
-- DEC-009 需显式转换、当次未加 CAST 的位置：avg(severity)、stddev_pop(attack_count)、
--   reqruleid IN / NOT IN (SELECT str1 ...) 的类型对齐、deviceId NOT IN (SELECT str1 ...)。
-- 风险：子查询里 str1 若出现 NULL，NOT IN 对所有行返回 UNKNOWN，结果为 0 行。
-- 规划超时 DEC-022 + 查询超时 DEC-024（用户 2026-12-04 要求预置）：同一提示里 query_timeout = 3600 秒。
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
   WHERE insertdate >= '2026-12-04' AND insertdate <= '2026-12-05'
     AND concat_ws('-',cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) NOT IN ('30-10-0','30-999-0','90-5-1','90-5-2','90-7-1','90-7-2','90-7-3','90-7-4','90-7-5','90-7-6','90-7-8','90-7-999','90-9-0','94-2-1','94-2-2','94-2-3','94-2-999','94-4-1','94-4-7','94-4-999','94-5-1','212-1-0','212-5-0','212-9-1','212-9-2','212-9-3','216-6-0','216-7-1','216-10-1','216-10-2','216-11-1','216-12-0','216-999-0','204-2-12','204-2-999')
     AND deviceId NOT IN
       (SELECT str1
        FROM paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync
        WHERE part1='af_test_device_id'
        AND part2='attack_ip_analysis')
     AND regexp_extract(srcip, '^((0\\.0\\.0\\.0)|(127\\.0\\.0\\.1)|(localhost)|(10\\.)|(172\\.1[6-9]\\.)|(172\\.2[0-9]\\.)|(172\\.3[0-1]\\.)|(192\\.168\\.))', 1) = ''
     AND regexp_extract(srcip, '^(\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3})$', 1) != ''
     AND cast(reqruleid AS string) NOT IN
       (SELECT str1
        FROM paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync
        WHERE part1='af_rule_id'
          AND (part2='low_trusted_ips_id' OR part2='low_trusted_waf_id'))),
     trusted_sid_stat AS
  (SELECT srcip,
          count(distinct(reqruleid)) AS trusted_rule_count
   FROM attack_security_log
   WHERE reqruleid IN
       (SELECT str1
        FROM paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync
        WHERE part1='af_rule_id'
          AND (part2='high_trusted_ips_id' OR part2='high_trusted_waf_id'))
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
