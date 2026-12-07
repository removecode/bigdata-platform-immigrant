-- domain-hit-devnum-cronjob（域名命中设备数统计 / 降误报）— StarRocks SQL（单条 hive_sql）
-- 旧来源：all.sql L291；default.dwb_domain_info + default.ods_custom_upload_data（Hive .format(start, end)）
-- 新表：paimon.ti.dwb_ti_domain_info（devid → manage）；仅 audit 链 src_log = 'domain-proxy-svc'（见 outputs/dwb-consumers-after-starrocks.sql @stmt 5）
-- 自定义上传：paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync（part1/part2/str1 列名沿用，DEC-031）
-- 窗口：day >= 20261107 AND day <= 20261207（30 天，end=调度日 2026-12-07；与 all.sql L284–288 query_interval_day=30 一致）
-- 生产请 SET time_zone = '+08:00'；无 Paimon 前缀时可改为 ti.
-- 本机：python3 lab/run_domain_hit_devnum.py

-- @stmt 1 | hive_sql | 域名命中设备数
SELECT /*+ SET_VAR(new_planner_optimize_timeout = 60000) */
       domain,
       devnum,
       total_times
FROM (
    SELECT domain,
           COUNT(DISTINCT manage) AS devnum,
           COUNT(manage) AS total_times
    FROM paimon.ti.dwb_ti_domain_info
    WHERE `day` >= 20261107 AND `day` <= 20261207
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