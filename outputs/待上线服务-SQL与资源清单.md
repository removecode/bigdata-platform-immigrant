# 待上线服务：每个服务的 SQL 与旧平台资源

生成日期：2026-12-04。范围：用户 2026-12-04 给出的 19 项（先给 17 项，去掉 `black-file-clean-cronjob`、`cipd-product-resource-monitor-prc`，加上 `topthreat_hot_stat`、`dashboard-stats-job`、`gnn-domain-hive-query-cronjob`、`ati-relations-loader-job`）。生成脚本：`scripts/build_launch_sql_resource_list.py`。

## 读法

- 旧 SQL 是旧平台（Hive/Trino）语句，取 `all.sql`（DEC-024 以 all.sql 为准）；`all.sql` 没有的三个服务取 917 梳理 CSV。里面的 `{DAY}` 等占位符是 `all.sql` 注释里解出的实验日期，不是生产调度参数。
- StarRocks 语句是仓库里已有的版本，原样收录，没有重新转换或执行。没有的标「未转换」。已有的版本都只在本机合成数据上验证，除非下表另有用户确认记录。
- 调度时间取 917 的「调度时间」列，转成自然语言；917 没写时区，按旧平台调度机时区理解，时区材料未提供。917 的调度写在服务级，同一服务的子任务共用。运行时间取 917 的单次示例。
- 资源是旧平台 YARN 分配量（ARA），不是实际使用量，也不能换算成 StarRocks 资源。平均占用 = ARA ÷ 运行时间。917 的运行时间和 ARA 是单次示例，多语句任务只含 917 里列出的那几行。

## 总览

| # | 服务 | 调度时间 | 单次运行时间 | 旧 SQL | StarRocks 语句 | 运行期间平均占用（并行口径 vcore / GB） | 状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 01 | `filter-layout-ip-seg-stat-prc` | 917 没有记录调度时间。用户 2026-10-17 说明每天运行（DEC-024） | 2 小时 19 分 36 秒 | 有（all.sql L2–L46） | 1 段 | 121.7 / 486.7 | 917：保留。用户确认已迁移（DEC-033，含义未说明）；v2 写法用户确认能执行（ACT-068） |
| 02 | `domain-heat-stats-cron-job` | 每天 01:05 | 最长子任务 1 小时 18 分 19 秒；各子任务合计 3 小时 42 分 50 秒 | 有（all.sql L47–L139） | 4 段 | 45.6 / 182.8 | 917：保留。SQL 已改读合并表（ACT-089），仅本机验证 |
| 03 | `cert-app-samplesync-country-job` | 每周一 04:00 | 10 分 48 秒 | 有（all.sql L140–L178） | 未转换 | 无 | 917：保留。DEC-032 暂缓（依赖 hashinfo 表）。无 StarRocks 语句 |
| 04 | `cert-app-samplesync-job` | 每月 3 日 00:00。按 917 原文 `0 0 3 * *` 解读，未核实 | 917 没有记录 | 有（all.sql L179–L212） | 未转换 | 无 | 917：待确认。DEC-032 暂缓（依赖 hashinfo 表）。无 StarRocks 语句 |
| 05 | `ati-pdns-cache-job` | 每天 01:06 | 1 小时 12 分 11 秒 | 有（all.sql L213–L254） | 未转换 | 2.1 / 8.5 | 917：保留。读 csc.ods_csc_ioc_vertex（ACT-049，2026-10-19 记录未同步，之后无更新记录）。无 StarRocks 语句 |
| 06 | `ti-hot-data-detection-fusing-prc` | 每小时一次，在每小时的第 5 分钟 | 917 没有记录 | 有（all.sql L255–L277） | 未转换 | 无 | 917：待确认。SQL 是 ClickHouse HTTP 查询（all.sql 注释），不是 Hive/Trino，917 无 YARN 数据。无 StarRocks 语句 |
| 07 | `domain-hit-devnum-cronjob` | 每天 09:00 | 59 分 10 秒 | 有（all.sql L278–L294） | 1 段 | 19.6 / 78.6 | 917：保留。SQL 已改读合并表（ACT-089），仅本机验证 |
| 08 | `ip-security-log-etl-prc` | 917 没有记录调度时间 | 1 小时 12 分 15 秒 | 有（all.sql L326–L356） | 1 段 | 6.4 / 25.8 | 917：保留。用户确认执行通过（ACT-051） |
| 09 | `active-domain-elt-job` | 每天 01:00 | 2 分 51 秒 | 有（all.sql L357–L447） | 3 段 | 126.2 / 509.0 | 917：保留。SQL 已改读合并表（ACT-089），仅本机验证 |
| 10 | `domain-security-log-etl-prc` | 917 没有记录调度时间 | 3 分 47 秒 | 有（all.sql L448–L493） | 2 段 | 86.8 / 350.7 | 917：保留。用户确认执行通过（ACT-053） |
| 11 | `black-ti-context-produce-prc` | 917 没有记录调度时间 | 最长子任务 12 分 12 秒；各子任务合计 17 分 39 秒 | 有（all.sql L494–L824） | 4 段 | 69.4 / 297.1 | 917：保留。DEC-030：ATTACK_IP_ACTIVE_STAT_SQL、MD5_ACTIVE_STAT_SQL 已标可下线（下面旧 SQL 里仍含这两条）；md5 存在性检查暂缓（DEC-032） |
| 12 | `ctig-report-data-analysis-prc` | 917 没有记录调度时间 | 917 没有记录 | 有（all.sql L825–L924） | all.sql 内已是 StarRocks | 无 | 917：保留。用户确认已迁移（DEC-034，含义未说明）。all.sql 里的 STAT_SQL 引擎已是 StarRocks |
| 13 | `ti-ip-detection-send-prc` | 每小时一次，在每小时的第 1 分钟。all.sql L938 注释写的调度是 `*/10 * * * *`，即每 10 分钟一次，与 917 不一致，未核实哪个对 | 917 没有记录 | 有（all.sql L925–L956） | 未转换 | 无 | 917：待确认。Go 应用，SQL 是 ClickHouse HTTP 查询（all.sql 注释），不是 Hive/Trino，917 无 YARN 数据。无 StarRocks 语句 |
| 14 | `top-visit-host-produce-job` | 每天 03:05 | 最长子任务 1 小时 24 分 18 秒；各子任务合计 2 小时 42 分 | 有（all.sql L957–L1050） | 3 段 | 62.1 / 240.4 | 917：保留。3 条非设备语句用户确认跑成功（ACT-055）；3 条 BY_DEVICE 变体未转换 |
| 15 | `attack-ip-analysis-cronjob` | 每天 03:30 | 最长子任务 47 分 32 秒；各子任务合计 1 小时 27 分 34 秒 | 有（all.sql L1157–L1982） | 4 段 | 234.8 / 944.6 | 917：保留。DEC-029：af_skyeye 子任务（SUB-JOB 2/6）已标可下线（下面旧 SQL 里仍含）。已转换 1a（含无 custom_upload 表的常量版）、5b、wiki；1b–1d、3a、3b、4、5a 未转换 |
| 16 | `topthreat_hot_stat` | 每小时一次，在每小时的第 7 分钟。取数窗口是调度时间往前 2 小时（all.sql 注释：`coord:nominalTime() - 2HOUR`） | 最长子任务 3 分 48 秒；各子任务合计 10 分 36 秒 | 有（all.sql L1983–L2224） | 3 段 | 202.8 / 819.3 | 917：保留。用户确认执行通过（ACT-054） |
| 17 | `dashboard-stats-job` | 每小时一次，在每小时的第 1 分钟 | 最长子任务 2 分 55 秒；各子任务合计 7 分 27 秒 | 有（917 梳理 CSV（all.sql 不含该任务）） | 5 段 | 128.1 / 522.7 | 917：保留。已转换（本机验证），无用户确认记录 |
| 18 | `gnn-domain-hive-query-cronjob` | 每小时一次，在每小时的第 30 分钟 | 11 分 30 秒 | 有（917 梳理 CSV（all.sql 不含该任务）） | 未转换 | 13.0 / 52.4 | 917：保留。读 csc.ods_csc_ioc_vertex（ACT-049，2026-10-19 记录未同步，之后无更新记录）。无 StarRocks 语句 |
| 19 | `ati-relations-loader-job` | load_tag2hive、load_edge2hive：常驻进程，持续运行；AtiRelationsLoader-iocEdges、AtiRelationsLoader-iocTags：每小时一次，在每小时的第 6 分钟 | 最长子任务 1 分 39 秒；各子任务合计 3 分 13 秒 | 无 SQL | 未转换 | 10.4 / 29.4 | 917：保留。Spark 加载任务，917 里没有 SQL；输出点表 csc.ods_csc_ioc_vertex、边表 csc.ods_csc_ioc_edge（DEC-007、DEC-008） |

---

## 01. `filter-layout-ip-seg-stat-prc`

状态：917：保留。用户确认已迁移（DEC-033，含义未说明）；v2 写法用户确认能执行（ACT-068）

调度时间：917 没有记录调度时间。用户 2026-10-17 说明每天运行（DEC-024）

单次运行时间：2 小时 19 分 36 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 121.7 vcore / 486.7 GB，顺序口径 121.7 vcore / 486.7 GB；每天累计 283.1 vcore·小时、1132.5 GB·小时；调度 `917 无调度时间`，每天 1 次。备注：917 无调度时间

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| hive_sql | tez | / | 2 小时 19 分 36 秒 | 4174666032 | 1019032 | 121.7 | 486.7 | - |

- 新平台（StarRocks）实测：7 天后台任务 99.7 分钟跑完，约 42.1 CPU 小时，约 4.2 GiB，返回 0 行（v1 写法）。来源 ACT-065；v2 写法没有同口径的耗时记录。

### 旧 SQL（all.sql L2–L46）

````sql
-- App: filter-layout-ip-seg-stat-prc  (CIPD/IP)
-- Repo: repos/SRI/SCIA/CIPD/IP/filter-layout-ip-seg-stat-prc
-- SQL source: assembly-workshop/cipd/filter-layout-ip-seg-stat-prc/app-cfg/ShenZhen-product/app_conf.yaml (key app_conf.hive_sql)
-- Engine: Hive (read-only SELECT). Executed via HiveDao cursor.execute(sql, dict, parameters=params)
--
-- Placeholder resolution (code: app-sdk/soapa-sangfor-lib/python/application/app.py:71-85)
--   today            = 2026-10-02
--   day_delta        = -1            (app_conf.yaml)
--   day_range        = 7             (app_conf.yaml)
--   day_max          = today + day_delta           = 2026-10-01 -> 20261001
--   day_min          = day_max - (day_range - 1)   = 2026-09-25 -> 20260925
--   day_unique       = hive_sql_params.day_unique  = 5
-- NOTE: substituted as bare integers, matching code (int(day_max.strftime("%Y%m%d"))).
-- ============================================================================

WITH rpt AS (
  SELECT DISTINCT regexp_extract(ip, '^(\d+\.\d+\.\d+)\.', 1) AS ip_seg
  FROM csc.ods_csc_tim_db_intelligence_tb_ip_reputation_sync
  WHERE direction='2' AND reputation='0'
),
resp_data AS (
  SELECT DAY AS date_day,
         split(get_json_object(resp, '$.ip'), ':')[0] AS ip,
         regexp_extract(split(get_json_object(resp, '$.ip'), ':')[0], '^(\d+\.\d+\.\d+)\.', 1) AS ip_c_seg
  FROM default.log_audit_source LATERAL VIEW explode(split(replace(regexp_replace(regexp_replace(regexp_replace(str10,'^\[',''),'~\]',''),'\}\,\{','\;\{'),'\"','"'), ';')) exploded_table AS resp
  WHERE log_app_id='ip-proxy-svc' AND DAY BETWEEN 20260925 AND 20261001
    AND module_id='ip-proxy-svc' AND str5 RLIKE 'cf'
    AND get_json_object(resp, '$.threat.reputation')='2'
    AND get_json_object(resp, '$.threat.direction')='2'
),
agg_data AS (
  SELECT ip_c_seg,
         count(DISTINCT date_day) AS day_unique,
         count(DISTINCT ip) AS ip_unique,
         count(*)/(count(DISTINCT date_day)+1) AS total
  FROM resp_data
  GROUP BY ip_c_seg
)
SELECT ip_c_seg, day_unique, ip_unique, total
FROM agg_data
WHERE day_unique >= 5
  AND NOT EXISTS (SELECT 1 FROM rpt WHERE rpt.ip_seg = agg_data.ip_c_seg)
;

-- ============================================================================
````

### StarRocks 语句

**filter-layout-ip-seg-stat-starrocks-v2.sql**

````sql
-- filter-layout-ip-seg-stat-prc 的 StarRocks 语句 v2：按用户给出的真实日志格式修正预处理。
-- v1 见 outputs/filter-layout-ip-seg-stat-starrocks.sql 和 outputs/migratable-tasks-starrocks.sql 第 1 条；v1 在真实格式的数据上返回 0 行。
-- 本文件没有替换 v1，是否取代 v1 等用户确认（DEC-024 当时选了 all.sql 的写法，本次证据与它冲突，见 ACT-064）。
--
-- 用户提供的真实日志（ip-proxy-svc，一行）：
--   str10 = [{\"ip\":\"61.147.175.38:443\",\"network\":{...},\"threat\":{\"reputation\":\"2\",...,\"direction\":2}}]
--   即：引号前带反斜杠（\"）；末尾是 ]，没有 ~；reputation 是字符串，direction 是数字 2。
--   这里按显示内容当作原文处理；控制台显示的反斜杠是否就是存储内容，用户日志里 stored 值需确认。
-- 与 v1 的区别（共三处，全部来自上面的真实格式）：
--   1) `\"` 的替换写成 '\\"'（StarRocks 里是两个字符 \"），v1 的 '\"' 在 StarRocks 里只是一个双引号，替换等于空操作；
--   2) `},{` 换成 `};{`（保留右花括号），v1 换成 `;{` 会丢掉 }，非末尾元素变成不合法 JSON；
--   3) 末尾的 ] 用 '~?\\]$' 去掉。StarRocks 的 get_json_object 遇到对象后面多出的 ] 返回 NULL，Hive 则容忍，
--      所以旧平台没有这一步也能解析最后一个元素，StarRocks 必须去掉。
-- 本机验证：Hive 4.0.1 上用 917 梳理 CSV 的原文，对 242 条真实格式的日志展开，命中 156 行；
--   本语句的 resp_data 在 StarRocks 3.5.21 上同一批日志命中 156 行，逐行一致；v1 在同一批日志上是 0 行。
-- 未覆盖：字段值里带分号时 `;` 拆分会把元素截断，Hive 和本语句行为一致（都丢失该元素），本语句没有修复，也没有改变。
-- DEC-009：day 的 BETWEEN、day_unique >= 5 的比较需要按实际编码转换，这里没有加 CAST。
-- csc.ods_csc_log_audit 依赖连接的当前 catalog 是 paimon，或改写成 paimon.csc.ods_csc_log_audit（见 ACT-062）。
-- 日期窗口、day_unique 沿用 all.sql；规划超时和 query_timeout 见 DEC-022、DEC-024。
WITH rpt AS (
  SELECT DISTINCT regexp_extract(ip, '^(\\d+\\.\\d+\\.\\d+)\\.', 1) AS ip_seg
  FROM ti.ods_ti_db_intelligence_tb_ip_reputation_sync
  WHERE direction = '2' AND reputation = '0'
),
resp_data AS (
  SELECT day AS date_day,
         split(get_json_object(resp, '$.ip'), ':')[1] AS ip,
         regexp_extract(split(get_json_object(resp, '$.ip'), ':')[1], '^(\\d+\\.\\d+\\.\\d+)\\.', 1) AS ip_c_seg
  FROM csc.ods_csc_log_audit,
       unnest(split(replace(regexp_replace(regexp_replace(regexp_replace(str10, '^\\[', ''), '~?\\]$', ''), '\\}\\,\\{', '};{'), '\\"', '"'), ';')) AS exploded_table(resp)
  WHERE app_id = 'ip-proxy-svc' AND day BETWEEN 20260925 AND 20261001
    AND module_id = 'ip-proxy-svc' AND str5 REGEXP 'cf'
    AND get_json_object(resp, '$.threat.reputation') = '2'
    AND get_json_object(resp, '$.threat.direction') = '2'
),
agg_data AS (
  SELECT ip_c_seg,
         count(DISTINCT date_day) AS day_unique,
         count(DISTINCT ip) AS ip_unique,
         count(*) / (count(DISTINCT date_day) + 1) AS total
  FROM resp_data
  GROUP BY ip_c_seg
)
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */ ip_c_seg, day_unique, ip_unique, total
FROM agg_data
WHERE day_unique >= 5
  AND NOT EXISTS (SELECT 1 FROM rpt WHERE rpt.ip_seg = agg_data.ip_c_seg);
````


---

## 02. `domain-heat-stats-cron-job`

状态：917：保留。SQL 已改读合并表（ACT-089），仅本机验证

调度时间：每天 01:05

单次运行时间：最长子任务 1 小时 18 分 19 秒；各子任务合计 3 小时 42 分 50 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 45.6 vcore / 182.8 GB，顺序口径 15.3 vcore / 61.4 GB；每天累计 56.8 vcore·小时、227.9 GB·小时；调度 `5 1 * * *`，每天 1 次。备注：third_level 与 cloud_domain 数值完全相同，疑似抄错

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| cloud_domain.sql | tez | 5 1 * * * | 1 小时 18 分 19 秒 | 312122071 | 75985 | 16.2 | 64.9 | - |
| second_level_domain.sql | tez | - | 1 小时 6 分 12 秒 | 215927423 | 52616 | 13.2 | 53.1 | - |
| third_level_domain.sql | tez | - | 1 小时 18 分 19 秒 | 312122071 | 75985 | 16.2 | 64.9 | - |

### 旧 SQL（all.sql L47–L139）

````sql
-- App: domain-heat-stats-cron-job  (CIPD/BDPD)
-- Repo: repos/SRI/SCIA/CIPD/BDPD/domain-heat-stats-cron-job
-- SQL source: assembly-workshop/cipd/domain-heat-stats-cron-job/app-cfg/ShenZhen-product/{second,third,cloud}_domain.sql
-- Engine: Hive (read-only SELECT). Executed via HiveHandler.execute(sql, parameters={"day_str": ...})
--
-- Placeholder resolution (code: app/update_domain_heat_stats/__main__.py:154-157, utils.py:58-75)
--   For each sql file the config sets parameters.day = 2 (app-cfg.yaml DOMAIN_STATS_SQL_FILES)
--   day_str = get_day_before_n_days(n=item["parameters"]["day"])   [n = 2]
--           = today - 2 days = 2026-10-02 - 2d = 2026-09-30 -> 20260930
--   (NOTE: the code always uses datetime.now(); the explicit `day` arg is None here.)
-- Engine queue: tez.queue.name = operation (ShenZhen-product app-cfg.yaml HIVE.default.configuration)
-- ============================================================================


