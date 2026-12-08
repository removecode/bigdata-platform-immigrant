# StarRocks 语句转换规则

转换旧平台 SQL 时先读本文件，并替换其中每一条已确认规则。本文件是库、表、路径和字段的对照。方言改写仍按 `AGENTS.md` 与当次语句处理。

未出现在本文件、当次消息也没有给出新名称的对象，保留原名。库表标明「缺少新平台表名」。字段标明「缺少新平台字段名」。不按命名习惯补名。

`docs/迁移事项进度与决策追踪.md` 的 DEC-009 继续有效：编码未给出时，标出数值比较、时间范围、排序、聚合和关联，不自行加 `CAST`。转换结果是语句草稿，不表示已在当前 StarRocks 执行，也不表示可以切流。

## 库与表

确认日期：2026-10-16。决策：DEC-014。来源：用户给出的当前 StarRocks 截图。截图中的库是 `csc`、`sodl`、`ti`。

| 旧平台名 | 当前 StarRocks 名 | 依据 |
| --- | --- | --- |
| `default.log_audit_source` | `csc.ods_csc_log_audit` | 截图中 `csc` 只有这张表。`log/DATA_FLOW.md` L101、`log/LOG_COMPRESS_AUDIT_DETAIL.md` L28–39 写明它由 `default.log_audit_source` 写入 |
| `csc.ods_csc_tim_db_intelligence_tb_ip_reputation_sync` | `ti.ods_ti_db_intelligence_tb_ip_reputation_sync` | 截图表名。Mongo 来源 `db_intelligence.tb_ip_reputation` 见 `docs/datax-server-SZ-MongoDB到Hive同步任务映射.md` L40 |
| `csc.ods_csc_db_domain_intelligence_tb_domain_reputation_sync` | `ti.ods_ti_db_domain_intelligence_tb_domain_reputation_sync` | 截图表名。Mongo 来源 `db_domain_intelligence.tb_domain_reputation` 见同一映射 L38 |
| `csc.ods_csc_db_url_intelligence_tb_url_reputation_sync` | `ti.ods_ti_db_url_intelligence_tb_url_reputation_sync` | 截图表名。旧名见 `log/DATA_FLOW.md` L109，映射见 L39 |
| `sri.ods_sri_ti_tags` | `ti.ods_ti_db_scia_analysis_tb_syn_ti_tags_sync` | 截图表名含 `scia_analysis` 与 `syn_ti_tags`。`syn_ti_tags_mongo2hive.py` 的来源是 `SCIA_ANALYSIS` / `SynTiTags`，Hive 路径 `/hive/ods/sri/ti_tags`，见映射 L69 |
| `sri.ods_sri_hashinfo` | `ti.ods_ti_db_fc_hashinfo_tb_fc_hashinfo_sync` | 截图中的 hashinfo 表。旧表材料来自 Mongo 文件云查。两边字符串不完全相同 |
| `default.ods_custom_upload_data` | `paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync` | 2026-11-26 用户确认表名（DEC-031）；2026-12-02 用户确认列与旧表一致（DEC-035）：列 `part1`、`part2`、`str1`–`str5` 沿用旧名，不再标「缺少新平台字段名」。此前 ACT-048 记录该表未同步，是否已有数据未验证 |

**sodl ODS（查询侧 Paimon catalog）**（2026-12-08 用户反馈 attack-ip SR 表名；与 DEC-027「catalog `paimon`」一致）：

| 旧平台名 | 当前 StarRocks / Paimon 查询名 | 说明 |
| --- | --- | --- |
| `sodl.<表>` | `paimon.sodl.<表>` | 交付给生产的 StarRocks SQL 写全 catalog；本机实验 StarRocks（`lab/`）仍建 `sodl` 库直查，不挂 Paimon |

截图未展开 `sodl` 表清单时，逻辑表名仍与 Hive 相同（如 `network_security_log`），不再单独标「缺少新平台表名」。

**TI / CSC 经 Paimon**：`paimon.ti.*`、`default.ods_custom_upload_data` → `paimon.ti.ods_ti_db_custom_upload_tb_custom_upload_sync`（DEC-031）。`csc.ods_csc_tim_db_intelligence_tb_ip_reputation_sync` → `paimon.ti.ods_ti_db_intelligence_tb_ip_reputation_sync`（与上表 DEC-014 行逻辑名一致，加 `paimon.` 前缀）。

截图还有 `ti.ads_ti_ip_heat_produce`。材料没有写明它对应哪张旧表，不把它填进旧 SQL。

## 字段

确认日期：2026-10-16。决策：DEC-015。来源：用户说明「log_app_id 要转为 app_id」。

| 旧字段 | 当前 StarRocks 字段 | 替换范围 |
| --- | --- | --- |
| `log_app_id` | `app_id` | 标识符。已经写成 `app_id` 的列保持不动。字符串字面量里的文本不替换 |

