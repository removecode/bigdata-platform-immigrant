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

| 平台 | 路径 |
|------|------|
| Hive 原文 | `outputs/topthreat-hot-stat-hive-reconcile-20261203.sql` |
| StarRocks | `outputs/topthreat-hot-stat-starrocks-reconcile-20261203.sql` |
| 原文存档 | `all.sql` L1992–2225 |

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