#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Gate 2: Cross-Platform 5-Target Token Parity Audit for lux-ui.

Validates tokens/lux-tokens.json and all 5 platform generated outputs
(Apple/Swift, Windows/Rust|C++, Android/Kotlin, HarmonyOS/ArkTS, Linux/GTK4)
for zero drift on dark/light color ramps, 0.5px segment outer border, 0px
segment inner thumb border, 28px segment height, 156/72px main sidebar,
184/156-260px settings sidebar, and 100% opaque #222224/#FFFFFF overlays.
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

PLATFORMS = ("apple", "windows", "android", "harmony", "linux")
BANNED_LEGACY_HEX = ("#1F2021", "#181818", "#090A0C")
SKIP_DIRS = frozenset({".git", ".build", "build", "target", "DerivedData", ".gradle", "node_modules", "oh_modules"})

DARK_REQUIRED_COLORS: dict[str, str] = {
    "bgCanvas": "#0A0A0A", "bgSidebar": "#111111", "bgCard": "#161616",
    "bgCardSecondary": "#1F1F1F", "bgTrack": "#0E0E0E", "bgElevated": "#222224",
    "segThumb": "#2A2A2A", "textPrimary": "#F5F5F5", "textSecondary": "#B5B5B5",
    "textMuted": "#888888", "switchOffKnob": "#9A9A9A", "pillActiveBg": "#F5F5F5",
    "pillActiveText": "#0A0A0A", "statusSuccess": "#30D158", "statusInfo": "#64D2FF",
    "statusWarning": "#FFD60A", "statusDanger": "#FF453A",
}

LIGHT_REQUIRED_COLORS: dict[str, str] = {
    "bgCanvas": "#FAFAFB", "bgSidebar": "#F6F7F9", "bgCard": "#FFFFFF",
    "bgCardSecondary": "#F4F5F8", "bgTrack": "#ECEEF2", "bgElevated": "#FFFFFF",
    "segThumb": "#FFFFFF", "textPrimary": "#0F1115", "textSecondary": "#454B54",
    "textMuted": "#68707C", "pillActiveBg": "#111318", "pillActiveText": "#FFFFFF",
    "statusSuccess": "#248A3D", "statusInfo": "#0071E3", "statusWarning": "#B25000",
    "statusDanger": "#D70015",
}

METRIC_SPECS: dict[str, tuple[float, tuple[str, ...]]] = {
    "segmentBorderWidth": (0.5, ("segmentborderwidth", "segborderwidth", "hairline2x", "segmentouterborderwidth")),
    "segmentThumbBorderWidth": (0.0, ("segmentthumbborderwidth", "segthumbborderwidth", "segmentinnerborderwidth")),
    "segmentHeight": (28.0, ("segmentheight", "segheight")),
    "sidebarDefaultWidth": (156.0, ("sidebardefaultwidth", "sidebarexpandedwidth", "sidebarmaindefault")),
    "sidebarCollapsedWidth": (72.0, ("sidebarcollapsedwidth", "sidebarmaincollapsed")),
    "settingsSidebarDefaultWidth": (184.0, ("settingssidebardefaultwidth", "sidebarsettingsdefault")),
    "settingsSidebarMinWidth": (156.0, ("settingssidebarminwidth", "sidebarsettingsmin")),
    "settingsSidebarMaxWidth": (260.0, ("settingssidebarmaxwidth", "sidebarsettingsmax")),
}

COLOR_KEY_ALIASES: dict[str, tuple[str, ...]] = {
    "bgCanvas": ("bgcanvas", "canvas"),
    "bgSidebar": ("bgsidebar", "bgsidebarfallback", "sidebarbg"),
    "bgCard": ("bgcard", "cardbg"),
    "bgCardSecondary": ("bgcardsecondary", "bgcard2", "btnbg"),
    "bgTrack": ("bgtrack", "trackbg"),
    "bgElevated": ("bgelevated", "popmenu", "popmenubg", "overlaybg"),
    "segThumb": ("segthumb", "segmentthumb"),
    "textPrimary": ("textprimary", "fgprimary"),
    "textSecondary": ("textsecondary", "fgsecondary"),
    "textMuted": ("textmuted", "fgmuted"),
    "switchOffKnob": ("switchoffknob", "switchknoboff"),
    "pillActiveBg": ("pillactivebg", "pillactive"),
    "pillActiveText": ("pillactivetext",),
    "statusSuccess": ("statussuccess", "statusgreen"),
    "statusInfo": ("statusinfo", "statusblue"),
    "statusWarning": ("statuswarning", "statusyellow"),
    "statusDanger": ("statusdanger", "statusred"),
}

