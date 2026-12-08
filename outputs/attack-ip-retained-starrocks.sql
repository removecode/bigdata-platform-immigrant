-- attack-ip-analysis-cronjob：ACT-110 保留子任务 — 全部 7 条 StarRocks（Paimon catalog 表名）
-- 评估窗：insertdate = '2026-12-07'（生产换成调度「昨天」）
-- 1b–1d：将文中全部字面量 1733500800000 换成任务运行时毫秒（原 Hive {RUN_TIME_MS}）
-- IP 信誉 deleted_time / expire_time：按 ACT-092 兼容 Mongo $numberLong 字符串；若现网已是 BIGINT 需对账
-- 依据：all.sql、outputs/all-starrocks.sql 语句 37–41、docs/StarRocks语句转换规则.md、ACT-111

-- =============================================================================
-- 1a | af_rule | NETWORK_SECURITY_LOG_SQL
-- =============================================================================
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
   FROM paimon.sodl.network_security_log
   WHERE insertdate = '2026-12-07'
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
FROM log_stat;

-- =============================================================================
-- 1b | af_rule | ATK_IP_VIBRANT_SQL（segment_num=5）
-- =============================================================================
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */ *
FROM
  (SELECT concat(split(ip, '.')[1], '.', split(ip, '.')[2], '.', split(ip, '.')[3]) AS ips,
          count(1) AS num
   FROM paimon.ti.ods_ti_db_intelligence_tb_ip_reputation_sync
   WHERE (deleted_time IN ('{"$numberLong":"0"}', '0') OR cast(deleted_time as bigint) = 0)
     AND direction = '1'
     AND cast(coalesce(nullif(regexp_extract(cast(expire_time as varchar), '"\\$numberLong":"([0-9]+)"', 1), ''), cast(expire_time as varchar)) as bigint) >= 1733500800000
   GROUP BY concat(split(ip, '.')[1], '.', split(ip, '.')[2], '.', split(ip, '.')[3])) black_ip
WHERE num >= 5
  AND ips NOT IN
    (SELECT str1
     FROM paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync
     WHERE part1 = 'attack_ip_analysis'
       AND part2 = 'attack_ip_filter');

-- =============================================================================
-- 1c | af_rule | ATK_IP_EXPIRE_SQL（segment_num=10）
-- =============================================================================
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */ *
FROM
  (SELECT concat(split(ip, '.')[1], '.', split(ip, '.')[2], '.', split(ip, '.')[3]) AS ips,
          count(1) AS num
   FROM paimon.ti.ods_ti_db_intelligence_tb_ip_reputation_sync
   WHERE (deleted_time IN ('{"$numberLong":"0"}', '0') OR cast(deleted_time as bigint) = 0)
     AND direction = '1'
     AND cast(coalesce(nullif(regexp_extract(cast(expire_time as varchar), '"\\$numberLong":"([0-9]+)"', 1), ''), cast(expire_time as varchar)) as bigint) < 1733500800000
   GROUP BY concat(split(ip, '.')[1], '.', split(ip, '.')[2], '.', split(ip, '.')[3])) black_ip
WHERE num >= 10
  AND ips NOT IN
    (SELECT str1
     FROM paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync
     WHERE part1 = 'attack_ip_analysis'
       AND part2 = 'attack_ip_filter');

