#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Gate 3: Repository Hygiene Audit for lux-ui.

Checks three non-negotiable repo invariants:
  1. Every source file is <= 400 lines.
  2. Zero GPL / AGPL dependencies, license files, or source license headers
     (LGPL dynamic linking on Linux GTK4 is permitted).
  3. Zero WebView / Electron / Flutter / React Native / Slint framework
     residues (with narrow exemption for the `sen` business content host slot
     for native web content host views only).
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

MAX_SOURCE_LINES = 400

SOURCE_EXTS = frozenset({
    ".py", ".swift", ".m", ".mm", ".h", ".hpp", ".c", ".cc", ".cpp",
    ".rs", ".kt", ".kts", ".java", ".ets", ".ts", ".tsx", ".js", ".jsx",
    ".css", ".scss", ".sh",
})

MANIFEST_NAMES = frozenset({
    "Cargo.toml", "Cargo.lock", "Package.swift", "Package.resolved",
    "build.gradle", "build.gradle.kts", "settings.gradle", "settings.gradle.kts",
    "oh-package.json5", "package.json", "CMakeLists.txt", "meson.build",
    "pyproject.toml", "pubspec.yaml",
})

SKIP_DIRS = frozenset({
    ".git", ".build", "build", "target", "DerivedData", ".gradle",
    "oh_modules", "node_modules", "__pycache__", ".hvigor", ".idea", ".vscode",
})

# Constructed dynamically so this audit script does not self-trigger on raw headers.
_GPL_CORE = r"(?<![A-Za-z])(?:A?G" + r"PL)(?:[-_ ]?v?[123](?:\.\d)?(?:-(?:only|or-later))?|\b)"
RE_GPL_TOKEN = re.compile(_GPL_CORE, re.IGNORECASE)
RE_GNU_GPL_PHRASE = re.compile(
    r"GNU\s+(?:Affero\s+)?General\s+Public\s+License", re.IGNORECASE
)
RE_NEGATED_GPL = re.compile(
    r"(?:zero|no|0|without|forbid(?:den)?|ban(?:ned)?|never|not|严禁|禁止|零)\s+[^\n]{0,20}A?G" + r"PL",
    re.IGNORECASE,
)
RE_MANIFEST_LICENSE_KEY = re.compile(
    r"""(?:SPDX-License-Identifier\s*:|^\s*"?license"?\s*[:=])""",
    re.IGNORECASE,
)

FRAMEWORK_PATTERNS: dict[str, re.Pattern[str]] = {
    "webview": re.compile(
        r"\b(?:" + "|".join((
            "WKWeb" + "View",
            "Web" + "View2",
            "ICoreWeb" + "View2",
            "WebKit" + "GTK",
            "webkit2" + "gtk",
            "webkit" + "gtk",
            "UIWeb" + "View",
            "Web" + "ViewClient",
            "wry",
            "tauri",
        )) + r")\b"
        r"|android\.webkit\.Web" + r"View"
        r"|@ohos\.web\.web" + r"view",
        re.IGNORECASE,
    ),
    "electron": re.compile(
        r"\b(?:" + "|".join((
            "elec" + "tron",
            "Browser" + "Window",
            "ipc" + "Renderer",
            "context" + "Bridge",
        )) + r")\b",
        re.IGNORECASE,
    ),
    "flutter": re.compile(
        r"package:flut" + r"ter"
        r"|\b(?:" + "|".join((
            "Flutter" + "Engine",
            "FlutterView" + "Controller",
            "Stateless" + "Widget",
            "Stateful" + "Widget",
            "flut" + "ter_sdk",
        )) + r")\b"
        r"|io\.flut" + r"ter",
    ),
    "react_native": re.compile(
        r"react-" + r"native"
        r"|\b(?:" + "|".join(("RCTRoot" + "View", "React" + "Activity")) + r")\b"
        r"|com\.facebook\.re" + r"act",
        re.IGNORECASE,
    ),
    "slint": re.compile(
        r"\bsli" + r"nt(?:-build|::|\b)",
        re.IGNORECASE,
    ),
}