PLATFORM_GEN_RULES: dict[str, tuple[tuple[str, ...], tuple[str, ...]]] = {
    "apple": (("apple", "swift", "macos", "ios"), (".swift",)),
    "windows": (("windows", "win", "win32", "rust", "cpp"), (".rs", ".hpp", ".h", ".cpp")),
    "android": (("android", "kotlin", "compose"), (".kt",)),
    "harmony": (("harmony", "arkts", "arkui", "ohos"), (".ets", ".ts")),
    "linux": (("linux", "gtk4", "gtk", "c"), (".h", ".c", ".hpp", ".rs", ".css")),
}

_INT_SFX = r"(?:[uUlL]{1,3}|[ui](?:32|64))?"
RE_BINDING_NUM = re.compile(
    r"(?:--)?([A-Za-z_][A-Za-z0-9_-]*)\s*(?::[^=\n]+)?(?:=|:)\s*"
    r"(?:CGFloat\s*\(|Dp\s*\(|f32::from\s*\()?\s*(-?\d+(?:\.\d+)?)(?![xX])"
    r"\s*(?:\.(?:dp|sp|vp|px)|f32|f64|f|px|dp|vp|pt)?\b"
)
RE_C_DEFINE_NUM = re.compile(
    r"#\s*define\s+([A-Za-z_][A-Za-z0-9_]*)\s+\(?\s*(-?\d+(?:\.\d+)?)(?![xX])[fFlL]?\s*\)?"
)
RE_HEX_LIT = re.compile(rf"(?:#|0[xX])([0-9A-Fa-f]{{6}}(?:[0-9A-Fa-f]{{2}})?){_INT_SFX}\b")
RE_RGB_BYTES = re.compile(
    r"(?:rgb|rgba|ColorRgba::rgba?|from_rgba?|Color::rgba?|LuxRgba::new)\s*\(\s*"
    r"(0[xX][0-9A-Fa-f]{1,2}|\d{1,3})\s*,\s*"
    r"(0[xX][0-9A-Fa-f]{1,2}|\d{1,3})\s*,\s*"
    r"(0[xX][0-9A-Fa-f]{1,2}|\d{1,3})"
    r"(?:\s*,\s*(255|0[xX][Ff]{2}|1(?:\.0+)?f?))?\s*\)"
)
RE_KEY_COLOR_BIND = re.compile(
    rf"(?:--)?([A-Za-z_][A-Za-z0-9_-]*)\s*(?::[^=\n]+)?(?:=|:)\s*[^\n]{{0,40}}?"
    rf"(?:#|0[xX])([0-9A-Fa-f]{{6}}(?:[0-9A-Fa-f]{{2}})?){_INT_SFX}\b"
)
RE_TRANSLUCENT_OVERLAY = re.compile(
    rf"(?:bg_?elevated|pop_?menu|overlay_?bg|popMenuDark|popMenuLight)[^\n]{{0,80}}"
    rf"(?:rgba\s*\([^)]*,\s*(0\.\d+|0)\s*\)|#([0-9A-Fa-f]{{8}})\b|0[xX]([0-9A-Fa-f]{{8}}){_INT_SFX}\b)",
    re.IGNORECASE,
)

VALID_CANVAS_HEX = frozenset({"#0A0A0A", "#FAFAFB", "#F7F7F9", "#000000", "#FFFFFF"})
VALID_ELEVATED_HEX = frozenset({"#222224", "#FFFFFF", "#1A1A1C"})


def norm_key(name: str) -> str:
    cleaned = re.sub(r"^k(?=[A-Z])", "", name.lstrip("-"))
    cleaned = re.sub(r"^(?:lux_?)?(?:metric_?)?", "", cleaned, flags=re.IGNORECASE)
    return re.sub(r"[^a-z0-9]", "", cleaned.lower())


def strip_c_comments(text: str) -> str:
    text = re.sub(r"/\*.*?\*/", " ", text, flags=re.DOTALL)
    return re.sub(r"(?<!:)//[^\n]*", "", text)