旧压缩 SQL 同时选出列 `log_app_id`，并把 `log_app_id AS app_id` 用作分区，见 `log/LOG_COMPRESS_AUDIT_DETAIL.md` L28–33 与 `docs/Hive到StarRocks任务分类与迁移边界.md` L124。这条规则按用户确认执行。截图没有字段清单，本表以外的列仍不能写成已经核对过的物理列。

## sodl 表的日期和小时

确认日期：2026-10-16。决策：DEC-016。来源：用户说明 `sodl` 后的表没有 `day` 和 `hour`，`day` 用 `insertdate = '2026-10-01'` 代替，`hour` 用 `inserttimestamp`。

只改 `sodl.*`。`csc.ods_csc_log_audit` 不在这条里，它的 `day`、`hour` 仍按旧名保留，并标明「缺少新平台字段名」。

| 旧写法 | 当前写法 | 说明 |
| --- | --- | --- |
| `day = 20261001` | `insertdate = '2026-10-01'` | 用户给出的具体替换。八位 `YYYYMMDD` 写成 `'YYYY-MM-DD'` |
| `hour = 0` | `hour(from_unixtime(inserttimestamp)) = 0` | 小时取 `inserttimestamp`。不用 `uploadtimestamp`，不用 `recordtimestamp` |

用户给出的三个时间戳：

| 字段 | 含义 | 是否用来代替 `hour` |
| --- | --- | --- |
| `uploadtimestamp` | 日志上传时间戳，设备发出的时间 | 不用。口径偏客户端上报 |
| `inserttimestamp` | 日志入库时间戳，数据湖收到的时间 | 用这个 |
| `recordtimestamp` | 日志记录时间戳，事件发生的时间 | 不用。口径偏事件实际发生 |

查询端使用 MySQLdb / SQLAlchemy 时，SQL 文本里的 `%` 会被当成 Python 格式化占位符。`date_format(..., '%H')` 会报 `not enough arguments for format string`。交给用户的语句不写这种格式串，小时用 `hour()`。见 DEC-017。

**推断：** `from_unixtime(inserttimestamp)` 按秒级 Unix 时间解释。依据是 `all.sql` L274 对 `sodl.handle_info_log` 使用 `toDateTime(insertTimestamp)`，以及本机实验列 `inserttimestamp:BIGINT`（`lab/build_bulk_data.py` 对 `handle_info_log`、`operation_rdp_event_log`）。用户没有给出 `sodl.network_security_log`、`sodl.sip_iocstat_log` 上 `inserttimestamp` 的类型。若实际是毫秒或字符串，这个小时表达式要改。`from_unixtime` 使用 StarRocks 会话时区，旧 `hour` 的时区材料没有写明。按 DEC-009，这里不另加 `CAST`。

## sodl 表的 log_num

确认日期：2026-10-16。决策：DEC-019、DEC-020。来源：用户说明「这个要改为count(1)，sodl现在没有这个字段log_num」。此前黑域名语句已报 `Column 'log_num' cannot be resolved`。

`sodl.*` 的语句不再写 `log_num`。原来的 `sum(log_num)` 改为 `count(1)`。

旧字段清单里 `sodl.network_security_log` 仍有 `log_num`，见 `outputs/01a0f033-77ef-7e82-ab87-1ada9098deb2/build_sodl_fields.mjs`。当前 StarRocks 以用户说明为准，不用那份旧清单。`sodl.sip_iocstat_log` 的 `record_count` 不是 `log_num`，继续保留。

## sodl 表的 manage

确认日期：2026-10-16。决策：DEC-021。来源：用户说明「deviceId as manage」。

`sodl.*` 不再写列 `manage`。当前列名是 `deviceId`。语句里写 `deviceId AS manage`。原语句已经把 `manage` 取成 `devid` 时，写成 `deviceId AS devid`，`GROUP BY` 改为 `deviceId`。

## sodl.network_security_log 的已知列

确认日期：2026-12-02。来源：用户此前上传的新平台表头与样例，归档在 `reference/real-data/sodl.network_security_log/`（ACT-073），用户 2026-12-02 提示以其为准。

表头中出现：`recordtimestamp`、`uploadtimestamp`、`inserttimestamp`、`producttype`、`manage`、`deviceid`、`srcip`、`dstip`、`threatclass`、`threattype`、`threatsubtype`、`engine`、`severity`、`url`、`dnsqueries`、`insertdate` 等。完整列表见该目录。

