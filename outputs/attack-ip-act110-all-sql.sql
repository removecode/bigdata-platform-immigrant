-- attack-ip-analysis-cronjob：ACT-110 保留子任务全部 SQL（7 条）
-- 范围：af_rule ×4、seclog ×2、wiki ×1（不含 skyeye / low_trusted / low_attack_type）
-- Hive 原文：all.sql（见各段注释行）
-- StarRocks 已交付：1a = outputs/attack-ip-af-rule-network-security-starrocks.sql；wiki = business-all @stmt 17
-- 1b–1d、seclog：下列为 Hive 原文；StarRocks 未定稿。{RUN_TIME_MS} 为运行时占位符。
-- 评估窗：Hive DAY/day=20261207；StarRocks insertdate = '2026-12-07'（Asia/Shanghai 昨天，2026-12-08 聊天）。


-- ======================================================================
-- SUB-JOB af_rule 1a NETWORK_SECURITY_LOG_SQL (Hive)
-- ======================================================================

-- ---- 1a) NETWORK_SECURITY_LOG_SQL (day=20261207) ----
WITH attack_security_log AS
  (SELECT srcip,
          log_num,
          concat_ws('-',cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) AS attack_type,
          manage,
          reqruleid,
          regexp_extract(rulename,'((cve-\d+-\d+)|(CVE-\d+-\d+)|(cnnvd-\d+-\d+)|(CNNVD-\d+-\d+))') AS bug_id,
          producttype,
          severity
   FROM sodl.network_security_log
   WHERE DAY=20261207
     AND concat_ws('-',cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) NOT IN ('30-10-0','30-999-0','90-5-1','90-5-2','90-7-1','90-7-2','90-7-3','90-7-4','90-7-5','90-7-6','90-7-8','90-7-999','90-9-0','94-2-1','94-2-2','94-2-3','94-2-999','94-4-1','94-4-7','94-4-999','94-5-1','212-1-0','212-5-0','212-9-1','212-9-2','212-9-3','216-6-0','216-7-1','216-10-1','216-10-2','216-11-1','216-12-0','216-999-0','204-2-12','204-2-999')
     AND manage NOT IN
       (SELECT str1
        FROM default.ods_custom_upload_data
        WHERE part1='af_test_device_id'
        AND part2='attack_ip_analysis')
     AND regexp_extract(srcip,'^((0\.0\.0\.0)|(127\.0\.0\.1)|(localhost)|(10\.)|(172\.1[6-9]\.)|(172\.2[0-9]\.)|(172\.3[0-1]\.)|(192\.168\.))') = ''
     AND regexp_extract(srcip,'^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})$') != ''
     AND cast(reqruleid AS string) NOT IN
       (SELECT str1
        FROM default.ods_custom_upload_data
        WHERE part1='af_rule_id'
          AND (part2='low_trusted_ips_id' OR part2='low_trusted_waf_id'))),
     trusted_sid_stat AS
  (SELECT srcip,
          count(distinct(reqruleid)) AS trusted_rule_count
   FROM attack_security_log
   WHERE reqruleid IN
       (SELECT str1
        FROM default.ods_custom_upload_data
        WHERE part1='af_rule_id'
          AND (part2='high_trusted_ips_id' OR part2='high_trusted_waf_id'))
   GROUP BY srcip),
   bug_id_stat AS
  (SELECT srcip,
          collect_list(bug_id || '@' || num) AS bug_sum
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
          collect_list(attack_type || '@' || num) AS attack_type_sum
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
              sum(if(log_num=0, 1, log_num)) AS attack_count,
              count(distinct(manage)) AS devid_count,
              collect_set(reqruleid) AS rule_id_list,
              collect_set(producttype) AS source_list,
              avg(severity) as avg_severity
        FROM attack_security_log
        GROUP BY srcip) s
   LEFT JOIN trusted_sid_stat ON s.srcip = trusted_sid_stat.srcip
   LEFT JOIN attack_type_stat ON s.srcip = attack_type_stat.srcip
   LEFT JOIN bug_id_stat ON s.srcip = bug_id_stat.srcip
   LEFT JOIN
      (SELECT srcip,
              collect_list(reqruleid || '@' || attack_std) AS attack_std
       FROM
         (SELECT srcip,
                 reqruleid,
                 cast(stddev_pop(attack_count) AS string) AS attack_std
          FROM
            (SELECT srcip,
                    reqruleid,
                    manage,
                    sum(if(log_num=0, 1, log_num)) AS attack_count
             FROM attack_security_log
             GROUP BY srcip,
                      reqruleid,
                      manage) a
          GROUP BY srcip,
                   reqruleid) b
       GROUP BY srcip)std ON s.srcip = std.srcip)
