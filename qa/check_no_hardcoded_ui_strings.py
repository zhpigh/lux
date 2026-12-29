#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Gate 4 (v2 Readiness): Zero Hardcoded UI Strings & Zero Engineering Jargon Audit.

Scans native & web component sources under apple/, windows/, android/, harmony/,
linux/, and web/ (exempting tokens/generated/, tests/, and i18n registries) to detect:
  1. Hardcoded CJK UI string literals outside generated i18n catalogs.
  2. Banned engineering jargon leaking into user-facing UI strings.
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

RE_C_STR_OR_COMMENT = re.compile(
    r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|//[^\n]*|/\*.*?\*/',
    re.DOTALL,
)
RE_STRING_LITERAL = re.compile(r'"((?:\\.|[^"\\])*)"|\'((?:\\.|[^\'\\])*)\'')
RE_CJK = re.compile(r"[\u4e00-\u9fff]")

BANNED_JARGON_PATTERNS: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("WebView2", re.compile(r"\bWeb" + r"View2\b", re.IGNORECASE)),
    ("WS_EX_NOACTIVATE", re.compile(r"\bWS_EX_NOACTIVATE\b")),
    ("HKCU Run", re.compile(r"\bHKCU\s+Run\b", re.IGNORECASE)),
    ("Named Pipe", re.compile(r"\bNamed\s+Pipe\b", re.IGNORECASE)),
    ("telemetry", re.compile(r"\btelemetry\b|\u9065\u6d4b", re.IGNORECASE)),
    ("0ms_hot_switch", re.compile(r"0\s*ms\s*\u70ed\u5207", re.IGNORECASE)),
    ("rtl_mirror_jargon", re.compile(r"RTL\s*\u955c\u50cf", re.IGNORECASE)),
    ("Direct2D", re.compile(r"\bDirect2D\b", re.IGNORECASE)),
    ("Electron", re.compile(r"\bElec" + r"tron\b", re.IGNORECASE)),
    ("daemon", re.compile(r"\bdaemon\b|\u5b88\u62a4\u8fdb\u7a0b", re.IGNORECASE)),
)


def is_exempt_path(rel_path: Path) -> bool:
    parts_lower = [p.lower() for p in rel_path.parts]
    joined = "/".join(parts_lower)
    if "tokens/generated/" in joined or "/generated/" in joined:
        return True
    if any(part in ("tests", "test", "examples", "example") for part in parts_lower[:-1]):
        return True
    name_low = rel_path.name.lower()
    if any(tok in name_low for tok in ("luxstrings", "lux_strings", "i18n", "localecatalog")):
        return True
    return False


def strip_comments_preserve_lines(text: str) -> str:
    def _repl(m: re.Match[str]) -> str:
        tok = m.group(0)
        if tok[0] in ('"', "'"):
            return tok
        return "\n" * tok.count("\n")

    return RE_C_STR_OR_COMMENT.sub(_repl, text)


def scan_file(path: Path, rel_posix: str) -> list[dict[str, Any]]:
    try:
        raw = path.read_text(encoding="utf-8", errors="ignore")
    except OSError:
        return []
    cleaned = strip_comments_preserve_lines(raw)
    raw_lines = raw.splitlines()
    violations: list[dict[str, Any]] = []

    for lineno, line in enumerate(cleaned.splitlines(), start=1):
        if not line.strip():
            continue
        snippet = raw_lines[lineno - 1].strip()[:140]
        seen: set[tuple[str, str]] = set()
        for sm in RE_STRING_LITERAL.finditer(line):
            lit = sm.group(1) if sm.group(1) is not None else (sm.group(2) or "")
            if not lit:
                continue
            if RE_CJK.search(lit):
                key = ("HARDCODED_CJK_UI_STRING", lit[:40])
                if key not in seen:
                    seen.add(key)
                    violations.append({
                        "file": rel_posix,
                        "line": lineno,
                        "rule": "HARDCODED_CJK_UI_STRING",
                        "match": lit[:60],
                        "snippet": snippet,
                    })
            for label, pat in BANNED_JARGON_PATTERNS:
                jm = pat.search(lit)
                if jm:
                    key = ("BANNED_ENGINEERING_JARGON", label)
                    if key not in seen:
                        seen.add(key)
                        violations.append({
                            "file": rel_posix,
                            "line": lineno,
                            "rule": "BANNED_ENGINEERING_JARGON",
                            "match": jm.group(0),
                            "snippet": snippet,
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
        "gate": "no_hardcoded_ui_strings",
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
    parser = argparse.ArgumentParser(description="lux-ui v2 zero hardcoded UI strings gate")
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument("--json", action="store_true", help="Print JSON output only")
    args = parser.parse_args(argv)
    report = audit(args.root)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(
            f"[no_hardcoded_ui_strings] {report['status']} | "
            f"scanned={report['files_scanned']} violations={report['violation_count']} "
            f"by_platform={report['by_platform']} ({report['elapsed_ms']}ms)"
        )
        for v in report["violations"][:20]:
            print(f"  - {v['file']}:{v['line']} [{v['rule']}] {v['match']}")
    return 0 if report["status"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