-- ---------------------------------------------------------------------------
-- 1) second_level_domain.sql   (:day_str -> 20260930)
-- ---------------------------------------------------------------------------
WITH t AS
  (SELECT DOMAIN,
           MANAGE,
           sum(log_num) AS log_num
   FROM sodl.dwb_sodl_domain_info
   WHERE DAY =20260930
     AND DOMAIN != ''
     AND locate(":",DOMAIN) == 0
     AND locate("_",DOMAIN) == 0
     AND locate("*",DOMAIN) == 0
     AND DOMAIN NOT rlike "[0-9]$"
     AND DOMAIN NOT rlike ".arpa$"
   GROUP BY DOMAIN,
            MANAGE),
     t2 AS
  (SELECT SUBSTRING_INDEX(DOMAIN,".",-2) AS sld,
          sum(log_num) AS log_sum,
          count(DISTINCT MANAGE) AS dev_cnt
   FROM t
   GROUP BY SUBSTRING_INDEX(DOMAIN,".",-2))
SELECT sld AS domain,
       log_sum AS log_cnt,
       dev_cnt
FROM t2
where log_sum >10
;


-- ---------------------------------------------------------------------------
-- 2) third_level_domain.sql   (:day_str -> 20260930)
-- ---------------------------------------------------------------------------
WITH t AS
  (SELECT DOMAIN,
           MANAGE,
           sum(log_num) AS log_num
   FROM sodl.dwb_sodl_domain_info
   WHERE DAY =20260930
   AND SUBSTRING_INDEX(DOMAIN,".",-2) in ("com.cn","org.cn")
   GROUP BY DOMAIN,
            MANAGE),
     t2 AS
  (SELECT SUBSTRING_INDEX(DOMAIN,".",-3) AS parent_domain,
          sum(log_num) AS log_sum,
          count(DISTINCT MANAGE) AS dev_cnt
   FROM t
   GROUP BY SUBSTRING_INDEX(DOMAIN,".",-3))
SELECT parent_domain AS domain,
       log_sum AS log_cnt,
       dev_cnt
FROM t2
where log_sum >10
;


-- ---------------------------------------------------------------------------
-- 3) cloud_domain.sql   (:day_str -> 20260930)
-- ---------------------------------------------------------------------------
WITH t AS
  (SELECT DOMAIN,
           MANAGE,
           sum(log_num) AS log_sum
   FROM sodl.dwb_sodl_domain_info
   WHERE DAY =20260930
   AND SUBSTRING_INDEX(DOMAIN,".",-2) in ("amazonaws.com","myqcloud.com","aliyuncs.com","myhuaweicloud.com","vercel.app","netlify.app","glitch.me","edgeone.app")
   GROUP BY DOMAIN,
            MANAGE)
SELECT domain,
        sum(log_sum) AS log_cnt,
        count(DISTINCT MANAGE) AS dev_cnt
FROM t
GROUP BY domain
;

-- test_domain.sql (select "a.cn" ...) is only deployed when env_type == "test"; omitted here.

-- ============================================================================
````

### StarRocks 语句

**@stmt 6 domain-heat-stats-cron-job / second_level_domain.sql**

````sql
-- @stmt 6 domain-heat-stats-cron-job / second_level_domain.sql
-- 改动：sodl.dwb_sodl_domain_info → paimon.ti.dwb_ti_domain_info，加 [A1] 的 sodl 来源过滤（不含 audit 的 domain-proxy-svc）；
--       == 改 =；rlike 改 REGEXP；双引号改单引号
WITH t AS
  (SELECT domain,
           manage,
           sum(log_num) AS log_num
   FROM paimon.ti.dwb_ti_domain_info
   WHERE `day` = 20260930
     AND src_log IN ('network_security_log', 'dns_log', 'sip_iocstat_log', 'endpoint_security_log', 'url_log')
     AND domain != ''
     AND locate(':', domain) = 0
     AND locate('_', domain) = 0
     AND locate('*', domain) = 0
     AND domain NOT REGEXP '[0-9]$'
     AND domain NOT REGEXP '.arpa$'
   GROUP BY domain,
            manage),
     t2 AS
  (SELECT substring_index(domain, '.', -2) AS sld,
          sum(log_num) AS log_sum,
          count(DISTINCT manage) AS dev_cnt
   FROM t
   GROUP BY substring_index(domain, '.', -2))
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
       sld AS domain,
       log_sum AS log_cnt,
       dev_cnt
FROM t2
WHERE log_sum > 10;
````

**@stmt 7 domain-heat-stats-cron-job / third_level_domain.sql**

````sql
-- @stmt 7 domain-heat-stats-cron-job / third_level_domain.sql
WITH t AS
  (SELECT domain,
           manage,
           sum(log_num) AS log_num
   FROM paimon.ti.dwb_ti_domain_info
   WHERE `day` = 20260930
     AND src_log IN ('network_security_log', 'dns_log', 'sip_iocstat_log', 'endpoint_security_log', 'url_log')
     AND substring_index(domain, '.', -2) IN ('com.cn', 'org.cn')
   GROUP BY domain,
            manage),
     t2 AS
  (SELECT substring_index(domain, '.', -3) AS parent_domain,
          sum(log_num) AS log_sum,
          count(DISTINCT manage) AS dev_cnt
   FROM t
   GROUP BY substring_index(domain, '.', -3))
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
       parent_domain AS domain,
       log_sum AS log_cnt,
       dev_cnt
FROM t2
WHERE log_sum > 10;
````

**@stmt 8 domain-heat-stats-cron-job / cloud_domain.sql**

````sql
-- @stmt 8 domain-heat-stats-cron-job / cloud_domain.sql
WITH t AS
  (SELECT domain,
           manage,
           sum(log_num) AS log_sum
   FROM paimon.ti.dwb_ti_domain_info
   WHERE `day` = 20260930
     AND src_log IN ('network_security_log', 'dns_log', 'sip_iocstat_log', 'endpoint_security_log', 'url_log')
     AND substring_index(domain, '.', -2) IN ('amazonaws.com', 'myqcloud.com', 'aliyuncs.com', 'myhuaweicloud.com', 'vercel.app', 'netlify.app', 'glitch.me', 'edgeone.app')
   GROUP BY domain,
            manage)
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
       domain,
       sum(log_sum) AS log_cnt,
       count(DISTINCT manage) AS dev_cnt
FROM t
GROUP BY domain;
````

**dwb-consumer-domain-heat-cloud-starrocks.sql**

````sql
-- 业务：domain-heat-stats-cron-job / cloud_domain.sql（云服务域名热度，深圳产品线）
-- 旧语句：sodl.dwb_sodl_domain_info，WHERE DAY =:day_str
-- 新语句：合并表 paimon.ti.dwb_ti_domain_info（DEC-026/027）
-- 注意：未加 src_log 过滤，见 outputs 说明；day 为 BIGINT，直接与数字比较。
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
    domain,
    sum(log_sum) AS log_cnt,
    count(DISTINCT manage) AS dev_cnt
FROM (
    SELECT
        domain,
        manage,
        sum(log_num) AS log_sum
    FROM paimon.ti.dwb_ti_domain_info
    WHERE `day` = 20261101
      AND substring_index(domain, '.', -2) IN (
          'amazonaws.com', 'myqcloud.com', 'aliyuncs.com', 'myhuaweicloud.com',
          'vercel.app', 'netlify.app', 'glitch.me', 'edgeone.app'
      )
    GROUP BY domain, manage
) t
GROUP BY domain;
````


---

## 03. `cert-app-samplesync-country-job`

状态：917：保留。DEC-032 暂缓（依赖 hashinfo 表）。无 StarRocks 语句

调度时间：每周一 04:00

单次运行时间：10 分 48 秒

### 旧平台资源

- 汇总表没有该服务：917 里没有可用的 ARA 或运行时间（见下表）。

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| / | tez | 0 4 * * 1 | 10 分 48 秒 | 128941948 | 31329 | 48.3 | 194.3 | - |

### 旧 SQL（all.sql L140–L178）

````sql
-- App: cert-app-samplesync-country-job  (datareport)
-- Repo: repos/SRI/SCIA/datareport/cert-app-samplesync-country-job
-- SQL source: code constant, cron-job/sync_cert_app_country_sample_data/hive_manager.py:44-60
-- Engine: Hive (read-only SELECT). Executed via HiveDao cursor.execute(sql, parameters={...})
--
-- Placeholder resolution (ShenZhen-product config: default/cert-app-samplesync-country-job/app-cfg/ShenZhen-product/config.json)
--   :regexp_str   = get_regexp_str()  -> '^k1|^k2|...' joined from behavior_map keys
--                   = ^Trojan|^Backdoor|^Worm|^Virus|^Rootkit|^Bootkit|^Exploit|^Hacktool|^PUP|^Riskware|^Adware|^Suspicious|^Spyware|^Ransom|^Rogue|^CoinMiner|^Infostealer
--   :ago_oid      = get_oid(age_month_num=6) -> str(ObjectId.from_datetime(now - 6 months))
--                   NOTE: this is a MongoDB ObjectId hex derived from (today - 6 months) = 2026-04-02.
--                   The timestamp embedded is 2026-04-02 00:00:00 local. This script CANNOT compute the
--                   exact ObjectId without a MongoDB/bson runtime -- see value placeholder below.
--   :black        = FILE_ATTR_BLACK = 0
--   :gray         = FILE_ATTR_GRAY  = 2
--   :android      = "Android"
--   :android_os   = "AndroidOS"
--   :file_size    = country_pkg_size / each_package_count = 52428800 / 50 = 1048576
--   :limit_num    = cncert_sample_num * 4 = 500 * 4 = 2000
--
-- !!! ACTION REQUIRED: replace {AGO_OID} below with the real 24-hex ObjectId for (today - 6 months).
--     Compute in python: from bson import ObjectId; from datetime import datetime
--     from dateutil.relativedelta import relativedelta
--     str(ObjectId.from_datetime(datetime.now() - relativedelta(months=6)))
--     (as of 2026-10-02 -> datetime(2026,4,2,<now time>))
-- ============================================================================

SELECT virus_name, file_md5 FROM sri.ods_sri_hashinfo
WHERE virus_name regexp '^Trojan|^Backdoor|^Worm|^Virus|^Rootkit|^Bootkit|^Exploit|^Hacktool|^PUP|^Riskware|^Adware|^Suspicious|^Spyware|^Ransom|^Rogue|^CoinMiner|^Infostealer'
AND oid > '{AGO_OID}'
AND file_attr in (0, 2)
AND platform IN ('Android', 'AndroidOS')
AND fdfs_path != ""
AND file_size != "0" AND CAST (file_size AS INT) < 1048576
AND file_md5 NOT IN (SELECT str1 FROM csc.ods_csc_business_data)
ORDER BY file_attr ASC, oid DESC
LIMIT 2000
;

-- ============================================================================
````

### StarRocks 语句

未转换。


---

## 04. `cert-app-samplesync-job`

状态：917：待确认。DEC-032 暂缓（依赖 hashinfo 表）。无 StarRocks 语句

调度时间：每月 3 日 00:00。按 917 原文 `0 0 3 * *` 解读，未核实

单次运行时间：917 没有记录

### 旧平台资源

- 汇总表没有该服务：917 里没有可用的 ARA 或运行时间（见下表）。

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| / | tez | 0 0 3 * * | / | / | / | / | / | - |

### 旧 SQL（all.sql L179–L212）

````sql
-- App: cert-app-samplesync-job  (datareport)
-- Repo: repos/SRI/SCIA/datareport/cert-app-samplesync-job
-- SQL source: code constant, cron-job/sync_cert_app_sample_data/hive_manager.py:45-59
-- Engine: Hive (read-only SELECT). Executed via HiveDao cursor.execute(sql, parameters={...})
--
-- Placeholder resolution (ShenZhen-product config: default/cert-app-samplesync-job/app-cfg/ShenZhen-product/config.json)
--   :regexp_str   = behavior_map keys joined -> ^Trojan|^Backdoor|^Worm|^Virus|^Rootkit|^Bootkit|^Exploit|^Hacktool|^PUP|^Riskware|^Adware|^Suspicious|^Spyware|^Ransom|^Rogue|^CoinMiner|^Infostealer
--   :ago_oid      = get_oid(age_month_num=6) -> str(ObjectId.from_datetime(now - 6 months)) = (~2026-04-02)
--                   !!! replace {AGO_OID} -- see python snippet below.
--   :black        = 0 ; :gray = 2
--   :android      = "Android" ; :android_os = "AndroidOS"
--   :file_size    = provinces_pkg_size / provinces_sample_num = 52428800 / 50 = 1048576
--   :limit_num    = (len(provinces_arr) + len(extra_pkg_arr)) * provinces_sample_num * 2
--                 = (31 + 10) * 50 * 2 = 4100
--
-- !!! ACTION REQUIRED: fill {AGO_OID}:
--     from bson import ObjectId; from datetime import datetime
--     from dateutil.relativedelta import relativedelta
--     str(ObjectId.from_datetime(datetime.now() - relativedelta(months=6)))
-- ============================================================================

SELECT virus_name, file_md5 FROM sri.ods_sri_hashinfo
WHERE virus_name regexp '^Trojan|^Backdoor|^Worm|^Virus|^Rootkit|^Bootkit|^Exploit|^Hacktool|^PUP|^Riskware|^Adware|^Suspicious|^Spyware|^Ransom|^Rogue|^CoinMiner|^Infostealer'
AND oid > '{AGO_OID}'
AND file_attr in (0, 2)
AND platform IN ('Android', 'AndroidOS')
AND fdfs_path != ""
AND file_size != "0" AND CAST (file_size AS INT) < 1048576
AND file_md5 NOT IN (SELECT str1 FROM csc.ods_csc_business_data)
ORDER BY file_attr ASC, oid DESC
LIMIT 4100
;

-- ============================================================================
````

### StarRocks 语句

未转换。


---

## 05. `ati-pdns-cache-job`

状态：917：保留。读 csc.ods_csc_ioc_vertex（ACT-049，2026-10-19 记录未同步，之后无更新记录）。无 StarRocks 语句

调度时间：每天 01:06

单次运行时间：1 小时 12 分 11 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 2.1 vcore / 8.5 GB，顺序口径 2.1 vcore / 8.5 GB；每天累计 2.5 vcore·小时、10.2 GB·小时；调度 `6 1 * * *`，每天 1 次。

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| / | tez | 6 1 * * * | 1 小时 12 分 11 秒 | 37662952 | 9169 | 2.1 | 8.5 | - |

### 旧 SQL（all.sql L213–L254）

````sql
-- App: ati-pdns-cache-job  (ATI)
-- Repo: repos/SRI/SCIA/ATI/ati-pdns-cache-job
-- SQL source: assembly-workshop/default/ati-pdns-cache-job/app-cfg/<env>/config.json (per task_id, key "sql")
--             NOTE: only ShenZhen-default / ShenZhen-dev / ShenZhen-test exist (no ShenZhen-product).
--                   Using ShenZhen-default set (1 task); dev/test sets add ngaf_dns/sip_dns/graph_ip tasks.
-- Engine: Hive (read-only SELECT). Executed via HiveUtil cursor.execute(sql)
--
-- Placeholder resolution (code: core/run.py, loader/sql_func.py:6-11, loader/hive_loader.py:33-38, utils/time_util.py)
--   {days} = "(d1, d2, ...)" comma list of days for the CURRENT ISO week-of-year starting from start_year.
--            get_all_week_info(): rrule WEEKLY byweekday=<current isoweekday> from Dec 1 of start_year(2021) to Dec 31 of year(yesterday).
--   Report reference: "today" per code = now - 1 day = 2026-10-01 (yesterday). isoweekday(2026-10-01)=3 (Wed).
--   => all Wednesdays from 2021-12-01..2021-12-31 (empty -> actually from 2021-12-01 window) through 2026-12-31.
--
--   !! The {days} list is long (Wednesdays from 2021-12 to 2026-12). Compute it exactly with:
--      from dateutil.rrule import rrule, WEEKLY
--      from datetime import datetime, timedelta
--      sy, y = 2021, (datetime.now()-timedelta(days=1)).year
--      wd = (datetime.now()-timedelta(days=1)).isoweekday()
--      days = [d.strftime("%Y%m%d") for d in rrule(WEEKLY, byweekday=wd,
--              dtstart=datetime(sy,12,1), until=datetime(y,12,31))]
--      days_str = "(" + ", ".join(days) + ")"
--   A truncated sample list for 2026 Wednesdays is shown below as {DAYS} placeholder.
-- ============================================================================

-- Task: ati_pdns_from_graph_domain  (ShenZhen-default config.json)
SELECT key AS domain FROM csc.ods_csc_ioc_vertex WHERE graph_type='Domain' AND day in ({DAYS}) AND data_source NOT IN ('pdns','ngaf_dns','sip_dns') GROUP BY key
;

-- ============================================================================
-- Extra tasks present only in ShenZhen-dev / ShenZhen-test (uncomment if needed):
--
-- ati_pdns_from_ngaf_dns:
-- SELECT queries AS domain FROM ngaf.ods_ngaf_dns WHERE day in ({DAYS}) AND answers NOT IN ('','-') GROUP BY queries
--
-- ati_pdns_from_sip_dns:
-- SELECT queries AS domain FROM sip.ods_sip_dns WHERE day in ({DAYS}) AND answers NOT IN ('','-') GROUP BY queries
--
-- ati_pdns_from_graph_ip:
-- SELECT key AS ip FROM csc.ods_csc_ioc_vertex WHERE graph_type='IP' AND day in ({DAYS}) AND data_source NOT IN ('pdns','ngaf_dns','sip_dns') GROUP BY key
-- ============================================================================

-- ============================================================================
````

### StarRocks 语句

未转换。


---

## 06. `ti-hot-data-detection-fusing-prc`

状态：917：待确认。SQL 是 ClickHouse HTTP 查询（all.sql 注释），不是 Hive/Trino，917 无 YARN 数据。无 StarRocks 语句

调度时间：每小时一次，在每小时的第 5 分钟

单次运行时间：917 没有记录

### 旧平台资源

- 汇总表没有该服务：917 里没有可用的 ARA 或运行时间（见下表）。

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| SQL | ck | 5 * * * * | / | / | / | / | / | - |

### 旧 SQL（all.sql L255–L277）

