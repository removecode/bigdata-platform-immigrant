-- dashboard-stats-job：不含 default.ods_devicemanager_deviceinfo（用户 2026-12-08：不需要用户信息/设备表）
-- 剔除：917 / migratable @stmt 11 DEVICE_STATS_SQL（仅读设备表）
-- 保留：@stmt 12–15，去掉 JOIN 与 customer_info 过滤；city/ip 原从设备表解析，本版不输出（口径变更，须与业务确认）
-- 评估窗：insertdate = '2026-12-07'，hour(from_unixtime(inserttimestamp)) = 1（917 快照；生产按调度小时改）
-- 表：paimon.sodl.network_security_log / paimon.sodl.endpoint_security_log（DEC-027、ACT-111）
-- DEC-009：reqruleid、titype/threatclass/threattype 比较未加 CAST

-- @stmt 12 | IP_SECURITY_SQL
SELECT t1.threatclass AS threatclass,
       t1.threattype AS threattype,
       t1.threatsubtype AS threatsubtype,
       t1.producttype AS producttype,
       t1.url AS ioc,
       t1.deviceId AS device_id
FROM paimon.sodl.network_security_log t1
WHERE t1.reqruleid >= '14000000'
  AND t1.reqruleid < '14999999'
  AND t1.titype = 2
  AND t1.threatclass = 209
  AND t1.threattype NOT IN (9, 14, 15)
  AND t1.producttype != 'NULL'
  AND t1.deviceId != 'NULL'
  AND t1.url != 'NULL'
  AND t1.insertdate = '2026-12-07'
  AND hour(from_unixtime(t1.inserttimestamp)) = 1
LIMIT 1000;

-- @stmt 13 | DOMAIN_SECURITY_SQL
SELECT t1.threatclass AS threatclass,
       t1.threattype AS threattype,
       t1.threatsubtype AS threatsubtype,
       t1.producttype AS producttype,
       t1.url AS ioc,
       t1.deviceId AS device_id
FROM paimon.sodl.network_security_log t1
WHERE t1.reqruleid >= '14000000'
  AND t1.reqruleid < '14999999'
  AND t1.titype = 0
  AND t1.threatclass = 209
  AND t1.threattype NOT IN (9, 14, 15)
  AND t1.producttype != 'NULL'
  AND t1.deviceId != 'NULL'
  AND t1.url != 'NULL'
  AND t1.insertdate = '2026-12-07'
  AND hour(from_unixtime(t1.inserttimestamp)) = 1
LIMIT 1000;

-- @stmt 14 | URL_SECURITY_SQL
SELECT t1.threatclass AS threatclass,
       t1.threattype AS threattype,
       t1.threatsubtype AS threatsubtype,
       t1.producttype AS producttype,
       t1.url AS ioc,
       t1.deviceId AS device_id
FROM paimon.sodl.network_security_log t1
WHERE t1.reqruleid >= '14000000'
  AND t1.reqruleid < '14999999'
  AND t1.titype = 1
  AND t1.threatclass = 214
  AND t1.threattype NOT IN (2, 3)
  AND t1.producttype != 'NULL'
  AND t1.deviceId != 'NULL'
  AND t1.dstip != 'NULL'
  AND t1.url != 'NULL'
  AND t1.insertdate = '2026-12-07'
  AND hour(from_unixtime(t1.inserttimestamp)) = 1
LIMIT 1000;

-- @stmt 15 | FILE_SECURITY_SQL
SELECT t1.threatclass AS threatclass,
       t1.threattype AS threattype,
       t1.threatsubtype AS threatsubtype,
       t1.producttype AS producttype,
       t1.filemd5 AS ioc,
       t1.deviceId AS device_id
FROM paimon.sodl.endpoint_security_log t1
WHERE t1.threatclass = 209
  AND t1.threattype NOT IN (9, 14, 15)
  AND t1.producttype != 'NULL'
  AND t1.deviceId != 'NULL'
  AND t1.filemd5 != 'NULL'
  AND t1.filemd5 != ''
  AND t1.insertdate = '2026-12-07'
  AND hour(from_unixtime(t1.inserttimestamp)) = 1
LIMIT 1000;