- 2026-12-02 用户又贴了 `DESC sodl.network_security_log`（共 469 列），但粘贴中第 1–344 行只有序号、没有字段名，只有第 345–469 行可读，归档为 `reference/real-data/sodl.network_security_log/desc-2026-12-02-rows-345-469.tsv`。其中 `rulename` 存在（第 349 行，`VARCHAR`），`insertdate` 是 `VARCHAR`、分区键（第 469 行）。`reqruleid`、`titype`、`action`、`severity`、`deviceid` 等不在可读的 125 行里，是否存在仍未确认（`action`、`severity` 由 ACT-081 的执行证明存在）。`reqruleid` 保留旧名并标明「缺少新平台字段名」。
- 新表头同时有 `manage` 和 `deviceid`，样例里两列取值不同。仍按 DEC-021 写 `deviceId AS manage`，不使用物理列 `manage`。与 `custom_upload.str1` 比较时对应哪一列，未验证。

## 规划时间

确认日期：2026-10-16。决策：DEC-022。来源：用户执行黑域名语句，StarRocks 报 `planner use long time 3072 ms in logical phase`，并提示增大 `new_planner_optimize_timeout`。

本机该变量默认值是 `3000` 毫秒。超过这个时间，语句在执行前就失败。复杂语句，以及 Hive 外表取元数据较慢时，会踩到这个上限。

交给用户的这类语句在最外层 `SELECT` 后写：

```sql
/*+ SET_VAR(new_planner_optimize_timeout = 60000) */
```

这是一条语句里的优化器提示，不依赖会话里先执行 `SET`。不要把提示拆成第二条语句。

## 查询超时

确认日期：2026-10-17。决策：DEC-024。来源：用户说明 filter-layout-ip-seg-stat-prc 的语句执行超时，要加 `SELECT /*+ SET_VAR(query_timeout=3600) */` 这类写法。

只针对用户点名超时的语句。该语句的提示写成 `/*+ SET_VAR(new_planner_optimize_timeout = 60000, query_timeout = 3600) */`，两个变量放在同一个提示里。其他语句出现 `Query reached its timeout` 时，再按这个写法加，不预先给所有语句加。

## 旧 SQL 来源不一致时

`all.sql` 与 917 梳理 CSV 对同一条语句的转义层数不同时，以 `all.sql` 为准（DEC-024，来源：用户说明「以all.sql为准」）。

## 用户的 UDF

确认日期：2026-10-16。决策：DEC-023。来源：用户说明「我的udf你别改」。

材料里的项目 UDF 是 `default.format_json_list`、`default.calc_url_mask`、`default.sub_parent_domain`（见 `log/ODS_TO_DWB_DETAIL.md`、`all.sql`）。转换时语句里的 UDF 调用原样保留，包括函数名、`default.` 前缀和参数，不改写成 `parse_json`、`unnest`、`regexp_replace` 等内置函数。不修改 `lab/udf` 下的 UDF 源码。若某个 UDF 在当前 StarRocks 不可用或签名不同，在输出的第三部分标明，不自行替换。

`default` 在 StarRocks 是保留字，`default.format_json_list(...)` 会报语法错误，函数库名要写成 `` `default`.format_json_list(...) ``。`explode` 没有对应写法，`LATERAL VIEW explode(UDF(...)) t AS x` 只能写成 `, unnest(UDF(...)) AS t(x)`。这两处是语法需要，函数名与参数不变。本机用 `lab/udf-sr` 里的孪生实现跑语句，见 ACT-046。

## 统一 TI 中间表（新旧 DWB 合并）

确认日期：2026-11-25。决策：DEC-026。来源：用户提供的 Paimon 建表与 audit 写入 SQL（归档 `outputs/paimon-dwb-ti-audit-merge.sql`）。

StarRocks / 查询侧库名以用户环境为准：Hive/Paimon 写 `paimon.ti.*`；若在 SR 上通过 catalog 查 `ti`，则下列新名为 `ti.dwb_ti_*`。

| 旧平台名 | 合并后名 | 说明 |
| --- | --- | --- |
| `default.dwb_ip_info` | `ti.dwb_ti_ip_info` | 旧链按 `src_log='log_audit'` 等过滤；合并后同一物理表用分区列 `src_log` 区分来源 |
| `sodl.dwb_sodl_ip_info` | `ti.dwb_ti_ip_info` | 同上；旧 SQL 的 `threatclass`、`reqruleid`、`network_security_log` 等写入对应 `src_log` 分区（**用户本条未给出 sodl INSERT，分区值待补**） |
| `default.dwb_domain_info` | `ti.dwb_ti_domain_info` | 旧 `devid`→`manage`，`domain`/`row_key` 见字段表 |
| `sodl.dwb_sodl_domain_info` | `ti.dwb_ti_domain_info` | 同上 |
| `default.dwb_md5_info` | `ti.dwb_ti_md5_info` | 旧 `md5`→`filehash`，`attr`→`file_attr` |
| `sodl.dwb_sodl_md5_info` | `ti.dwb_ti_md5_info` | 同上 |
| `default.dwb_url_info` | `ti.dwb_ti_url_info` | DEC-027 已确认存在（21 列，`docs/DWB合并表-paimon-ti-字段结构-SR.md`） |
| `sodl.dwb_sodl_url_info` | `ti.dwb_ti_url_info` | 同上 |
| `default.dwb_md5_record` | **缺少新平台表名** | `yara-sample-query-job` 仍无合并目标 |