-- =============================================================================
-- 1d | af_rule | ATK_IP_REVIVE_SQL
-- =============================================================================
WITH black_ips AS
  (SELECT concat(split(ip, '.')[1], '.', split(ip, '.')[2], '.', split(ip, '.')[3]) AS ips,
          count(1) AS num
   FROM paimon.ti.ods_ti_db_intelligence_tb_ip_reputation_sync
   WHERE (deleted_time IN ('{"$numberLong":"0"}', '0') OR cast(deleted_time as bigint) = 0)
     AND direction = '1'
     AND cast(coalesce(nullif(regexp_extract(cast(expire_time as varchar), '"\\$numberLong":"([0-9]+)"', 1), ''), cast(expire_time as varchar)) as bigint) >= 1733500800000
   GROUP BY concat(split(ip, '.')[1], '.', split(ip, '.')[2], '.', split(ip, '.')[3]))
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */ ip
FROM paimon.ti.ods_ti_db_intelligence_tb_ip_reputation_sync
WHERE (deleted_time IN ('{"$numberLong":"0"}', '0') OR cast(deleted_time as bigint) = 0)
  AND direction = '1'
  AND cast(coalesce(nullif(regexp_extract(cast(expire_time as varchar), '"\\$numberLong":"([0-9]+)"', 1), ''), cast(expire_time as varchar)) as bigint) < 1733500800000
  AND concat(split(ip, '.')[1], '.', split(ip, '.')[2], '.', split(ip, '.')[3]) IN
    (SELECT ips FROM black_ips WHERE num >= 10)
  AND concat(split(ip, '.')[1], '.', split(ip, '.')[2], '.', split(ip, '.')[3]) NOT IN
    (SELECT str1
     FROM paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync
     WHERE part1 = 'attack_ip_analysis'
       AND part2 = 'attack_ip_filter');

-- =============================================================================
-- 3a | seclog | NETWORK_SECURITY_LOG_SQL (RCE)
-- =============================================================================
WITH attack_security_log_rce AS
  (SELECT srcip,
          concat_ws('-', cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) AS attack_type,
          deviceId AS manage,
          reqruleid,
          regexp_extract(rulename, '((cve-\\d+-\\d+)|(CVE-\\d+-\\d+)|(cnnvd-\\d+-\\d+)|(CNNVD-\\d+-\\d+))', 1) AS bug_id,
          producttype
   FROM paimon.sodl.network_security_log
   WHERE insertdate = '2026-12-07'
     AND deviceId NOT IN
       (SELECT str1
        FROM paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync
        WHERE part1 = 'af_test_device_id'
          AND part2 = 'attack_ip_analysis')),
   bug_id_stat AS
  (SELECT srcip,
          array_agg(concat(bug_id, '@', num)) AS bug_sum
   FROM
     (SELECT srcip,
             cast(bug_id AS string) AS bug_id,
             cast(count(bug_id) AS string) AS num
      FROM attack_security_log_rce
      GROUP BY srcip, bug_id) bug_s
   GROUP BY srcip),
   rule_id_stat AS
  (SELECT srcip,
          array_agg(concat(reqruleid, '@', num)) AS reqruleid_sum
   FROM
     (SELECT srcip,
             cast(reqruleid AS string) AS reqruleid,
             cast(count(reqruleid) AS string) AS num
      FROM attack_security_log_rce
      GROUP BY srcip, reqruleid) reqruleid_s
   GROUP BY srcip),
   attack_type_stat AS
  (SELECT srcip,
          array_agg(concat(attack_type, '@', num)) AS attack_type_sum
   FROM
     (SELECT srcip,
             cast(attack_type AS string) AS attack_type,
             cast(count(attack_type) AS string) AS num
      FROM attack_security_log_rce
      GROUP BY srcip, attack_type) attack_s
   GROUP BY srcip),
   keyword_stat AS (
      SELECT srcip, array_agg(DISTINCT keyword) AS hit_keywords
      FROM (
        SELECT srcip, keyword
        FROM (
          SELECT srcip,
                 regexp_extract(requesthead, 'eval\\(|assert\\(|preg_replace\\(|call_user_func\\(|call_user_func_array\\(|create_function\\(|array_map\\(|system\\(|passthru\\(|exec\\(|pcntl_exec\\(|shell_exec\\(|popen\\(|proc_open\\(|ob_start\\(|ProcessBuilder\\(|runtime\\.exec\\(|Runtime\\.getRuntime\\(\\)\\.exec\\(|os\\.system\\(|os\\.popen\\(|subprocess\\.Popen\\(|cat \\/etc\\/passwd ', 0) AS keyword
          FROM paimon.sodl.network_security_log
          WHERE insertdate = '2026-12-07'
          UNION
          SELECT srcip,
                 regexp_extract(url, 'eval\\(|assert\\(|preg_replace\\(|call_user_func\\(|call_user_func_array\\(|create_function\\(|array_map\\(|system\\(|passthru\\(|exec\\(|pcntl_exec\\(|shell_exec\\(|popen\\(|proc_open\\(|ob_start\\(|ProcessBuilder\\(|runtime\\.exec\\(|Runtime\\.getRuntime\\(\\)\\.exec\\(|os\\.system\\(|os\\.popen\\(|subprocess\\.Popen\\(|cat \\/etc\\/passwd ', 0) AS keyword
          FROM paimon.sodl.network_security_log
          WHERE insertdate = '2026-12-07'
        ) t
        WHERE keyword != ''
      ) t2
      GROUP BY srcip),
   rce_stat AS (
     SELECT keyword_stat.srcip,
            keyword_stat.hit_keywords,
            bug_id_stat.bug_sum,
            rule_id_stat.reqruleid_sum,
            attack_type_stat.attack_type_sum
     FROM keyword_stat
     LEFT JOIN bug_id_stat ON keyword_stat.srcip = bug_id_stat.srcip
     LEFT JOIN rule_id_stat ON keyword_stat.srcip = rule_id_stat.srcip
     LEFT JOIN attack_type_stat ON keyword_stat.srcip = attack_type_stat.srcip)
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */
       'attack_security_log_rce' AS table_name,
       srcip,
       hit_keywords,
       bug_sum,
       reqruleid_sum,
       attack_type_sum