RE_SEN_SLOT_PATH = re.compile(
    r"(?:^|/)(?:slots/sen/|sen/slots/|[^/]*sen[^/]*(?:slot|web_?host|content_?host|browser_?host)[^/]*$"
    r"|[^/]*(?:slot|web_?host|content_?host|browser_?host)[^/]*sen[^/]*$)",
    re.IGNORECASE,
)


def is_sen_content_slot(rel_posix: str) -> bool:
    """True when a file is explicitly scoped as the `sen` business content host slot."""
    return bool(RE_SEN_SLOT_PATH.search(rel_posix))


def is_static_audit_file(rel: Path) -> bool:
    """True for QA / static-audit scripts (still line-count & license-header checked)."""
    if len(rel.parts) >= 2 and rel.parts[0] == "qa":
        return True
    parts_lower = [p.lower() for p in rel.parts]
    if "tests" in parts_lower[:-1]:
        if re.fullmatch(r"verify_[a-z0-9_]*tokens\.py", rel.name):
            return True
        if rel.name.endswith(("AuditTests.swift", "AuditTest.swift")):
            return True
    return False


def is_linux_sen_webkitgtk_decl(
    rel_posix: str,
    lines: list[str],
    line_idx: int,
    match_text: str,
) -> bool:
    """Narrow exemption for linux/lux-ui-linux `sen` browser content host slot declarations."""
    if not rel_posix.startswith("linux/lux-ui-linux/") or "webkit" not in match_text.lower():
        return False
    line = lines[line_idx - 1]
    if rel_posix == "linux/lux-ui-linux/include/lux_ui_linux.h":
        return "LUX_SLOT_WEBKITGTK" in line
    if rel_posix == "linux/lux-ui-linux/src/lux_gtk_slots.c":
        return any("LUX_SLOT_WEBKITGTK" in l and "sen" in "\n".join(lines).lower() for l in lines)
    if rel_posix == "linux/lux-ui-linux/CMakeLists.txt":
        if "LUX_ENABLE_WEBKITGTK" in line:
            return True
        window = "\n".join(lines[max(0, line_idx - 8):line_idx])
        return "LUX_ENABLE_WEBKITGTK" in window
    if rel_posix == "linux/lux-ui-linux/meson.build":
        return "required: false" in line and any("LUX_HAS_WEBKITGTK" in l for l in lines)
    return False


RE_HEADER_COMMENT_LINE = re.compile(
    r"^\s*(?:#|//|/\*|\*|\"\"\"|'''|SPDX-License-Identifier\s*:|License\s*:)",
    re.IGNORECASE,
)


def check_gpl_lines(lines: list[str], rel_posix: str, is_manifest: bool, header_only: bool) -> list[dict[str, Any]]:
    """Detect GPL/AGPL headers, license declarations, or dependencies."""
    violations: list[dict[str, Any]] = []
    limit = 25 if header_only else len(lines)
    for idx, line in enumerate(lines[:limit], start=1):
        if header_only and not RE_HEADER_COMMENT_LINE.search(line):
            continue
        is_decl = is_manifest or bool(RE_MANIFEST_LICENSE_KEY.search(line))
        if not is_decl and not RE_GNU_GPL_PHRASE.search(line) and RE_NEGATED_GPL.search(line):
            continue
        m = RE_GNU_GPL_PHRASE.search(line) or RE_GPL_TOKEN.search(line)
        if m:
            violations.append({
                "check": "zero_gpl_agpl",
                "file": rel_posix,
                "line": idx,
                "rule": "GPL_AGPL_PROHIBITED",
                "match": m.group(0),
                "snippet": line.strip()[:140],
            })
    return violations


