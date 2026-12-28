#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Gate 1: Zero Magic Numbers & Hardcoded Color Audit for lux-ui.

Scans native component sources under apple/, windows/, android/, harmony/, and
linux/ (auto-exempting tokens/generated/ and *Tokens* abstraction layers) to
block scattered hardcoded Hex colors, platform color literals, legacy grey-fog
colors (#1F2021/#181818/#090A0C), and forbidden col-resize cursors.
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

PLATFORM_DIRS = ("apple", "windows", "android", "harmony", "linux")

SOURCE_EXTS = frozenset({
    ".swift", ".m", ".mm", ".h", ".hpp", ".c", ".cc", ".cpp",
    ".rs", ".kt", ".kts", ".java", ".ets", ".ts", ".css", ".scss", ".xml",
})

SKIP_DIRS = frozenset({
    ".git", ".build", "build", "target", "DerivedData", ".gradle",
    "oh_modules", "node_modules", "__pycache__", ".hvigor", ".idea", ".vscode",
})

LEGACY_GREY_FOG_HEX = frozenset({"1F2021", "181818", "090A0C"})
BANNED_LEGACY_HEX = frozenset({"9E9E9E", "B4BAC4", "868E9C", "007AFF"})

RE_HEX_6_8 = re.compile(r"(?<![A-Za-z0-9_])#([0-9A-Fa-f]{6}(?:[0-9A-Fa-f]{2})?)\b")
RE_HEX_3_COLOR = re.compile(
    r"""(?:['"]#[0-9A-Fa-f]{3}['"]|(?<=:\s)#[0-9A-Fa-f]{3}\b|(?<=:)#[0-9A-Fa-f]{3}\b)"""
)
RE_LEGACY_HEX_0X = re.compile(
    r"\b0[xX](?:[0-9A-Fa-f]{2})?(1[Ff]2021|181818|090[Aa]0[Cc])(?:[0-9A-Fa-f]{2})?[uUlL]*\b"
)
RE_LEGACY_RGB_TUPLE = re.compile(
    r"\brgba?\s*\(\s*(?:0x1[Ff]|31)\s*,\s*(?:0x20|32)\s*,\s*(?:0x21|33)\b"
    r"|\brgba?\s*\(\s*(?:0x18|24)\s*,\s*(?:0x18|24)\s*,\s*(?:0x18|24)\b"
    r"|\brgba?\s*\(\s*(?:0x09|9)\s*,\s*(?:0x0[Aa]|10)\s*,\s*(?:0x0[Cc]|12)\b"
)
RE_COLOR_HEX_API = re.compile(
    r"\b(?:Color|NSColor|UIColor|CGColor|ColorRgba|RGBA|RGB|from_hex|fromHex|"
    r"backgroundColor|fontColor|borderColor|fillColor|strokeColor)\s*(?:::|\.)?\s*"
    r"(?:rgb|rgba|hex|from_hex|fromHex)?\s*\(\s*(?:hex\s*:\s*)?"
    r"0[xX][0-9A-Fa-f]{6,8}[uUlL]*"
)
RE_COLOR_RGB_CONSTRUCTOR = re.compile(
    r"\b(?:NSColor|UIColor|CGColor|Color)\s*\(\s*(?:srgbRed|displayP3Red|calibratedRed|red)\s*:"
    r"|\bColor\s*\(\s*red\s*="
    r"|\bColorRgba::rgba?\s*\(\s*(?:0[xX][0-9A-Fa-f]+|\d+)"
    r"|\bD2D1_COLOR_F\s*\{\s*[0-9.]"
    r"|\bGdkRGBA\s*\{\s*[0-9.]"
    r"|\b(?:from_rgb|from_rgba|fromRgb|fromRgba)\s*\(\s*(?:0[xX][0-9A-Fa-f]+|\d+)"
)
RE_CSS_RGBA = re.compile(
    r"\brgba?\s*\(\s*\d{1,3}\s*,\s*\d{1,3}\s*,\s*\d{1,3}(?:\s*,\s*[0-9.]+)?\s*\)"
)
RE_COL_RESIZE = re.compile(r"\bcol-resize\b", re.IGNORECASE)


def is_exempt_path(rel_path: Path) -> bool:
    """Return True for tokens/generated/ and *Tokens* abstraction layer files."""
    parts_lower = [p.lower() for p in rel_path.parts]
    joined = "/".join(parts_lower)
    if "tokens/generated/" in joined or "/generated/" in joined:
        return True
    if any("token" in part for part in parts_lower):
        return True
    return False


def strip_comments_preserve_lines(text: str, ext: str) -> str:
    """Strip comments while preserving line numbers and keeping string literals."""
    if ext == ".xml":
        return re.sub(
            r"<!--.*?-->",
            lambda m: "\n" * m.group(0).count("\n"),
            text,
            flags=re.DOTALL,
        )
    out: list[str] = []
    i = 0
    n = len(text)
    in_str: str | None = None
    in_line_comment = False
    in_block_comment = False
    while i < n:
        ch = text[i]
        nxt = text[i + 1] if i + 1 < n else ""
        if in_line_comment:
            if ch == "\n":
                in_line_comment = False
                out.append("\n")
            else:
                out.append(" ")
            i += 1
            continue
        if in_block_comment:
            if ch == "*" and nxt == "/":
                in_block_comment = False
                out.append("  ")
                i += 2
            else:
                out.append("\n" if ch == "\n" else " ")
                i += 1
            continue
        if in_str is not None:
            out.append(ch)
            if ch == "\\" and i + 1 < n:
                out.append(text[i + 1])
                i += 2
                continue
            if ch == in_str:
                in_str = None
            i += 1
            continue
        if ch in ('"', "'"):
            in_str = ch
            out.append(ch)
            i += 1
            continue
        if ch == "/" and nxt == "/":
            in_line_comment = True
            out.append("  ")
            i += 2
            continue
        if ch == "/" and nxt == "*":
            in_block_comment = True
            out.append("  ")
            i += 2
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def _normalize_hex6(hex_digits: str) -> str:
    upper = hex_digits.upper()
    if len(upper) == 8:
        # Handle both #AARRGGBB (Android/Harmony) and #RRGGBBAA (CSS/Swift).
        if upper[2:] in LEGACY_GREY_FOG_HEX or upper[2:] in BANNED_LEGACY_HEX:
            return upper[2:]
        return upper[:6]
    return upper


def scan_file(path: Path, rel_path: str) -> list[dict[str, Any]]:
    """Scan one component source file and return structured violations."""
    try:
        raw = path.read_text(encoding="utf-8", errors="ignore")
    except OSError:
        return []
    cleaned = strip_comments_preserve_lines(raw, path.suffix.lower())
    raw_lines = raw.splitlines()
    violations: list[dict[str, Any]] = []

    for lineno, line in enumerate(cleaned.splitlines(), start=1):
        if not line.strip():
            continue
        snippet = raw_lines[lineno - 1].strip()[:140]
        seen_matches: set[tuple[str, str]] = set()

        def add(rule: str, match_text: str) -> None:
            key = (rule, match_text)
            if key not in seen_matches:
                seen_matches.add(key)
                violations.append({
                    "file": rel_path,
                    "line": lineno,
                    "rule": rule,
                    "match": match_text,
                    "snippet": snippet,
                })

        for m in RE_HEX_6_8.finditer(line):
            hex6 = _normalize_hex6(m.group(1))
            token = f"#{m.group(1).upper()}"
            if hex6 in LEGACY_GREY_FOG_HEX:
                add("LEGACY_GREY_FOG_HEX", token)
            elif hex6 in BANNED_LEGACY_HEX:
                add("BANNED_LEGACY_COLOR", token)
            else:
                add("HARDCODED_HEX_COLOR", token)

        for m in RE_HEX_3_COLOR.finditer(line):
            add("HARDCODED_HEX_COLOR", m.group(0))

        for m in RE_LEGACY_HEX_0X.finditer(line):
            add("LEGACY_GREY_FOG_HEX", m.group(0))

        for m in RE_LEGACY_RGB_TUPLE.finditer(line):
            add("LEGACY_GREY_FOG_HEX", m.group(0))

        for m in RE_COLOR_HEX_API.finditer(line):
            add("HARDCODED_COLOR_API_LITERAL", m.group(0))

        for m in RE_COLOR_RGB_CONSTRUCTOR.finditer(line):
            add("HARDCODED_COLOR_API_LITERAL", m.group(0))

        for m in RE_CSS_RGBA.finditer(line):
            add("HARDCODED_CSS_RGBA_LITERAL", m.group(0))

        for m in RE_COL_RESIZE.finditer(line):
            add("BANNED_COL_RESIZE_CURSOR", m.group(0))

    return violations


def audit(root: Path) -> dict[str, Any]:
    """Run zero-magic-numbers audit across all 5 platform directories."""
    t0 = time.perf_counter()
    root = root.resolve()
    files_scanned = 0
    files_exempted = 0
    scanned_platforms: list[str] = []
    violations: list[dict[str, Any]] = []

    for plat in PLATFORM_DIRS:
        plat_dir = root / plat
        if not plat_dir.is_dir():
            continue
        scanned_platforms.append(plat)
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
                violations.extend(scan_file(fpath, rel.as_posix()))

    elapsed_ms = round((time.perf_counter() - t0) * 1000.0, 2)
    status = "PASS" if not violations else "FAIL"
    return {
        "gate": "zero_magic_numbers",
        "status": status,
        "root": str(root),
        "platforms_found": scanned_platforms,
        "files_scanned": files_scanned,
        "files_exempted": files_exempted,
        "violation_count": len(violations),
        "elapsed_ms": elapsed_ms,
        "violations": violations,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="lux-ui 0-Token zero magic numbers gate")
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument("--json", action="store_true", help="Print JSON output only")
    args = parser.parse_args(argv)
    report = audit(args.root)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(
            f"[zero_magic_numbers] {report['status']} | "
            f"scanned={report['files_scanned']} exempted={report['files_exempted']} "
            f"violations={report['violation_count']} ({report['elapsed_ms']}ms)"
        )
        for v in report["violations"][:20]:
            print(f"  - {v['file']}:{v['line']} [{v['rule']}] {v['match']} :: {v['snippet']}")
    return 0 if report["status"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