SELECT 'attack_security_log' AS table_name,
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

-- ======================================================================
-- SUB-JOB af_rule 1b ATK_IP_VIBRANT_SQL (Hive)
-- ======================================================================

-- ---- 1b) ATK_IP_VIBRANT_SQL  (run_time={RUN_TIME_MS}, segment_num=5) ----
SELECT *
FROM
  (SELECT concat(split(ip, '\\.')[0] , '.', split(ip, '\\.')[1], '.', split(ip, '\\.')[2]) AS ips,
          count(1) AS num
   FROM csc.ods_csc_tim_db_intelligence_tb_ip_reputation_sync
   WHERE deleted_time=0
     AND direction='1'
     AND expire_time>={RUN_TIME_MS}
   GROUP BY concat(split(ip, '\\.')[0] , '.', split(ip, '\\.')[1], '.', split(ip, '\\.')[2])) black_ip
WHERE num>=5
  AND ips NOT IN
    (SELECT str1
     FROM default.ods_custom_upload_data
     WHERE part1='attack_ip_analysis'
       AND part2='attack_ip_filter' )
;

-- ======================================================================
-- SUB-JOB af_rule 1c ATK_IP_EXPIRE_SQL (Hive)
-- ======================================================================

-- ---- 1c) ATK_IP_EXPIRE_SQL  (run_time={RUN_TIME_MS}, segment_num=10) ----
SELECT *
FROM
  (SELECT concat(split(ip, '\\.')[0] , '.', split(ip, '\\.')[1], '.', split(ip, '\\.')[2]) AS ips,
          count(1) AS num
   FROM csc.ods_csc_tim_db_intelligence_tb_ip_reputation_sync
   WHERE deleted_time=0
     AND direction='1'
     AND expire_time<{RUN_TIME_MS}
   GROUP BY concat(split(ip, '\\.')[0] , '.', split(ip, '\\.')[1], '.', split(ip, '\\.')[2])) black_ip
WHERE num>=10
  AND ips NOT IN
    (SELECT str1
     FROM default.ods_custom_upload_data
     WHERE part1='attack_ip_analysis'
       AND part2='attack_ip_filter' )
;

-- ======================================================================
-- SUB-JOB af_rule 1d ATK_IP_REVIVE_SQL (Hive)
-- ======================================================================

-- ---- 1d) ATK_IP_REVIVE_SQL  (run_time={RUN_TIME_MS}, segment_num=10) ----
WITH black_ips AS
  (SELECT concat(split(ip, '\\.')[0] , '.', split(ip, '\\.')[1], '.', split(ip, '\\.')[2]) AS ips,
          count(1) AS num
   FROM csc.ods_csc_tim_db_intelligence_tb_ip_reputation_sync
   WHERE deleted_time=0
     AND direction='1'
     AND expire_time>={RUN_TIME_MS}
   GROUP BY concat(split(ip, '\\.')[0] , '.', split(ip, '\\.')[1], '.', split(ip, '\\.')[2]))
SELECT ip
FROM csc.ods_csc_tim_db_intelligence_tb_ip_reputation_sync
WHERE deleted_time=0
  AND direction='1'
  AND expire_time<{RUN_TIME_MS}
  AND concat(split(ip, '\\.')[0] , '.', split(ip, '\\.')[1], '.', split(ip, '\\.')[2]) IN
    (SELECT ips
     FROM black_ips
     WHERE num>=10)
  AND concat(split(ip, '\\.')[0] , '.', split(ip, '\\.')[1], '.', split(ip, '\\.')[2]) NOT IN
    (SELECT str1
     FROM default.ods_custom_upload_data
     WHERE part1='attack_ip_analysis'
       AND part2='attack_ip_filter')
;

-- ###########################################################################

-- ======================================================================
-- SUB-JOB seclog 3a RCE (Hive)
-- ======================================================================

