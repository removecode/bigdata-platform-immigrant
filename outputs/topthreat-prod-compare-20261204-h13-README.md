# 生产对账：用户版 vs 助手版（同一时间窗）

**时区**：Asia/Shanghai（+08）。执行前建议：

```sql
SET time_zone = '+08:00';
```

**固定窗口**（两侧一致）：

| 参数 | 值 |
|------|-----|
| 日历日 | `2026-12-04` |
| `day`（整数） | `20261204` |
| `hour`（整点分区，13:00–14:00） | `13` |
| `log_time` | `>= '2026-12-04 13:00:00'` 且 `< '2026-12-04 14:00:00'` |
| `insertdate` | `'2026-12-04'` |
| `inserttimestamp`（Unix 秒，+8） | `>= 1796360400` 且 `< 1796364000` |
| `year` / `month` | `2026` / `202612` |

**文件**：

- **SQL-A（你现网写法）**：`outputs/topthreat-prod-compare-user-20261204-h13.sql`
- **SQL-B（助手版）**：`outputs/topthreat-prod-compare-assistant-20261204-h13.sql`

**sodl 时间**：两文件均用 **`insertdate` + `inserttimestamp` 数值区间**（与用户 YAML 一致）。助手版 **不再**使用 `hour(from_unixtime(...))`，避免时间口径不一致。

**audit 时间**：

- SQL-A：`year/month/day` + **`log_time` 半开区间**
- SQL-B：`day` + **`hour = 13`**（Hive 分区语义，对应 13 点档）

若两侧 **仅 audit 分支** 行数不同，把 SQL-B 里三处 audit 条件改成与 SQL-A 相同的 `log_time`（SQL-B 文件末尾有替换片段）。

**catalog**：均写 `paimon.csc` / `paimon.sodl`；若你环境无 paimon 前缀，去掉即可。

**对比键**：domain/url/md5 + `devid`；指标 `*_num`。各执行 3 条（黑域名、黑文件、黑 URL）。

**查询端报错 `not enough arguments for format string`**：SQL-A 已把 `LIKE '%://%'` 改成 `instr(url, '://') > 0`（与「是否带协议」判断等价）。若 YAML 里仍写 `LIKE '%://%'`，在经 MySQLdb 的路径上需改成 `%%` 或 `instr`。