````sql
-- App: ti-hot-data-detection-fusing-prc  (FCC)
-- Repo: repos/SRI/SCIA/FCC/ti-hot-data-detection-fusing-prc
-- SQL source: assembly-workshop/fcc/ti-hot-data-detection-fusing-prc/app-cfg/default/config.json (key "sql")
-- Engine: ClickHouse over HTTP GET (read-only SELECT).
--         core/core.py: url = cfg.URL ; requests.get(url, params={"user":..,"password":..,"query": sql})
--         (There is no DB cursor; run this against the ClickHouse HTTP endpoint directly.)
--
-- Placeholder resolution (code: core/core.py:73-81, utils/utils.py)
--   sql = AppConfig.sql.format(format_timestamp(last_time), format_timestamp(now))   -- TWO positional {}
--   format_timestamp(t) = strftime("%Y%m%d%H")   (hourly, local time)
--   now       = int(time.time())                       -> current hour
--   last_time = get_last_time(TASK_ID) if present, else now - task_before_hours(1)
--
-- today = 2026-10-02. First slot = (now - 1 hour); second slot = now.
-- Fill in the two hour-stamps {LAST_HOUR} and {NOW_HOUR} (format YYYYMMDDHH), e.g.:
--   if run at 2026-10-02 10:00 -> {LAST_HOUR}=2026100209, {NOW_HOUR}=2026100210
-- (last_time may already exist in task status; the fresh-start default is now-1h.)
-- ============================================================================

SELECT fileMd5, deviceId, virusName FROM sodl.handle_info_log WHERE formatDateTime(toDateTime(insertTimestamp), '%Y%m%d%H') >= '{LAST_HOUR}' AND formatDateTime(toDateTime(insertTimestamp), '%Y%m%d%H') < '{NOW_HOUR}' AND engineInfo LIKE '%IsHotspot%' AND detectEngine = '4'
;

-- ============================================================================
````

### StarRocks 语句

未转换。


---

## 07. `domain-hit-devnum-cronjob`

状态：917：保留。SQL 已改读合并表（ACT-089），仅本机验证

调度时间：每天 09:00

单次运行时间：59 分 10 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 19.6 vcore / 78.6 GB，顺序口径 19.6 vcore / 78.6 GB；每天累计 19.3 vcore·小时、77.5 GB·小时；调度 `0 9 * * *`，每天 1 次。

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| hive_sql | tez | 0 9 * * * | 59 分 10 秒 | 285682979 | 69606 | 19.6 | 78.6 | - |

### 旧 SQL（all.sql L278–L294）

````sql
-- App: domain-hit-devnum-cronjob  (ATI / IOC-PRODUCT)
-- Repo: repos/SRI/SCIA/ATI/IOC-PRODUCT/domain-hit-devnum-cronjob
-- SQL source: assembly-workshop/cipd/domain-hit-devnum-cronjob/app-cfg/default/app_cfg.json (key app_cfg.hive_sql)
--             (repo copy in unittest/data/app_cfg.json is the sample; production uses the app-cfg file)
-- Engine: Hive (read-only SELECT). Executed via driver/hive_handler.py:27 cursor.execute(hive_sql.format(start_time, end_time))
--
-- Placeholder resolution (code: app/domain_hit_devnum_cronjob/__main__.py:24, utils/utils.py:43-56)
--   query_interval_day = 30  (app_cfg.json)
--   start_time = today - 30 days = 2026-10-02 - 30d = 2026-09-02 -> 20260902
--   end_time   = today           = 2026-10-02            -> 20261002
--   (both format %Y%m%d, positional {} slots)
-- ============================================================================

SELECT DOMAIN,devnum,total_times FROM (SELECT DOMAIN,COUNT(DISTINCT devid) AS devnum,COUNT(devid) as total_times FROM default.dwb_domain_info WHERE DAY>=20260902 and DAY<=20261002 AND devid NOT IN (SELECT str1 AS dev FROM ods_custom_upload_data WHERE part1='test_dev' AND part2='test_devid') GROUP BY DOMAIN) subquery WHERE devnum > 10 LIMIT 15000000
;

-- ============================================================================
````

### StarRocks 语句

**@stmt 5 domain-hit-devnum-cronjob / hive_sql**

````sql
-- @stmt 5 domain-hit-devnum-cronjob / hive_sql
-- 改动：default.dwb_domain_info → paimon.ti.dwb_ti_domain_info，devid → manage；加 [A2] 的 src_log = 'domain-proxy-svc'（旧表只有 audit 链数据）；
--       default.ods_custom_upload_data → paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync（[A3]，列名沿用旧名）；窗口取 start=20260902、end=20261002
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
       domain, devnum, total_times
FROM (
    SELECT domain,
           COUNT(DISTINCT manage) AS devnum,
           COUNT(manage) AS total_times
    FROM paimon.ti.dwb_ti_domain_info
    WHERE `day` >= 20260902 AND `day` <= 20261002
      AND src_log = 'domain-proxy-svc'
      AND manage NOT IN (
          SELECT str1 AS dev
          FROM paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync
          WHERE part1 = 'test_dev' AND part2 = 'test_devid'
      )
    GROUP BY domain
) subquery
WHERE devnum > 10
LIMIT 15000000;
````


---

## 08. `ip-security-log-etl-prc`

状态：917：保留。用户确认执行通过（ACT-051）

调度时间：917 没有记录调度时间

单次运行时间：1 小时 12 分 15 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 6.4 vcore / 25.8 GB，顺序口径 6.4 vcore / 25.8 GB；每天累计 7.7 vcore·小时、31.1 GB·小时；调度 `917 无调度时间`，每天 1 次。备注：917 无调度时间

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| / | tez | / | 1 小时 12 分 15 秒 | 114652903 | 27861 | 6.4 | 25.8 | - |

### 旧 SQL（all.sql L326–L356）

````sql
-- App: ip-security-log-etl-prc  (CIPD/IP/C2IP-TMP)
-- Repo: repos/SRI/SCIA/CIPD/IP/C2IP-TMP/ip-security-log-etl-prc
-- SQL source: code constant, app-sdk/soapa-sangfor-lib/python/config.py:15-29 (C2_IP_SECURITY_LOG_SQL)
-- Engine: Hive (read-only SELECT). Executed via driver/hive_db.py:35 cursor.execute(sql, configuration=HIVE_CONFIG)
-- Config: no app-cfg env dir (deploy.yaml datacenter ShenZhen only). All values are code constants.
--
-- Placeholder resolution (code: security_log_handler.py:63-66, utils/comm_util.py:12-24, __main__.py:40)
--   {day}                   = get_yesterday_date(query_timestamp)
--                             query_timestamp = last_handle_time + 24h; fresh run -> today
--                             = today - 1 day = 2026-10-01 -> 20261001   (bare int, %Y%m%d)
--   {ipv4_pattren}          = IPV4_ADDRESS      = ^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})$
--   {private_network_pattren} = PRIVATE_ADDRESS = ^((0\.0\.0\.0)|(127\.0\.0\.1)|(localhost)|(10\.)|(172\.1[6-9]\.)|(172\.2[0-9]\.)|(172\.3[0-1]\.)|(192\.168\.))
--   {data_limit}            = C2_IP_SECURITY_LOG_LIMIT = 100000
-- ============================================================================

select
    distinct dstip
from sodl.network_security_log
where DAY=20261001
    AND regexp_extract(dstip,'^((0\.0\.0\.0)|(127\.0\.0\.1)|(localhost)|(10\.)|(172\.1[6-9]\.)|(172\.2[0-9]\.)|(172\.3[0-1]\.)|(192\.168\.))') = ''
    AND regexp_extract(dstip,'^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})$') != ''
    AND engine not in ('premise_ioc', 'cloud_ioc', 'sase_ioc')
    AND severity > 50
    AND (threatclass in (209, 208, 216, 214,  203, 40)
        or concat_ws('-',cast(threatclass as String),
                        cast(threattype as String),
                        cast(threatsubtype as String)) = '212-10-0')
limit 100000
;

-- ============================================================================
````

### StarRocks 语句

**@stmt 2 | ip-security-log-etl-prc | C2_IP_SECURITY_LOG_SQL**

````sql
-- @stmt 2 | ip-security-log-etl-prc | C2_IP_SECURITY_LOG_SQL
-- 表：sodl.network_security_log（缺少新平台表名，截图未列出 sodl 表）
-- DEC-016：DAY=20261001 改为 insertdate = '2026-10-01'
-- 方言：regexp_extract 两参数补组号 1
-- DEC-009：severity > 50、threatclass in (...) 的比较需要按实际编码转换，未加 CAST
SELECT distinct dstip
FROM sodl.network_security_log
WHERE insertdate = '2026-10-01'
    AND regexp_extract(dstip, '^((0\\.0\\.0\\.0)|(127\\.0\\.0\\.1)|(localhost)|(10\\.)|(172\\.1[6-9]\\.)|(172\\.2[0-9]\\.)|(172\\.3[0-1]\\.)|(192\\.168\\.))', 1) = ''
    AND regexp_extract(dstip, '^(\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3})$', 1) != ''
    AND engine not in ('premise_ioc', 'cloud_ioc', 'sase_ioc')
    AND severity > 50
    AND (threatclass in (209, 208, 216, 214,  203, 40)
        OR concat_ws('-', cast(threatclass as String),
                          cast(threattype as String),
                          cast(threatsubtype as String)) = '212-10-0')
limit 100000;
````


---

## 09. `active-domain-elt-job`

状态：917：保留。SQL 已改读合并表（ACT-089），仅本机验证

调度时间：每天 01:00

单次运行时间：2 分 51 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 126.2 vcore / 509.0 GB，顺序口径 126.2 vcore / 509.0 GB；每天累计 6.0 vcore·小时、24.2 GB·小时；调度 `0 1 * * *`，每天 1 次。备注：917 第 94 行子任务标 INFO_EXIST_CHECK_SQL，但语句列是 ACTIVE_DOMAIN 主查询；第 95 行反过来。ARA 在第 94 行，推断属于主查询（ACT-104 更正 ACT-099）

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| INFO_EXIST_CHECK_SQL | tez | 0 1 * * * | 2 分 51 秒 | 89125447 | 21572 | 126.2 | 509.0 | - |
| ACTIVE_DOMAIN_SQL | tez | / | / | / | / | / | / | - |

- 注意：917 第 94 行子任务名写 INFO_EXIST_CHECK_SQL，但它的语句列是 ACTIVE_DOMAIN 主查询（`WITH black_dns AS ...`）；第 95 行子任务名写 ACTIVE_DOMAIN_SQL，语句列却是存在性检查。ARA 在第 94 行，推断属于主查询。917 的 Application 列为空，无法核实。见 ACT-104。

### 旧 SQL（all.sql L357–L447）

````sql
-- App: active-domain-elt-job  (CIPD/DOMAIN/PRE)
-- Repo: repos/SRI/SCIA/CIPD/DOMAIN/PRE/active-domain-elt-job
-- SQL source: app-sdk/soapa-sangfor-lib/python/configs/sql.py
--   INFO_EXIST_CHECK_SQL (sql.py:18-23)  -- :mday
--   ACTIVE_DOMAIN_SQL    (sql.py:28-90)  -- :start_day
-- Engine: Hive (read-only SELECT). Executed via driver/hive.py cursor.execute(sql, parameters=...)
-- Config: no app-cfg env dir (values are code constants).
--
-- Placeholder resolution (code: app/black-active-domain-etl-job/__main__.py:21-22, utils/public_module.py:13-21)
--   date = get_yesterday_date() = (now - 1 day).strftime("%Y%m%d") = 2026-10-01 -> 20261001
--   :mday      = date = 20261001
--   :start_day = date = 20261001
-- ============================================================================


-- ---------------------------------------------------------------------------
-- 1) INFO_EXIST_CHECK_SQL  (:mday -> 20261001)  -- table-exists gate, run first
-- ---------------------------------------------------------------------------
SELECT 1 FROM default.dwb_domain_info WHERE day=20261001 LIMIT 1
;
SELECT 1 FROM sodl.dwb_sodl_domain_info WHERE day=20261001 LIMIT 1
;


-- ---------------------------------------------------------------------------
-- 2) ACTIVE_DOMAIN_SQL  (:start_day -> 20261001)
-- ---------------------------------------------------------------------------
WITH black_dns AS (
SELECT domain,
       regexp_extract(labels, 'category=([^,]+)', 1) AS category,
       regexp_extract(labels, 'family=([^,]+)', 1) AS family,
       regexp_extract(label_details, 'source=([^,]+)', 1) AS source,
       regexp_extract(label_details, 'rule=([^,]+)', 1) AS rule,
       add_time AS addtime
FROM csc.ods_csc_db_domain_intelligence_tb_domain_reputation_sync
WHERE deleted_time=0
  AND reputation='0'),
     test_dev AS (
SELECT str1 AS dev1
FROM default.ods_custom_upload_data
WHERE part1='test_dev'
  AND part2='test_devid')

SELECT blackdns,
       addtime,
       category,
       family,
       source,
       rule,
       count(DISTINCT dev) AS devcn
FROM
  (SELECT a.row_key AS blackdns,
          b.addtime,
          b.category,
          b.family,
          b.source,
          b.rule,
          a.manage AS dev
   FROM sodl.dwb_sodl_domain_info a
   JOIN black_dns b ON (a.row_key=b.domain)
   WHERE a.day=20261001
     AND a.row_key IS NOT NULL
     AND a.manage NOT IN
       (SELECT *
        FROM test_dev)

   UNION ALL

   SELECT a.row_key AS blackdns,
          b.addtime,
          b.category,
          b.family,
          b.source,
          b.rule,
          a.devid AS dev
   FROM default.dwb_domain_info a
   JOIN black_dns b ON (a.row_key=b.domain)
   WHERE a.day=20261001
     AND a.row_key IS NOT NULL
     AND a.devid NOT IN
       (SELECT *
        FROM test_dev) )t
GROUP BY blackdns,
         addtime,
         category,
         family,
         source,
         rule
;

-- ============================================================================
````

### StarRocks 语句

**@stmt 9 active-domain-elt-job / INFO_EXIST_CHECK_SQL（旧 default.dwb_domain_info）**

````sql
-- @stmt 9 active-domain-elt-job / INFO_EXIST_CHECK_SQL（旧 default.dwb_domain_info）
-- 改动：→ paimon.ti.dwb_ti_domain_info，[A2] src_log = 'domain-proxy-svc'
SELECT 1 FROM paimon.ti.dwb_ti_domain_info
WHERE `day` = 20261001 AND src_log = 'domain-proxy-svc'
LIMIT 1;
````

**@stmt 10 active-domain-elt-job / INFO_EXIST_CHECK_SQL（旧 sodl.dwb_sodl_domain_info）**

````sql
-- @stmt 10 active-domain-elt-job / INFO_EXIST_CHECK_SQL（旧 sodl.dwb_sodl_domain_info）
SELECT 1 FROM paimon.ti.dwb_ti_domain_info
WHERE `day` = 20261001
  AND src_log IN ('network_security_log', 'dns_log', 'sip_iocstat_log', 'endpoint_security_log', 'url_log')
LIMIT 1;
````

**@stmt 11 active-domain-elt-job / ACTIVE_DOMAIN_SQL**

````sql
-- @stmt 11 active-domain-elt-job / ACTIVE_DOMAIN_SQL
-- 改动：新旧两个域名表的 UNION ALL 合并为单表读取；csc.ods_csc_db_domain_intelligence_tb_domain_reputation_sync → ti.ods_ti_db_domain_intelligence_tb_domain_reputation_sync；
--       devid → manage；default.ods_custom_upload_data → paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync（[A3]，列名沿用旧名）。
--       不加 src_log 过滤：audit 域名分区 row_key 为 NULL，被 row_key IS NOT NULL 排除，旧 default 分支在 audit 来源上不再有数据（口径变化，见交付说明）
WITH black_dns AS (
SELECT domain,
       regexp_extract(labels, 'category=([^,]+)', 1) AS category,
       regexp_extract(labels, 'family=([^,]+)', 1) AS family,
       regexp_extract(label_details, 'source=([^,]+)', 1) AS source,
       regexp_extract(label_details, 'rule=([^,]+)', 1) AS rule,
       add_time AS addtime
FROM ti.ods_ti_db_domain_intelligence_tb_domain_reputation_sync
WHERE deleted_time = 0
  AND reputation = '0'),
     test_dev AS (
SELECT str1 AS dev1
FROM paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync
WHERE part1 = 'test_dev'
  AND part2 = 'test_devid')

SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
       blackdns,
       addtime,
       category,
       family,
       source,
       rule,
       count(DISTINCT dev) AS devcn
FROM
  (SELECT a.row_key AS blackdns,
          b.addtime,
          b.category,
          b.family,
          b.source,
          b.rule,
          a.manage AS dev
   FROM paimon.ti.dwb_ti_domain_info a
   JOIN black_dns b ON (a.row_key = b.domain)
   WHERE a.`day` = 20261001
     AND a.row_key IS NOT NULL
     AND a.manage NOT IN
       (SELECT dev1
        FROM test_dev)) t
GROUP BY blackdns,
         addtime,
         category,
         family,
         source,
         rule;
````


---

## 10. `domain-security-log-etl-prc`

状态：917：保留。用户确认执行通过（ACT-053）

调度时间：917 没有记录调度时间

单次运行时间：3 分 47 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 86.8 vcore / 350.7 GB，顺序口径 86.8 vcore / 350.7 GB；每天累计 5.5 vcore·小时、22.1 GB·小时；调度 `917 无调度时间`，每天 1 次。备注：只含 EXTRACT 语句，INFO_EXIST_CHECK 无数据

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| DOMAIN_SECURITY_LOG_EXTRACT_SQL | tez | / | 3 分 47 秒 | 81530103 | 19696 | 86.8 | 350.7 | - |
| INFO_EXIST_CHECK_SQL | tez | / | / | / | / | / | / | - |

### 旧 SQL（all.sql L448–L493）

````sql
-- App: domain-security-log-etl-prc  (CIPD/DOMAIN/PRE)
-- Repo: repos/SRI/SCIA/CIPD/DOMAIN/PRE/domain-security-log-etl-prc
-- SQL source: app-sdk/soapa-sangfor-lib/python/configs/config.py
--   INFO_EXIST_CHECK_SQL              (config.py:20-23)  -- :mday
--   DOMAIN_SECURITY_LOG_EXTRACT_SQL   (config.py:27-47)  -- positional {} via .format(date)
-- Engine: Hive (read-only SELECT). Executed via driver/hive.py cursor.execute(sql, parameters=...)
-- Config: no app-cfg env dir (deploy ShenZhen only; values are code constants).
--
-- Placeholder resolution (code: app/domain-security-log-etl/__main__.py:26, common/util.py:12-20, core/data_load.py:27,55)
--   date = get_yesterday_date() = (now - 1 day).strftime("%Y%m%d") = 2026-10-01 -> 20261001
--   :mday = 20261001 ;  {} in extract SQL = 20261001 (bare int)
-- ============================================================================


-- ---------------------------------------------------------------------------
-- 1) INFO_EXIST_CHECK_SQL  (:mday -> 20261001)  -- gate, run first
-- ---------------------------------------------------------------------------
SELECT 1 FROM sodl.network_security_log WHERE day=20261001 LIMIT 1
;