def _parse_byte(tok: str) -> int:
    return int(tok, 16) if tok.lower().startswith("0x") else int(tok, 10)


def extract_opaque_hexes(text: str) -> set[str]:
    opaque: set[str] = set()
    for m in RE_HEX_LIT.finditer(text):
        h = m.group(1).upper()
        if len(h) == 6:
            opaque.add(f"#{h}")
        elif len(h) == 8 and h.startswith("FF"):
            opaque.add(f"#{h[2:]}")
        elif len(h) == 8 and h.endswith("FF"):
            opaque.add(f"#{h[:6]}")
    for m in RE_RGB_BYTES.finditer(text):
        r, g, b = (_parse_byte(m.group(i)) for i in (1, 2, 3))
        if 0 <= r <= 255 and 0 <= g <= 255 and 0 <= b <= 255:
            opaque.add(f"#{r:02X}{g:02X}{b:02X}")
    return opaque


def extract_numeric_bindings(text: str) -> dict[str, list[float]]:
    bindings: dict[str, list[float]] = {}
    for pattern in (RE_BINDING_NUM, RE_C_DEFINE_NUM):
        for m in pattern.finditer(text):
            k = norm_key(m.group(1))
            try:
                bindings.setdefault(k, []).append(float(m.group(2)))
            except ValueError:
                continue
    return bindings


def _lookup_norm(mapping: dict[str, Any], aliases: tuple[str, ...]) -> tuple[bool, Any]:
    norm_map = {norm_key(k): v for k, v in mapping.items()}
    for alias in aliases:
        if alias in norm_map:
            return True, norm_map[alias]
    return False, None


def _viol(scope: str, rule: str, detail: str) -> dict[str, Any]:
    return {"scope": scope, "rule": rule, "detail": detail}


def validate_tokens_json(tokens_path: Path) -> list[dict[str, Any]]:
    violations: list[dict[str, Any]] = []
    rel = tokens_path.name
    try:
        raw_text = tokens_path.read_text(encoding="utf-8")
        data = json.loads(raw_text)
    except (OSError, json.JSONDecodeError) as exc:
        return [_viol("ssot_json", "INVALID_TOKENS_JSON", f"{rel}: {exc}")]

    for banned in BANNED_LEGACY_HEX:
        if banned in raw_text.upper():
            violations.append(_viol("ssot_json", "LEGACY_GREY_FOG_IN_SSOT", f"Banned {banned} in {rel}"))

    colors = data.get("colors", {})
    for theme_name, expected_map in (("dark", DARK_REQUIRED_COLORS), ("light", LIGHT_REQUIRED_COLORS)):
        theme_colors = colors.get(theme_name)
        if not isinstance(theme_colors, dict):
            violations.append(_viol("ssot_json", "MISSING_THEME_RAMP", f"Missing colors.{theme_name} in {rel}"))
            continue
        for key, expected_hex in expected_map.items():
            found, actual = _lookup_norm(theme_colors, COLOR_KEY_ALIASES[key])
            if not found:
                violations.append(_viol("ssot_json", "MISSING_COLOR_TOKEN", f"colors.{theme_name}.{key} missing ({expected_hex})"))
            elif str(actual).upper() != expected_hex:
                violations.append(_viol("ssot_json", "COLOR_TOKEN_DRIFT", f"colors.{theme_name}.{key}={actual!r} != {expected_hex}"))

    solid = data.get("materials", {}).get("mandatoryOpaqueSolid", {})
    if isinstance(solid, dict) and solid:
        if float(solid.get("minOpacity", 1.0)) < 1.0 or float(solid.get("minAncestorOpacity", 1.0)) < 1.0:
            violations.append(_viol("ssot_json", "OVERLAY_OPACITY_VIOLATION", "mandatoryOpaqueSolid requires minOpacity == 1.0"))
        if solid.get("allowBackdropBlur") is True:
            violations.append(_viol("ssot_json", "OVERLAY_BLUR_VIOLATION", "mandatoryOpaqueSolid allowBackdropBlur must be false"))
        for field, expected in (("popMenuDarkHex", "#222224"), ("popMenuLightHex", "#FFFFFF")):
            if field in solid and str(solid[field]).upper() != expected:
                violations.append(_viol("ssot_json", "OVERLAY_COLOR_DRIFT", f"{field}={solid[field]!r} != {expected}"))

    metrics = data.get("metrics", {})
    if not isinstance(metrics, dict):
        violations.append(_viol("ssot_json", "MISSING_METRICS_SECTION", f"Missing metrics section in {rel}"))
    else:
        for key, (expected_val, aliases) in METRIC_SPECS.items():
            found, actual = _lookup_norm(metrics, aliases)
            if not found:
                violations.append(_viol("ssot_json", "MISSING_METRIC_TOKEN", f"metrics.{key} missing ({expected_val})"))
            elif abs(float(actual) - expected_val) > 1e-6:
                violations.append(_viol("ssot_json", "METRIC_TOKEN_DRIFT", f"metrics.{key}={actual!r} != {expected_val}"))

    return violations


