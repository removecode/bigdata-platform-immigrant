# 保留业务 StarRocks SQL 交付清单

依据：`DEC-012` 可迁移范围、`docs/StarRocks语句转换规则.md`。用户 2026-12-05 称新平台表已齐全；下列为仓库内**已改写且本机实验库执行**的集合（合成数据，非生产行数）。

**评估窗口（本版 SQL 已写死）：`2026-12-07`（Asia/Shanghai 昨天）**；`sodl.*` 用 `insertdate = '2026-12-07'`，`csc` 审计用 `day = 20261207` 等。生产请按调度日再改。一键改窗：`python3 scripts/set_sr_eval_window_20261204_05.py`（默认取 Shanghai 昨天）。

## 一键本机复跑

```bash
bash lab/udf-sr/build.sh && python3 lab/udf-sr/register.py   # topthreat 需要 UDF
python3 lab/run_business_all.py
```

结果：`outputs/business-all-starrocks-execution.tsv`、`outputs/migratable-tasks-starrocks-results.tsv`。

## 主交付（生产 COPY 用）

| 文件 | 内容 |
|------|------|
| **`outputs/business-all-starrocks.sql`** | **18 条**：`migratable-tasks-starrocks.sql` 17 条 + **attack-ip 1a** |
| **`outputs/business-all-starrocks-paimon.sql`** | 同上，表名加 `paimon.` 前缀（`paimon.ti.*` 已存在的不重复） |
| `outputs/migratable-tasks-starrocks.sql` | 与合集 1–17 相同，供 `lab/run_migratable.py` 解析 |
| `outputs/attack-ip-af-rule-network-security-starrocks.sql` | attack-ip **1a** 单独文件（含 `paimon.ti` custom_upload） |
| `outputs/attack-ip-af-rule-network-security-starrocks-const.sql` | 无 custom_upload 表时的常量版 |

### 18 条对应任务

| @stmt | 任务 | 段 |
|------|------|-----|
| 1 | filter-layout-ip-seg-stat-prc | hive_sql |
| 2–4 | domain/ip-security-log-etl-prc | C2_IP / INFO / EXTRACT |
| 5–7 | topthreat_hot_stat | domain / file / url |
| 8–10 | top-visit-host-produce-job | dns / ip / url stat |
| 11–15 | dashboard-stats-job | device + 四类 security |
| 16–17 | attack-ip-analysis-cronjob | 5b WEAK_PASSWORD / 6 WIKI |
| **18** | attack-ip-analysis-cronjob | **1a NETWORK_SECURITY_LOG_SQL** |

## 现网 topthreat（用户 YAML / json_each）

与助手版 `@stmt 5–7` **不等价**（ACT-078）。对账用：

- `outputs/topthreat-prod-compare-user-20261204-h13.sql`
- `outputs/topthreat-prod-compare-assistant-20261204-h13.sql`
- `scripts/render_topthreat_reconcile_sql.py --date … --hour …`

## 扩展草稿（未全部纳入 18 条合集）

| 文件 | 说明 |
|------|------|
| `outputs/all-starrocks.sql` | 48 条自动转换草稿（含 DWB 消费者等），`lab/convert_all_to_sr.py` 生成 |
| `outputs/filter-layout-ip-seg-stat-*.sql` | filter-layout 调优/诊断变体 |
| `outputs/dwb-ti-discovery-starrocks.sql` | DWB/TI 探针 |
| `outputs/dwb-consumers-after-starrocks.sql` | DWB 下游消费者子集 |
| `outputs/table-volume-stats-starrocks.sql` | 体量统计 @stat 1–11 |

## 生产执行注意

1. **`SET time_zone = '+08:00'`**；sodl 窗口与 audit `day/hour` 或 `log_time` 按 DEC-011 锁定。
2. 当前合集已用 **`insertdate` / `day` = 昨天（2026-12-07）**；以后上线按调度改（top-visit 为 **T-1**，topthreat 为 **T-2 小时** 等）。
3. 避免 `LIKE '%…%'` 经 MySQLdb 提交；用 `instr` 或 `%%`（见 topthreat 用户 SQL 修复）。
4. 复杂语句保留 `/*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */`（DEC-022/024）。
5. 合集执行证明见 **`outputs/business-all-starrocks-execution.tsv`**（本机 StarRocks 3.5.21）。