-- ---------------------------------------------------------------------------
-- 2) DOMAIN_SECURITY_LOG_EXTRACT_SQL  ({} -> 20261001)
-- ---------------------------------------------------------------------------
SELECT DOMAIN,
       COLLECT_SET(producttype) AS producttype_list,
       COLLECT_SET(CONCAT(CAST(threatclass AS STRING), '-', CAST(threattype AS STRING),
       '-', CAST(threatsubtype AS STRING))) AS type_list,
       SORT_ARRAY(COLLECT_SET(engine)) AS engine_list,
       COUNT(DISTINCT engine) AS engine_num
FROM
  (SELECT REGEXP_EXTRACT(url, '^(?:https?://)?(?:www\.)?([^/]+)', 1) AS DOMAIN,
          *
   FROM sodl.network_security_log
   WHERE DAY=20261001
     AND engine NOT IN ('premise_ioc', 'cloud_ioc', 'sase_ioc')
     AND severity > 50
     AND (threatclass IN (209, 208, 216, 214, 203, 40)
          OR CONCAT(CAST(threatclass AS STRING), '-', CAST(threattype AS STRING), '-',
          CAST(threatsubtype AS STRING)) = '212-10-0')
     AND action = 2) s
WHERE NOT (DOMAIN RLIKE '\d+\.\d+\.\d+\.\d+$' OR DOMAIN RLIKE ':')
GROUP BY DOMAIN
;

-- ============================================================================
````

### StarRocks 语句

**@stmt 3 | domain-security-log-etl-prc | INFO_EXIST_CHECK_SQL**

````sql
-- @stmt 3 | domain-security-log-etl-prc | INFO_EXIST_CHECK_SQL
-- 表：sodl.network_security_log（缺少新平台表名）
-- DEC-016：day=20261001 改为 insertdate = '2026-10-01'
SELECT 1 FROM sodl.network_security_log WHERE insertdate = '2026-10-01' LIMIT 1;
````

**@stmt 4 | domain-security-log-etl-prc | DOMAIN_SECURITY_LOG_EXTRACT_SQL**

````sql
-- @stmt 4 | domain-security-log-etl-prc | DOMAIN_SECURITY_LOG_EXTRACT_SQL
-- 表：sodl.network_security_log（缺少新平台表名）
-- DEC-016 日期；方言：collect_set 改为 array_agg(DISTINCT ...)，sort_array 改为 array_sort，rlike 改为 REGEXP，反斜杠加倍
-- DEC-009：severity > 50、action = 2、threatclass in (...) 的比较需要按实际编码转换，未加 CAST
SELECT DOMAIN,
       array_agg(DISTINCT producttype) AS producttype_list,
       array_agg(DISTINCT CONCAT(CAST(threatclass AS STRING), '-', CAST(threattype AS STRING),
       '-', CAST(threatsubtype AS STRING))) AS type_list,
       array_sort(array_agg(DISTINCT engine)) AS engine_list,
       COUNT(DISTINCT engine) AS engine_num
FROM
  (SELECT regexp_extract(url, '^(?:https?://)?(?:www\\.)?([^/]+)', 1) AS DOMAIN,
          *
   FROM sodl.network_security_log
   WHERE insertdate = '2026-10-01'
     AND engine NOT IN ('premise_ioc', 'cloud_ioc', 'sase_ioc')
     AND severity > 50
     AND (threatclass IN (209, 208, 216, 214, 203, 40)
          OR CONCAT(CAST(threatclass AS STRING), '-', CAST(threattype AS STRING), '-',
          CAST(threatsubtype AS STRING)) = '212-10-0')
     AND action = 2) s
WHERE NOT (DOMAIN REGEXP '\\d+\\.\\d+\\.\\d+\\.\\d+$' OR DOMAIN REGEXP ':')
GROUP BY DOMAIN;
````


---

## 11. `black-ti-context-produce-prc`

状态：917：保留。DEC-030：ATTACK_IP_ACTIVE_STAT_SQL、MD5_ACTIVE_STAT_SQL 已标可下线（下面旧 SQL 里仍含这两条）；md5 存在性检查暂缓（DEC-032）

调度时间：917 没有记录调度时间

单次运行时间：最长子任务 12 分 12 秒；各子任务合计 17 分 39 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 69.4 vcore / 297.1 GB，顺序口径 41.7 vcore / 179.4 GB；每天累计 12.3 vcore·小时、52.8 GB·小时；调度 `917 无调度时间`，每天 1 次。备注：只含 C2_IP、DOMAIN 两条；ATTACK_IP、INFO_EXIST_CHECK 无数据；MD5 已退役

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| C2_IP_ACTIVE_STAT_SQL | tez | - | 5 分 27 秒 | 22758744 | 5390 | 16.5 | 68.0 | - |
| ATTACK_IP_ACTIVE_STAT_SQL | tez | - | / | / | / | / | / | - |
| DOMAIN_ACTIVE_STAT_SQL | tez | - | 12 分 12 秒 | 171744573 | 38742 | 52.9 | 229.1 | - |
| MD5_ACTIVE_STAT_SQL | tez | - | 27 分 26 秒 | 23548996 | 5617 | 3.4 | 14.0 | - |
| INFO_EXIST_CHECK_SQL | tez | - | / | / | / | / | / | - |

### 旧 SQL（all.sql L494–L824）

````sql
-- App: black-ti-context-produce-prc  (TIBAE)
-- Repo: repos/SRI/SCIA/TIBAE/black-ti-context-produce-prc
-- SQL source: app-sdk/soapa-sangfor-lib/python/active_info_update/config/active_stat_sql.py
--   C2_IP_ACTIVE_STAT_SQL, ATTACK_IP_ACTIVE_STAT_SQL, DOMAIN_ACTIVE_STAT_SQL, MD5_ACTIVE_STAT_SQL
--   + INFO_EXIST_CHECK_SQL (config.py:122-133)
-- Engine: Hive (read-only SELECT). Executed via core/active_data_load.py:50 cursor.execute(sql, parameters={"mday": stat_date})
-- Config: only default/ShenZhen-dev/ShenZhen-test config.yaml (pulsar only; no SQL params).
--
-- Placeholder resolution (code: app/black-{ip,md5,domain}-active-context-produce-job/__main__.py)
--   stat_date = (now + timedelta(days=-1)).strftime("%Y%m%d") = 2026-10-01 -> 20261001
--   :mday = 20261001  (all statements)
-- ============================================================================


-- ---------------------------------------------------------------------------
-- 1) INFO_EXIST_CHECK_SQL (:mday -> 20261001)  -- gates, run first
-- ---------------------------------------------------------------------------
SELECT 1 FROM sodl.dwb_sodl_domain_info WHERE day=20261001 LIMIT 1
;
SELECT 1 FROM sodl.dwb_sodl_ip_info WHERE day=20261001 LIMIT 1
;


-- ---------------------------------------------------------------------------
-- 2) C2_IP_ACTIVE_STAT_SQL  (direction="2", :mday -> 20261001)
-- ---------------------------------------------------------------------------
WITH reputation_ip_stat AS
  (SELECT
      ip,
      port,
      direction,
      expire_time,
      deleted_time,
      attack_count,
      devid,
      "其他" as industry,
      "其他" as country,
      "其他" as province,
      src_log
   FROM
   (
    SELECT
        ip,
        port,
        direction,
        expire_time,
        deleted_time
    FROM csc.ods_csc_tim_db_intelligence_tb_ip_reputation_sync
    WHERE direction="2"
        AND port=0
    ) black_reputation_ip
   JOIN
     (SELECT sum(attack_count) as attack_count,
             MANAGE AS devid,
             COALESCE(CAST(threatclass AS STRING), '0') AS src_log,
             dstip AS dip
      FROM sodl.dwb_sodl_ip_info
      WHERE DAY=20261001
        and src_log in ('sip_iocstat_log', 'network_security_log')
        and dstip !=''
        and dstip not in ('8.8.8.8', '8.8.4.4','114.114.114.114', '114.114.115.115', '119.29.29.29', '223.5.5.5', '223.6.6.6', '1.1.1.1', '1.0.0.1')
        and regexp_extract(dstip,'^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})$') != ''
        and regexp_extract(dstip, '^(0\.|127\.|10\.|172\.1[6-9]\.|172\.2[0-9]\.|172\.3[01]\.|192\.168\.|169\.254\.|192\.0\.0\.|192\.88\.99\.|198\.18\.|198\.19\.|198\.51\.100\.|203\.0\.113\.|224\.|240\.|255\.)') = ''
      group by dstip, MANAGE, threatclass
        ) b ON black_reputation_ip.ip=b.dip
),
industry_stats AS (
  SELECT ip, industry, SUM(attack_count) AS industry_attack_count
  FROM reputation_ip_stat GROUP BY ip, industry
),
region_stats AS (
  SELECT ip, country, province, SUM(attack_count) AS region_attack_count
  FROM reputation_ip_stat GROUP BY ip, country, province
),
log_stats AS (
  SELECT ip, src_log, SUM(attack_count) AS log_attack_count
  FROM reputation_ip_stat GROUP BY ip, src_log
)
SELECT
    ris.ip,
    ris.port,
    ris.direction,
    ris.expire_time,
    ris.deleted_time,
    SUM(ris.attack_count) AS attack_count,
    COLLECT_set(CONCAT(ris.devid)) AS devids,
    COLLECT_set(CONCAT(ris.industry, '@', ins.industry_attack_count)) AS industry_count,
    COLLECT_set(CONCAT(ris.country, '@', ris.province, '@', rs.region_attack_count)) AS region_count,
    COLLECT_set(CONCAT(ris.src_log, '@', ls.log_attack_count)) AS src_log_count
FROM
    reputation_ip_stat ris
JOIN industry_stats ins ON ris.ip=ins.ip AND ris.industry=ins.industry
JOIN region_stats rs ON ris.ip=rs.ip AND ris.country=rs.country AND ris.province=rs.province
JOIN log_stats ls ON ris.ip=ls.ip AND ris.src_log=ls.src_log
GROUP BY ris.ip,
         ris.port,
         ris.direction,
         ris.expire_time,
         ris.deleted_time
;


-- ---------------------------------------------------------------------------
-- 3) ATTACK_IP_ACTIVE_STAT_SQL  (direction="1", :mday -> 20261001)
-- ---------------------------------------------------------------------------
WITH black_reputation_ip AS (
    SELECT
        ip,
        port,
        direction,
        expire_time,
        deleted_time
    FROM csc.ods_csc_tim_db_intelligence_tb_ip_reputation_sync
    WHERE direction="1"
        AND port=0
),
reputation_ip_stat AS
  (SELECT ip,
          port,
          direction,
          expire_time,
          deleted_time,
          attack_count,
          devid,
          industry,
          country,
          province,
          src_log
   FROM
     black_reputation_ip
   JOIN
     (SELECT attack_count,
             MANAGE AS devid,
             CASE
                 WHEN industry IS NULL
                      OR length(industry) = 0 THEN "其他"
                 ELSE industry
             END AS industry,
             CASE
                 WHEN country IS NULL
                      OR length(country) = 0 THEN "其他"
                 ELSE country
             END AS country,
             CASE
                 WHEN province IS NULL
                      OR length(province) = 0 THEN "其他"
                 ELSE province
             END AS province,
             COALESCE(CAST(threatclass AS STRING), '0') AS src_log,
             srcip AS sip
      FROM sodl.dwb_sodl_ip_info
      WHERE DAY=20261001
        ) b ON black_reputation_ip.ip=b.sip
   )
SELECT ip,
       port,
       direction,
       expire_time,
       deleted_time,
       attack_count,
       devids,
       industry_count,
       region_count,
       src_log_count
FROM
    (SELECT ip,
            port,
            direction,
            expire_time,
            deleted_time,
            SUM(attack_count) AS attack_count,
            COLLECT_set(CONCAT(devid)) AS devids,
            COLLECT_set(CONCAT(industry, '@', industry_attack_count)) AS industry_count,
            COLLECT_set(CONCAT(country, '@', province, '@', region_attack_count)) AS region_count,
            COLLECT_set(CONCAT(src_log, '@', log_attack_count)) AS src_log_count
     FROM
       (SELECT ip,
               port,
               direction,
               expire_time,
               deleted_time,
               attack_count,
               devid,
               industry,
               country,
               province,
               src_log,
               SUM(attack_count) OVER (PARTITION BY ip, industry) AS industry_attack_count,
               SUM(attack_count) OVER (PARTITION BY ip, country, province) AS region_attack_count,
               SUM(attack_count) OVER (PARTITION BY ip, src_log) AS log_attack_count
        FROM reputation_ip_stat) t
     GROUP BY ip,
              port,
              direction,
              expire_time,
              deleted_time) b
;


-- ---------------------------------------------------------------------------
-- 4) DOMAIN_ACTIVE_STAT_SQL  (:mday -> 20261001)
-- ---------------------------------------------------------------------------
WITH domain_stat AS
(SELECT black_reputation_domain.domain,
      black_reputation_domain.deleted_time,
      attack_count,
      devid,
      "其他" as industry,
      "其他" as country,
      "其他" as province,
      src_log
FROM
 (
    SELECT domain, deleted_time
      FROM csc.ods_csc_db_domain_intelligence_tb_domain_reputation_sync
      where reputation = '0'
 ) black_reputation_domain
JOIN
 (SELECT sum(attack_count) as attack_count,
         MANAGE AS devid,
         COALESCE(CAST(threatclass AS STRING), '0') AS src_log,
         domain
  FROM sodl.dwb_sodl_domain_info
      WHERE DAY=20261001
      and row_key!=''
  group by domain, MANAGE, threatclass
      ) b ON black_reputation_domain.domain=b.domain
),
industry_stats AS (
  SELECT domain, industry, SUM(attack_count) AS industry_attack_count
  FROM domain_stat GROUP BY domain, industry
),
region_stats AS (
  SELECT domain, country, province, SUM(attack_count) AS region_attack_count
  FROM domain_stat GROUP BY domain, country, province
),
log_stats AS (
  SELECT domain, src_log, SUM(attack_count) AS log_attack_count
  FROM domain_stat GROUP BY domain, src_log
)
SELECT ds.domain,
       ds.deleted_time,
       SUM(ds.attack_count) AS attack_count,
       COLLECT_set(CONCAT(ds.devid)) AS devids,
       COLLECT_set(CONCAT(ds.industry, '@', ins.industry_attack_count)) AS industry_count,
       COLLECT_set(CONCAT(ds.country, '@', ds.province, '@', rs.region_attack_count)) AS region_count,
       COLLECT_set(CONCAT(ds.src_log, '@', ls.log_attack_count)) AS src_log_count
FROM
    domain_stat ds
JOIN industry_stats ins ON ds.domain=ins.domain AND ds.industry=ins.industry
JOIN region_stats rs ON ds.domain=rs.domain AND ds.country=rs.country AND ds.province=rs.province
JOIN log_stats ls ON ds.domain=ls.domain AND ds.src_log=ls.src_log
GROUP BY ds.domain, ds.deleted_time
;


-- ---------------------------------------------------------------------------
-- 5) MD5_ACTIVE_STAT_SQL  (:mday -> 20261001, appears twice)
-- ---------------------------------------------------------------------------
WITH md5_stat AS
  (SELECT filehash AS md5,
          manage AS devid,
                    attack_count,
                    industry,
                    country,
                    province
   FROM sodl.dwb_sodl_md5_info
   WHERE src_log='endpoint_security_log'
     AND file_attr='0'
     AND DAY=20261001
   UNION ALL SELECT md5,
                    devid,
                    attack_count,
                    industry,
                    country,
                    province
   FROM default.dwb_md5_info
   WHERE src_log='log_audit'
     AND SOURCE='file_hash'
     AND attr='0'
     AND DAY=20261001)
SELECT base_stat.md5,
       base_stat.attack_count,
       base_stat.devids,
       industry_count,
       region_count
FROM
  (SELECT md5,
          sum(attack_count) AS attack_count,
          collect_list(concat(devid)) AS devids
   FROM md5_stat
   GROUP BY md5) base_stat
JOIN
  (SELECT md5,
          collect_list(concat(industry, '@', attack_count)) AS industry_count
   FROM
     (SELECT md5,
             CASE
                 WHEN industry IS NULL
                      OR length(industry) = 0 THEN "其他"
                 ELSE industry
             END AS industry,
             sum(attack_count) AS attack_count
      FROM md5_stat
      GROUP BY md5,
               industry) industry_temp
   GROUP BY md5) industry_stat ON base_stat.md5 = industry_stat.md5
JOIN
  (SELECT md5,
          collect_list(concat(country, '@', province, '@', attack_count)) AS region_count
   FROM
     (SELECT md5,
             CASE
                 WHEN country IS NULL
                      OR length(country) = 0 THEN "其他"
                 ELSE country
             END AS country,
             CASE
                 WHEN province IS NULL
                      OR length(province) = 0 THEN "其他"
                 ELSE province
             END AS province,
             sum(attack_count) AS attack_count
      FROM md5_stat
      GROUP BY md5,
               country,
               province) region_temp
   GROUP BY md5) region_stat ON base_stat.md5 = region_stat.md5
;

-- ============================================================================
````

### StarRocks 语句

**@stmt 1 black-ti-context-produce-prc / INFO_EXIST_CHECK_SQL（domain）**

````sql
-- @stmt 1 black-ti-context-produce-prc / INFO_EXIST_CHECK_SQL（domain）
-- 改动：表改为 paimon.ti.dwb_ti_domain_info；合并表含 audit 行，加 [A1] 的 sodl 来源过滤，否则 audit 数据会让检查误通过
SELECT 1 FROM paimon.ti.dwb_ti_domain_info
WHERE `day` = 20261001
  AND src_log IN ('network_security_log', 'dns_log', 'sip_iocstat_log', 'endpoint_security_log', 'url_log')
LIMIT 1;
````

**@stmt 2 black-ti-context-produce-prc / INFO_EXIST_CHECK_SQL（ip）**

````sql
-- @stmt 2 black-ti-context-produce-prc / INFO_EXIST_CHECK_SQL（ip）
SELECT 1 FROM paimon.ti.dwb_ti_ip_info
WHERE `day` = 20261001
  AND src_log IN ('network_security_log', 'dns_log', 'url_log', 'http_log', 'sip_iocstat_log')
LIMIT 1;
````

**@stmt 3 black-ti-context-produce-prc / C2_IP_ACTIVE_STAT_SQL**

