#!/usr/bin/env python3
"""
verify_arkts_tokens.py — Zero-Token Static Structure & 100% SSOT Token Alignment Verifier
for @lux-ui/harmony (v2.0.0 — HarmonyOS NEXT ArkTS + ArkUI HAR).

Checks:
1. Standard HAR manifest & clean-room MIT / Apache-2.0 licensing (zero GPL/AGPL).
2. Official native ArkTS + ArkUI enforcement (zero WebView/ArkWeb/Flutter/RN/Electron/Slint).
3. Every source file strictly <= 400 lines.
4. Layer 0 Zero Magic Numbers: zero hex/rgba color literals outside generated/ and tokens/.
5. Byte-identical single-source parity of src/main/ets/generated/{LuxTokens,LuxIconCatalog,LuxStrings}.ets
   against repo tokens/generated/harmony/*.ets.
6. Presence & Index.ets export completeness for Shell, v2 components, Phone Inset Grouped Settings,
   PC Window Chrome, 7 universal settings pages, 7 native slots, and Showcase.
7. HarmonyOS NEXT 3.5x DPR px viewBox invariants, Scroll().align(Alignment.TopStart),
   22vp Phone Bottom Tab Bar, dual-semantic LuxSwitch, WEST_EAST cursor, and TYPE_KEYBOARD docking.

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

EXPECTED_GENERATED_FILES = ("LuxTokens.ets", "LuxIconCatalog.ets", "LuxStrings.ets")

EXPECTED_FORM_METRICS: Dict[str, float] = {
    "phoneTabBarHeight": 52,
    "phoneTabIcon": 22,
    "phoneTabLabelSize": 10.5,
    "phoneTabItemGap": 3,
    "phoneInsetRowMinHeight": 52,
    "tabletMasterDetailBreakpoint": 900,
    "tabletFormSheetWidth": 540,
}

REQUIRED_COMPONENTS: List[str] = [
    "LuxCard", "LuxSegmentedControl", "LuxButton", "LuxSwitch",
    "LuxPopMenu", "LuxModal", "LuxSheet", "LuxTextInput",
    "LuxStatusDot", "LuxToast", "LuxIcon", "LuxBrandMotion",
    "LuxProgressBar", "LuxListRow", "LuxBadge", "LuxSlider",
    "LuxTable", "LuxFilterBar", "LuxAvatar", "LuxQrCode",
    "LuxMarkdownView", "LuxMasterDetailSplit", "LuxCommandPalette",
]

REQUIRED_SETTINGS: List[str] = [
    "LuxPhoneSettingsListPage",
    "GeneralSettingsPage", "AiModelsSettingsPage", "McpCliSettingsPage",
    "PermissionsSettingsPage", "OpLogSettingsPage", "AdvancedSettingsPage",
    "AboutSettingsPage",
]

REQUIRED_SLOTS: List[str] = [
    "HardwareVideoSlot", "LiveViewControlSlot", "ScanKitSlot",
    "PcKeyboardShortcutSlot", "TriLayerAiAuraSlot", "SparklineTelemetrySlot",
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


def extract_numeric_constants(src: str) -> Dict[str, float]:
    return {
        key: float(val)
        for key, val in re.findall(
            r"static\s+readonly\s+(\w+)\s*:\s*number\s*=\s*(-?\d+(?:\.\d+)?);", src
        )
    }


def run_checks() -> Tuple[int, List[str]]:
    errors: List[str] = []
    checks_passed = 0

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

    # Single-source generated parity check against tokens/generated/harmony/*.ets
    for gen_name in EXPECTED_GENERATED_FILES:
        local_gen = SRC_ROOT / "generated" / gen_name
        repo_gen = REPO_ROOT / "tokens" / "generated" / "harmony" / gen_name
        if not local_gen.is_file():
            errors.append(f"Missing synced generated SSOT file: src/main/ets/generated/{gen_name}")
        elif repo_gen.is_file() and local_gen.read_bytes() != repo_gen.read_bytes():
            errors.append(f"Generated SSOT drift: {local_gen.name} differs from tokens/generated/harmony/{gen_name}")
        else:
            checks_passed += 1

    ets_files = sorted(HAR_ROOT.rglob("*.ets"))
    if not ets_files:
        errors.append("No .ets files found under harmony/lux-ui-harmony/")
        return checks_passed, errors

    for ets_path in ets_files:
        rel = ets_path.relative_to(HAR_ROOT)
        if "build" in rel.parts or "oh_modules" in rel.parts:
            continue
        raw = ets_path.read_text(encoding="utf-8")
        line_count = len(raw.splitlines())
        if line_count > MAX_LINES_PER_FILE:
            errors.append(f"File exceeds {MAX_LINES_PER_FILE} lines ({line_count}): {rel}")
        else:
            checks_passed += 1

        code_only = strip_comments(raw)
        for label, pattern in (
            ("Forbidden non-native UI framework reference", FORBIDDEN_FRAMEWORK_RE),
            ("Forbidden GPL/AGPL reference in code", FORBIDDEN_LICENSE_RE),
        ):
            if pattern.search(code_only):
                errors.append(f"{label} in {rel}")
            else:
                checks_passed += 1

        if "generated" not in rel.parts:
            hits = HEX_COLOR_RE.findall(code_only) + RGBA_COLOR_RE.findall(code_only)
            if hits:
                errors.append(f"Layer 0 violation (hardcoded color literal) in {rel}: {hits}")
            else:
                checks_passed += 1

    tokens_path = SRC_ROOT / "tokens" / "LuxTokens.ets"
    palettes_path = SRC_ROOT / "tokens" / "LuxPalettes.ets"
    if not tokens_path.is_file() or not palettes_path.is_file():
        errors.append("Missing src/main/ets/tokens/LuxTokens.ets or LuxPalettes.ets")
        return checks_passed, errors

    tokens_src = tokens_path.read_text(encoding="utf-8")
    palettes_src = palettes_path.read_text(encoding="utf-8")
    if "../generated/LuxTokens" not in palettes_src or "../generated/LuxTokens" not in tokens_src:
        errors.append("LuxPalettes.ets and LuxTokens.ets must import directly from ../generated/LuxTokens")
    else:
        checks_passed += 1

    numeric_consts = extract_numeric_constants(tokens_src)
    for key, expected_num in EXPECTED_FORM_METRICS.items():
        actual_num = numeric_consts.get(key)
        if actual_num is None or abs(actual_num - expected_num) > 1e-6:
            errors.append(f"Metric mismatch in LuxTokens.{key}: expected {expected_num}, got {actual_num}")
        else:
            checks_passed += 1

    lux_tokens_json = REPO_ROOT / "tokens" / "lux-tokens.json"
    if lux_tokens_json.is_file() and isinstance(json.loads(lux_tokens_json.read_text(encoding="utf-8")), dict):
        checks_passed += 1

    index_src = index_path.read_text(encoding="utf-8") if index_path.is_file() else ""
    for kind, names, subdir, label in (
        ("core component", REQUIRED_COMPONENTS, "components", "Core component"),
        ("settings template", REQUIRED_SETTINGS, "settings", "Settings template"),
        ("native slot", REQUIRED_SLOTS, "slots", "Native slot"),
    ):
        for name in names:
            path = SRC_ROOT / subdir / f"{name}.ets"
            if not path.is_file():
                errors.append(f"Missing {kind}: {path.relative_to(HAR_ROOT)}")
            elif name not in index_src:
                errors.append(f"{label} not exported from Index.ets: {name}")
            else:
                checks_passed += 1

    for extra_rel, symbol in (
        ("shell/LuxShell.ets", "LuxShell"),
        ("shell/LuxHarmonyWindowChrome.ets", "syncLuxHarmonyWindowChrome"),
        ("tokens/LuxLocale.ets", "LuxLocaleController"),
        ("showcase/LuxShowcasePage.ets", "LuxShowcasePage"),
    ):
        if not (SRC_ROOT / extra_rel).is_file() or symbol not in index_src:
            errors.append(f"Missing required module or export: {extra_rel} ({symbol})")
        else:
            checks_passed += 1

    # Structural SSOT invariants on key modules
    checks: List[Tuple[Path, str, str]] = [
        (SRC_ROOT / "components" / "LuxSegmentedControl.ets", "LuxMetrics.segHeight", "LuxSegmentedControl"),
        (SRC_ROOT / "components" / "LuxSegmentedControl.ets", "LuxMetrics.segOuterBorderWidth", "LuxSegmentedControl"),
        (SRC_ROOT / "components" / "LuxSegmentedControl.ets", "LuxMetrics.segThumbBorderWidth", "LuxSegmentedControl"),
        (SRC_ROOT / "components" / "LuxSwitch.ets", "semanticGreen", "LuxSwitch dual-tone"),
        (SRC_ROOT / "components" / "LuxIcon.ets", "LuxIconCatalog", "LuxIcon 195-icon catalog"),
        (SRC_ROOT / "components" / "LuxIcon.ets", "mirrorInRtl", "LuxIcon RTL mirroring"),
        (SRC_ROOT / "components" / "LuxIcon.ets", "flagCornerRadius", "LuxIcon flag hairline frame"),
        (SRC_ROOT / "components" / "LuxPopMenu.ets", "bindPopup", "LuxAdaptiveMenu floating popup"),
        (SRC_ROOT / "components" / "LuxModal.ets", "tabletFormSheetWidth", "LuxModal 540vp Form Sheet"),
        (SRC_ROOT / "components" / "LuxSheet.ets", "TYPE_KEYBOARD", "LuxSheet IME docking"),
        (SRC_ROOT / "shell" / "LuxHarmonyWindowChrome.ets", "PointerStyle.WEST_EAST", "PC WEST_EAST cursor"),
        (SRC_ROOT / "shell" / "LuxHarmonyWindowChrome.ets", "setWindowSystemBarProperties", "PC titlebar chrome sync"),
        (SRC_ROOT / "shell" / "LuxHarmonyWindowChrome.ets", "setColorMode", "PC colorMode sync"),
        (SRC_ROOT / "shell" / "LuxHarmonyWindowChrome.ets", "setWindowDecorVisible", "PC hide duplicate decor"),
        (SRC_ROOT / "shell" / "LuxShellChrome.ets", "LuxTokens.FormFactors.phoneTabIcon", "Phone 22vp tab icon"),
        (SRC_ROOT / "shell" / "LuxShellChrome.ets", "LuxHarmonyOptics.topBandOpaqueGuardHeight", "Phone top-band guard"),
        (SRC_ROOT / "components" / "LuxBrandMotion.ets", "LUX_JVS_BODY_PATH", "LuxBrandMotion"),
        (SRC_ROOT / "slots" / "HardwareVideoSlot.ets", "XComponentType.SURFACE", "HardwareVideoSlot"),
    ]
    for path, marker, desc in checks:
        if marker not in path.read_text(encoding="utf-8"):
            errors.append(f"{desc} missing invariant marker: {marker}")
        else:
            checks_passed += 1

    # 3.5x DPR px viewBox invariants
    geometry_src = (SRC_ROOT / "components" / "LuxShapeGeometry.ets").read_text(encoding="utf-8")
    for marker in ("export interface LuxShapeViewPort", "export function buildLuxShapeViewPort",
                   "export function toLuxViewBoxPx", "width: `${viewBoxSize}px`", "height: `${viewBoxSize}px`"):
        if marker not in geometry_src:
            errors.append(f"LuxShapeGeometry missing px viewBox invariant: {marker}")
        else:
            checks_passed += 1

    for icon_file, vb_token in (("LuxIcon.ets", "LuxIconMetrics.viewBoxSize"),
                                ("LuxBrandMotion.ets", "LuxIconMetrics.brandViewBoxSize")):
        icon_src = (SRC_ROOT / "components" / icon_file).read_text(encoding="utf-8")
        for marker in ("Shape() {", ".commands(", ".viewPort(buildLuxShapeViewPort(", vb_token):
            if marker not in icon_src:
                errors.append(f"{icon_file} missing 3.5x DPR invariant: {marker}")
            else:
                checks_passed += 1

    if ".strokeWidth(toLuxViewBoxPx(" not in (SRC_ROOT / "components" / "LuxIcon.ets").read_text(encoding="utf-8"):
        errors.append("LuxIcon strokeWidth must be expressed in viewBox px units")
    else:
        checks_passed += 1

    # Every Scroll() container must top-align its content (.align(Alignment.TopStart)).
    scroll_count = 0
    for ets_path in ets_files:
        rel = ets_path.relative_to(HAR_ROOT)
        if "build" in rel.parts or "oh_modules" in rel.parts:
            continue
        lines = ets_path.read_text(encoding="utf-8").splitlines()
        for idx, line in enumerate(lines):
            if "Scroll()" not in line:
                continue
            scroll_count += 1
            indent = len(line) - len(line.lstrip())
            closing = next(
                (pos for pos in range(idx + 1, len(lines))
                 if lines[pos].strip() == "}" and (len(lines[pos]) - len(lines[pos].lstrip())) == indent),
                None,
            )
            tail = "\n".join(lines[closing + 1:closing + 8]) if closing is not None else ""
            if ".align(Alignment.TopStart)" not in tail:
                errors.append(f"{rel}:{idx + 1} Scroll() missing .align(Alignment.TopStart)")
            else:
                checks_passed += 1
    if scroll_count < 10:
        errors.append(f"Expected at least 10 Scroll() containers, found {scroll_count}")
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