DEC-027（2026-11-25）：用户确认老大数据平台上新旧中间表已合并，当前 StarRocks（`10.115.51.1`，catalog `paimon`，库 `ti`）实际表结构见 `docs/DWB合并表-paimon-ti-字段结构-SR.md`。以该文件为准；DEC-026 里「URL 表待补」「待补 sodl INSERT」两句已被 DEC-027 取代。

实际物理类型（与 DEC-009「统一 VARCHAR」不同，以现网为准）：`threatclass`、`threattype`、`threatsubtype`、`action`、`dstport` 为 `INT`；`log_num`、`attack_count`、`day` 为 `BIGINT`；其余为 `VARCHAR`。分区键 `src_log`、`day`（`SHOW PARTITIONS` 的 PartitionKey 显示为 `day,src_log`，取值对应关系以现网为准）。

相对旧 `sodl.dwb_sodl_*` 的字段变化（按现网四张表核对）：

| 表 | 旧 sodl 有、合并后没有 | 合并后新增 |
| --- | --- | --- |
| `dwb_ti_domain_info` | `titype`、`city`、`province`、`country`、`industry`、`sub_industry` | `attr`、`agentid`、`tenant` |
| `dwb_ti_ip_info` | 同上 | `object`、`direction`、`dstport`、`attr`、`agentid`、`tenant` |
| `dwb_ti_md5_info` | `oid`、`city`、`province`、`country`、`industry`、`sub_industry` | `srcip`、`agentid`、`tenant` |
| `dwb_ti_url_info` | `titype`、`city`、`province`、`country`、`industry`、`sub_industry` | `action`、`tenant` |

旧 `default.dwb_*` 的 `extends`、`source`、`attr`（MD5/URL）、`dev_version` 等同样没有同名列。地域/行业画像列在合并表里都没有，依赖它们的语句（如 `black-ti-context-produce-prc` 的攻击 IP、MD5 行业/地域统计）不能只改表名，需另取设备画像（如 `default.ods_devicemanager_deviceinfo`，仍缺少新平台表名）。

分区：两列分区 `` `day` ``（`bigint`，`yyyyMMdd`）+ `src_log`（`string`）。用户已给出的 audit 分区常量：`ip-proxy-svc`、`domain-proxy-svc`、`analysis-proxy-api`。

消费者 SQL 改写要点（DEC-009 仍有效）：

| 旧字段（旧 DWB） | 新字段（`dwb_ti_*`） |
| --- | --- |
| `dip` | `dstip` |
| `devid` | `manage` |
| `dev_version` | `productver` |
| `prod` | `producttype` |
| `md5` | `filehash` |
| `attr`（旧 MD5） | `file_attr` |
| `source`（旧 MD5 部分 SQL） | 视语义映射 `upload_source` 或保留过滤条件待确认 |

原先 `UNION ALL` 读 `default.dwb_*` 与 `sodl.dwb_sodl_*` 的语句，改为单表 `ti.dwb_ti_*`，用 `` `day` `` 与 `src_log IN (...)` 表达原链路；**不能**在未对齐各 `src_log` 枚举前删除分支过滤。

本条 INSERT 仅覆盖 audit 源（`ods_csc_log_audit_tmp` / `ods_csc_log_audit_longterm`），不等于已完成与旧 Hive DWB、sodl DWB 的数值对账。

## 不在本文件中的对象

以下名称在材料里出现过，当前没有用户确认的新名称，转换时保留原名并标明「缺少新平台表名」：

- `default.log_stats_source`
- `csc.ods_csc_log_stats`
- `business.*`（`ctig-report` 在 `all-starrocks.sql` 的 business 改写与 DWB 原版并存，以当次任务目标表为准）

`module_id`、`str1`–`str10`、`long1` 只在旧压缩 SQL 的选择列表中出现。它们不在本文件的字段表里，语句中保留原名，并标明「缺少新平台字段名」。

`day`、`hour` 在非 `sodl` 表上同样保留原名，并标明「缺少新平台字段名」。`sodl.*` 按上一节改成 `insertdate` 和 `inserttimestamp`。

## 本机实验草稿

`outputs/all-starrocks.sql` 是本机实验库草稿。实验表的列名仍是 `log_app_id`、`day`、`hour`。该文件不按本规则改名。交给用户的 StarRocks 语句按本文件替换。