-- ---- 3a) NETWORK_SECURITY_LOG_SQL (RCE) ----
WITH attack_security_log_rce AS
  (SELECT srcip,
          log_num,
          concat_ws('-',cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) AS attack_type,
          manage,
          reqruleid,
          regexp_extract(rulename,
          '((cve-\d+-\d+)|(CVE-\d+-\d+)|(cnnvd-\d+-\d+)|(CNNVD-\d+-\d+))') AS bug_id,
          producttype
   FROM sodl.network_security_log
   WHERE DAY=20261207
     AND manage NOT IN
       (SELECT str1
        FROM default.ods_custom_upload_data
        WHERE part1='af_test_device_id'
        AND part2='attack_ip_analysis')
        ),
   bug_id_stat AS
  (SELECT srcip,
          collect_list(bug_id || '@' || num) AS bug_sum
   FROM
     (SELECT srcip,
             cast(bug_id AS string) AS bug_id,
             cast(count(bug_id) AS string) AS num
      FROM attack_security_log_rce
      GROUP BY srcip,
               bug_id) bug_s
   GROUP BY srcip),

   rule_id_stat AS
  (SELECT srcip,
          collect_list(reqruleid || '@' || num) AS reqruleid_sum
   FROM
     (SELECT srcip,
             cast(reqruleid AS string) AS reqruleid,
             cast(count(reqruleid) AS string) AS num
      FROM attack_security_log_rce
      GROUP BY srcip,
               reqruleid) reqruleid_s
   GROUP BY srcip),

   attack_type_stat AS
  (SELECT srcip,
          collect_list(attack_type || '@' || num) AS attack_type_sum
   FROM
     (SELECT srcip,
             cast(attack_type AS string) AS attack_type,
             cast(count(attack_type) AS string) AS num
      FROM attack_security_log_rce
      GROUP BY srcip,
               attack_type) attack_s
   GROUP BY srcip),

   keyword_stat AS (
      SELECT srcip, collect_set(keyword) AS hit_keywords
    FROM (
      SELECT srcip, keyword
      FROM (
        SELECT srcip, regexp_extract(requesthead, 'eval\(|assert\(|preg_replace\(|call_user_func\(|call_user_func_array\(|create_function\(|array_map\(|system\(|passthru\(|exec\(|pcntl_exec\(|shell_exec\(|popen\(|proc_open\(|ob_start\(|ProcessBuilder\(|runtime\.exec\(|Runtime\.getRuntime\(\)\.exec\(|os\.system\(|os\.popen\(|subprocess\.Popen\(|cat \/etc\/passwd ', 0) AS keyword
        FROM sodl.network_security_log
        where day=20261207
        UNION
        SELECT srcip, regexp_extract(url, 'eval\(|assert\(|preg_replace\(|call_user_func\(|call_user_func_array\(|create_function\(|array_map\(|system\(|passthru\(|exec\(|pcntl_exec\(|shell_exec\(|popen\(|proc_open\(|ob_start\(|ProcessBuilder\(|runtime\.exec\(|Runtime\.getRuntime\(\)\.exec\(|os\.system\(|os\.popen\(|subprocess\.Popen\(|cat \/etc\/passwd ', 0) AS keyword
        FROM sodl.network_security_log
        where day=20261207
      ) t
      WHERE keyword != ''
    ) t2
    GROUP BY srcip
   ),
     rce_stat AS
  (
     select keyword_stat.srcip, keyword_stat.hit_keywords, bug_id_stat.bug_sum, rule_id_stat.reqruleid_sum,
     attack_type_stat.attack_type_sum from keyword_stat
     left join bug_id_stat on keyword_stat.srcip = bug_id_stat.srcip
     left join rule_id_stat on keyword_stat.srcip = rule_id_stat.srcip
     left join attack_type_stat on keyword_stat.srcip = attack_type_stat.srcip
    )
SELECT 'attack_security_log_rce' AS table_name,
        srcip,
        hit_keywords,
        bug_sum,
        reqruleid_sum,
        attack_type_sum
FROM rce_stat
where regexp_extract(srcip,'^((0\.0\.0\.0)|(127\.0\.0\.1)|(localhost)|(10\.)|(172\.1[6-9]\.)|(172\.2[0-9]\.)|(172\.3[0-1]\.)|(192\.168\.))') = ''
     AND regexp_extract(srcip,'^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})$') != ''