````sql
-- @stmt 3 black-ti-context-produce-prc / C2_IP_ACTIVE_STAT_SQL
-- 改动：sodl.dwb_sodl_ip_info → paimon.ti.dwb_ti_ip_info；csc.ods_csc_tim_db_intelligence_tb_ip_reputation_sync → ti.ods_ti_db_intelligence_tb_ip_reputation_sync（DEC-014）；
--       collect_set → array_agg(DISTINCT)；regexp_extract 补组号 1；双引号改单引号；:mday → 20261001；src_log 过滤保留（[A1]，挡住 ip-proxy-svc）
WITH reputation_ip_stat AS
  (SELECT
      ip,
      port,
      direction,
      expire_time,
      deleted_time,
      attack_count,
      devid,
      '其他' AS industry,
      '其他' AS country,
      '其他' AS province,
      src_log
   FROM
   (
    SELECT
        ip,
        port,
        direction,
        expire_time,
        deleted_time
    FROM ti.ods_ti_db_intelligence_tb_ip_reputation_sync
    WHERE direction = '2'
        AND port = 0
    ) black_reputation_ip
   JOIN
     (SELECT sum(attack_count) AS attack_count,
             manage AS devid,
             COALESCE(CAST(threatclass AS STRING), '0') AS src_log,
             dstip AS dip
      FROM paimon.ti.dwb_ti_ip_info
      WHERE `day` = 20261001
        AND src_log IN ('sip_iocstat_log', 'network_security_log')
        AND dstip != ''
        AND dstip NOT IN ('8.8.8.8', '8.8.4.4', '114.114.114.114', '114.114.115.115', '119.29.29.29', '223.5.5.5', '223.6.6.6', '1.1.1.1', '1.0.0.1')
        AND regexp_extract(dstip, '^(\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3})$', 1) != ''
        AND regexp_extract(dstip, '^(0\\.|127\\.|10\\.|172\\.1[6-9]\\.|172\\.2[0-9]\\.|172\\.3[01]\\.|192\\.168\\.|169\\.254\\.|192\\.0\\.0\\.|192\\.88\\.99\\.|198\\.18\\.|198\\.19\\.|198\\.51\\.100\\.|203\\.0\\.113\\.|224\\.|240\\.|255\\.)', 1) = ''
      GROUP BY dstip, manage, threatclass
     ) b ON black_reputation_ip.ip = b.dip
),
industry_stats AS (
  SELECT ip, industry, SUM(attack_count) AS industry_attack_count
  FROM reputation_ip_stat GROUP BY ip, industry
),
region_stats AS (
  SELECT ip, country, province, SUM(attack_count) AS region_attack_count
  FROM reputation_ip_stat GROUP BY ip, country, province
),
log_stats AS (
  SELECT ip, src_log, SUM(attack_count) AS log_attack_count
  FROM reputation_ip_stat GROUP BY ip, src_log
)
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
    ris.ip,
    ris.port,
    ris.direction,
    ris.expire_time,
    ris.deleted_time,
    SUM(ris.attack_count) AS attack_count,
    array_agg(DISTINCT CONCAT(ris.devid)) AS devids,
    array_agg(DISTINCT CONCAT(ris.industry, '@', ins.industry_attack_count)) AS industry_count,
    array_agg(DISTINCT CONCAT(ris.country, '@', ris.province, '@', rs.region_attack_count)) AS region_count,
    array_agg(DISTINCT CONCAT(ris.src_log, '@', ls.log_attack_count)) AS src_log_count
FROM
    reputation_ip_stat ris
JOIN industry_stats ins ON ris.ip = ins.ip AND ris.industry = ins.industry
JOIN region_stats rs ON ris.ip = rs.ip AND ris.country = rs.country AND ris.province = rs.province
JOIN log_stats ls ON ris.ip = ls.ip AND ris.src_log = ls.src_log
GROUP BY ris.ip,
         ris.port,
         ris.direction,
         ris.expire_time,
         ris.deleted_time;
````

**@stmt 4 black-ti-context-produce-prc / DOMAIN_ACTIVE_STAT_SQL**

````sql
-- @stmt 4 black-ti-context-produce-prc / DOMAIN_ACTIVE_STAT_SQL
-- 改动：sodl.dwb_sodl_domain_info → paimon.ti.dwb_ti_domain_info；csc.ods_csc_db_domain_intelligence_tb_domain_reputation_sync → ti.ods_ti_db_domain_intelligence_tb_domain_reputation_sync；
--       collect_set → array_agg(DISTINCT)。未加 src_log 过滤：audit 域名分区 row_key 写 NULL，被 row_key != '' 排除（依据用户的 audit INSERT）
WITH domain_stat AS
(SELECT black_reputation_domain.domain,
      black_reputation_domain.deleted_time,
      attack_count,
      devid,
      '其他' AS industry,
      '其他' AS country,
      '其他' AS province,
      src_log
FROM
 (
    SELECT domain, deleted_time
      FROM ti.ods_ti_db_domain_intelligence_tb_domain_reputation_sync
      WHERE reputation = '0'
 ) black_reputation_domain
JOIN
 (SELECT sum(attack_count) AS attack_count,
         manage AS devid,
         COALESCE(CAST(threatclass AS STRING), '0') AS src_log,
         domain
  FROM paimon.ti.dwb_ti_domain_info
      WHERE `day` = 20261001
      AND row_key != ''
  GROUP BY domain, manage, threatclass
      ) b ON black_reputation_domain.domain = b.domain
),
industry_stats AS (
  SELECT domain, industry, SUM(attack_count) AS industry_attack_count
  FROM domain_stat GROUP BY domain, industry
),
region_stats AS (
  SELECT domain, country, province, SUM(attack_count) AS region_attack_count
  FROM domain_stat GROUP BY domain, country, province
),
log_stats AS (
  SELECT domain, src_log, SUM(attack_count) AS log_attack_count
  FROM domain_stat GROUP BY domain, src_log
)
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
       ds.domain,
       ds.deleted_time,
       SUM(ds.attack_count) AS attack_count,
       array_agg(DISTINCT CONCAT(ds.devid)) AS devids,
       array_agg(DISTINCT CONCAT(ds.industry, '@', ins.industry_attack_count)) AS industry_count,
       array_agg(DISTINCT CONCAT(ds.country, '@', ds.province, '@', rs.region_attack_count)) AS region_count,
       array_agg(DISTINCT CONCAT(ds.src_log, '@', ls.log_attack_count)) AS src_log_count
FROM
    domain_stat ds
JOIN industry_stats ins ON ds.domain = ins.domain AND ds.industry = ins.industry
JOIN region_stats rs ON ds.domain = rs.domain AND ds.country = rs.country AND ds.province = rs.province
JOIN log_stats ls ON ds.domain = ls.domain AND ds.src_log = ls.src_log
GROUP BY ds.domain, ds.deleted_time;
````


---

## 12. `ctig-report-data-analysis-prc`

状态：917：保留。用户确认已迁移（DEC-034，含义未说明）。all.sql 里的 STAT_SQL 引擎已是 StarRocks

调度时间：917 没有记录调度时间

单次运行时间：917 没有记录

### 旧平台资源

- 汇总表没有该服务：917 里没有可用的 ARA 或运行时间（见下表）。

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| STAT_SQL | tez | / | / | / | / | / | / | - |

### 旧 SQL（all.sql L825–L924）

````sql
-- App: ctig-report-data-analysis-prc  (CIPD/BDPD)
-- Repo: repos/SRI/SCIA/CIPD/BDPD/ctig-report-data-analysis-prc
-- SQL source: code constant STAT_SQL, app-sdk/soapa-sangfor-lib/python/config/internal_config.py:221-317
-- Engine: StarRocks (MySQL protocol via pymysql). Executed at data_analysis.py:203-205 cursor.execute(stat_sql) -- read-only SELECT.
--
-- Placeholder resolution (code: data_analysis.py:188-193, __main__.py:62-68)
--   {tenant_ids} = ','.join(["'{}'".format(tid) for tid in tenant_ids])
--                  tenant_ids comes from the runtime task payload (Redis priority queue), NOT from date/config.
--                  -> MUST be supplied by the calling task. Replace {TENANT_IDS} with the tenant list.
--   {start_time} = task['start_time']  (date string, format %Y%m%d, e.g. 20250715) -- from task payload
--   {end_time}   = task['end_time']    (date string, format %Y%m%d)               -- from task payload
--                  NOTHING in this app derives start/end from "today"; they are the report window requested.
--                  For a fresh manual run ending today (2026-10-02), a typical window would be e.g.
--                  start_time=20260901, end_time=20261002 -- confirm with the report request.
--
-- !! ACTION REQUIRED: fill {TENANT_IDS}, {START_TIME}, {END_TIME}.
--    tenant_ids substituted as:  'tid1','tid2','tid3'   (quoted, comma-separated)
-- ============================================================================

WITH black_domain AS (
    SELECT
        domain AS ioc,
        concat_ws(',',
                  regexp_extract(CAST(labels AS STRING), '"category": "([a-zA-Z0-9_]+)"', 1),
                  regexp_extract(CAST(labels AS STRING), '"family": "([a-zA-Z0-9_]+)"', 1)
        ) AS label,
        threat_level,
        add_time
    FROM business.ti_domain_reputation_info
    WHERE reputation = '0' AND deleted_time = 0
),
black_ip AS (
    SELECT
        ip AS ioc,
        concat_ws(',',
                regexp_extract(CAST(labels AS STRING), '"category": "([a-zA-Z0-9_]+)"', 1),
                regexp_extract(CAST(labels AS STRING), '"family": "([a-zA-Z0-9_]+)"', 1)
        ) AS label,
        threat_level,
        add_time
    FROM business.ti_ip_reputation_info
    WHERE reputation = '0' AND direction = '2' AND port = 0 AND deleted_time = 0
),
black_list AS (
    SELECT 'domain' AS ioc_type, ioc, label, threat_level, add_time FROM black_domain
    UNION ALL
    SELECT 'ip' AS ioc_type, ioc, label, threat_level, add_time FROM black_ip
),
tenant_device AS (
    SELECT DISTINCT tenant_id, device_id
    FROM business.tb_tenant_subscribe_info
    WHERE tenant_id IN ({TENANT_IDS})
),
log_base AS (
    SELECT
        t.tenant_id,
        t.device_id,
        log.alarmDate AS day,
        log.srcIp AS srcip,
        log.intelligence AS ioc,
        log.alarmCount,
        bl.label,
        bl.threat_level,
        bl.add_time
    FROM business.ti_network_security_log log
            INNER JOIN tenant_device t ON log.manage = t.device_id
            INNER JOIN black_list bl ON log.intelligence = bl.ioc
    WHERE log.alarmDate BETWEEN '{START_TIME}' AND '{END_TIME}'
),
day_stat AS (
    SELECT tenant_id, day, SUM(alarmCount) AS log_num
    FROM log_base
    GROUP BY tenant_id, day
),
log_stat AS (
    SELECT
        tenant_id, srcip, device_id, ioc,
        SUM(alarmCount) AS log_num,
        add_time, label, threat_level
    FROM log_base
    GROUP BY tenant_id, srcip, device_id, ioc, add_time, label, threat_level
)
SELECT
    t1.tenant_id,
    t2.log_stat_arr,
    t1.day_stat_arr
FROM (
         SELECT tenant_id, ARRAY_AGG(concat_ws('|', CAST(day AS STRING), CAST(log_num AS STRING))) AS day_stat_arr
         FROM day_stat
         GROUP BY tenant_id
     ) t1
         JOIN (
    SELECT tenant_id,
           ARRAY_AGG(concat_ws('|', srcip, device_id, ioc, CAST(log_num AS STRING),
                               CAST(add_time AS STRING), label, threat_level)) AS log_stat_arr
    FROM log_stat
    GROUP BY tenant_id
) t2 ON t1.tenant_id = t2.tenant_id;

-- ============================================================================
````

### StarRocks 语句

`all.sql` 里的 STAT_SQL 引擎标注为 StarRocks，已在上面的旧 SQL 中，不另有转换版本。用户确认已迁移，但迁移后实际使用的语句仓库里没有（DEC-034）。


---

## 13. `ti-ip-detection-send-prc`

状态：917：待确认。Go 应用，SQL 是 ClickHouse HTTP 查询（all.sql 注释），不是 Hive/Trino，917 无 YARN 数据。无 StarRocks 语句

调度时间：每小时一次，在每小时的第 1 分钟。all.sql L938 注释写的调度是 `*/10 * * * *`，即每 10 分钟一次，与 917 不一致，未核实哪个对

单次运行时间：917 没有记录

### 旧平台资源

- 汇总表没有该服务：917 里没有可用的 ARA 或运行时间（见下表）。

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| SQL | ck | 1 * * * * | / | / | / | / | / | - |

### 旧 SQL（all.sql L925–L956）

````sql
-- App: ti-ip-detection-send-prc  (CIPD/IP)   [Go app]
-- Repo: repos/SRI/SCIA/CIPD/IP/ti-ip-detection-send-prc
-- SQL source: src/soapa-app/cmd/ti-ip-detection-send-prc/config.yaml  (keys ip_sql / ip_sql_with_limit)
-- Engine: ClickHouse over HTTP GET (read-only SELECT).
--         core/ip_extractor.go:102-147 -> GET cfg.ClickHouseConf.Addr?user=..&password=..&query=<sql>
--
-- Placeholder resolution (code: core/ip_extractor.go:75-97, utils/utils.go)
--   %d slots are UNIX EPOCH SECONDS (int64 seconds, NOT %Y%m%d).
--   lastTime = MongoDB TaskSynStatus last time; on first run (0):
--                now - task_before_minutes(10)   -> GetTimestampBeforeMinute
--   endTime  = now (GetCurrentTimestamp) - default_exec_sec(0); task_range_sec=0 so unchanged.
--   ip_limit = 2000000 -> the WITH-LIMIT variant is used.
--
-- "today" = 2026-10-02. The schedule is "*/10 * * * *" (every 10 min).
-- Fill {LAST_TS} and {END_TS}, plus <LIMIT>=2000000. Example if run at 2026-10-02 10:00:00 local:
--   end   = epoch seconds of 2026-10-02 10:00:00  = 1790901600   (compute: date -d '2026-10-02 10:00:00' +%s)
--   last  = end - 600                              = 1790901000
-- (In production lastTime comes from the task-status DB, not now-10min; the fresh-run default is now-10min.)
-- ============================================================================

SELECT DISTINCT
    splitByChar(':', JSONExtractString(element, 'ip'))[1] AS ip_address,
    splitByChar(':', JSONExtractString(element, 'ip'))[2] AS port,
    insertTimestamp
FROM
    sodl.operation_rdp_event_log
ARRAY JOIN JSONExtractArrayRaw(businessContent) AS element
WHERE
    businessType = '21'
    AND insertTimestamp >= {LAST_TS} AND insertTimestamp < {END_TS} limit 2000000;

-- ============================================================================
````

### StarRocks 语句

未转换。


---

## 14. `top-visit-host-produce-job`

状态：917：保留。3 条非设备语句用户确认跑成功（ACT-055）；3 条 BY_DEVICE 变体未转换

调度时间：每天 03:05

单次运行时间：最长子任务 1 小时 24 分 18 秒；各子任务合计 2 小时 42 分

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 62.1 vcore / 240.4 GB，顺序口径 20.6 vcore / 78.0 GB；每天累计 55.6 vcore·小时、210.6 GB·小时；调度 `5 3 * * *`，每天 1 次。

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| DNS_LOG_STAT_SQL | tez | 5 3 * * * | 1 小时 24 分 18 秒 | 206765545 | 61338 | 12.1 | 39.9 | - |
| DNS_LOG_STAT_SQL_BY_DEVICE | tez | - | 50 分 18 秒 | / | / | / | / | - |
| IP_LOG_STAT_SQL | tez | - | 50 分 18 秒 | 509969502 | 124186 | 41.1 | 165.0 | - |
| IP_LOG_STAT_SQL_BY_DEVICE | tez | - | / | / | / | / | / | - |
| URL_LOG_STAT_SQL | tez | - | 27 分 24 秒 | 59697052 | 14526 | 8.8 | 35.5 | - |
| URL_LOG_STAT_SQL_BY_DEVICE | tez | - | / | / | / | / | / | - |

### 旧 SQL（all.sql L957–L1050）

````sql
-- App: top-visit-host-produce-job  (CIPD/BDPD)  -- 3 jobs: domain / ip / url
-- Repo: repos/SRI/SCIA/CIPD/BDPD/top-visit-host-produce-job
-- SQL source: app-sdk/soapa-sangfor-lib/python/data_etl/log_stat_sql.py (verbatim below)
-- Engine: Hive (read-only SELECT). Executed via data_etl/log_extract.py cursor.execute(sql, parameters=param)
-- Config: only default/ShenZhen-dev app-cfg (no SQL params there).
--
-- Placeholder resolution (code: log_extract.py:52-97, common/utils.py:36-46, data_etl/constant.py)
--   :date       = get_time_before_n_days(now, n=1, date_format=PARTITION_DATE_FORMAT="%Y%m%d")
--               = 2026-10-02 - 1 day = 2026-10-01 -> 20261001
--   %(devices)s = self.device_id (tuple of subscribed device ids + CUSTOM_DEVICE, list->tuple).
--                 RUNTIME data (device subscription), NOT derivable from date/config.
--                 Substitute as a tuple literal, e.g. ('dev1','dev2',0). Only *_BY_DEVICE uses it.
--   Runtime path: the domain/ip/url produce jobs call etl(need_device=False) -> non-device SQL runs.
-- ============================================================================


-- ---------------------------------------------------------------------------
-- 1) DNS_LOG_STAT_SQL   (:date -> 20261001)
-- ---------------------------------------------------------------------------
SELECT queries as domain,
       sum(log_num) AS num
FROM sodl.dns_log
WHERE day = 20261001
  AND producttype in ('AF', 'NGAF', 'VNGAF')
  AND qr=0
  AND length(queries) > 3
  AND locate('.', queries) != 0
GROUP BY queries
;


-- ---------------------------------------------------------------------------
-- 2) IP_LOG_STAT_SQL   (:date -> 20261001)
-- ---------------------------------------------------------------------------
with ip_stat as (
SELECT concat(split(ip, '\\.')[0], '.', split(ip, '\\.')[1], '.', split(ip, '\\.')[2]) AS c_segment
FROM
    (SELECT get_json_object(replace(str4, '\\', ''), '$[*].ip') AS ip_list
      FROM default.log_audit_source
      WHERE day = 20261001
        AND log_app_id='ip-proxy-svc'
        AND module_id='ip-proxy-svc'
        AND str1='NGAF'
        AND str5='[cf]') s
   LATERAL VIEW explode(split(regexp_replace(ip_list, '\\[|\\]|\\"', ''), ',')) exploded_table AS ip
   WHERE locate('.', ip) != 0
)
SELECT c_segment as ip,
       count(1) as num
FROM ip_stat
GROUP BY c_segment
LIMIT 500000
;


-- ---------------------------------------------------------------------------
-- 3) URL_LOG_STAT_SQL   (:date -> 20261001)
-- ---------------------------------------------------------------------------
SELECT host,
       sum(log_num) AS num
FROM sodl.url_log
WHERE day = 20261001
  AND host is not null
  AND locate('.', host)  != 0
  AND producttype in ('AF', 'NGAF', 'VNGAF')
GROUP BY host
;