def check_frameworks(
    lines: list[str],
    rel_posix: str,
    exempted_sen_slots: set[str],
) -> list[dict[str, Any]]:
    """Detect forbidden non-native framework residues."""
    violations: list[dict[str, Any]] = []
    sen_exempt = is_sen_content_slot(rel_posix)
    for idx, line in enumerate(lines, start=1):
        for fw_name, pat in FRAMEWORK_PATTERNS.items():
            m = pat.search(line)
            if not m:
                continue
            if fw_name == "webview" and (
                sen_exempt or is_linux_sen_webkitgtk_decl(rel_posix, lines, idx, m.group(0))
            ):
                exempted_sen_slots.add(rel_posix)
                continue
            violations.append({
                "check": "zero_forbidden_frameworks",
                "file": rel_posix,
                "line": idx,
                "rule": f"FORBIDDEN_FRAMEWORK_{fw_name.upper()}",
                "match": m.group(0),
                "snippet": line.strip()[:140],
            })
    return violations


def audit(root: Path, max_lines: int = MAX_SOURCE_LINES) -> dict[str, Any]:
    """Run all 3 repository hygiene checks."""
    t0 = time.perf_counter()
    root = root.resolve()
    source_files_checked = 0
    manifests_checked = 0
    violations: list[dict[str, Any]] = []
    exempted_sen_slots: set[str] = set()

    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = sorted(d for d in dirnames if d not in SKIP_DIRS)
        for fname in sorted(filenames):
            fpath = Path(dirpath) / fname
            rel = fpath.relative_to(root)
            rel_posix = rel.as_posix()
            ext = fpath.suffix.lower()
            upper_name = fname.upper()

            is_source = ext in SOURCE_EXTS
            is_manifest = fname in MANIFEST_NAMES
            is_license_file = upper_name.startswith(("LICENSE", "COPYING"))
            if not (is_source or is_manifest or is_license_file):
                continue

            try:
                text = fpath.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            lines = text.splitlines()
            audit_file = is_static_audit_file(rel)

            if is_source:
                source_files_checked += 1
                if len(lines) > max_lines:
                    violations.append({
                        "check": "max_line_count",
                        "file": rel_posix,
                        "line": len(lines),
                        "rule": "SOURCE_FILE_EXCEEDS_400_LINES",
                        "match": f"{len(lines)} > {max_lines}",
                        "snippet": f"{rel_posix} has {len(lines)} lines (limit {max_lines})",
                    })

            if is_manifest or is_license_file:
                manifests_checked += 1

            # GPL/AGPL check: full scan for manifests/licenses/code, header-only for static audit scripts
            violations.extend(
                check_gpl_lines(
                    lines,
                    rel_posix,
                    is_manifest=is_manifest,
                    header_only=audit_file,
                )
            )

            # Framework residue check: scan all non-audit source files and manifests
            if (is_source or is_manifest) and not audit_file:
                violations.extend(check_frameworks(lines, rel_posix, exempted_sen_slots))

    elapsed_ms = round((time.perf_counter() - t0) * 1000.0, 2)
    status = "PASS" if not violations else "FAIL"
    return {
        "gate": "repo_hygiene",
        "status": status,
        "root": str(root),
        "max_lines_limit": max_lines,
        "source_files_checked": source_files_checked,
        "manifests_and_licenses_checked": manifests_checked,
        "exempted_sen_slots": sorted(exempted_sen_slots),
        "violation_count": len(violations),
        "elapsed_ms": elapsed_ms,
        "violations": violations,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="lux-ui repo hygiene gate")
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument("--max-lines", type=int, default=MAX_SOURCE_LINES)
    parser.add_argument("--json", action="store_true", help="Print JSON output only")
    args = parser.parse_args(argv)
    report = audit(args.root, max_lines=args.max_lines)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(
            f"[repo_hygiene] {report['status']} | "
            f"sources={report['source_files_checked']} "
            f"manifests={report['manifests_and_licenses_checked']} "
            f"violations={report['violation_count']} ({report['elapsed_ms']}ms)"
        )
        for v in report["violations"][:20]:
            print(f"  - {v['file']}:{v['line']} [{v['rule']}] {v['match']}")
    return 0 if report["status"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