FROM rce_stat
WHERE regexp_extract(srcip, '^((0\\.0\\.0\\.0)|(127\\.0\\.0\\.1)|(localhost)|(10\\.)|(172\\.1[6-9]\\.)|(172\\.2[0-9]\\.)|(172\\.3[0-1]\\.)|(192\\.168\\.))', 1) = ''
  AND regexp_extract(srcip, '^(\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3})$', 1) != '';

-- =============================================================================
-- 3b | seclog | NETWORK_SECURITY_LOG_SQL_UA
-- =============================================================================
WITH attack_security_log_ua AS
  (SELECT srcip,
          concat_ws('-', cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) AS attack_type,
          deviceId AS manage,
          reqruleid,
          regexp_extract(rulename, '((cve-\\d+-\\d+)|(CVE-\\d+-\\d+)|(cnnvd-\\d+-\\d+)|(CNNVD-\\d+-\\d+))', 1) AS bug_id,
          regexp_extract(lower(requesthead), 'user-agent: ([^\\r\\n]*)', 1) AS user_agent
   FROM paimon.sodl.network_security_log
   WHERE insertdate = '2026-12-07'
     AND requesthead != ''
     AND regexp_extract(srcip, '^((0\\.0\\.0\\.0)|(127\\.0\\.0\\.1)|(localhost)|(10\\.)|(172\\.1[6-9]\\.)|(172\\.2[0-9]\\.)|(172\\.3[0-1]\\.)|(192\\.168\\.))', 1) = ''
     AND regexp_extract(srcip, '^(\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3})$', 1) != ''
     AND deviceId NOT IN
       (SELECT str1
        FROM paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync
        WHERE part1 = 'af_test_device_id'
          AND part2 = 'attack_ip_analysis')),
   bug_id_stat AS
  (SELECT srcip,
          array_agg(concat(bug_id, '@', num)) AS bug_sum
   FROM
     (SELECT srcip,
             cast(bug_id AS string) AS bug_id,
             cast(count(bug_id) AS string) AS num
      FROM attack_security_log_ua
      GROUP BY srcip, bug_id) bug_s
   GROUP BY srcip),
   rule_id_stat AS
  (SELECT srcip,
          array_agg(concat(reqruleid, '@', num)) AS reqruleid_sum
   FROM
     (SELECT srcip,
             cast(reqruleid AS string) AS reqruleid,
             cast(count(reqruleid) AS string) AS num
      FROM attack_security_log_ua
      GROUP BY srcip, reqruleid) reqruleid_s
   GROUP BY srcip),
   attack_type_stat AS
  (SELECT srcip,
          array_agg(concat(attack_type, '@', num)) AS attack_type_sum
   FROM
     (SELECT srcip,
             cast(attack_type AS string) AS attack_type,
             cast(count(attack_type) AS string) AS num
      FROM attack_security_log_ua
      GROUP BY srcip, attack_type) attack_s
   GROUP BY srcip),
   ua_hit_record AS (
     SELECT srcip, array_agg(DISTINCT mal_ua) AS hit_mal_ua
     FROM (
       SELECT srcip,
              regexp_extract(user_agent, 'zgrab|datacha0s|masscan|morfeus fucking scanner|netsparker|nessus|nmap scripting engine|openvas|sqlmap|wordpress hash grabber|wpscan|struts\\-pwn|detectify|dirbuster|\\(hydra\\)|\\.nasl|absinthe|advanced email extractor|arachni\\/|autogetcontent|bilbo|brutus|bsqlbf|cgichk|cisco\\-torch|commix|core\\-project\\/1\\.0|crimscanner\\/|domino hunter|dotdotpwn|email extractor|fhscan core 1\\.|floodgate|f\\-secure radar|get\\-minimal|gobuster|gootkit auto\\-rooter scanner|grabber|grendel\\-scan|havij|inspath|internet ninja|jaascois|zmeu|Jorgee|metis|mysqloit|n\\-stealth|nikto|nmap nse|nmap\\-nse|nsauditor|pangolin|paros|pmafind|prog\\.customcrawler|qualys was|s\\.t\\.a\\.l\\.k\\.e\\.r\\.|security scan|springenwerk|sql power injector|sqlninja|sysscan|teh forest lobster|this is an exploit|toata dragostea|toata dragostea mea pentru diavola|uil2pn|vega\\/|voideye|w3af\\.sf\\.net|w3af\\.sourceforge\\.net|w3af\\.org|webbandit|webinspect|webshag|webtrends security analyzer|webvulnscan|whatweb|whcc\\/|xmlrpc exploit ', 0) AS mal_ua
       FROM attack_security_log_ua
       WHERE user_agent != '') ua_agg
     WHERE mal_ua != ''
     GROUP BY srcip),
   ua_stat AS (
     SELECT ua_hit_record.srcip,
            ua_hit_record.hit_mal_ua,
            bug_id_stat.bug_sum,
            rule_id_stat.reqruleid_sum,
            attack_type_stat.attack_type_sum
     FROM ua_hit_record
     LEFT JOIN bug_id_stat ON ua_hit_record.srcip = bug_id_stat.srcip
     LEFT JOIN rule_id_stat ON ua_hit_record.srcip = rule_id_stat.srcip
     LEFT JOIN attack_type_stat ON ua_hit_record.srcip = attack_type_stat.srcip)
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */
       'attack_security_log_ua' AS table_name,
       srcip,
       hit_mal_ua,
       bug_sum,
       reqruleid_sum,
       attack_type_sum
