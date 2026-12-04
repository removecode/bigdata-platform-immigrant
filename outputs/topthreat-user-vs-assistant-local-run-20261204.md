# 本地 StarRocks：你的 topthreat SQL vs 助手版（2026-12-04 跑）

环境：本机 StarRocks **3.5.21**，`SET time_zone = '+08:00'`；UDF `default.format_json_list`（`lab/udf-sr`）。

数据：`scripts/compare_topthreat_user_vs_assistant.py` 固定夹具 + `reference/real-data/sodl.network_security_log` 键列样例 + 边界 URL；**不是**你生产 2026-12-04 13:00 全量。

时间窗口（脚本常量，模拟「单小时」对账）：

- 用户版 audit：`log_time` ∈ `[2026-10-05 23:50:00, 2026-10-06 00:10:00)`，`day=20261005`
- 用户版 sodl：`unix_timestamp` 同上区间
- 助手版 sodl（默认）：`insertdate='2026-10-05'` 且 `hour(from_unixtime(inserttimestamp))=23`（DEC-016）

执行：`python3 scripts/compare_topthreat_user_vs_assistant.py` → `outputs/topthreat-user-vs-assistant-compare.tsv`

## 黑域名 full_domain_stat

| 对比项 | 用户版行数 | 助手版行数 | 集合相等 |
|--------|------------|------------|----------|
| 全语句聚合结果 | **8** | **5** | **否** |

**仅用户版有（节选）**：`NULL` 计数 2、纯域名 `www.pure-domain.example`、`a.com`（嵌套斜杠 URL 按 `split_part` 解析）。

**仅助手版有（节选）**：`single-object.example`、`tilde-bracket.example`（str10 **单对象** / **`~]` 尾**；`json_each($[*])` 不出行，UDF+unnest 出行）。

## 分分支

| 分支 | 相等 | 用户行 | 助手行 | 说明 |
|------|------|--------|--------|------|
| branch1 audit 展开条数 | 否 | 2 | 4 | 单对象、`~]` 仅助手侧展开 |
| branch1 audit domain 行 | 否 | 2 | 4 | 同上 |
| branch2 sodl（助手用 day/hour） | 否 | 7 | **0** | 样例 `inserttimestamp` 在 +8 为 **hour=0**，助手 `hour=23` 全漏 |
| branch2 sodl（助手改用同 unix 窗口） | 否 | 7 | 7 | **仅域名解析不同**（嵌套 URL、`//host`、双斜杠） |
| branch3 ioc domain | **是** | 1 | 1 | 同时间戳窗口时一致 |

## 黑 URL

本次未改脚本跑 full_url（domain 脚本已覆盖主要差异类型）。**推断**：URL 分支 1 与 domain 相同（`json_each` vs UDF）；分支 2 两版均为「直接取 url」，**在相同 sodl 时间窗口下应一致**（ACT-078；你生产 file 两版一致的用户反馈可类推到 url 分支 2）。

## 对你生产语句的含义（有边界）

1. **与助手版不等价**已在本地复现（domain 8 vs 5 行）。
2. 若要对平助手版 sodl，除改域名解析外，须统一 **sodl 时间**（`inserttimestamp` 范围 vs `insertdate`+`hour(from_unixtime)`）；同 ts 窗口下 branch3 已相等。
3. 若 audit 侧要对平，须统一 **json_each vs format_json_list** 或接受单对象/`~]` 差集。
4. 本结果 **不能**解释你「domain 1 条 / url 34 条」写库数（全量、另一时间窗）；只能证明**语法差异会带来行级差**。

依据：`ACT-082`、`outputs/topthreat-user-vs-assistant-compare.md`、本次 `compare.tsv` 重跑输出。