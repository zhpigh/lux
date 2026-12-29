#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Master QA Gate Runner for lux-ui (3 core 0-Token gates + 3 v2 readiness gates).

Core 0-Token Gates (default):
  1. qa/check_zero_magic_numbers.py
  2. qa/check_tokens_parity.py
  3. qa/check_repo_hygiene.py

Additional v2 Readiness Gates (--include-v2-audit):
  4. qa/check_no_hardcoded_ui_strings.py
  5. qa/check_no_stick_figure_icons.py
  6. qa/check_visual_proof_matrix.py

Pure Python 3 standard library, 0 external dependencies, target runtime < 3s.
"""

from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path
from typing import Any

QA_DIR = Path(__file__).resolve().parent
if str(QA_DIR) not in sys.path:
    sys.path.insert(0, str(QA_DIR))

import check_no_hardcoded_ui_strings  # noqa: E402
import check_no_stick_figure_icons  # noqa: E402
import check_repo_hygiene  # noqa: E402
import check_tokens_parity  # noqa: E402
import check_visual_proof_matrix  # noqa: E402
import check_zero_magic_numbers  # noqa: E402

RUNTIME_BUDGET_MS = 3000.0


def run_all(
    root: Path,
    max_lines: int = check_repo_hygiene.MAX_SOURCE_LINES,
    include_v2_audit: bool = False,
    include_wave2: bool = False,
) -> dict[str, Any]:
    """Execute core (and optionally v2 readiness) QA gates and return an aggregated report."""
    t0 = time.perf_counter()
    resolved_root = root.resolve()

    gates = [
        check_zero_magic_numbers.audit(resolved_root),
        check_tokens_parity.audit(resolved_root),
        check_repo_hygiene.audit(resolved_root, max_lines=max_lines),
    ]
    if include_v2_audit:
        gates.extend([
            check_no_hardcoded_ui_strings.audit(resolved_root),
            check_no_stick_figure_icons.audit(resolved_root),
            check_visual_proof_matrix.audit(resolved_root, include_wave2=include_wave2),
        ])

    total_elapsed_ms = round((time.perf_counter() - t0) * 1000.0, 2)
    gates_passed = sum(1 for g in gates if g["status"] == "PASS")
    gates_failed = len(gates) - gates_passed
    total_violations = sum(int(g["violation_count"]) for g in gates)
    overall_status = "PASS" if gates_failed == 0 else "FAIL"

    return {
        "suite": "lux-ui-v2-6-gates" if include_v2_audit else "lux-ui-0-token-qa-gates",
        "root": str(resolved_root),
        "status": overall_status,
        "total_elapsed_ms": total_elapsed_ms,
        "within_budget_3s": total_elapsed_ms < RUNTIME_BUDGET_MS,
        "summary": {
            "gates_total": len(gates),
            "gates_passed": gates_passed,
            "gates_failed": gates_failed,
            "total_violations": total_violations,
        },
        "gates": gates,
    }


def format_summary(report: dict[str, Any]) -> str:
    """Format a clear human-readable gate summary table."""
    lines = [
        "=" * 76,
        f"lux-ui QA Gates         : {report['status']} "
        f"({report['summary']['gates_passed']}/{report['summary']['gates_total']} passed, "
        f"violations={report['summary']['total_violations']}, "
        f"elapsed={report['total_elapsed_ms']}ms)",
        f"Root                    : {report['root']}",
        "-" * 76,
    ]
    for gate in report["gates"]:
        lines.append(
            f"  [{gate['status']:4s}] {gate['gate']:24s} | "
            f"violations={gate['violation_count']:<5d} | {gate['elapsed_ms']:6.2f} ms"
        )
        for v in gate["violations"][:5]:
            loc = v.get("file") or v.get("scope") or "-"
            line = f":{v['line']}" if "line" in v else ""
            detail = v.get("detail") or v.get("match") or ""
            lines.append(f"         -> {loc}{line} [{v['rule']}] {detail}")
        if gate["violation_count"] > 5:
            lines.append(f"         -> ... and {gate['violation_count'] - 5} more violation(s)")
    lines.append("=" * 76)
    return "\n".join(lines)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Run lux-ui QA gates")
    parser.add_argument("--root", type=Path, default=QA_DIR.parent, help="Repository root path")
    parser.add_argument("--max-lines", type=int, default=check_repo_hygiene.MAX_SOURCE_LINES)
    parser.add_argument("--include-v2-audit", action="store_true", help="Include the 3 v2 readiness gates (6 total)")
    parser.add_argument("--include-wave2", action="store_true", help="Include Wave-2 Browser/Watch/TV visual proofs")
    parser.add_argument("--json", action="store_true", help="Emit pure structured JSON only")
    parser.add_argument("--summary-only", action="store_true", help="Emit human-readable summary only")
    parser.add_argument("--json-out", type=Path, default=None, help="Write structured JSON report to file")
    args = parser.parse_args(argv)

    report = run_all(
        args.root,
        max_lines=args.max_lines,
        include_v2_audit=args.include_v2_audit,
        include_wave2=args.include_wave2,
    )

    if args.json_out is not None:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    elif args.summary_only:
        print(format_summary(report))
    else:
        print(format_summary(report))
        print(json.dumps(report, ensure_ascii=False, indent=2))

    return 0 if report["status"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