FROM ua_stat;

-- =============================================================================
-- wiki | WIKI_RELATED_SQL
-- =============================================================================
SELECT
    'network_security_log' AS table_name,
    concat_ws('-', cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) AS attack_type,
    1 AS attack_count,
    deviceId AS device_id,
    reqruleid AS sid,
    srcip,
    requesthead,
    requestbody,
    insertdate AS day
FROM paimon.sodl.network_security_log
WHERE insertdate = '2026-12-07'
  AND (length(requesthead) + length(requestbody)) > 10
  AND regexp_extract(srcip, '^((0\\.0\\.0\\.0)|(127\\.0\\.0\\.1)|(localhost)|(10\\.)|(172\\.1[6-9]\\.)|(172\\.2[0-9]\\.)|(172\\.3[0-1]\\.)|(192\\.168\\.))', 1) = ''
  AND (requesthead != '' OR requestbody != '')
  AND (regexp_extract(requesthead, '[^a-zA-Z](wget|curl|downloadfile|downloadstring|powershell|certutil|bitsadmin|mshta|ncat|msiexec|msxsl|rundll32|regsvr32|tftp|ipc$|pubprn.vbs|wmiexec|psexec|ftp:|jndi:|ldap:|rmi:)[^a-zA-Z0-9)_;,|]', 1) != ''
    OR regexp_extract(requestbody, '[^a-zA-Z](wget|curl|downloadfile|downloadstring|powershell|certutil|bitsadmin|mshta|ncat|msiexec|msxsl|rundll32|regsvr32|tftp|ipc$|pubprn.vbs|wmiexec|psexec|ftp:|jndi:|ldap:|rmi:)[^a-zA-Z0-9)_;,|]', 1) != '');