def discover_platform_files(root: Path) -> dict[str, list[Path]]:
    found: dict[str, list[Path]] = {p: [] for p in PLATFORMS}
    gen_dir = root / "tokens" / "generated"

    if gen_dir.is_dir():
        all_gen = [
            Path(dp) / fn
            for dp, dns, fns in os.walk(gen_dir)
            if not dns.__setitem__(slice(None), sorted(d for d in dns if d not in SKIP_DIRS))
            for fn in sorted(fns)
        ]
        for plat in PLATFORMS:
            keywords, exts = PLATFORM_GEN_RULES[plat]
            matched: list[Path] = []
            for fp in all_gen:
                stem_low = fp.stem.lower()
                if "string" in stem_low or "icon" in stem_low:
                    continue
                rel_lower = fp.relative_to(gen_dir).as_posix().lower()
                parts_lower = [p.lower() for p in fp.relative_to(gen_dir).parts]
                has_kw = any(kw in parts_lower[:-1] or kw in stem_low for kw in keywords)
                if has_kw and fp.suffix.lower() in exts:
                    matched.append(fp)
                elif len(parts_lower) == 1 and fp.suffix.lower() in exts:
                    if plat == "windows" and fp.suffix.lower() in (".rs", ".hpp") and "linux" not in rel_lower:
                        matched.append(fp)
                    elif plat == "linux" and fp.suffix.lower() in (".h", ".c", ".css") and "win" not in rel_lower:
                        matched.append(fp)
                    elif plat in ("apple", "android", "harmony"):
                        matched.append(fp)
            found[plat] = sorted(set(matched))

    for plat in PLATFORMS:
        if found[plat] or not (root / plat).is_dir():
            continue
        _, exts = PLATFORM_GEN_RULES[plat]
        plat_dir = root / plat
        fallback: list[Path] = []
        for dp, dns, fns in os.walk(plat_dir):
            dns[:] = sorted(d for d in dns if d not in SKIP_DIRS)
            for fn in sorted(fns):
                fp = Path(dp) / fn
                if fp.suffix.lower() in exts and "token" in fp.relative_to(plat_dir).as_posix().lower():
                    fallback.append(fp)
        found[plat] = sorted(set(fallback))

    return found


