#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Gate 5 (v2 Readiness): Zero Stick-Figure Icons & Raw Platform Icon Escape Audit.

Detects hand-drawn geometric primitive icon catalogs (`drawLine`/`drawCircle` icon
drawers), raw `Image(systemName:)` usage in shared Lux icons/shells, Material icon
shortcuts, and Unicode flag emojis across all 6 platform directories outside official
SVG path engines and generated catalogs.
Pure Python 3 standard library, 0 external dependencies.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import time
from pathlib import Path
from typing import Any

SCAN_DIRS = ("apple", "windows", "android", "harmony", "linux", "web")

SOURCE_EXTS = frozenset({
    ".swift", ".m", ".mm", ".h", ".hpp", ".c", ".cc", ".cpp",
    ".rs", ".kt", ".java", ".ets", ".ts", ".tsx", ".js", ".jsx",
})

SKIP_DIRS = frozenset({
    ".git", ".build", "build", "target", "DerivedData", ".gradle",
    "oh_modules", "node_modules", "__pycache__", ".hvigor", ".idea", ".vscode",
})

OFFICIAL_SVG_ENGINE_FILES = frozenset({
    "windows/lux-ui-win/src/svg_path.cpp",
    "windows/lux-ui-win/include/lux_svg_path.hpp",
    "apple/LuxUIApple/Sources/LuxTokens/LuxSVGPathParser.swift",
    "apple/LuxUIApple/Sources/LuxTokens/LuxBeastVectors.swift",
})

RE_C_COMMENT = re.compile(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|//[^\n]*|/\*.*?\*/', re.DOTALL)
RE_PRIMITIVE_DRAW = re.compile(
    r"\b(?:drawLine|drawCircle|drawArc|drawOval|drawRoundRect|drawRect|strokeLine|fillCircle|moveTo|lineTo)\s*\("
)
RE_SF_SYMBOL = re.compile(r"\bImage\s*\(\s*systemName\s*:")
RE_MATERIAL_ICON = re.compile(r"\bIcons\.(?:Default|Outlined|Rounded|Sharp|Filled|TwoTone)\.")
RE_REGIONAL_FLAG_EMOJI = re.compile(r"[\U0001F1E6-\U0001F1FF]{2}")


def is_exempt_path(rel_path: Path) -> bool:
    posix = rel_path.as_posix()
    if posix in OFFICIAL_SVG_ENGINE_FILES:
        return True
    parts_lower = [p.lower() for p in rel_path.parts]
    joined = "/".join(parts_lower)
    if "tokens/generated/" in joined or "/generated/" in joined:
        return True
    if any(part in ("tests", "test", "examples", "example") for part in parts_lower[:-1]):
        return True
    if "iconcatalog" in rel_path.name.lower() or "icon_tokens" in rel_path.name.lower():
        return True
    return False


def strip_comments_preserve_lines(text: str) -> str:
    def _repl(m: re.Match[str]) -> str:
        tok = m.group(0)
        if tok[0] in ('"', "'"):
            return tok
        return "\n" * tok.count("\n")

    return RE_C_COMMENT.sub(_repl, text)


def scan_file(path: Path, rel_posix: str) -> list[dict[str, Any]]:
    try:
        raw = path.read_text(encoding="utf-8", errors="ignore")
    except OSError:
        return []
    cleaned = strip_comments_preserve_lines(raw)
    raw_lines = raw.splitlines()
    violations: list[dict[str, Any]] = []
    is_icon_file = "icon" in path.name.lower() or "symbol" in path.name.lower()

    # 1. Explicit banned hand-drawn icon catalog filename
    if "icondrawings" in path.name.lower():
        violations.append({
            "file": rel_posix,
            "line": 1,
            "rule": "STICK_FIGURE_ICON_CATALOG_FILE",
            "match": path.name,
            "snippet": f"Hand-drawn icon file {rel_posix} must be replaced by generated SVG catalog",
        })

    prim_hits: list[tuple[int, str]] = []
    for lineno, line in enumerate(cleaned.splitlines(), start=1):
        if not line.strip():
            continue
        snippet = raw_lines[lineno - 1].strip()[:140]

        if is_icon_file:
            pm = RE_PRIMITIVE_DRAW.search(line)
            if pm:
                prim_hits.append((lineno, pm.group(0)))

        sm = RE_SF_SYMBOL.search(line)
        if sm:
            violations.append({
                "file": rel_posix,
                "line": lineno,
                "rule": "RAW_SF_SYMBOL_ESCAPE",
                "match": sm.group(0),
                "snippet": snippet,
            })

        mm = RE_MATERIAL_ICON.search(line)
        if mm:
            violations.append({
                "file": rel_posix,
                "line": lineno,
                "rule": "RAW_MATERIAL_ICON_ESCAPE",
                "match": mm.group(0),
                "snippet": snippet,
            })

        fm = RE_REGIONAL_FLAG_EMOJI.search(line)
        if fm:
            violations.append({
                "file": rel_posix,
                "line": lineno,
                "rule": "UNICODE_FLAG_EMOJI_FORBIDDEN",
                "match": fm.group(0),
                "snippet": snippet,
            })

    # Flag primitive stick-figure icon drawers inside *Icon* files (>= 3 primitive draw calls)
    if len(prim_hits) >= 3:
        for lineno, match in prim_hits:
            violations.append({
                "file": rel_posix,
                "line": lineno,
                "rule": "STICK_FIGURE_PRIMITIVE_ICON",
                "match": match,
                "snippet": raw_lines[lineno - 1].strip()[:140],
            })

    return violations


def audit(root: Path) -> dict[str, Any]:
    t0 = time.perf_counter()
    root = root.resolve()
    files_scanned = 0
    files_exempted = 0
    by_platform: dict[str, int] = {}
    violations: list[dict[str, Any]] = []

    for plat in SCAN_DIRS:
        plat_dir = root / plat
        if not plat_dir.is_dir():
            continue
        plat_count = 0
        for dirpath, dirnames, filenames in os.walk(plat_dir):
            dirnames[:] = sorted(d for d in dirnames if d not in SKIP_DIRS)
            for fname in sorted(filenames):
                fpath = Path(dirpath) / fname
                if fpath.suffix.lower() not in SOURCE_EXTS:
                    continue
                rel = fpath.relative_to(root)
                if is_exempt_path(rel):
                    files_exempted += 1
                    continue
                files_scanned += 1
                file_v = scan_file(fpath, rel.as_posix())
                plat_count += len(file_v)
                violations.extend(file_v)
        by_platform[plat] = plat_count

    elapsed_ms = round((time.perf_counter() - t0) * 1000.0, 2)
    return {
        "gate": "no_stick_figure_icons",
        "status": "PASS" if not violations else "FAIL",
        "root": str(root),
        "files_scanned": files_scanned,
        "files_exempted": files_exempted,
        "by_platform": by_platform,
        "violation_count": len(violations),
        "elapsed_ms": elapsed_ms,
        "violations": violations,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="lux-ui v2 zero stick-figure icons gate")
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument("--json", action="store_true", help="Print JSON output only")
    args = parser.parse_args(argv)
    report = audit(args.root)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(
            f"[no_stick_figure_icons] {report['status']} | "
            f"scanned={report['files_scanned']} violations={report['violation_count']} "
            f"by_platform={report['by_platform']} ({report['elapsed_ms']}ms)"
        )
        for v in report["violations"][:20]:
            print(f"  - {v['file']}:{v['line']} [{v['rule']}] {v['match']}")
    return 0 if report["status"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