;

-- ======================================================================
-- SUB-JOB seclog 3b UA (Hive)
-- ======================================================================

-- ---- 3b) NETWORK_SECURITY_LOG_SQL_UA (malicious UA) ----
WITH attack_security_log_ua AS
  (SELECT srcip,
          log_num,
          concat_ws('-',cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) AS attack_type,
          manage,
          reqruleid,
          regexp_extract(rulename,
          '((cve-\d+-\d+)|(CVE-\d+-\d+)|(cnnvd-\d+-\d+)|(CNNVD-\d+-\d+))') AS bug_id,
          regexp_extract(lower(requesthead), '(?<=user-agent: ).*?(?=\r\n)', 0) as user_agent
   FROM sodl.network_security_log
   WHERE DAY=20261207
    and requesthead != ''
    and regexp_extract(srcip,'^((0\.0\.0\.0)|(127\.0\.0\.1)|(localhost)|(10\.)|(172\.1[6-9]\.)|(172\.2[0-9]\.)|(172\.3[0-1]\.)|(192\.168\.))') = ''
     AND regexp_extract(srcip,'^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})$') != ''
     AND manage NOT IN
       (SELECT str1
        FROM default.ods_custom_upload_data
        WHERE part1='af_test_device_id'
        AND part2='attack_ip_analysis')
        ),
    bug_id_stat AS
  (SELECT srcip,
          collect_list(bug_id || '@' || num) AS bug_sum
   FROM
     (SELECT srcip,
             cast(bug_id AS string) AS bug_id,
             cast(count(bug_id) AS string) AS num
      FROM attack_security_log_ua
      GROUP BY srcip,
               bug_id) bug_s
   GROUP BY srcip),

   rule_id_stat AS
  (SELECT srcip,
          collect_list(reqruleid || '@' || num) AS reqruleid_sum
   FROM
     (SELECT srcip,
             cast(reqruleid AS string) AS reqruleid,
             cast(count(reqruleid) AS string) AS num
      FROM attack_security_log_ua
      GROUP BY srcip,
               reqruleid) reqruleid_s
   GROUP BY srcip),

   attack_type_stat AS
  (SELECT srcip,
          collect_list(attack_type || '@' || num) AS attack_type_sum
   FROM
     (SELECT srcip,
             cast(attack_type AS string) AS attack_type,
             cast(count(attack_type) AS string) AS num
      FROM attack_security_log_ua
      GROUP BY srcip,
               attack_type) attack_s
   GROUP BY srcip),

   ua_hit_record as
   (
    select srcip, collect_set(mal_ua) AS hit_mal_ua
    from (
     SELECT srcip, regexp_extract(user_agent, 'zgrab|datacha0s|masscan|morfeus fucking scanner|netsparker|nessus|nmap scripting engine|openvas|sqlmap|wordpress hash grabber|wpscan|struts\-pwn|detectify|dirbuster|\(hydra\)|\.nasl|absinthe|advanced email extractor|arachni\/|autogetcontent|bilbo|brutus|bsqlbf|cgichk|cisco\-torch|commix|core\-project\/1\.0|crimscanner\/|domino hunter|dotdotpwn|email extractor|fhscan core 1\.|floodgate|f\-secure radar|get\-minimal|gobuster|gootkit auto\-rooter scanner|grabber|grendel\-scan|havij|inspath|internet ninja|jaascois|zmeu|Jorgee|metis|mysqloit|n\-stealth|nikto|nmap nse|nmap\-nse|nsauditor|pangolin|paros|pmafind|prog\.customcrawler|qualys was|s\.t\.a\.l\.k\.e\.r\.|security scan|springenwerk|sql power injector|sqlninja|sysscan|teh forest lobster|this is an exploit|toata dragostea|toata dragostea mea pentru diavola|uil2pn|vega\/|voideye|w3af\.sf\.net|w3af\.sourceforge\.net|w3af\.org|webbandit|webinspect|webshag|webtrends security analyzer|webvulnscan|whatweb|whcc\/|xmlrpc exploit ', 0)
     AS mal_ua
     FROM attack_security_log_ua
     where user_agent != '') ua_agg
     where mal_ua != ''
     group by srcip
   ),


   ua_stat as (
     select ua_hit_record.srcip, ua_hit_record.hit_mal_ua, bug_id_stat.bug_sum, rule_id_stat.reqruleid_sum,
     attack_type_stat.attack_type_sum from ua_hit_record
     left join bug_id_stat on ua_hit_record.srcip = bug_id_stat.srcip
     left join rule_id_stat on ua_hit_record.srcip = rule_id_stat.srcip
     left join attack_type_stat on ua_hit_record.srcip = attack_type_stat.srcip
   )
     SELECT 'attack_security_log_ua' AS table_name,
            srcip,
            hit_mal_ua,
            bug_sum,
            reqruleid_sum,
            attack_type_sum
  FROM ua_stat