-- ============================================================================
-- _BY_DEVICE variants (only used when need_device=True; fill {DEVICES})
--   %(devices)s -> tuple literal, e.g. ('dev1','dev2',0)
-- ---------------------------------------------------------------------------
-- DNS_LOG_STAT_SQL_BY_DEVICE:
-- SELECT queries as domain, sum(log_num) AS num
-- FROM sodl.dns_log
-- WHERE day = 20261001
--   AND producttype in ('AF', 'NGAF', 'VNGAF')
--   AND qr=0 AND length(queries) > 3 AND locate('.', queries) != 0
--   AND manage in {DEVICES}
-- GROUP BY queries
--
-- IP_LOG_STAT_SQL_BY_DEVICE:
-- SELECT c_segment as ip, count(1) as num
-- FROM (
--   SELECT concat(split(ip, '\\.')[0], '.', split(ip, '\\.')[1], '.', split(ip, '\\.')[2]) AS c_segment
--   FROM (
--     SELECT get_json_object(replace(str4, '\\', ''), '$[*].ip') AS ip_list
--     FROM default.log_audit_source
--     WHERE day = 20261001 AND log_app_id='ip-proxy-svc' AND module_id='ip-proxy-svc'
--       AND str1='NGAF' AND str5 = '[cf]' AND str2 in {DEVICES}) s
--   LATERAL VIEW explode(split(regexp_replace(ip_list, '\\[|\\]|\\"', ''), ',')) explod

-- ============================================================================
````

### StarRocks 语句

**@stmt 8 | top-visit-host-produce-job | DNS_LOG_STAT_SQL**

````sql
-- @stmt 8 | top-visit-host-produce-job | DNS_LOG_STAT_SQL
-- 表：sodl.dns_log（缺少新平台表名）
-- DEC-016：day = 20261001 改为 insertdate = '2026-10-01'
-- DEC-020：sodl 没有 log_num，sum(log_num) 改为 count(1)
-- DEC-009：qr=0、length(queries) > 3 的比较需要按实际编码转换，未加 CAST
SELECT queries as domain,
       count(1) AS num
FROM sodl.dns_log
WHERE insertdate = '2026-10-01'
  AND producttype in ('AF', 'NGAF', 'VNGAF')
  AND qr=0
  AND length(queries) > 3
  AND locate('.', queries) != 0
GROUP BY queries;
````

**@stmt 9 | top-visit-host-produce-job | IP_LOG_STAT_SQL**

````sql
-- @stmt 9 | top-visit-host-produce-job | IP_LOG_STAT_SQL
-- 表：csc.ods_csc_log_audit
-- DEC-014 表名；DEC-015 log_app_id 改为 app_id
-- csc.ods_csc_log_audit 的 day、module_id、str1、str4、str5 缺少新平台字段名，保留旧名
-- 方言：LATERAL VIEW explode 改为 unnest；Hive 数组下标从 0 起，StarRocks 从 1 起；split 的分隔符在 StarRocks 是字面量，'\.' 改为 '.'
-- get_json_object 的 '$[*].ip' 路径在 StarRocks 是否返回与 Hive 相同的数组字符串，需在目标环境核对
with ip_stat as (
SELECT concat(split(ip, '.')[1], '.', split(ip, '.')[2], '.', split(ip, '.')[3]) AS c_segment
FROM
    (SELECT get_json_object(replace(str4, '\\', ''), '$[*].ip') AS ip_list
      FROM csc.ods_csc_log_audit
      WHERE day = 20261001
        AND app_id='ip-proxy-svc'
        AND module_id='ip-proxy-svc'
        AND str1='NGAF'
        AND str5='[cf]') s
   , unnest(split(regexp_replace(ip_list, '\\[|\\]|\\"', ''), ',')) AS exploded_table(ip)
   WHERE locate('.', ip) != 0
)
SELECT c_segment as ip,
       count(1) as num
FROM ip_stat
GROUP BY c_segment
LIMIT 500000;
````

**@stmt 10 | top-visit-host-produce-job | URL_LOG_STAT_SQL**

````sql
-- @stmt 10 | top-visit-host-produce-job | URL_LOG_STAT_SQL
-- 表：sodl.url_log（缺少新平台表名）
-- DEC-016 日期；DEC-020 sum(log_num) 改为 count(1)
SELECT host,
       count(1) AS num
FROM sodl.url_log
WHERE insertdate = '2026-10-01'
  AND host is not null
  AND locate('.', host)  != 0
  AND producttype in ('AF', 'NGAF', 'VNGAF')
GROUP BY host;
````


---

## 15. `attack-ip-analysis-cronjob`

状态：917：保留。DEC-029：af_skyeye 子任务（SUB-JOB 2/6）已标可下线（下面旧 SQL 里仍含）。已转换 1a（含无 custom_upload 表的常量版）、5b、wiki；1b–1d、3a、3b、4、5a 未转换

调度时间：每天 03:30

单次运行时间：最长子任务 47 分 32 秒；各子任务合计 1 小时 27 分 34 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 234.8 vcore / 944.6 GB，顺序口径 42.7 vcore / 171.8 GB；每天累计 94.9 vcore·小时、381.3 GB·小时；调度 `30 3 * * *`，每天 1 次。备注：seclog 运行时间缺失，不进平均；skyeye 已退役不计；ARA 按子任务级汇总理解（推断）

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| attack_ip_wiki_related_analysis | tez | 30 3 * * * | 13 分 58 秒 | 165305676 | 40232 | 48.0 | 192.6 | - |
| （未命名） | tez | - | / | / | / | / | / | - |
| attack_ip_af_rule_analysis | tez | - | 2 分 8 秒 | 300904427 | 73148 | 571.5 | 2295.7 | - |
| （未命名） | tez | - | 39 分 23 秒 | / | / | / | / | - |
| （未命名） | tez | - | 3 分 42 秒 | / | / | / | / | - |
| （未命名） | tez | - | 2 分 19 秒 | / | / | / | / | - |
| attack_ip_af_skyeye_analysis | tez | - | 7 分 22 秒 | 328272464 | 79869 | 180.7 | 725.3 | - |
| attack_ip_seclog_analysis | tez | - | / | 481096743 | 117189 | / | / | - |
| （未命名） | tez | - | / | / | / | / | / | - |
| attack_ip_low_trusted_analysis | tez | - | 19 分 35 秒 | 298506999 | 72527 | 61.7 | 248.1 | - |
| low_attack_type_ip_analysis | tez | - | 2 分 55 秒 | 159671126 | 38680 | 221.0 | 891.0 | - |
| （未命名） | tez | - | 3 分 34 秒 | / | / | / | / | - |

- 注意：上表「平均」列是按本行运行时间直接相除，af_rule 一行（571.5 vcore）因此偏高。917 的 ARA 更可能是子任务级汇总（ACT-098，推断），汇总表按子任务下全部语句的运行时间之和计算（af_rule 为 2 分 8 秒 + 39 分 23 秒 + 3 分 42 秒 + 2 分 19 秒），所以上面的 234.8 vcore 和 944.6 GB 用的是汇总口径。seclog 运行时间缺失，不进平均。

### 旧 SQL（all.sql L1157–L1982）

````sql
-- App: attack-ip-analysis-cronjob  (TIBAE)  -- 6 sub-jobs
-- Repo: repos/SRI/SCIA/TIBAE/attack-ip-analysis-cronjob
-- SQL source: code constants under
--   app-sdk/soapa-sangfor-lib/python/attack_ip_*_analysis/filter_log/constant.py
-- Engine: Hive (read-only SELECT). Executed via base_db/hive_db.py HiveSqlCli (cursor.execute).
-- Config: no SQL params in app-cfg (default/ShenZhen-dev only, pulsar config). Values are code constants.
--
-- Shared placeholder resolution (code: utils/run_time.py, each filter_log_data.py)
--   DAY/`day` = SRTime.get_yesterday_date() = (now - 1d).strftime("%Y%m%d") = 2026-10-01 -> 20261001
--   run_time  = SRTime.get_time_ms() = int(time.time()*1000)  -> MILLISECOND epoch at run time
--               !! not derivable from "today"; compute: python -c "import time;print(int(time.time()*1000))"
--               -> fill {RUN_TIME_MS} (e.g. run at 2026-10-02 10:00 -> 1790901600000)
--   skyeye_update_time = SRTime.get_nday_time(n=365) = (now_ms - 365*86400*1000) -> MILLISECOND epoch
--               -> fill {SKYEYE_UPDATE_MS} (now - 365d in ms)   (af_skyeye only)
--   exclude_type_list = the 35 EXCLUDE_THREAT_TYPE literals joined with commas (shared, given inline below)
--   private_network_pattren / ipv4_pattren = PRIVATE_ADDRESS / IPV4_ADDRESS (regex, given inline)
--   tag_stats = TAG_STATS.format(log_type=<X>)  (inlined per sub-query below)
-- ============================================================================


-- ###########################################################################
-- SUB-JOB 1/6: af_rule  (attack_ip_af_rule_analysis)  -- 4 statements
--   NETWORK_SECURITY_LOG_SQL, ATK_IP_VIBRANT_SQL, ATK_IP_EXPIRE_SQL, ATK_IP_REVIVE_SQL
--   log_type=attack_security_log ; NET_VIBRANT_NUM=5 ; NET_EXPIRE_NUM=10
-- ###########################################################################

-- ---- 1a) NETWORK_SECURITY_LOG_SQL (day=20261001) ----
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
   WHERE DAY=20261001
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
-- SUB-JOB 2/6: af_skyeye  (attack_ip_af_skyeye_analysis)  -- 1 statement
--   log_type=skyeye_attack_security_log ; skyeye_high_num=100 ; skyeye_num=30
--   skyeye_update_time={SKYEYE_UPDATE_MS} (= now_ms - 365d)
-- ###########################################################################
WITH skyeye_attack_security_log AS
  (SELECT srcip,
          log_num,
          concat_ws('-',cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) AS attack_type,
          manage,
          reqruleid,
          regexp_extract(rulename,'((cve-\d+-\d+)|(CVE-\d+-\d+)|(cnnvd-\d+-\d+)|(CNNVD-\d+-\d+))') AS bug_id
   FROM sodl.network_security_log
   WHERE DAY=20261001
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
     skyeye_ip AS
  (SELECT ips,
          count(1) AS num
   FROM
     (SELECT ip,
             concat(split(ip, '\\.')[0] , '.', split(ip, '\\.')[1], '.', split(ip, '\\.')[2]) AS ips
      FROM csc.ods_csc_tim_db_unknown_intelligence_tb_skyeye_ip_info_sync
      WHERE update_time>={SKYEYE_UPDATE_MS}
      GROUP BY ip) t
   WHERE ips NOT IN
       (SELECT str1
        FROM default.ods_custom_upload_data
        WHERE part1='attack_ip_analysis'
          AND part2='attack_ip_filter')
   GROUP BY ips),
     trusted_sid_stat AS
  (SELECT srcip,
          count(distinct(reqruleid)) AS trusted_rule_count
   FROM skyeye_attack_security_log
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
      FROM skyeye_attack_security_log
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
      FROM skyeye_attack_security_log
      GROUP BY srcip,
               attack_type) attack_s
   GROUP BY srcip),
     log_stat AS
  (SELECT s.*,
          coalesce(trusted_sid_stat.trusted_rule_count, 0) AS trusted_rule_count,
          bug_id_stat.bug_sum AS bug_sum,
          attack_type_stat.attack_type_sum AS attack_type_sum
   FROM
     (SELECT srcip,
             count(distinct(reqruleid)) AS rule_count,
             sum(if(log_num=0, 1, log_num)) AS attack_count,
             count(distinct(manage)) AS devid_count,
             collect_set(distinct(reqruleid)) AS rule_id_list
   FROM skyeye_attack_security_log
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
      FROM skyeye_attack_security_log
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
      FROM skyeye_attack_security_log
      GROUP BY srcip,
               attack_type) attack_s
   GROUP BY srcip),
     log_stat AS
  (SELECT s.*,
          coalesce(trusted_sid_stat.trusted_rule_count, 0) AS trusted_rule_count,
          bug_id_stat.bug_sum AS bug_sum,
          attack_type_stat.attack_type_sum AS attack_type_sum
   FROM
     (SELECT srcip,
             count(distinct(reqruleid)) AS rule_count,
             sum(if(log_num=0, 1, log_num)) AS attack_count,
             count(distinct(manage)) AS devid_count,
             collect_set(distinct(reqruleid)) AS rule_id_list
      FROM skyeye_attack_security_log
      GROUP BY srcip) s
   LEFT JOIN trusted_sid_stat ON s.srcip = trusted_sid_stat.srcip
   LEFT JOIN attack_type_stat ON s.srcip = attack_type_stat.srcip
   LEFT JOIN bug_id_stat ON s.srcip = bug_id_stat.srcip)
SELECT *
FROM log_stat
WHERE concat(split(srcip, '\\.')[0] , '.', split(srcip, '\\.')[1], '.', split(srcip, '\\.')[2]) IN
    (SELECT ips
     FROM skyeye_ip
     WHERE num>=100)
  OR (concat(split(srcip, '\\.')[0] , '.', split(srcip, '\\.')[1], '.', split(srcip, '\\.')[2]) IN
        (SELECT ips
         FROM skyeye_ip
         WHERE num>=30)
      AND trusted_rule_count > 0)
  OR (srcip IN
        (SELECT ip
         FROM csc.ods_csc_tim_db_unknown_intelligence_tb_skyeye_ip_info_sync
         WHERE update_time>={SKYEYE_UPDATE_MS})
      AND trusted_rule_count > 0)
;

-- ###########################################################################
-- SUB-JOB 3/6: seclog (RCE + UA)  (attack_ip_seclog_analysis)  -- 2 statements
--   log_type=attack_security_log_rce / attack_security_log_ua
-- ###########################################################################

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
   WHERE DAY=20261001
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
        where day=20261001
        UNION
        SELECT srcip, regexp_extract(url, 'eval\(|assert\(|preg_replace\(|call_user_func\(|call_user_func_array\(|create_function\(|array_map\(|system\(|passthru\(|exec\(|pcntl_exec\(|shell_exec\(|popen\(|proc_open\(|ob_start\(|ProcessBuilder\(|runtime\.exec\(|Runtime\.getRuntime\(\)\.exec\(|os\.system\(|os\.popen\(|subprocess\.Popen\(|cat \/etc\/passwd ', 0) AS keyword
        FROM sodl.network_security_log
        where day=20261001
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
   WHERE DAY=20261001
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
-- SUB-JOB 4/6: low_trusted  (attack_ip_low_trusted_analysis)  -- 1 statement
--   log_type=low_trusted_log ; low_trusted_filter='' (empty)
-- ###########################################################################
WITH low_trusted_log AS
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
   WHERE DAY=20261001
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
     ),
     trusted_sid_stat AS
  (SELECT srcip,
          count(distinct(reqruleid)) AS trusted_rule_count
   FROM low_trusted_log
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
      FROM low_trusted_log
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
      FROM low_trusted_log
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
        FROM low_trusted_log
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
             FROM low_trusted_log
             GROUP BY srcip,
                      reqruleid,
                      manage) a
          GROUP BY srcip,
                   reqruleid) b
       GROUP BY srcip)std ON s.srcip = std.srcip)
SELECT 'low_trusted_log' AS table_name,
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
-- ###########################################################################
-- SUB-JOB 5/6: low_attack_type (XSS/SQLi + weak password)
--   log_type=xss_sql_injection_log / weak_password_log
-- ###########################################################################

-- ---- 5a) XSS_SQl_INJECTION_LOG_SQL ----
WITH xss_sql_injection_log AS
  (SELECT srcip,
          log_num,
          concat_ws('-',cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) AS attack_type,
          manage,
          reqruleid,
          regexp_extract(rulename,'((cve-\d+-\d+)|(CVE-\d+-\d+)|(cnnvd-\d+-\d+)|(CNNVD-\d+-\d+))') AS bug_id,
          producttype,
          severity,
          action
   FROM sodl.network_security_log
   WHERE DAY=20261001
     AND concat_ws('-',cast(threatclass as String),
            cast(threattype as String),
            cast(threatsubtype as String)) IN ('90-5-1', '90-5-2')
     AND manage NOT IN
       (SELECT str1
        FROM default.ods_custom_upload_data
        WHERE part1='af_test_device_id'
        AND part2='attack_ip_analysis')
     AND regexp_extract(srcip,'^((0\.0\.0\.0)|(127\.0\.0\.1)|(localhost)|(10\.)|(172\.1[6-9]\.)|(172\.2[0-9]\.)|(172\.3[0-1]\.)|(192\.168\.))') = ''
     AND regexp_extract(srcip,'^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})$') != ''
     ),
     trusted_sid_stat AS
  (SELECT srcip,
          count(distinct(reqruleid)) AS trusted_rule_count
   FROM xss_sql_injection_log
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
      FROM xss_sql_injection_log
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
      FROM xss_sql_injection_log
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
              avg(severity) as avg_severity,
              collect_set(action) as action_list
        FROM xss_sql_injection_log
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
             FROM xss_sql_injection_log
             GROUP BY srcip,
                      reqruleid,
                      manage) a
          GROUP BY srcip,
                   reqruleid) b
       GROUP BY srcip)std ON s.srcip = std.srcip)
SELECT 'xss_sql_injection_log' AS log_type,
        srcip as ip,
        trusted_rule_count,
        rule_count,
        attack_count,
        devid_count,
        rule_id_list,
        attack_std,
        bug_sum as bug_id_agg,
        attack_type_sum as attack_type_agg,
        source_list,
        avg_severity,
        action_list
FROM log_stat
;
-- ---- 5b) WEAK_PASSWORD_SQL ----
select
  'weak_password_log' as log_type,
  srcip as ip,
  count(distinct pwd) as pwd_num,
  collect_set(pwd) as pwd_list
from
(
  SELECT
    srcip,
    regexp_extract(requesthead, '(pwd|password)=([^&; ]+)', 2) as pwd
  FROM sodl.network_security_log
  WHERE day=20261001
    AND regexp_extract(srcip,'^((0\.0\.0\.0)|(127\.0\.0\.1)|(localhost)|(10\.)|(172\.1[6-9]\.)|(172\.2[0-9]\.)|(172\.3[0-1]\.)|(192\.168\.))') = ''
    AND regexp_extract(srcip,'^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})$') != ''
    AND concat_ws('-',cast(threatclass as String),
                        cast(threattype as String)) in ('94-4')
    and regexp_extract(requesthead, '(pwd|password)=([^&; ]+)', 2) != ''
  union
  SELECT
    srcip,
    regexp_extract(requestbody, '(pwd|password)=([^&; ]+)', 2)  as pwd
  FROM sodl.network_security_log
  WHERE day=20261001
    AND regexp_extract(srcip,'^((0\.0\.0\.0)|(127\.0\.0\.1)|(localhost)|(10\.)|(172\.1[6-9]\.)|(172\.2[0-9]\.)|(172\.3[0-1]\.)|(192\.168\.))') = ''
    AND regexp_extract(srcip,'^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})$') != ''
    AND concat_ws('-',cast(threatclass as String),
                        cast(threattype as String)) in ('94-4')
    and regexp_extract(requestbody, '(pwd|password)=([^&; ]+)', 2) != ''
)a
group by srcip
;

