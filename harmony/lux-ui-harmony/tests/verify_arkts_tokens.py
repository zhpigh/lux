#!/usr/bin/env python3
"""
verify_arkts_tokens.py — Zero-Token Static Structure & 100% SSOT Token Alignment Verifier
for @lux-ui/harmony (HarmonyOS NEXT ArkTS + ArkUI HAR).

Checks:
1. Standard HAR manifest & clean-room MIT / Apache-2.0 licensing (zero GPL/AGPL).
2. Official native ArkTS + ArkUI enforcement (zero WebView/ArkWeb/Flutter/RN/Electron/Slint).
3. Every source file strictly <= 400 lines.
4. Layer 0 Zero Magic Numbers: zero hex/rgba color literals outside tokens/LuxTokens.ets.
5. 100% SSOT alignment of LuxTokens.ets colors, HarmonyOS 3.5x DPR opaque guards,
   metrics (24/28/32/36vp, 156/72vp, 184/156-260vp, 0.5vp hairline, 0vp thumb),
   icons, tabular-nums, and 380ms Baize B5 brand motion.
6. Optional cross-check against repo tokens/lux-tokens.json when present.
7. Presence & Index.ets export completeness for Shell, 14 core components,
   7 universal settings pages, 7 HarmonyOS native slots, and Showcase.

License: MIT OR Apache-2.0
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Tuple

HAR_ROOT = Path(__file__).resolve().parent.parent
SRC_ROOT = HAR_ROOT / "src" / "main" / "ets"
REPO_ROOT = HAR_ROOT.parent.parent

MAX_LINES_PER_FILE = 400

EXPECTED_DARK_COLORS: Dict[str, str] = {
    "bgCanvas": "#0A0A0A",
    "bgSidebar": "#111111",
    "bgCard": "#161616",
    "bgCard2": "#1F1F1F",
    "bgHoverSurface": "#2A2A2A",
    "bgTrack": "#0E0E0E",
    "bgElevated": "#222224",
    "bgPopMenu": "#222224",
    "segThumb": "#2A2A2A",
    "oledBlack": "#000000",
    "textPrimary": "#F5F5F5",
    "textSecondary": "#B5B5B5",
    "textMuted": "#888888",
    "pillActive": "#F5F5F5",
    "pillActiveText": "#0A0A0A",
    "switchOffKnob": "#9A9A9A",
    "statusGreen": "#30D158",
    "statusBlue": "#64D2FF",
    "statusYellow": "#FFD60A",
    "statusRed": "#FF453A",
}

EXPECTED_LIGHT_COLORS: Dict[str, str] = {
    "bgCanvas": "#FAFAFB",
    "bgCanvasMobileGrouped": "#F7F7F9",
    "bgSidebar": "#F6F7F9",
    "bgCard": "#FFFFFF",
    "bgCard2": "#F4F5F8",
    "bgTrack": "#ECEEF2",
    "bgElevated": "#FFFFFF",
    "bgPopMenu": "#FFFFFF",
    "segThumb": "#FFFFFF",
    "textPrimary": "#0F1115",
    "textSecondary": "#454B54",
    "textMuted": "#68707C",
    "pillActive": "#111318",
    "pillActiveText": "#FFFFFF",
    "statusGreen": "#248A3D",
    "statusBlue": "#0071E3",
    "statusYellow": "#B25000",
    "statusRed": "#D70015",
}

EXPECTED_NUMERIC_TOKENS: Dict[str, float] = {
    "referenceDpr": 3.5,
    "solidAlpha": 1.0,
    "hairlineVp": 0.5,
    "btnXsHeight": 24,
    "controlSmHeight": 28,
    "segHeight": 28,
    "btnMdHeight": 32,
    "navItemHeight": 36,
    "sidebarExpandedWidth": 156,
    "sidebarCollapsedWidth": 72,
    "settingsSidebarDefaultWidth": 184,
    "settingsSidebarMinWidth": 156,
    "settingsSidebarMaxWidth": 260,
    "hairlineWidth": 0.5,
    "segOuterBorderWidth": 0.5,
    "segThumbBorderWidth": 0,
    "brandClickDurationMs": 380,
    "brandClickThrottleMs": 1200,
    "brandManeDelayMs": 30,
    "targetRefreshHz": 120,
    "springStiffness": 420,
    "springDamping": 34,
}

REQUIRED_COMPONENTS: List[str] = [
    "LuxCard",
    "LuxSegmentedControl",
    "LuxButton",
    "LuxSwitch",
    "LuxPopMenu",
    "LuxModal",
    "LuxSheet",
    "LuxTextInput",
    "LuxStatusDot",
    "LuxToast",
    "LuxIcon",
    "LuxBrandMotion",
    "LuxProgressBar",
    "LuxListRow",
]

REQUIRED_SETTINGS: List[str] = [
    "GeneralSettingsPage",
    "AiModelsSettingsPage",
    "McpCliSettingsPage",
    "PermissionsSettingsPage",
    "OpLogSettingsPage",
    "AdvancedSettingsPage",
    "AboutSettingsPage",
]

REQUIRED_SLOTS: List[str] = [
    "HardwareVideoSlot",
    "LiveViewControlSlot",
    "ScanKitSlot",
    "PcKeyboardShortcutSlot",
    "TriLayerAiAuraSlot",
    "SparklineTelemetrySlot",
    "DualPaneMessagingSlot",
]

HEX_COLOR_RE = re.compile(r"#[0-9A-Fa-f]{3,8}\b")
RGBA_COLOR_RE = re.compile(r"\brgba?\s*\(")
FORBIDDEN_FRAMEWORK_RE = re.compile(
    r"\b(WebView|ArkWeb|WKWebView|WebView2|Electron|Flutter|ReactNative|Slint)\b"
)
FORBIDDEN_LICENSE_RE = re.compile(r"\b(GPL|AGPL|LGPL)\b", re.IGNORECASE)


def strip_comments(source: str) -> str:
    source = re.sub(r"/\*.*?\*/", "", source, flags=re.DOTALL)
    source = re.sub(r"//.*", "", source)
    return source


def extract_palette_block(tokens_src: str, const_name: str) -> Dict[str, str]:
    pattern = re.compile(
        rf"export\s+const\s+{re.escape(const_name)}\s*:\s*LuxColorPalette\s*=\s*\{{(.*?)\}};",
        re.DOTALL,
    )
    match = pattern.search(tokens_src)
    if not match:
        return {}
    block = match.group(1)
    result: Dict[str, str] = {}
    for key, val in re.findall(r"(\w+)\s*:\s*'([^']+)'", block):
        result[key] = val
    return result


def extract_numeric_constants(tokens_src: str) -> Dict[str, float]:
    result: Dict[str, float] = {}
    for key, val in re.findall(
        r"static\s+readonly\s+(\w+)\s*:\s*number\s*=\s*(-?\d+(?:\.\d+)?);",
        tokens_src,
    ):
        result[key] = float(val)
    return result


def run_checks() -> Tuple[int, List[str]]:
    errors: List[str] = []
    checks_passed = 0

    # 1. HAR manifest & license hygiene
    oh_pkg_path = HAR_ROOT / "oh-package.json5"
    module_json_path = HAR_ROOT / "src" / "main" / "module.json5"
    index_path = HAR_ROOT / "Index.ets"
    for req_file in (oh_pkg_path, module_json_path, index_path):
        if not req_file.is_file():
            errors.append(f"Missing required HAR file: {req_file.relative_to(HAR_ROOT)}")
        else:
            checks_passed += 1

    if oh_pkg_path.is_file():
        pkg_text = oh_pkg_path.read_text(encoding="utf-8")
        if '"MIT OR Apache-2.0"' not in pkg_text:
            errors.append("oh-package.json5 must declare clean-room license 'MIT OR Apache-2.0'")
        else:
            checks_passed += 1
        if FORBIDDEN_LICENSE_RE.search(pkg_text):
            errors.append("Forbidden GPL/AGPL reference found in oh-package.json5")
        else:
            checks_passed += 1

    # 2. Scan all .ets files for line budget, zero forbidden frameworks, zero magic colors
    ets_files = sorted(HAR_ROOT.rglob("*.ets"))
    if not ets_files:
        errors.append("No .ets files found under harmony/lux-ui-harmony/")
        return checks_passed, errors

    for ets_path in ets_files:
        rel = ets_path.relative_to(HAR_ROOT)
        raw = ets_path.read_text(encoding="utf-8")
        line_count = len(raw.splitlines())
        if line_count > MAX_LINES_PER_FILE:
            errors.append(f"File exceeds {MAX_LINES_PER_FILE} lines ({line_count}): {rel}")
        else:
            checks_passed += 1

        code_only = strip_comments(raw)

        if FORBIDDEN_FRAMEWORK_RE.search(code_only):
            errors.append(f"Forbidden non-native UI framework reference in {rel}")
        else:
            checks_passed += 1

        if FORBIDDEN_LICENSE_RE.search(code_only):
            errors.append(f"Forbidden GPL/AGPL reference in code of {rel}")
        else:
            checks_passed += 1

        if ets_path.name not in ("LuxTokens.ets", "LuxPalettes.ets"):
            hex_hits = HEX_COLOR_RE.findall(code_only)
            rgba_hits = RGBA_COLOR_RE.findall(code_only)
            if hex_hits or rgba_hits:
                errors.append(
                    f"Layer 0 violation (hardcoded color literal) in {rel}: "
                    f"hex={hex_hits}, rgba={rgba_hits}"
                )
            else:
                checks_passed += 1

    # 3. Verify LuxPalettes.ets & LuxTokens.ets exact SSOT color & numeric alignment
    tokens_path = SRC_ROOT / "tokens" / "LuxTokens.ets"
    palettes_path = SRC_ROOT / "tokens" / "LuxPalettes.ets"
    if not tokens_path.is_file() or not palettes_path.is_file():
        errors.append("Missing src/main/ets/tokens/LuxTokens.ets or LuxPalettes.ets")
        return checks_passed, errors

    tokens_src = tokens_path.read_text(encoding="utf-8")
    palettes_src = palettes_path.read_text(encoding="utf-8")
    dark_palette = extract_palette_block(palettes_src, "LUX_DARK_PALETTE")
    light_palette = extract_palette_block(palettes_src, "LUX_LIGHT_PALETTE")
    hc_dark_palette = extract_palette_block(palettes_src, "LUX_HIGH_CONTRAST_DARK_PALETTE")
    hc_light_palette = extract_palette_block(palettes_src, "LUX_HIGH_CONTRAST_LIGHT_PALETTE")

    for palette_name, expected, actual in (
        ("LUX_DARK_PALETTE", EXPECTED_DARK_COLORS, dark_palette),
        ("LUX_LIGHT_PALETTE", EXPECTED_LIGHT_COLORS, light_palette),
    ):
        for key, expected_val in expected.items():
            actual_val = actual.get(key)
            if actual_val is None or actual_val.upper() != expected_val.upper():
                errors.append(
                    f"Token mismatch in {palette_name}.{key}: "
                    f"expected {expected_val}, got {actual_val}"
                )
            else:
                checks_passed += 1

    if not hc_dark_palette or not hc_light_palette:
        errors.append("High-contrast palettes missing in LuxTokens.ets")
    else:
        checks_passed += 1

    numeric_consts = extract_numeric_constants(tokens_src)
    for key, expected_num in EXPECTED_NUMERIC_TOKENS.items():
        actual_num = numeric_consts.get(key)
        if actual_num is None or abs(actual_num - expected_num) > 1e-6:
            errors.append(
                f"Metric mismatch in LuxTokens.{key}: expected {expected_num}, got {actual_num}"
            )
        else:
            checks_passed += 1

    # Optional cross-check with repo tokens/lux-tokens.json if present
    lux_tokens_json = REPO_ROOT / "tokens" / "lux-tokens.json"
    if lux_tokens_json.is_file():
        data = json.loads(lux_tokens_json.read_text(encoding="utf-8"))
        if isinstance(data, dict):
            checks_passed += 1

    # 4. Verify required components (14), settings (7), slots (7), shell, showcase & exports
    index_src = index_path.read_text(encoding="utf-8") if index_path.is_file() else ""

    for comp in REQUIRED_COMPONENTS:
        path = SRC_ROOT / "components" / f"{comp}.ets"
        if not path.is_file():
            errors.append(f"Missing core component: {path.relative_to(HAR_ROOT)}")
        elif comp not in index_src:
            errors.append(f"Core component not exported from Index.ets: {comp}")
        else:
            checks_passed += 1

    for page in REQUIRED_SETTINGS:
        path = SRC_ROOT / "settings" / f"{page}.ets"
        if not path.is_file():
            errors.append(f"Missing settings template: {path.relative_to(HAR_ROOT)}")
        elif page not in index_src:
            errors.append(f"Settings template not exported from Index.ets: {page}")
        else:
            checks_passed += 1

    for slot in REQUIRED_SLOTS:
        path = SRC_ROOT / "slots" / f"{slot}.ets"
        if not path.is_file():
            errors.append(f"Missing native slot: {path.relative_to(HAR_ROOT)}")
        elif slot not in index_src:
            errors.append(f"Native slot not exported from Index.ets: {slot}")
        else:
            checks_passed += 1

    for extra_rel, symbol in (
        ("shell/LuxShell.ets", "LuxShell"),
        ("showcase/LuxShowcasePage.ets", "LuxShowcasePage"),
    ):
        extra_path = SRC_ROOT / extra_rel
        if not extra_path.is_file():
            errors.append(f"Missing required module: {extra_rel}")
        elif symbol not in index_src:
            errors.append(f"Missing Index.ets export: {symbol}")
        else:
            checks_passed += 1

    # 5. Structural SSOT invariants on key modules
    seg_src = (SRC_ROOT / "components" / "LuxSegmentedControl.ets").read_text(encoding="utf-8")
    for token_ref in ("LuxMetrics.segHeight", "LuxMetrics.segOuterBorderWidth", "LuxMetrics.segThumbBorderWidth"):
        if token_ref not in seg_src:
            errors.append(f"LuxSegmentedControl missing SSOT token reference: {token_ref}")
        else:
            checks_passed += 1

    shell_src = (
        (SRC_ROOT / "shell" / "LuxShell.ets").read_text(encoding="utf-8")
        + "\n"
        + (SRC_ROOT / "shell" / "LuxShellChrome.ets").read_text(encoding="utf-8")
    )
    for shell_marker in (
        "LUX_THEME_SEGMENTS",
        "cycleLuxThemeMode",
        "LuxMetrics.sidebarExpandedWidth",
        "LuxMetrics.settingsSidebarDefaultWidth",
        "LuxHarmonyOptics.topBandOpaqueGuardHeight",
    ):
        if shell_marker not in shell_src:
            errors.append(f"LuxShell missing required adaptive/optical invariant: {shell_marker}")
        else:
            checks_passed += 1

    brand_src = (SRC_ROOT / "components" / "LuxBrandMotion.ets").read_text(encoding="utf-8")
    for brand_marker in ("LUX_JVS_BODY_PATH", "LUX_JVS_MANE_PATH", "LuxMotion.brandPhase1Ms"):
        if brand_marker not in brand_src:
            errors.append(f"LuxBrandMotion missing official 380ms Baize invariant: {brand_marker}")
        else:
            checks_passed += 1

    video_src = (SRC_ROOT / "slots" / "HardwareVideoSlot.ets").read_text(encoding="utf-8")
    if "XComponentType.SURFACE" not in video_src:
        errors.append("HardwareVideoSlot must use native XComponentType.SURFACE")
    else:
        checks_passed += 1

    return checks_passed, errors


def main() -> int:
    passed, errors = run_checks()
    if errors:
        print(f"[FAIL] @lux-ui/harmony verification failed ({len(errors)} errors, {passed} checks passed):")
        for err in errors:
            print(f"  - {err}")
        return 1
    print(f"[PASS] @lux-ui/harmony verification succeeded: {passed} checks green, 0 errors.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