def validate_platform_parity(plat: str, files: list[Path], root: Path) -> list[dict[str, Any]]:
    if not files:
        return [_viol(plat, "MISSING_PLATFORM_GENERATED_TOKENS", f"No generated token files found for '{plat}'")]

    raw_combined = "\n".join(f.read_text(encoding="utf-8", errors="ignore") for f in files)
    combined = strip_c_comments(raw_combined)
    rel_list = ", ".join(f.relative_to(root).as_posix() for f in files)
    violations: list[dict[str, Any]] = []

    opaque_hexes = extract_opaque_hexes(combined)
    for banned in BANNED_LEGACY_HEX:
        if banned in opaque_hexes or banned in combined.upper():
            violations.append(_viol(plat, "LEGACY_GREY_FOG_IN_GENERATED", f"{plat} ({rel_list}) has banned {banned}"))

    for m in RE_KEY_COLOR_BIND.finditer(combined):
        nk = norm_key(m.group(1))
        h = m.group(2).upper()
        hex6 = f"#{h[2:]}" if len(h) == 8 and h.startswith("FF") else (f"#{h[:6]}" if len(h) == 8 and h.endswith("FF") else f"#{h}")
        if nk in ("bgcanvas", "darkbgcanvas", "lightbgcanvas") and hex6 not in VALID_CANVAS_HEX:
            violations.append(_viol(plat, "PLATFORM_CANVAS_COLOR_DRIFT", f"{plat} {m.group(1)}={hex6} invalid canvas"))
        if nk in ("bgelevated", "darkbgelevated", "lightbgelevated", "popmenu", "popmenudark", "popmenulight"):
            if len(h) == 8 and not (h.startswith("FF") or h.endswith("FF")):
                violations.append(_viol(plat, "OVERLAY_NOT_100_PERCENT_OPAQUE", f"{plat} {m.group(1)}=#{h} not opaque"))
            elif hex6 not in VALID_ELEVATED_HEX:
                violations.append(_viol(plat, "PLATFORM_OVERLAY_COLOR_DRIFT", f"{plat} {m.group(1)}={hex6}"))

    required_hexes = sorted(set(DARK_REQUIRED_COLORS.values()) | set(LIGHT_REQUIRED_COLORS.values()))
    missing_hexes = [h for h in required_hexes if h not in opaque_hexes]
    if missing_hexes:
        violations.append(_viol(plat, "PLATFORM_COLOR_PARITY_DRIFT", f"{plat} missing hexes: {', '.join(missing_hexes)}"))

    for m in RE_TRANSLUCENT_OVERLAY.finditer(combined):
        alpha_f, hex_hash, hex_0x = m.group(1), m.group(2), m.group(3)
        if alpha_f is not None and float(alpha_f) < 1.0:
            violations.append(_viol(plat, "OVERLAY_NOT_100_PERCENT_OPAQUE", f"{plat} overlay alpha={alpha_f} < 1.0"))
        h8 = (hex_hash or hex_0x or "").upper()
        if len(h8) == 8 and not (h8.startswith("FF") or h8.endswith("FF")):
            violations.append(_viol(plat, "OVERLAY_NOT_100_PERCENT_OPAQUE", f"{plat} overlay translucent #{h8}"))

    bindings = extract_numeric_bindings(combined)
    for key, (expected_val, aliases) in METRIC_SPECS.items():
        vals = [v for alias in aliases if alias in bindings for v in bindings[alias]]
        if not vals:
            violations.append(_viol(plat, "PLATFORM_METRIC_MISSING", f"{plat} missing '{key}' ({expected_val})"))
        elif any(abs(v - expected_val) > 1e-6 for v in vals):
            violations.append(_viol(plat, "PLATFORM_METRIC_DRIFT", f"{plat} '{key}'={vals} != {expected_val}"))

    return violations


def audit(root: Path) -> dict[str, Any]:
    t0 = time.perf_counter()
    root = root.resolve()
    violations: list[dict[str, Any]] = []

    tokens_path = root / "tokens" / "lux-tokens.json"
    if not tokens_path.is_file() and (root / "tokens" / "tokens.json").is_file():
        tokens_path = root / "tokens" / "tokens.json"

    if not tokens_path.is_file():
        violations.append(_viol("ssot_json", "MISSING_TOKENS_JSON", "Missing tokens/lux-tokens.json"))
    else:
        violations.extend(validate_tokens_json(tokens_path))

    platform_files = discover_platform_files(root)
    platform_summary: dict[str, list[str]] = {}
    for plat in PLATFORMS:
        files = platform_files[plat]
        platform_summary[plat] = [f.relative_to(root).as_posix() for f in files]
        violations.extend(validate_platform_parity(plat, files, root))

    elapsed_ms = round((time.perf_counter() - t0) * 1000.0, 2)
    return {
        "gate": "tokens_parity",
        "status": "PASS" if not violations else "FAIL",
        "root": str(root),
        "tokens_json": tokens_path.relative_to(root).as_posix() if tokens_path.is_file() else None,
        "platforms": platform_summary,
        "violation_count": len(violations),
        "elapsed_ms": elapsed_ms,
        "violations": violations,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="lux-ui 5-platform token parity gate")
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument("--json", action="store_true", help="Print JSON output only")
    args = parser.parse_args(argv)
    report = audit(args.root)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(f"[tokens_parity] {report['status']} | violations={report['violation_count']} ({report['elapsed_ms']}ms)")
        for v in report["violations"][:20]:
            print(f"  - [{v['scope']}] {v['rule']}: {v['detail']}")
    return 0 if report["status"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