-- ###########################################################################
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
WHERE day=20261001
AND (length(requesthead) + length(requestbody)) > 10
AND regexp_extract(srcip, "^((0\.0\.0\.0)|(127\.0\.0\.1)|(localhost)|(10\.)|(172\.1[6-9]\.)|(172\.2[0-9]\.)|(172\.3[0-1]\.)|(192\.168\.))", 1) = ""
AND (requesthead != "" OR requestbody != "")
AND (regexp_extract(requesthead, "[^a-zA-Z](wget|curl|downloadfile|downloadstring|powershell|certutil|bitsadmin|mshta|ncat|msiexec|msxsl|rundll32|regsvr32|tftp|ipc$|pubprn.vbs|wmiexec|psexec|ftp:|jndi:|ldap:|rmi:)[^a-zA-Z0-9)_;,|]") != ""
    OR
    regexp_extract(requestbody, "[^a-zA-Z](wget|curl|downloadfile|downloadstring|powershell|certutil|bitsadmin|mshta|ncat|msiexec|msxsl|rundll32|regsvr32|tftp|ipc$|pubprn.vbs|wmiexec|psexec|ftp:|jndi:|ldap:|rmi:)[^a-zA-Z0-9)_;,|]") != "")
;
````

### StarRocks 语句

**attack-ip-af-rule-network-security-starrocks.sql**

````sql
-- attack-ip-analysis-cronjob / af_rule / 1a NETWORK_SECURITY_LOG_SQL 的 StarRocks 语句。
-- 旧语句：all.sql L1183–L1294（Hive）。转换依据：docs/StarRocks语句转换规则.md。
-- 窗口：insertdate = '2026-10-01' 是 all.sql 的实验日期（旧 DAY=20261001），不是生产调度参数；生产取昨天。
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
--   DAY=20261001                -> insertdate = '2026-10-01'（DEC-016）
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
   WHERE insertdate = '2026-10-01'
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
````

**attack-ip-af-rule-network-security-starrocks-const.sql**

````sql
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
     -- 低可信规则：custom_upload 未同步时不施加（等价于子查询 0 行）。同步后恢复 NOT IN (SELECT ... low_trusted_*)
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
````

**@stmt 16 | attack-ip-analysis-cronjob | 5b) WEAK_PASSWORD_SQL**

````sql
-- @stmt 16 | attack-ip-analysis-cronjob | 5b) WEAK_PASSWORD_SQL
-- 表：sodl.network_security_log（缺少新平台表名）
-- DEC-016 日期；方言：collect_set 改为 array_agg(DISTINCT ...)，regexp_extract 两参数补组号 1
-- 该语句不读 default.ods_custom_upload_data，所以不受其未同步影响
-- DEC-009：threatclass、threattype 经 cast 后比较，无需额外处理
select
  'weak_password_log' as log_type,
  srcip as ip,
  count(distinct pwd) as pwd_num,
  array_agg(DISTINCT pwd) as pwd_list
from
(
  SELECT
    srcip,
    regexp_extract(requesthead, '(pwd|password)=([^&; ]+)', 2) as pwd
  FROM sodl.network_security_log
  WHERE insertdate = '2026-10-01'
    AND regexp_extract(srcip, '^((0\\.0\\.0\\.0)|(127\\.0\\.0\\.1)|(localhost)|(10\\.)|(172\\.1[6-9]\\.)|(172\\.2[0-9]\\.)|(172\\.3[0-1]\\.)|(192\\.168\\.))', 1) = ''
    AND regexp_extract(srcip, '^(\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3})$', 1) != ''
    AND concat_ws('-',cast(threatclass as String),
                        cast(threattype as String)) in ('94-4')
    and regexp_extract(requesthead, '(pwd|password)=([^&; ]+)', 2) != ''
  union
  SELECT
    srcip,
    regexp_extract(requestbody, '(pwd|password)=([^&; ]+)', 2)  as pwd
  FROM sodl.network_security_log
  WHERE insertdate = '2026-10-01'
    AND regexp_extract(srcip, '^((0\\.0\\.0\\.0)|(127\\.0\\.0\\.1)|(localhost)|(10\\.)|(172\\.1[6-9]\\.)|(172\\.2[0-9]\\.)|(172\\.3[0-1]\\.)|(192\\.168\\.))', 1) = ''
    AND regexp_extract(srcip, '^(\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3})$', 1) != ''
    AND concat_ws('-',cast(threatclass as String),
                        cast(threattype as String)) in ('94-4')
    and regexp_extract(requestbody, '(pwd|password)=([^&; ]+)', 2) != ''
)a
group by srcip;
````

**@stmt 17 | attack-ip-analysis-cronjob | 6) WIKI_RELATED_SQL**

````sql
-- @stmt 17 | attack-ip-analysis-cronjob | 6) WIKI_RELATED_SQL
-- 表：sodl.network_security_log（缺少新平台表名）
-- DEC-016：day=20261001 改为 insertdate = '2026-10-01'；输出列 day 写成 insertdate AS day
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
FROM sodl.network_security_log
WHERE insertdate = '2026-10-01'
AND (length(requesthead) + length(requestbody)) > 10
AND regexp_extract(srcip, '^((0\\.0\\.0\\.0)|(127\\.0\\.0\\.1)|(localhost)|(10\\.)|(172\\.1[6-9]\\.)|(172\\.2[0-9]\\.)|(172\\.3[0-1]\\.)|(192\\.168\\.))', 1) = ''
AND (requesthead != '' OR requestbody != '')
AND (regexp_extract(requesthead, '[^a-zA-Z](wget|curl|downloadfile|downloadstring|powershell|certutil|bitsadmin|mshta|ncat|msiexec|msxsl|rundll32|regsvr32|tftp|ipc$|pubprn.vbs|wmiexec|psexec|ftp:|jndi:|ldap:|rmi:)[^a-zA-Z0-9)_;,|]', 1) != ''
    OR
    regexp_extract(requestbody, '[^a-zA-Z](wget|curl|downloadfile|downloadstring|powershell|certutil|bitsadmin|mshta|ncat|msiexec|msxsl|rundll32|regsvr32|tftp|ipc$|pubprn.vbs|wmiexec|psexec|ftp:|jndi:|ldap:|rmi:)[^a-zA-Z0-9)_;,|]', 1) != '');
````


---

## 16. `topthreat_hot_stat`

状态：917：保留。用户确认执行通过（ACT-054）

调度时间：每小时一次，在每小时的第 7 分钟。取数窗口是调度时间往前 2 小时（all.sql 注释：`coord:nominalTime() - 2HOUR`）

单次运行时间：最长子任务 3 分 48 秒；各子任务合计 10 分 36 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 202.8 vcore / 819.3 GB，顺序口径 67.5 vcore / 272.8 GB；每天累计 286.4 vcore·小时、1156.9 GB·小时；调度 `07 * * * *`，每天 24 次。

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| blcak_file_stat | tez | 07 * * * * | 3 分 39 秒 | 24667215 | 5960 | 27.2 | 110.0 | - |
| blcak_url_stat | tez | - | 3 分 9 秒 | 60947554 | 14657 | 77.6 | 314.9 | - |
| black_domain_stat | tez | - | 3 分 48 秒 | 92080199 | 22344 | 98.0 | 394.4 | - |

### 旧 SQL（all.sql L1983–L2224）

````sql
# topthreat_hot_stat — 黑域名统计 SQL

> 源文件: `oozie-sz/oozie_projects/jobs/ShenZhen/topthreat_hot_stat/code/black_domain_stat.yaml`
> Shell: `black_domain_stat.sh`
> output: `mongo-int.db_statistic.tb_original_domain_stat`
> processor_module: `topthreat_domain_stat`
> 调度: 每小时第 7 分钟（`07 * * * *`），取数窗口 `coord:nominalTime() - 2HOUR`
> 说明: `${day}` / `${hour}` 为占位符，由 shell 传入实际值替换

```sql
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
      WHERE log_app_id IN ('domain-proxy-svc' ,
                           'cloudcheck')
        AND module_id IN ('domain-proxy-svc' ,
                          'CloudCheck')
        AND str1 IN ('VNGAF' ,
                     'NGAF' ,
                     'EDR' ,
                     'EDR_BOTNET' ,
                     'SIP' ,
                     'SIP_SMTP' ,
                     'SIP_SMB' ,
                     'AC' ,
                     'VAC' ,
                     'CWPP' ,
                     'SASE' ,
                     'EDR_WEBSITE' ,
                     'EDR_NPE' ,
                     'EDR_CLOUD_IDENTIFY' ,
                     'EDR_PK')
        AND long1 = 0
        AND get_json_object(str10_tmp, "$.info.attr")='0'
        AND day = ${day}
        AND hour = ${hour} ) a
   WHERE domain IS NOT NULL
     AND domain NOT IN ('',
                        '-')
   GROUP BY domain,
            devid

   UNION ALL

    SELECT domain,
           devid,
           sum(log_num) AS domain_num
    FROM
      (SELECT split(split(url, '//')[size(split(url, '//')) -1], '/')[0] AS domain,
              MANAGE AS devid,
              log_num
       FROM sodl.network_security_log
       WHERE url IS NOT NULL
         AND url NOT IN ('',
                         '-')
         AND day = ${day}
         AND hour = ${hour})t
    WHERE domain IS NOT NULL
      AND domain != ''
    GROUP BY domain,
             devid

   UNION ALL

   SELECT ioc AS domain,
          manage AS devid,
          sum(record_count) AS domain_num
   FROM sodl.sip_iocstat_log
   WHERE ioc_type = 'domain'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('',
                     '-')
     AND day = ${day}
     AND hour = ${hour}
   GROUP BY ioc,
            manage ) t
GROUP BY domain,
         devid
ORDER BY domain_num DESC
LIMIT 100000
```

## 依赖 sodl 且用 hour 过滤的分支

| # | 源表 | 位置 | 说明 |
|---|------|------|------|
| 1 | `sodl.network_security_log` | black_domain_stat.yaml:56-61 | split url 剥出 domain，按 domain+devid 聚合 |
| 2 | `sodl.sip_iocstat_log` | black_domain_stat.yaml:72-78 | `ioc_type='domain'`，按 ioc+manage 聚合 |

# topthreat_hot_stat — 黑文件统计 SQL

> 源文件: `oozie-sz/oozie_projects/jobs/ShenZhen/topthreat_hot_stat/code/black_file_stat.yaml`
> Shell: `black_file_stat.sh`
> output: `mongo-int.db_statistic.tb_original_file_stat`
> processor_module: `file_processor`
> 调度: 每小时第 7 分钟（`07 * * * *`），取数窗口 `coord:nominalTime() - 2HOUR`
> 说明: `${day}` / `${hour}` 为占位符，由 shell 传入实际值替换

```sql
SELECT md5,
       count(1) AS md5_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT lower(get_json_object(str10_tmp, "$.filemd5")) AS md5,
          get_json_object(str10_tmp, "$.info.attr") AS attr,
          str2 AS devid
   FROM default.log_audit_source LATERAL VIEW explode(default.format_json_list(regexp_replace(str10, '[\\]+"', '"'))) str10_tbl AS str10_tmp
   WHERE log_app_id = 'analysis-proxy-api'
     AND module_id IN ('file_hash' ,
                       'file_scan')
     AND str1 IN ('VNGAF' ,
                  'NGAF' ,
                  'EDR' ,
                  'EDR_BOTNET' ,
                  'SIP' ,
                  'SIP_SMTP' ,
                  'SIP_SMB' ,
                  'AC' ,
                  'VAC' ,
                  'CWPP' ,
                  'SASE' ,
                  'EDR_WEBSITE' ,
                  'EDR_NPE' ,
                  'EDR_CLOUD_IDENTIFY' ,
                  'EDR_PK')
     AND long1 = 0
     AND day = ${day}
     AND hour = ${hour}) a
WHERE md5 IS NOT NULL
  AND md5 NOT IN ('',
                  '-')
  AND attr='0'
GROUP BY md5,
         devid
ORDER BY md5_num DESC
LIMIT 100000
```

## 说明

- **不使用 sodl 库**，仅依赖 `default.log_audit_source`。
- 与 domain/url 维度的差异：`log_app_id = 'analysis-proxy-api'`、`module_id IN ('file_hash','file_scan')`、取 `$.filemd5` 字段、仅校验 `attr='0'`（不含 `long1=0`）。

# topthreat_hot_stat — 黑URL统计 SQL

> 源文件: `oozie-sz/oozie_projects/jobs/ShenZhen/topthreat_hot_stat/code/blcak_url_stat.yaml`（文件名拼写为历史遗留 `blcak`）
> Shell: `black_url_stat.sh`
> output: `mongo-int.db_statistic.tb_original_url_stat`
> processor_module: `topthreat_url_stat`
> 调度: 每小时第 7 分钟（`07 * * * *`），取数窗口 `coord:nominalTime() - 2HOUR`
> 说明: `${day}` / `${hour}` 为占位符，由 shell 传入实际值替换

```sql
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
      WHERE log_app_id IN ('url-proxy-svc' ,
                           'cloudcheck')
        AND module_id IN ('url-proxy-svc' ,
                          'CloudCheck')
        AND str1 IN ('VNGAF' ,
                     'NGAF' ,
                     'EDR' ,
                     'EDR_BOTNET' ,
                     'SIP' ,
                     'SIP_SMTP' ,
                     'SIP_SMB' ,
                     'AC' ,
                     'VAC' ,
                     'CWPP' ,
                     'SASE' ,
                     'EDR_WEBSITE' ,
                     'EDR_NPE' ,
                     'EDR_CLOUD_IDENTIFY' ,
                     'EDR_PK')
        AND long1 = 0
        AND get_json_object(str10_tmp, "$.info.attr")='0'
        AND day = ${day}
        AND hour = ${hour} ) a
   WHERE url IS NOT NULL
     AND url NOT IN ('',
                     '-')
   GROUP BY url,
            devid

   UNION ALL

   SELECT url,
          manage AS devid,
          sum(log_num) AS url_num
   FROM sodl.network_security_log
   WHERE url IS NOT NULL
     AND url NOT IN ('',
                     '-')
     AND day = ${day}
     AND hour = ${hour}
   GROUP BY url,
            manage

   UNION ALL

   SELECT ioc AS url,
          manage AS devid,
          sum(record_count) AS url_num
   FROM sodl.sip_iocstat_log
   WHERE ioc_type = 'url'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('',
                     '-')
     AND day = ${day}
     AND hour = ${hour}
   GROUP BY ioc,
            manage ) t
GROUP BY url,
         devid
ORDER BY url_num DESC
LIMIT 100000
```

## 依赖 sodl 且用 hour 过滤的分支

| # | 源表 | 位置 | 说明 |
|---|------|------|------|
| 1 | `sodl.network_security_log` | blcak_url_stat.yaml:52-57 | 直接取 url，按 url+manage 聚合 |
| 2 | `sodl.sip_iocstat_log` | blcak_url_stat.yaml:66-72 | `ioc_type='url'`，按 ioc+manage 聚合 |
````

### StarRocks 语句

**@stmt 5 | topthreat_hot_stat | black_domain_stat**

````sql
-- @stmt 5 | topthreat_hot_stat | black_domain_stat
-- 表：csc.ods_csc_log_audit；sodl.network_security_log；sodl.sip_iocstat_log（sodl 表缺少新平台表名）
-- DEC-014/015/016/017/020/021/022/023：详见 outputs/topthreat-hot-stat-starrocks.sql 头部
-- UDF `default`.format_json_list 原样保留（DEC-023）
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */ domain,
       sum(domain_num) AS domain_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT domain,
          devid,
          count(1) AS domain_num
   FROM
     (SELECT lower(get_json_object(str10_tmp, '$.domain')) AS domain,
             str2 AS devid
      FROM csc.ods_csc_log_audit,
           unnest(`default`.format_json_list(regexp_replace(str10, '\\\\+"', '"'))) AS str10_tbl(str10_tmp)
      WHERE app_id IN ('domain-proxy-svc', 'cloudcheck')
        AND module_id IN ('domain-proxy-svc', 'CloudCheck')
        AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                     'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                     'EDR_CLOUD_IDENTIFY', 'EDR_PK')
        AND long1 = 0
        AND get_json_object(str10_tmp, '$.info.attr') = '0'
        AND day = 20261001
        AND hour = 0) a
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
      FROM sodl.network_security_log
      WHERE url IS NOT NULL
        AND url NOT IN ('', '-')
        AND insertdate = '2026-10-01'
        AND hour(from_unixtime(inserttimestamp)) = 0) t
   WHERE domain IS NOT NULL
     AND domain != ''
   GROUP BY domain, devid

   UNION ALL

   SELECT ioc AS domain,
          deviceId AS devid,
          sum(record_count) AS domain_num
   FROM sodl.sip_iocstat_log
   WHERE ioc_type = 'domain'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('', '-')
     AND insertdate = '2026-10-01'
     AND hour(from_unixtime(inserttimestamp)) = 0
   GROUP BY ioc, deviceId) t
GROUP BY domain, devid
ORDER BY domain_num DESC
LIMIT 100000;
````

**@stmt 6 | topthreat_hot_stat | blcak_file_stat**

````sql
-- @stmt 6 | topthreat_hot_stat | blcak_file_stat
-- 表：csc.ods_csc_log_audit；sodl.network_security_log；sodl.sip_iocstat_log（sodl 表缺少新平台表名）
-- DEC-014/015/016/017/020/021/022/023：详见 outputs/topthreat-hot-stat-starrocks.sql 头部
-- UDF `default`.format_json_list 原样保留（DEC-023）
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */ md5,
       count(1) AS md5_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT lower(get_json_object(str10_tmp, '$.filemd5')) AS md5,
          get_json_object(str10_tmp, '$.info.attr') AS attr,
          str2 AS devid
   FROM csc.ods_csc_log_audit,
        unnest(`default`.format_json_list(regexp_replace(str10, '\\\\+"', '"'))) AS str10_tbl(str10_tmp)
   WHERE app_id = 'analysis-proxy-api'
     AND module_id IN ('file_hash', 'file_scan')
     AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                  'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                  'EDR_CLOUD_IDENTIFY', 'EDR_PK')
     AND long1 = 0
     AND day = 20261001
     AND hour = 0) a
WHERE md5 IS NOT NULL
  AND md5 NOT IN ('', '-')
  AND attr = '0'
GROUP BY md5, devid
ORDER BY md5_num DESC
LIMIT 100000;
````

**@stmt 7 | topthreat_hot_stat | blcak_url_stat**

````sql
-- @stmt 7 | topthreat_hot_stat | blcak_url_stat
-- 表：csc.ods_csc_log_audit；sodl.network_security_log；sodl.sip_iocstat_log（sodl 表缺少新平台表名）
-- DEC-014/015/016/017/020/021/022/023：详见 outputs/topthreat-hot-stat-starrocks.sql 头部
-- UDF `default`.format_json_list 原样保留（DEC-023）
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */ url,
       sum(url_num) AS url_num,
       count(DISTINCT devid) AS device_num
