#!/usr/bin/env python3
"""Set eval window in main StarRocks deliverables (default: yesterday Asia/Shanghai)."""
from __future__ import annotations

import re
from datetime import date, timedelta
from pathlib import Path
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parents[1]
_TZ = ZoneInfo("Asia/Shanghai")
_YESTERDAY = date.today() - timedelta(days=1)  # machine UTC ok for agent runs; override D0 below if needed
D0 = _YESTERDAY.isoformat()
D1 = D0
I0 = int(_YESTERDAY.strftime("%Y%m%d"))
I1 = I0
SODL = f"insertdate = '{D0}'"
DAY_RANGE = f"day = {I0}"
DAY_BETWEEN = f"day = {I0}"

HEADER_NOTE = (
    f"-- 评估窗口：{D0}（Asia/Shanghai 昨天）；生产请按调度再改。\n"
)


def patch_sql(text: str) -> str:
    # normalize prior eval windows to current target
    text = re.sub(
        r"insertdate >= '[^']+' AND insertdate <= '[^']+'",
        SODL,
        text,
    )
    text = re.sub(
        r"t1\.insertdate >= '[^']+' AND insertdate <= '[^']+'",
        f"t1.insertdate = '{D0}'",
        text,
    )
    text = re.sub(r"day BETWEEN \d+ AND \d+", DAY_BETWEEN, text)
    text = re.sub(r"day >= \d+ AND day <= \d+", DAY_RANGE, text)
    text = text.replace("day BETWEEN 20260925 AND 20261001", DAY_BETWEEN)
    text = text.replace("insertdate = '2026-10-01'", SODL)
    text = text.replace("insertdate = '2025-08-25'", SODL)
    # audit single day (before AND hour)
    text = re.sub(
        r"\bday = 20261001\b",
        DAY_RANGE,
        text,
    )
    text = text.replace(
        "WHERE insertdate = '2026-10-01'",
        f"WHERE {SODL}",
    )
    text = text.replace("2026-10-01", D0)  # comments / residual
    text = text.replace("20261001", str(I0))
    text = text.replace("2025-08-25", D0)
    text = text.replace("20250825", str(I0))
    return text


def patch_file(path: Path) -> None:
    if not path.is_file():
        return
    raw = path.read_text(encoding="utf-8")
    lines = raw.splitlines(keepends=True)
    while lines and lines[0].startswith("-- 评估窗口："):
        lines.pop(0)
    body = HEADER_NOTE + "".join(lines)
    body = patch_sql(body)
    body % ()
    path.write_text(body, encoding="utf-8")
    print("patched", path.relative_to(ROOT))


def rebuild_business_all() -> None:
    mig = (ROOT / "outputs/migratable-tasks-starrocks.sql").read_text(encoding="utf-8")
    atk_path = ROOT / "outputs/attack-ip-af-rule-network-security-starrocks.sql"
    atk_lines = atk_path.read_text(encoding="utf-8").splitlines()
    start = next(i for i, l in enumerate(atk_lines) if l.startswith("WITH "))
    sql_body = "\n".join(atk_lines[start:]).strip()
    header = f"""-- 保留业务 StarRocks SQL 合集（可迁移 17 条 + attack-ip 1a）
-- 评估窗口：{D0}～{D1}
-- 规则：docs/StarRocks语句转换规则.md
-- 本机：python3 lab/run_business_all.py

"""
    out = ROOT / "outputs/business-all-starrocks.sql"
    text = (
        header
        + mig.rstrip()
        + "\n\n-- @stmt 18 | attack-ip-analysis-cronjob | 1a NETWORK_SECURITY_LOG_SQL\n"
        + sql_body
        + "\n"
    )
    out.write_text(text, encoding="utf-8")
    p = text
    for a, b in [
        ("FROM sodl.", "FROM paimon.sodl."),
        ("JOIN sodl.", "JOIN paimon.sodl."),
        ("from sodl.", "from paimon.sodl."),
        ("FROM csc.", "FROM paimon.csc."),
        ("from csc.", "from paimon.csc."),
        ("FROM ti.", "FROM paimon.ti."),
        ("from ti.", "from paimon.ti."),
    ]:
        p = p.replace(a, b)
    p = p.replace("paimon.paimon.", "paimon.")
    (ROOT / "outputs/business-all-starrocks-paimon.sql").write_text(p, encoding="utf-8")
    text % ()
    p % ()
    print("rebuilt business-all-starrocks.sql + paimon variant")


def main() -> None:
    for rel in (
        "outputs/migratable-tasks-starrocks.sql",
        "outputs/attack-ip-af-rule-network-security-starrocks.sql",
        "outputs/attack-ip-af-rule-network-security-starrocks-const.sql",
        "outputs/topthreat-hot-stat-starrocks.sql",
    ):
        patch_file(ROOT / rel)
    rebuild_business_all()
    import sys

    sys.path.insert(0, str(ROOT / "lab"))
    import run_migratable as rm  # noqa: E402

    stmts = rm.parse_statements((ROOT / "outputs/migratable-tasks-starrocks.sql").read_text(encoding="utf-8"))
    import yaml

    class Literal(str):
        pass

    yaml.add_representer(
        Literal, lambda d, v: d.represent_scalar("tag:yaml.org,2002:str", v, style="|")
    )
    items = [
        {"id": s["id"], "app": s["app"], "segment": s["seg"], "sql": Literal(s["sql"])} for s in stmts
    ]
    ypath = ROOT / "outputs/migratable-tasks-starrocks.yaml"
    text = yaml.dump({"sqls": items}, allow_unicode=True, sort_keys=False, width=10**6)
    ypath.write_text(
        "# 由 scripts/set_sr_eval_window_20261204_05.py 从 outputs/migratable-tasks-starrocks.sql 生成\n"
        + text,
        encoding="utf-8",
    )
    print("regenerated outputs/migratable-tasks-starrocks.yaml")


if __name__ == "__main__":
    main()