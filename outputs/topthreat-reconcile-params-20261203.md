# topthreat_hot_stat 新旧对账参数单

**生成依据**：`DEC-011`；任务说明 `log/TOPTHREAT_HOT_STAT_DETAIL.md`。

## 固定窗口（相对聊天日 2026-12-04，Asia/Shanghai）

| 参数 | 旧 Hive | 新 StarRocks |
|------|---------|----------------|
| 日历「昨天」 | `day = 20261203` | audit：`day = 20261203`；sodl：`insertdate = '2026-12-03'` |
| 小时（默认） | `hour = 0` | audit：`hour = 0`；sodl：`hour(from_unixtime(inserttimestamp)) = 0` |
| 时区 | Asia/Shanghai（调度文档） | 与旧侧同一整点对齐 |

**注意**：生产调度为每小时 `:07` 跑 **T-2 小时** 分区（`nominalTime - 2h`），不是「昨天全天一条 SQL」。对账某一 Oozie 批次时，把上表 `hour` 改成该批次的 `mhour`。

## SQL 文件

| 窗口 | Hive | StarRocks（day/hour） | StarRocks（audit 用 log_time，可选） |
|------|------|----------------------|--------------------------------------|
| 2026-12-03 **00** 点 | `outputs/topthreat-hot-stat-hive-reconcile-20261203-h00.sql` | `outputs/topthreat-hot-stat-starrocks-reconcile-20261203-h00.sql` | — |
| 2026-12-03 **09** 点 | `outputs/topthreat-hot-stat-hive-reconcile-20261203-h09.sql` | `outputs/topthreat-hot-stat-starrocks-reconcile-20261203-h09.sql` | `outputs/topthreat-hot-stat-starrocks-reconcile-20261203-h09-audit-logtime.sql` |

无 `-hNN` 后缀的早期文件与 **h00** 等价（`hour=0`）。原文存档：`all.sql` L1992–2225。

### 自定义日期/小时

```bash
python3 scripts/render_topthreat_reconcile_sql.py --date 2026-12-03 --hour 9
python3 scripts/render_topthreat_reconcile_sql.py --date 2026-12-03 --hour 9 --audit-log-time
```

生成 `outputs/topthreat-hot-stat-*-reconcile-YYYYMMDD-hNN.sql`。脚本会打印 `log_time` 窗口与 `inserttimestamp` 的 Unix 秒（Asia/Shanghai）。

**09 点窗口**：`log_time` ∈ `[2026-12-03 09:00:00, 2026-12-03 10:00:00)`；sodl `inserttimestamp` ∈ `[1796259600, 1796263200)`（与上式一致，**推断**：仅当会话/列时区与 +8 一致时与 `hour=9` 等价，见 ACT-078）。

## 业务键与指标（DEC-010 离线对账）

| 子任务 | 业务键 | 指标列 |
|--------|--------|--------|
| black_domain_stat | `domain`, `devid` | `domain_num`, `device_num`（外层） |
| black_file_stat | `md5`, `devid` | `md5_num`, `device_num` |
| blcak_url_stat | `url`, `devid` | `url_num`, `device_num` |

## 已知新旧差异（对账解读用）

1. **sodl `log_num`**：旧 Hive `sum(log_num)`；新 StarRocks `count(1)`（DEC-019，`log_num∈{0,1}` 时等价）。
2. **设备列**：旧 `MANAGE`/`manage`；新 `deviceId AS devid`（DEC-021）。
3. **URL 剥域名**：旧 `split(...)[size(...)-1]`；新 `cardinality` + 下标 1（DEC-017）；边界 URL 可能单行不等。
4. **audit JSON**：UDF `format_json_list` + `unnest`；str10 转义与 Hive `explode` 需抽样核对（ACT-064 类问题）。

## 改小时 / 改日期

在两份 `.sql` 中**同步**替换：

- `20261203` / `'2026-12-03'`
- `hour = 0` / `hour(from_unixtime(inserttimestamp)) = 0`

对账全天：对 `hour` 从 0 到 23 各执行一对 SQL，再按业务键合并或逐小时比对。

## 导出与比对（建议）

1. 旧 Hive、新 SR **各跑三条**（domain / file / url），同一 `hour`。
2. 结果落盘 TSV，列序与 SQL 一致：`entity, entity_num, device_num`（file 为 `md5, md5_num, device_num`）。
3. 按业务键外连接：`domain+devid` / `url+devid` / `md5+devid`；先看行数，再比 `*_num`（允许 sodl 分支因 `log_num` vs `count(1)` 在 `log_num≠1` 时不一致，DEC-019）。
4. audit 若 `day/hour` 与 SR 行数偏小，再用 **audit-logtime** 版只对账 audit 分支行数（ACT-078）；sodl 仍用 `insertdate`+`hour` 或 `inserttimestamp` 范围版。

建议执行顺序：**file**（仅 audit，最快）→ **url** / **domain**（三分支）。