;


-- ###########################################################################

-- ======================================================================
-- SUB-JOB wiki WIKI_RELATED_SQL (Hive)
-- ======================================================================

-- SUB-JOB 6/6: wiki_related  (attack_ip_wiki_related_analysis)  -- 1 statement
--   log_name=network_security_log ; result_min_len=10 ; filter_word=NECESSARY_WORD joined by '|'
--   (SIP_LOG_HIVE_SQL is commented out in code -> omitted)
-- ###########################################################################
SELECT
    "network_security_log" as table_name,
    concat_ws('-',cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) AS attack_type,
    log_num as attack_count,
    manage as device_id,
    reqruleid as sid,
    srcip,
    requesthead,
    requestbody,
    day
FROM sodl.network_security_log
WHERE day=20261207
AND (length(requesthead) + length(requestbody)) > 10
AND regexp_extract(srcip, "^((0\.0\.0\.0)|(127\.0\.0\.1)|(localhost)|(10\.)|(172\.1[6-9]\.)|(172\.2[0-9]\.)|(172\.3[0-1]\.)|(192\.168\.))", 1) = ""
AND (requesthead != "" OR requestbody != "")
AND (regexp_extract(requesthead, "[^a-zA-Z](wget|curl|downloadfile|downloadstring|powershell|certutil|bitsadmin|mshta|ncat|msiexec|msxsl|rundll32|regsvr32|tftp|ipc$|pubprn.vbs|wmiexec|psexec|ftp:|jndi:|ldap:|rmi:)[^a-zA-Z0-9)_;,|]") != ""
    OR
    regexp_extract(requestbody, "[^a-zA-Z](wget|curl|downloadfile|downloadstring|powershell|certutil|bitsadmin|mshta|ncat|msiexec|msxsl|rundll32|regsvr32|tftp|ipc$|pubprn.vbs|wmiexec|psexec|ftp:|jndi:|ldap:|rmi:)[^a-zA-Z0-9)_;,|]") != "")
;

-- ======================================================================
-- StarRocks 附录（生产 catalog 表名：paimon.sodl / paimon.ti）
-- ======================================================================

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
FROM log_stat
;

-- ======================================================================
-- StarRocks：wiki WIKI_RELATED_SQL
-- ======================================================================

-- @stmt 17 | attack-ip-analysis-cronjob | 6) WIKI_RELATED_SQL
-- 表：paimon.sodl.network_security_log（DEC-027 Paimon catalog；逻辑表 sodl.network_security_log）
-- DEC-016：day=20261207 改为 insertdate = '2026-12-07'；输出列 day 写成 insertdate AS day
-- DEC-021：manage 改为 deviceId AS device_id
-- 推断：DEC-020 只规定 sum(log_num) 改 count(1)；这里是逐行输出 log_num AS attack_count，没有聚合，暂写成 1 AS attack_count，需用户确认
-- 该语句不读 default.ods_custom_upload_data，所以不受其未同步影响
-- DEC-009：length(requesthead) + length(requestbody) > 10 为数值比较，不涉及 VARCHAR 字段比较
SELECT
    'network_security_log' as table_name,
    concat_ws('-',cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) AS attack_type,
    1 AS attack_count,
    deviceId AS device_id,
    reqruleid as sid,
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
    OR
    regexp_extract(requestbody, '[^a-zA-Z](wget|curl|downloadfile|downloadstring|powershell|certutil|bitsadmin|mshta|ncat|msiexec|msxsl|rundll32|regsvr32|tftp|ipc$|pubprn.vbs|wmiexec|psexec|ftp:|jndi:|ldap:|rmi:)[^a-zA-Z0-9)_;,|]', 1) != '');
