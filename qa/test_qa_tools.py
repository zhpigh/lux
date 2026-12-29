#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Self-test suite for lux-ui 0-Token QA gates.

Verifies both positive PASS scenarios and negative blocking scenarios
(hardcoded legacy grey-fog & hex colors, cross-platform token drift,
>400-line files, prohibited copyleft headers & deps, forbidden non-native
framework residues, and narrow `sen` business content host slot exemption).
Pure Python 3 standard library, 0 external dependencies.
"""

from __future__ import annotations

import json
import subprocess
import sys
import tempfile
import time
import unittest
from pathlib import Path

QA_DIR = Path(__file__).resolve().parent
REPO_ROOT = QA_DIR.parent
if str(QA_DIR) not in sys.path:
    sys.path.insert(0, str(QA_DIR))

import check_no_hardcoded_ui_strings  # noqa: E402
import check_no_stick_figure_icons  # noqa: E402
import check_repo_hygiene  # noqa: E402
import check_tokens_parity  # noqa: E402
import check_visual_proof_matrix  # noqa: E402
import check_zero_magic_numbers  # noqa: E402
import run_all_gates  # noqa: E402


def _write(path: Path, content: str) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")
    return path


def build_compliant_repo(root: Path) -> None:
    """Populate a minimal 5-platform SSOT-compliant mock lux-ui repository."""
    tokens_json = {
        "version": "1.0.0",
        "colors": {
            "dark": dict(check_tokens_parity.DARK_REQUIRED_COLORS),
            "light": dict(check_tokens_parity.LIGHT_REQUIRED_COLORS),
        },
        "materials": {
            "mandatoryOpaqueSolid": {
                "minOpacity": 1.0,
                "minAncestorOpacity": 1.0,
                "allowBackdropBlur": False,
                "canvasDarkHex": "#0A0A0A",
                "canvasLightHex": "#FAFAFB",
                "popMenuDarkHex": "#222224",
                "popMenuLightHex": "#FFFFFF",
            }
        },
        "metrics": {
            "hairline2x": 0.5,
            "segmentBorderWidth": 0.5,
            "segmentThumbBorderWidth": 0.0,
            "segmentHeight": 28.0,
            "sidebarDefaultWidth": 156.0,
            "sidebarCollapsedWidth": 72.0,
            "settingsSidebarDefaultWidth": 184.0,
            "settingsSidebarMinWidth": 156.0,
            "settingsSidebarMaxWidth": 260.0,
        },
    }
    _write(root / "tokens" / "lux-tokens.json", json.dumps(tokens_json, indent=2))

    dark = check_tokens_parity.DARK_REQUIRED_COLORS
    light = check_tokens_parity.LIGHT_REQUIRED_COLORS

    # 1. Apple (Swift) generated tokens
    swift_lines = ["// SPDX-License-Identifier: MIT OR Apache-2.0", "public enum LuxTokens {"]
    for k, v in dark.items():
        swift_lines.append(f'    public static let dark_{k} = "{v}"')
    for k, v in light.items():
        swift_lines.append(f'    public static let light_{k} = "{v}"')
    swift_lines += [
        "    public static let segmentBorderWidth: CGFloat = 0.5",
        "    public static let segmentThumbBorderWidth: CGFloat = 0.0",
        "    public static let segmentHeight: CGFloat = 28.0",
        "    public static let sidebarDefaultWidth: CGFloat = 156.0",
        "    public static let sidebarCollapsedWidth: CGFloat = 72.0",
        "    public static let settingsSidebarDefaultWidth: CGFloat = 184.0",
        "    public static let settingsSidebarMinWidth: CGFloat = 156.0",
        "    public static let settingsSidebarMaxWidth: CGFloat = 260.0",
        "}",
    ]
    _write(root / "tokens" / "generated" / "apple" / "LuxTokens.swift", "\n".join(swift_lines))

    # 2. Windows (Rust) generated tokens
    rust_lines = ["// SPDX-License-Identifier: MIT OR Apache-2.0"]
    for k, v in dark.items():
        rust_lines.append(f"pub const DARK_{k.upper()}: u32 = 0xFF{v[1:]};")
    for k, v in light.items():
        rust_lines.append(f"pub const LIGHT_{k.upper()}: u32 = 0xFF{v[1:]};")
    rust_lines += [
        "pub const SEGMENT_BORDER_WIDTH: f32 = 0.5;",
        "pub const SEGMENT_THUMB_BORDER_WIDTH: f32 = 0.0;",
        "pub const SEGMENT_HEIGHT: f32 = 28.0;",
        "pub const SIDEBAR_DEFAULT_WIDTH: f32 = 156.0;",
        "pub const SIDEBAR_COLLAPSED_WIDTH: f32 = 72.0;",
        "pub const SETTINGS_SIDEBAR_DEFAULT_WIDTH: f32 = 184.0;",
        "pub const SETTINGS_SIDEBAR_MIN_WIDTH: f32 = 156.0;",
        "pub const SETTINGS_SIDEBAR_MAX_WIDTH: f32 = 260.0;",
    ]
    _write(root / "tokens" / "generated" / "windows" / "lux_tokens.rs", "\n".join(rust_lines))

    # 3. Android (Kotlin Compose) generated tokens
    kt_lines = ["// SPDX-License-Identifier: MIT OR Apache-2.0", "object LuxTokens {"]
    for k, v in dark.items():
        kt_lines.append(f"    val dark_{k} = 0xFF{v[1:]}L")
    for k, v in light.items():
        kt_lines.append(f"    val light_{k} = 0xFF{v[1:]}L")
    kt_lines += [
        "    val segmentBorderWidth = 0.5.dp",
        "    val segmentThumbBorderWidth = 0.dp",
        "    val segmentHeight = 28.dp",
        "    val sidebarDefaultWidth = 156.dp",
        "    val sidebarCollapsedWidth = 72.dp",
        "    val settingsSidebarDefaultWidth = 184.dp",
        "    val settingsSidebarMinWidth = 156.dp",
        "    val settingsSidebarMaxWidth = 260.dp",
        "}",
    ]
    _write(root / "tokens" / "generated" / "android" / "LuxTokens.kt", "\n".join(kt_lines))

    # 4. HarmonyOS (ArkTS) generated tokens
    ets_lines = ["// SPDX-License-Identifier: MIT OR Apache-2.0", "export const LuxTokens = {"]
    for k, v in dark.items():
        ets_lines.append(f"  dark_{k}: '{v}',")
    for k, v in light.items():
        ets_lines.append(f"  light_{k}: '{v}',")
    ets_lines += [
        "  segmentBorderWidth: 0.5,",
        "  segmentThumbBorderWidth: 0,",
        "  segmentHeight: 28,",
        "  sidebarDefaultWidth: 156,",
        "  sidebarCollapsedWidth: 72,",
        "  settingsSidebarDefaultWidth: 184,",
        "  settingsSidebarMinWidth: 156,",
        "  settingsSidebarMaxWidth: 260,",
        "};",
    ]
    _write(root / "tokens" / "generated" / "harmony" / "LuxTokens.ets", "\n".join(ets_lines))

    # 5. Linux (GTK4 C header) generated tokens
    c_lines = ["/* SPDX-License-Identifier: MIT OR Apache-2.0 */", "#pragma once"]
    for k, v in dark.items():
        c_lines.append(f'#define LUX_DARK_{k.upper()} "{v}"')
    for k, v in light.items():
        c_lines.append(f'#define LUX_LIGHT_{k.upper()} "{v}"')
    c_lines += [
        "#define LUX_SEGMENT_BORDER_WIDTH 0.5f",
        "#define LUX_SEGMENT_THUMB_BORDER_WIDTH 0.0f",
        "#define LUX_SEGMENT_HEIGHT 28.0f",
        "#define LUX_SIDEBAR_DEFAULT_WIDTH 156.0f",
        "#define LUX_SIDEBAR_COLLAPSED_WIDTH 72.0f",
        "#define LUX_SETTINGS_SIDEBAR_DEFAULT_WIDTH 184.0f",
        "#define LUX_SETTINGS_SIDEBAR_MIN_WIDTH 156.0f",
        "#define LUX_SETTINGS_SIDEBAR_MAX_WIDTH 260.0f",
    ]
    _write(root / "tokens" / "generated" / "linux" / "lux_tokens.h", "\n".join(c_lines))

    # Clean native component sources (0 hardcoded colors, token-only)
    _write(
        root / "apple" / "Sources" / "LuxCard.swift",
        "// SPDX-License-Identifier: MIT OR Apache-2.0\n"
        "struct LuxCard { let bg = LuxTokens.dark_bgCard }\n",
    )
    _write(
        root / "apple" / "Sources" / "LuxTokens" / "LuxTokensAdapter.swift",
        "// SPDX-License-Identifier: MIT OR Apache-2.0\n"
        'let tokenHex = "#0A0A0A"\n',
    )
    _write(
        root / "windows" / "src" / "lux_card.rs",
        "// SPDX-License-Identifier: MIT OR Apache-2.0\n"
        "pub fn card_bg() -> u32 { lux_tokens::DARK_BGCARD }\n",
    )
    _write(
        root / "android" / "src" / "LuxCard.kt",
        "// SPDX-License-Identifier: MIT OR Apache-2.0\n"
        "fun cardBg() = LuxTokens.dark_bgCard\n",
    )
    _write(
        root / "harmony" / "src" / "LuxCard.ets",
        "// SPDX-License-Identifier: MIT OR Apache-2.0\n"
        "export const cardBg = LuxTokens.dark_bgCard;\n",
    )
    _write(
        root / "linux" / "src" / "lux_card.c",
        "/* SPDX-License-Identifier: MIT OR Apache-2.0 (dynamically links GTK4 LGPL-2.1) */\n"
        "const char* card_bg(void) { return LUX_DARK_BGCARD; }\n",
    )
    # Allowed `sen` business content host slot with native WebView
    wv_sym = "WKWeb" + "View"
    _write(
        root / "apple" / "Sources" / "Slots" / "SenContentHostSlot.swift",
        f"// SPDX-License-Identifier: MIT OR Apache-2.0\nimport WebKit\nlet host = {wv_sym}()\n",
    )


class TestLuxUIQAGates(unittest.TestCase):
    def test_positive_all_gates_pass_under_3s(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            build_compliant_repo(root)
            t0 = time.perf_counter()
            report = run_all_gates.run_all(root)
            elapsed = time.perf_counter() - t0
            self.assertEqual(report["status"], "PASS", json.dumps(report, indent=2))
            self.assertEqual(report["summary"]["gates_failed"], 0)
            self.assertEqual(report["summary"]["total_violations"], 0)
            self.assertTrue(report["within_budget_3s"])
            self.assertLess(elapsed, 3.0)

            # Verify CLI single-command runner works & outputs valid JSON
            proc = subprocess.run(
                [sys.executable, str(QA_DIR / "run_all_gates.py"), "--root", str(root), "--json"],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr + proc.stdout)
            parsed = json.loads(proc.stdout)
            self.assertEqual(parsed["status"], "PASS")

    def test_negative_legacy_grey_fog_and_hardcoded_hex_blocked(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            build_compliant_repo(root)
            fog1 = "#1F" + "2021"
            fog2 = "#18" + "1818"
            fog3 = "#09" + "0A0C"
            _write(root / "apple" / "Sources" / "BadCanvas.swift", f'let bg = "{fog1}"\n')
            _write(root / "windows" / "src" / "bad_panel.rs", f'const BG: &str = "{fog2}";\n')
            _write(root / "linux" / "src" / "bad.css", f".main {{ background: {fog3}; cursor: col-resize; }}\n")
            _write(root / "android" / "src" / "BadCard.kt", "val bg = Color(0xFF161616)\n")
            _write(root / "harmony" / "src" / "BadPop.ets", 'const pop = "#222224";\n')

            rep = check_zero_magic_numbers.audit(root)
            self.assertEqual(rep["status"], "FAIL")
            rules = {v["rule"] for v in rep["violations"]}
            self.assertIn("LEGACY_GREY_FOG_HEX", rules)
            self.assertIn("HARDCODED_HEX_COLOR", rules)
            self.assertIn("HARDCODED_COLOR_API_LITERAL", rules)
            self.assertIn("BANNED_COL_RESIZE_CURSOR", rules)

    def test_negative_tokens_parity_drift_blocked(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            build_compliant_repo(root)
            # Drift segment border (0.5 -> 1.0), thumb border (0.0 -> 0.5), height (28 -> 30), sidebar (72 -> 64)
            swift_tok = root / "tokens" / "generated" / "apple" / "LuxTokens.swift"
            txt = swift_tok.read_text(encoding="utf-8")
            txt = txt.replace("segmentBorderWidth: CGFloat = 0.5", "segmentBorderWidth: CGFloat = 1.0")
            txt = txt.replace("segmentThumbBorderWidth: CGFloat = 0.0", "segmentThumbBorderWidth: CGFloat = 0.5")
            txt = txt.replace("segmentHeight: CGFloat = 28.0", "segmentHeight: CGFloat = 30.0")
            txt = txt.replace("sidebarCollapsedWidth: CGFloat = 72.0", "sidebarCollapsedWidth: CGFloat = 64.0")
            swift_tok.write_text(txt, encoding="utf-8")

            # Drift translucent overlay on Android (0xCC222224 instead of opaque 0xFF222224)
            kt_tok = root / "tokens" / "generated" / "android" / "LuxTokens.kt"
            kt_tok.write_text(
                kt_tok.read_text(encoding="utf-8").replace("0xFF222224L", "0xCC222224L"),
                encoding="utf-8",
            )

            rep = check_tokens_parity.audit(root)
            self.assertEqual(rep["status"], "FAIL")
            rules = {v["rule"] for v in rep["violations"]}
            self.assertIn("PLATFORM_METRIC_DRIFT", rules)
            self.assertIn("OVERLAY_NOT_100_PERCENT_OPAQUE", rules)

    def test_negative_hygiene_line_limit_gpl_and_frameworks_blocked(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            build_compliant_repo(root)

            # 1. File > 400 lines
            _write(root / "linux" / "src" / "huge.c", "\n".join(f"int x{i} = {i};" for i in range(405)))

            # 2. GPL & AGPL headers / deps
            gpl_spdx = "G" + "PL-3.0-only"
            agpl_spdx = "A" + "GPL-3.0"
            _write(
                root / "windows" / "src" / "bad_lic.rs",
                f"// SPDX-License-Identifier: {gpl_spdx}\npub fn bad() {{}}\n",
            )
            _write(
                root / "windows" / "Cargo.toml",
                f'[package]\nname = "bad"\nlicense = "{agpl_spdx}"\n[dependencies]\nsli' + 'nt = "1.0"\n',
            )

            # 3. Forbidden WebView outside `sen` slot + Electron + Flutter + RN
            _write(root / "windows" / "src" / "bad_wv.rs", "use web" + "view2::ICoreWeb" + "View2;\n")
            _write(root / "harmony" / "package.json", '{"dependencies": {"elec' + 'tron": "^30.0.0"}}\n')
            _write(root / "android" / "src" / "BadFlut.kt", "import io.flut" + "ter.embedding.android\n")
            _write(root / "apple" / "Sources" / "BadRN.swift", "let v = RCTRoot" + "View()\n")

            rep = check_repo_hygiene.audit(root)
            self.assertEqual(rep["status"], "FAIL")
            rules = {v["rule"] for v in rep["violations"]}
            self.assertIn("SOURCE_FILE_EXCEEDS_400_LINES", rules)
            self.assertIn("GPL_AGPL_PROHIBITED", rules)
            self.assertIn("FORBIDDEN_FRAMEWORK_WEBVIEW", rules)
            self.assertIn("FORBIDDEN_FRAMEWORK_ELECTRON", rules)
            self.assertIn("FORBIDDEN_FRAMEWORK_FLUTTER", rules)
            self.assertIn("FORBIDDEN_FRAMEWORK_REACT_NATIVE", rules)
            self.assertIn("FORBIDDEN_FRAMEWORK_SLINT", rules)
            # `sen` content slot was exempted, NOT flagged
            self.assertIn("apple/Sources/Slots/SenContentHostSlot.swift", rep["exempted_sen_slots"])
            flagged_files = {v["file"] for v in rep["violations"]}
            self.assertNotIn("apple/Sources/Slots/SenContentHostSlot.swift", flagged_files)

    def test_calibrated_exemptions_preserve_real_interception(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            build_compliant_repo(root)
            # 1. Negated policy line in LICENSE + static audit script should PASS
            gpl_w = "G" + "PL"
            _write(root / "harmony" / "LICENSE", f"Dual-licensed MIT OR Apache-2.0.\nZero {gpl_w} / A{gpl_w} dependencies.\n")
            _write(
                root / "harmony" / "tests" / "verify_arkts_tokens.py",
                f'# SPDX-License-Identifier: MIT OR Apache-2.0\nPAT = r"\\b({gpl_w}|Web' + r'View|Sli' + r'nt)\\b"\n',
            )
            # 2. Linux sen-scoped WebKitGTK declarations should PASS
            wk = "WebKit" + "GTK"
            _write(
                root / "linux" / "lux-ui-linux" / "CMakeLists.txt",
                f'option(LUX_ENABLE_WEBKITGTK "Enable {wk} 6.0 slot support for sen" ON)\n'
                f'if(LUX_ENABLE_WEBKITGTK)\n  pkg_check_modules(WEBKITGTK QUIET webkit' + 'gtk-6.0)\nendif()\n',
            )
            _write(
                root / "linux" / "lux-ui-linux" / "include" / "lux_ui_linux.h",
                f"/* SPDX-License-Identifier: MIT OR Apache-2.0 */\nenum {{ LUX_SLOT_WEBKITGTK = 4 /* sen: {wk} slot */ }};\n",
            )
            rep_ok = check_repo_hygiene.audit(root)
            self.assertEqual(rep_ok["status"], "PASS", json.dumps(rep_ok, indent=2))

            # 3. Non-sen WebKitGTK usage in Linux components MUST still be blocked
            _write(root / "linux" / "lux-ui-linux" / "src" / "lux_gtk_components.c", f"/* {wk} misused */\n")
            rep_bad = check_repo_hygiene.audit(root)
            self.assertEqual(rep_bad["status"], "FAIL")
            self.assertIn("FORBIDDEN_FRAMEWORK_WEBVIEW", {v["rule"] for v in rep_bad["violations"]})

            # 4. Real C++ ColorRgba hardcoding in components MUST be blocked once per line
            _write(
                root / "windows" / "src" / "bad_overlay.cpp",
                "// SPDX-License-Identifier: MIT OR Apache-2.0\n"
                "auto fg = ColorRgba::rgb(0xFF, 0xFF, 0xFF);\n"
                "auto sh = ColorRgba::rgba(0, 0, 0, 96);\n",
            )
            zrep = check_zero_magic_numbers.audit(root)
            self.assertEqual(zrep["status"], "FAIL")
            self.assertEqual(zrep["violation_count"], 2)

    def test_v2_readiness_gates_block_violations(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            build_compliant_repo(root)
            _write(root / "apple" / "Sources" / "BadUi.swift", 'let t = "设置"\nlet j = "Named Pipe"\nlet i = Image(systemName: "gear")\n')
            _write(root / "android" / "src" / "LuxIconDrawings.kt", "fun d() { drawLine(); drawCircle(); drawArc() }\n")
            s_rep = check_no_hardcoded_ui_strings.audit(root)
            i_rep = check_no_stick_figure_icons.audit(root)
            v_rep = check_visual_proof_matrix.audit(root)
            self.assertEqual(s_rep["status"], "FAIL")
            self.assertEqual(i_rep["status"], "FAIL")
            self.assertEqual(v_rep["status"], "FAIL")
            self.assertEqual(v_rep["required_total"], 60)

    def test_real_qa_directory_self_hygiene(self) -> None:
        rep = check_repo_hygiene.audit(REPO_ROOT)
        self.assertEqual(rep["status"], "PASS", json.dumps(rep, indent=2))
        for py in sorted(QA_DIR.glob("*.py")):
            line_count = len(py.read_text(encoding="utf-8").splitlines())
            self.assertLessEqual(line_count, 400, f"{py.name} exceeds 400 lines ({line_count})")


if __name__ == "__main__":
    unittest.main(verbosity=2)