FROM
  (SELECT url,
          devid,
          count(1) AS url_num
   FROM
     (SELECT lower(get_json_object(str10_tmp, '$.url')) AS url,
             str2 AS devid
      FROM csc.ods_csc_log_audit,
           unnest(`default`.format_json_list(regexp_replace(str10, '\\\\+"', '"'))) AS str10_tbl(str10_tmp)
      WHERE app_id IN ('url-proxy-svc', 'cloudcheck')
        AND module_id IN ('url-proxy-svc', 'CloudCheck')
        AND str1 IN ('VNGAF', 'NGAF', 'EDR', 'EDR_BOTNET', 'SIP', 'SIP_SMTP', 'SIP_SMB',
                     'AC', 'VAC', 'CWPP', 'SASE', 'EDR_WEBSITE', 'EDR_NPE',
                     'EDR_CLOUD_IDENTIFY', 'EDR_PK')
        AND long1 = 0
        AND get_json_object(str10_tmp, '$.info.attr') = '0'
        AND day = 20261001
        AND hour = 0) a
   WHERE url IS NOT NULL
     AND url NOT IN ('', '-')
   GROUP BY url, devid

   UNION ALL

   SELECT url,
          deviceId AS devid,
          count(1) AS url_num
   FROM sodl.network_security_log
   WHERE url IS NOT NULL
     AND url NOT IN ('', '-')
     AND insertdate = '2026-10-01'
     AND hour(from_unixtime(inserttimestamp)) = 0
   GROUP BY url, deviceId

   UNION ALL

   SELECT ioc AS url,
          deviceId AS devid,
          sum(record_count) AS url_num
   FROM sodl.sip_iocstat_log
   WHERE ioc_type = 'url'
     AND ioc IS NOT NULL
     AND ioc NOT IN ('', '-')
     AND insertdate = '2026-10-01'
     AND hour(from_unixtime(inserttimestamp)) = 0
   GROUP BY ioc, deviceId) t
GROUP BY url, devid
ORDER BY url_num DESC
LIMIT 100000;
````


---

## 17. `dashboard-stats-job`

状态：917：保留。已转换（本机验证），无用户确认记录

调度时间：每小时一次，在每小时的第 1 分钟

单次运行时间：最长子任务 2 分 55 秒；各子任务合计 7 分 27 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 128.1 vcore / 522.7 GB，顺序口径 21.9 vcore / 89.3 GB；每天累计 65.2 vcore·小时、266.0 GB·小时；调度 `1 * * * *`，每天 24 次。

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| DEVICE_STATS_SQL | tez | 1 * * * * | 1 分 39 秒 | 4204875 | 1004 | 10.1 | 41.5 | - |
| IP_SECURITY_SQL | tez | - | 1 分 40 秒 | 7890698 | 1882 | 18.8 | 77.1 | - |
| DOMAIN_SECURITY_SQL | tez | - | 50 秒 | 13078388 | 3131 | 62.6 | 255.4 | - |
| URL_SECURITY_SQL | tez | - | 2 分 55 秒 | 14022017 | 3368 | 19.2 | 78.2 | - |
| FILE_SECURITY_SQL | tez | - | 23 秒 | 1660490 | 398 | 17.3 | 70.5 | - |

### 旧 SQL（917 梳理 CSV（all.sql 不含该任务））

````sql
-- DEVICE_STATS_SQL（917 梳理 CSV 第 39 行）
SELECT product,
count(DISTINCT(dev_id)) as dev_num
FROM default.ods_devicemanager_deviceinfo
GROUP BY product

-- IP_SECURITY_SQL（917 梳理 CSV 第 43 行）
SELECT t1.threatclass as threatclass,
t1.threattype as threattype,
t1.threatsubtype as threatsubtype,
t1.producttype as producttype,
t1.url as ioc,
regexp_extract(t2.customer_info, 'city=(.*?)[,}]', 1) AS city,
regexp_extract(t2.customer_info, 'ip=(.*?)[,}]', 1) AS ip
FROM sodl.network_security_log t1
LEFT JOIN default.ods_devicemanager_deviceinfo t2 ON t1.manage = t2.dev_id
WHERE t1.reqruleid >='14000000'
AND t1.reqruleid < '14999999'
AND t1.titype = 2
AND t1.threatclass=209
AND t1.threattype NOT IN (9,
14,
15)
AND t1.producttype != 'NULL'
AND t1.manage != 'NULL'
AND t1.url != 'NULL'
AND t2.customer_info != 'NULL'
AND t1.DAY = 20250825
AND t1.hour = 1
LIMIT 1000

-- DOMAIN_SECURITY_SQL（917 梳理 CSV 第 66 行）
SELECT t1.threatclass as threatclass,
t1.threattype as threattype,
t1.threatsubtype as threatsubtype,
t1.producttype as producttype,
t1.url as ioc,
regexp_extract(t2.customer_info, 'city=(.*?)[,}]', 1) AS city,
regexp_extract(t2.customer_info, 'ip=(.*?)[,}]', 1) AS ip
FROM sodl.network_security_log t1
LEFT JOIN default.ods_devicemanager_deviceinfo t2 ON t1.manage = t2.dev_id
WHERE t1.reqruleid >='14000000'
AND t1.reqruleid < '14999999'
AND t1.titype = 0
AND t1.threatclass=209
AND t1.threattype NOT IN (9,
14,
15)
AND t1.producttype != 'NULL'
AND t1.manage != 'NULL'
AND t1.url != 'NULL'
AND t2.customer_info != 'NULL'
AND t1.DAY = 20250825
AND t1.hour = 1
LIMIT 1000

-- URL_SECURITY_SQL（917 梳理 CSV 第 89 行）
SELECT t1.threatclass as threatclass,
t1.threattype as threattype,
t1.threatsubtype as threatsubtype,
t1.producttype as producttype,
t1.url as ioc,
regexp_extract(t2.customer_info, 'city=(.*?)[,}]', 1) AS city,
regexp_extract(t2.customer_info, 'ip=(.*?)[,}]', 1) AS ip
FROM sodl.network_security_log t1
LEFT JOIN default.ods_devicemanager_deviceinfo t2 ON t1.manage = t2.dev_id
WHERE t1.reqruleid >='14000000'
AND t1.reqruleid < '14999999'
AND t1.titype = 1
AND t1.threatclass=214
AND t1.threattype NOT IN (2,
3)
AND t1.producttype != 'NULL'
AND t1.manage != 'NULL'
AND t1.dstip != 'NULL'
AND t1.url != 'NULL'
AND t2.customer_info != 'NULL'
AND t1.DAY = 20250825
AND t1.hour = 1
LIMIT 1000

-- FILE_SECURITY_SQL（917 梳理 CSV 第 112 行）
SELECT t1.threatclass as threatclass,
t1.threattype as threattype,
t1.threatsubtype as threatsubtype,
t1.producttype as producttype,
t1.filemd5 as ioc,
regexp_extract(t2.customer_info, 'city=(.*?)[,}]', 1) AS city,
regexp_extract(t2.customer_info, 'ip=(.*?)[,}]', 1) AS ip
FROM sodl.endpoint_security_log t1
LEFT JOIN default.ods_devicemanager_deviceinfo t2 ON t1.manage = t2.dev_id
WHERE t1.threatclass=209
AND t1.threattype NOT IN (9,
14,
15)
AND t1.producttype != 'NULL'
AND t1.manage != 'NULL'
AND t1.filemd5 != 'NULL'
AND t1.filemd5 != ''
AND t2.customer_info != 'NULL'
AND t1.DAY = 20250825
AND t1.hour = 1
LIMIT 1000
````

### StarRocks 语句

**@stmt 11 | dashboard-stats-job | DEVICE_STATS_SQL**

````sql
-- @stmt 11 | dashboard-stats-job | DEVICE_STATS_SQL
-- 表：`default`.ods_devicemanager_deviceinfo（缺少新平台表名）
-- 来源：917 梳理 CSV
-- `default` 是 StarRocks 保留字，库名加反引号
SELECT product,
count(DISTINCT(dev_id)) as dev_num
FROM `default`.ods_devicemanager_deviceinfo
GROUP BY product;
````

**@stmt 12 | dashboard-stats-job | IP_SECURITY_SQL**

````sql
-- @stmt 12 | dashboard-stats-job | IP_SECURITY_SQL
-- 表：sodl.network_security_log；`default`.ods_devicemanager_deviceinfo（均缺少新平台表名）
-- 来源：917 梳理 CSV 的 dashboard-stats-job（该任务不在 all.sql，无 all.sql 版本可对照）
-- DEC-016：t1.DAY = 20250825 与 t1.hour = 1 改为 insertdate = '2025-08-25' 与 hour(from_unixtime(t1.inserttimestamp)) = 1；日期是 CSV 里的固定值，不是调度参数
-- DEC-021：t1.manage 改为 t1.deviceId
-- default.ods_devicemanager_deviceinfo 缺少新平台表名，`default` 是 StarRocks 保留字，库名加反引号
-- DEC-009：reqruleid 的字符串比较、titype/threatclass/threattype 的数值比较需要按实际编码转换，未加 CAST
SELECT t1.threatclass as threatclass,
t1.threattype as threattype,
t1.threatsubtype as threatsubtype,
t1.producttype as producttype,
t1.url as ioc,
regexp_extract(t2.customer_info, 'city=(.*?)[,}]', 1) AS city,
regexp_extract(t2.customer_info, 'ip=(.*?)[,}]', 1) AS ip
FROM sodl.network_security_log t1
LEFT JOIN `default`.ods_devicemanager_deviceinfo t2 ON t1.deviceId = t2.dev_id
WHERE t1.reqruleid >='14000000'
AND t1.reqruleid < '14999999'
AND t1.titype = 2
AND t1.threatclass=209
AND t1.threattype NOT IN (9,
14,
15)
AND t1.producttype != 'NULL'
AND t1.deviceId != 'NULL'
AND t1.url != 'NULL'
AND t2.customer_info != 'NULL'
AND t1.insertdate = '2025-08-25'
AND hour(from_unixtime(t1.inserttimestamp)) = 1
LIMIT 1000;
````

**@stmt 13 | dashboard-stats-job | DOMAIN_SECURITY_SQL**

````sql
-- @stmt 13 | dashboard-stats-job | DOMAIN_SECURITY_SQL
-- 表：sodl.network_security_log；`default`.ods_devicemanager_deviceinfo（均缺少新平台表名）
-- 来源：917 梳理 CSV 的 dashboard-stats-job（该任务不在 all.sql，无 all.sql 版本可对照）
-- DEC-016：t1.DAY = 20250825 与 t1.hour = 1 改为 insertdate = '2025-08-25' 与 hour(from_unixtime(t1.inserttimestamp)) = 1；日期是 CSV 里的固定值，不是调度参数
-- DEC-021：t1.manage 改为 t1.deviceId
-- default.ods_devicemanager_deviceinfo 缺少新平台表名，`default` 是 StarRocks 保留字，库名加反引号
-- DEC-009：reqruleid 的字符串比较、titype/threatclass/threattype 的数值比较需要按实际编码转换，未加 CAST
SELECT t1.threatclass as threatclass,
t1.threattype as threattype,
t1.threatsubtype as threatsubtype,
t1.producttype as producttype,
t1.url as ioc,
regexp_extract(t2.customer_info, 'city=(.*?)[,}]', 1) AS city,
regexp_extract(t2.customer_info, 'ip=(.*?)[,}]', 1) AS ip
FROM sodl.network_security_log t1
LEFT JOIN `default`.ods_devicemanager_deviceinfo t2 ON t1.deviceId = t2.dev_id
WHERE t1.reqruleid >='14000000'
AND t1.reqruleid < '14999999'
AND t1.titype = 0
AND t1.threatclass=209
AND t1.threattype NOT IN (9,
14,
15)
AND t1.producttype != 'NULL'
AND t1.deviceId != 'NULL'
AND t1.url != 'NULL'
AND t2.customer_info != 'NULL'
AND t1.insertdate = '2025-08-25'
AND hour(from_unixtime(t1.inserttimestamp)) = 1
LIMIT 1000;
````

**@stmt 14 | dashboard-stats-job | URL_SECURITY_SQL**

````sql
-- @stmt 14 | dashboard-stats-job | URL_SECURITY_SQL
-- 表：sodl.network_security_log；`default`.ods_devicemanager_deviceinfo（均缺少新平台表名）
-- 来源：917 梳理 CSV 的 dashboard-stats-job（该任务不在 all.sql，无 all.sql 版本可对照）
-- DEC-016：t1.DAY = 20250825 与 t1.hour = 1 改为 insertdate = '2025-08-25' 与 hour(from_unixtime(t1.inserttimestamp)) = 1；日期是 CSV 里的固定值，不是调度参数
-- DEC-021：t1.manage 改为 t1.deviceId
-- default.ods_devicemanager_deviceinfo 缺少新平台表名，`default` 是 StarRocks 保留字，库名加反引号
-- DEC-009：reqruleid 的字符串比较、titype/threatclass/threattype 的数值比较需要按实际编码转换，未加 CAST
SELECT t1.threatclass as threatclass,
t1.threattype as threattype,
t1.threatsubtype as threatsubtype,
t1.producttype as producttype,
t1.url as ioc,
regexp_extract(t2.customer_info, 'city=(.*?)[,}]', 1) AS city,
regexp_extract(t2.customer_info, 'ip=(.*?)[,}]', 1) AS ip
FROM sodl.network_security_log t1
LEFT JOIN `default`.ods_devicemanager_deviceinfo t2 ON t1.deviceId = t2.dev_id
WHERE t1.reqruleid >='14000000'
AND t1.reqruleid < '14999999'
AND t1.titype = 1
AND t1.threatclass=214
AND t1.threattype NOT IN (2,
3)
AND t1.producttype != 'NULL'
AND t1.deviceId != 'NULL'
AND t1.dstip != 'NULL'
AND t1.url != 'NULL'
AND t2.customer_info != 'NULL'
AND t1.insertdate = '2025-08-25'
AND hour(from_unixtime(t1.inserttimestamp)) = 1
LIMIT 1000;
````

**@stmt 15 | dashboard-stats-job | FILE_SECURITY_SQL**

````sql
-- @stmt 15 | dashboard-stats-job | FILE_SECURITY_SQL
-- 表：sodl.endpoint_security_log；`default`.ods_devicemanager_deviceinfo（均缺少新平台表名）
-- 来源：917 梳理 CSV 的 dashboard-stats-job（该任务不在 all.sql，无 all.sql 版本可对照）
-- DEC-016：t1.DAY = 20250825 与 t1.hour = 1 改为 insertdate = '2025-08-25' 与 hour(from_unixtime(t1.inserttimestamp)) = 1；日期是 CSV 里的固定值，不是调度参数
-- DEC-021：t1.manage 改为 t1.deviceId
-- default.ods_devicemanager_deviceinfo 缺少新平台表名，`default` 是 StarRocks 保留字，库名加反引号
-- DEC-009：reqruleid 的字符串比较、titype/threatclass/threattype 的数值比较需要按实际编码转换，未加 CAST
SELECT t1.threatclass as threatclass,
t1.threattype as threattype,
t1.threatsubtype as threatsubtype,
t1.producttype as producttype,
t1.filemd5 as ioc,
regexp_extract(t2.customer_info, 'city=(.*?)[,}]', 1) AS city,
regexp_extract(t2.customer_info, 'ip=(.*?)[,}]', 1) AS ip
FROM sodl.endpoint_security_log t1
LEFT JOIN `default`.ods_devicemanager_deviceinfo t2 ON t1.deviceId = t2.dev_id
WHERE t1.threatclass=209
AND t1.threattype NOT IN (9,
14,
15)
AND t1.producttype != 'NULL'
AND t1.deviceId != 'NULL'
AND t1.filemd5 != 'NULL'
AND t1.filemd5 != ''
AND t2.customer_info != 'NULL'
AND t1.insertdate = '2025-08-25'
AND hour(from_unixtime(t1.inserttimestamp)) = 1
LIMIT 1000;
````


---

## 18. `gnn-domain-hive-query-cronjob`

状态：917：保留。读 csc.ods_csc_ioc_vertex（ACT-049，2026-10-19 记录未同步，之后无更新记录）。无 StarRocks 语句

调度时间：每小时一次，在每小时的第 30 分钟

单次运行时间：11 分 30 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 13.0 vcore / 52.4 GB，顺序口径 13.0 vcore / 52.4 GB；每天累计 60.0 vcore·小时、241.0 GB·小时；调度 `30 * * * *`，每天 24 次。

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| / | tez | 30 * * * * | 11 分 30 秒 | 37019654 | 8999 | 13.0 | 52.4 | - |

### 旧 SQL（917 梳理 CSV（all.sql 不含该任务））

````sql
-- (未命名)（917 梳理 CSV 第 38 行）
SELECT DISTINCT key FROM csc.ods_csc_ioc_vertex WHERE graph_type='Domain' and atime>=1756202400 and atime<1756206000 and utime>=1755601200 and str1 in ('2','3','4')
````

### StarRocks 语句

未转换。


---

## 19. `ati-relations-loader-job`

状态：917：保留。Spark 加载任务，917 里没有 SQL；输出点表 csc.ods_csc_ioc_vertex、边表 csc.ods_csc_ioc_edge（DEC-007、DEC-008）

调度时间：load_tag2hive、load_edge2hive：常驻进程，持续运行；AtiRelationsLoader-iocEdges、AtiRelationsLoader-iocTags：每小时一次，在每小时的第 6 分钟

单次运行时间：最长子任务 1 分 39 秒；各子任务合计 3 分 13 秒

### 旧平台资源

- 运行期间平均占用（`outputs/yarn-resource-by-service.tsv`）：并行口径 10.4 vcore / 29.4 GB，顺序口径 5.2 vcore / 14.7 GB；每天累计 6.7 vcore·小时、18.9 GB·小时；调度 `6 * * * *`，每天 24 次。

| 子任务 | task type | 调度 | 运行时间 | ARA-MB-seconds | ARA-vcore-seconds | 平均 vcore | 平均 GB | 常驻：集群占比% / container / CPU / memory(MB) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| load_tag2hive | spark | 常驻 | / | / | / | / | / | 1.4 / 6 / 6 / 32768 |
| load_edge2hive | spark | 常驻 | / | / | / | / | / | 1.4 / 6 / 6 / 32678 |
| AtiRelationsLoader-iocEdges | spark | 6 * * * * | 1 分 39 秒 | 1450978 | 499 | 5.0 | 14.3 | - |
| AtiRelationsLoader-iocTags | spark | 6 * * * * | 1 分 34 秒 | 1450791 | 501 | 5.3 | 15.1 | - |

### 旧 SQL（无）

917 梳理 CSV 和 `all.sql` 里都没有该任务的 SQL。


### StarRocks 语句

未转换。

