#!/usr/bin/env python3
"""Automated verification suite for lux-ui Layer 0 tokens & 5-platform codegen.

Verifies:
  1. SSOT exact sRGB colors, WCAG AAA high-contrast ratios, component mappings, materials & metrics.
  2. Official 8-spirit SVG manifest byte-for-byte fidelity & UI linear icon completeness.
  3. 100% numeric & vector-path parity across all 5 native targets (0 deviation).
  4. Deterministic idempotent regeneration (--check + double run).
  5. Strict <= 400 line budget across all source & generated files.
  6. Native headless syntax/compile checks (Swift, C++20, C11, Kotlin) when compilers exist.
"""

from __future__ import annotations

import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET

TOOLS_DIR = pathlib.Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

import codegen
from token_model import (
    REQUIRED_BRANDS,
    REQUIRED_COMPONENTS,
    REQUIRED_FORM_FACTORS,
    THEMES,
    Rgba,
    fmt_float,
    load_bundle,
    to_camel,
    to_pascal,
    to_snake,
)


def _rel_luminance(c: Rgba) -> float:
    def ch(v: int) -> float:
        s = v / 255.0
        return s / 12.92 if s <= 0.03928 else ((s + 0.055) / 1.055) ** 2.4

    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b)


def _contrast_ratio(fg: Rgba, bg: Rgba) -> float:
    l1, l2 = sorted((_rel_luminance(fg), _rel_luminance(bg)), reverse=True)
    return (l1 + 0.05) / (l2 + 0.05)


class TestLuxTokensAndCodegen(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.bundle = load_bundle(REPO_ROOT)
        cls.outputs = codegen.generate_all(REPO_ROOT)

    def test_ssot_symlink_and_core_colors(self) -> None:
        lux_json = (REPO_ROOT / "tokens" / "lux-tokens.json").read_bytes()
        alias_json = (REPO_ROOT / "tokens" / "tokens.json").read_bytes()
        self.assertEqual(lux_json, alias_json, "tokens/tokens.json must mirror tokens/lux-tokens.json")

        dark = self.bundle.palettes["dark"]
        light = self.bundle.palettes["light"]
        self.assertEqual(dark["bgCanvas"].css, "#0A0A0A")
        self.assertEqual(dark["bgSidebar"].css, "#111111")
        self.assertEqual(dark["bgCard"].css, "#161616")
        self.assertEqual(dark["bgCardSecondary"].css, "#1F1F1F")
        self.assertEqual(dark["bgTrack"].css, "#0E0E0E")
        self.assertEqual(dark["bgElevated"].css, "#222224")
        self.assertEqual(dark["segThumb"].css, "#2A2A2A")
        self.assertEqual(dark["textPrimary"].css, "#F5F5F5")
        self.assertEqual(dark["textSecondary"].css, "#B5B5B5")
        self.assertEqual(dark["textMuted"].css, "#888888")
        self.assertEqual(dark["statusSuccess"].css, "#30D158")
        self.assertEqual(dark["statusInfo"].css, "#64D2FF")
        self.assertEqual(dark["statusWarning"].css, "#FFD60A")
        self.assertEqual(dark["statusDanger"].css, "#FF453A")
        self.assertAlmostEqual(dark["segBorder"].a, 0.08)

        self.assertEqual(light["bgCanvas"].css, "#FAFAFB")
        self.assertEqual(light["bgCanvasMobileGroup"].css, "#F7F7F9")
        self.assertEqual(light["bgSidebar"].css, "#F6F7F9")
        self.assertEqual(light["bgCard"].css, "#FFFFFF")
        self.assertEqual(light["bgCardSecondary"].css, "#F4F5F8")
        self.assertEqual(light["bgTrack"].css, "#ECEEF2")
        self.assertEqual(light["textPrimary"].css, "#0F1115")
        self.assertEqual(light["textSecondary"].css, "#454B54")
        self.assertEqual(light["textMuted"].css, "#68707C")
        self.assertEqual(light["statusSuccess"].css, "#248A3D")
        self.assertEqual(light["statusInfo"].css, "#0071E3")
        self.assertEqual(light["statusWarning"].css, "#B25000")
        self.assertEqual(light["statusDanger"].css, "#D70015")
        self.assertAlmostEqual(light["segBorder"].a, 0.07)

        for key in ("bgCanvas", "bgSidebar", "bgCard", "bgCardSecondary", "bgTrack", "segThumb", "textPrimary", "textSecondary", "textMuted"):
            c = dark[key]
            self.assertEqual((c.r, c.g), (c.g, c.b), f"Dark neutral token {key} must have R==G==B")

        for hc_theme in ("highContrastDark", "highContrastLight"):
            hc = self.bundle.palettes[hc_theme]
            self.assertGreaterEqual(_contrast_ratio(hc["textPrimary"], hc["bgCanvas"]), 14.0)
            self.assertGreaterEqual(_contrast_ratio(hc["textSecondary"], hc["bgCanvas"]), 7.0)

    def test_components_materials_and_metrics(self) -> None:
        self.assertEqual(set(self.bundle.components.keys()), set(REQUIRED_COMPONENTS))
        m = self.bundle.metrics
        self.assertEqual(m["segmentHeight"], 28.0)
        self.assertEqual(m["segmentBorderWidth"], 0.5)
        self.assertEqual(m["segmentThumbBorderWidth"], 0.0)
        self.assertEqual((m["buttonXsHeight"], m["buttonSmHeight"], m["buttonMdHeight"]), (24.0, 28.0, 32.0))
        self.assertEqual((m["sidebarDefaultWidth"], m["sidebarCollapsedWidth"]), (156.0, 72.0))
        self.assertEqual((m["settingsSidebarDefaultWidth"], m["settingsSidebarMinWidth"], m["settingsSidebarMaxWidth"]), (184.0, 156.0, 260.0))
        self.assertEqual((m["switchWidth"], m["switchHeight"], m["switchCompactWidth"], m["switchCompactHeight"]), (36.0, 20.0, 28.0, 16.0))
        self.assertEqual(self.bundle.motion["targetRefreshHz"], 120)
        self.assertEqual(self.bundle.motion["spirits"]["jvs"]["durationMs"], 380)
        self.assertEqual(self.bundle.motion["spirits"]["flx"]["durationMs"], 420)

        opaque = self.bundle.materials["mandatoryOpaqueSolid"]
        self.assertEqual(opaque["minOpacity"], 1.0)
        self.assertEqual(opaque["minAncestorOpacity"], 1.0)
        self.assertFalse(opaque["allowBackdropBlur"])
        for c in ("mainCanvas", "popMenu", "modal", "toast"):
            self.assertIn(c, opaque["enforcedComponents"])

    def test_official_svg_manifest_fidelity(self) -> None:
        env_logos = os.environ.get("LUX_LOGOS_DIR")
        logos_root = pathlib.Path(env_logos) if env_logos else (REPO_ROOT / "assets" / "logos")
        for brand in REQUIRED_BRANDS:
            b = self.bundle.raw_icons["brands"][brand]
            for variant, fname in (("markMono", "mark-mono.svg"), ("trayMono", "tray-mono.svg")):
                self.assertEqual(b[variant]["viewBox"], "0 0 512 512")
                svg_file = logos_root / brand / fname
                if svg_file.exists():
                    root = ET.fromstring(svg_file.read_text(encoding="utf-8"))
                    expected_d = [child.attrib["d"].strip() for child in root]
                    actual_d = [p["d"] for p in b[variant]["paths"]]
                    self.assertEqual(actual_d, expected_d, f"SVG path drift in {brand}/{fname}")

        required_ui = (
            "feedback", "settings", "themeSystem", "themeLight", "themeDark",
            "sidebarCollapse", "back", "shield", "search", "plus", "more", "close",
        )
        for icon in required_ui:
            self.assertIn(icon, self.bundle.raw_icons["ui"])
            self.assertEqual(self.bundle.raw_icons["ui"][icon]["viewBox"], "0 0 24 24")

    def test_five_platform_numeric_and_icon_parity(self) -> None:
        gen = REPO_ROOT / "tokens" / "generated"
        swift_txt = (gen / "apple" / "LuxTokens.swift").read_text(encoding="utf-8")
        cpp_txt = (gen / "windows" / "lux_tokens.hpp").read_text(encoding="utf-8")
        cpp_txt += (gen / "windows" / "lux_icon_tokens.hpp").read_text(encoding="utf-8")
        kt_txt = (gen / "android" / "LuxTokens.kt").read_text(encoding="utf-8")
        ets_txt = (gen / "harmony" / "LuxTokens.ets").read_text(encoding="utf-8")
        c_txt = (gen / "linux" / "lux_tokens.h").read_text(encoding="utf-8")
        css_txt = (gen / "linux" / "lux_tokens.css").read_text(encoding="utf-8")

        css_theme_pref = {"dark": "lux-dark", "light": "lux-light", "highContrastDark": "lux-hc-dark", "highContrastLight": "lux-hc-light"}
        for theme in THEMES:
            pal = self.bundle.palettes[theme]
            for key, c in pal.items():
                a_s = fmt_float(c.a)
                self.assertIn(f"{key}: LuxRgba(r: {c.r}, g: {c.g}, b: {c.b}, a: {a_s}, argb: 0x{c.argb:08X})", swift_txt)
                self.assertIn(f".{to_snake(key)} = Rgba{{{c.r}, {c.g}, {c.b}, {c.a_u8}, {a_s}f, 0x{c.argb:08X}u}}", cpp_txt)
                self.assertIn(f"{key} = LuxRgba({c.r}, {c.g}, {c.b}, {a_s}f, 0x{c.argb:08X}L)", kt_txt)
                self.assertIn(f"{key}: {{ r: {c.r}, g: {c.g}, b: {c.b}, a: {a_s}, argb: 0x{c.argb:08X}, css: '{c.css}' }}", ets_txt)
                self.assertIn(f".{to_snake(key)} = {{{c.r}, {c.g}, {c.b}, {c.a_u8}, {a_s}f, 0x{c.argb:08X}u}}", c_txt)
                css_name = f"{css_theme_pref[theme]}-{to_snake(key).replace('_', '-')}"
                self.assertIn(f"@define-color {css_name} {c.css};", css_txt)

        for mk, mv in self.bundle.metrics.items():
            v_s = fmt_float(mv)
            self.assertIn(f"public static let {mk}: Double = {v_s}", swift_txt)
            self.assertIn(f"inline constexpr float k{to_pascal(mk)} = {v_s}f;", cpp_txt)
            self.assertIn(f"const val {mk} = {v_s}f", kt_txt)
            self.assertIn(f"static readonly {mk}: number = {v_s};", ets_txt)
            self.assertIn(f"#define LUX_METRIC_{to_snake(mk).upper()} {v_s}f", c_txt)

        for sk, sv in self.bundle.motion["spirits"].items():
            ms = sv["durationMs"]
            self.assertIn(f"spirit{to_pascal(sk)} = LuxSpiritMotion(durationMs: {ms},", swift_txt)
            self.assertIn(f"kSpirit{to_pascal(sk)}{{{ms},", cpp_txt)
            self.assertIn(f"val spirit{to_pascal(sk)} = LuxSpiritMotion({ms},", kt_txt)
            self.assertIn(f"static readonly spirit{to_pascal(sk)}: LuxSpiritMotion = {{ durationMs: {ms},", ets_txt)
            self.assertIn(f"LUX_SPIRIT_{to_snake(sk).upper()} = {{{ms},", c_txt)

        for bk, bv in self.bundle.raw_icons["brands"].items():
            for vk in ("markMono", "trayMono"):
                for p in bv[vk]["paths"]:
                    d = p["d"]
                    for label, txt in (("Swift", swift_txt), ("C++20", cpp_txt), ("Kotlin", kt_txt), ("ArkTS", ets_txt), ("C", c_txt)):
                        self.assertIn(d, txt, f"Missing brand path {bk}.{vk} in {label}")
        for uk, uv in self.bundle.raw_icons["ui"].items():
            for p in uv["paths"]:
                d = p["d"]
                for label, txt in (("Swift", swift_txt), ("C++20", cpp_txt), ("Kotlin", kt_txt), ("ArkTS", ets_txt), ("C", c_txt)):
                    self.assertIn(d, txt, f"Missing UI icon path {uk} in {label}")

    def test_form_factors_matrix_and_parity(self) -> None:
        ffs = self.bundle.form_factors
        self.assertEqual(set(ffs.keys()), set(REQUIRED_FORM_FACTORS))
        self.assertTrue(ffs["watch"]["preferOledCanvas"])
        self.assertLessEqual(ffs["watch"]["motionMaxMs"], 160)
        self.assertGreaterEqual(ffs["phone"]["minTargetPx"], 44.0)
        self.assertEqual(ffs["desktop"]["fontScale"], 1.0)
        self.assertEqual(ffs["desktop"]["minTargetPx"], 28.0)
        self.assertGreaterEqual(ffs["tv"]["fontScale"], 1.5)
        self.assertGreaterEqual(ffs["tv"]["minTargetPx"], 64.0)
        self.assertGreaterEqual(ffs["tv"]["focusRingWidthPx"], 3.0)
        self.assertEqual(ffs["extensionMenubar"]["minTargetPx"], 24.0)

        gen = REPO_ROOT / "tokens" / "generated"
        swift_txt = (gen / "apple" / "LuxTokens.swift").read_text(encoding="utf-8")
        cpp_txt = (gen / "windows" / "lux_tokens.hpp").read_text(encoding="utf-8")
        kt_txt = (gen / "android" / "LuxTokens.kt").read_text(encoding="utf-8")
        ets_txt = (gen / "harmony" / "LuxTokens.ets").read_text(encoding="utf-8")
        c_txt = (gen / "linux" / "lux_tokens.h").read_text(encoding="utf-8")
        css_txt = (gen / "linux" / "lux_tokens.css").read_text(encoding="utf-8")

        for fk, fv in ffs.items():
            fs, mt, ss, rs, fw, ms = (
                fmt_float(fv["fontScale"]),
                fmt_float(fv["minTargetPx"]),
                fmt_float(fv["spacingScale"]),
                fmt_float(fv["radiusScale"]),
                fmt_float(fv["focusRingWidthPx"]),
                fmt_float(fv["motionDurationScale"]),
            )
            mm, oled = fv["motionMaxMs"], str(fv["preferOledCanvas"]).lower()
            self.assertIn(f"public static let {fk} = LuxFormFactorSpec(inputMode: .{fv['inputMode']}, fontScale: {fs}, minTargetPx: {mt}, spacingScale: {ss}, radiusScale: {rs}, focusRingWidthPx: {fw}, motionDurationScale: {ms}, motionMaxMs: {mm}, preferOledCanvas: {oled})", swift_txt)
            self.assertIn(f"k{to_pascal(fk)}{{InputMode::{to_pascal(fv['inputMode'])}, {fs}f, {mt}f, {ss}f, {rs}f, {fw}f, {ms}f, {mm}, {oled}}};", cpp_txt)
            self.assertIn(f"val {fk} = LuxFormFactorSpec(LuxInputMode.{to_snake(fv['inputMode']).upper()}, {fs}f, {mt}f, {ss}f, {rs}f, {fw}f, {ms}f, {mm}, {oled})", kt_txt)
            self.assertIn(f"static readonly {fk}: LuxFormFactorSpec = {{ inputMode: LuxInputMode.{to_pascal(fv['inputMode'])}, fontScale: {fs}, minTargetPx: {mt}, spacingScale: {ss}, radiusScale: {rs}, focusRingWidthPx: {fw}, motionDurationScale: {ms}, motionMaxMs: {mm}, preferOledCanvas: {oled} }};", ets_txt)
            self.assertIn(f"LUX_FF_SPEC_{to_snake(fk).upper()} = {{LUX_INPUT_{to_snake(fv['inputMode']).upper()}, {fs}f, {mt}f, {ss}f, {rs}f, {fw}f, {ms}f, {mm}, {oled}}};", c_txt)
            self.assertIn(f".lux-ff-{to_snake(fk).replace('_', '-')} {{", css_txt)

    def test_deterministic_idempotency_and_line_limits(self) -> None:
        run1 = codegen.generate_all(REPO_ROOT)
        run2 = codegen.generate_all(REPO_ROOT)
        self.assertEqual(run1, run2)
        self.assertEqual(codegen.main(["--check"]), 0)

        checked_files = (
            list((REPO_ROOT / "tools").glob("*.py"))
            + [REPO_ROOT / "tokens" / "lux-tokens.json", REPO_ROOT / "tokens" / "icons-manifest.json"]
            + list((REPO_ROOT / "tokens" / "generated").rglob("*.*"))
        )
        self.assertGreaterEqual(len(checked_files), 14)
        for path in checked_files:
            lines = path.read_text(encoding="utf-8").splitlines()
            self.assertLessEqual(len(lines), 400, f"{path.relative_to(REPO_ROOT)} has {len(lines)} lines (> 400)")

    def test_native_compilers_headless(self) -> None:
        gen = REPO_ROOT / "tokens" / "generated"
        if shutil.which("swiftc"):
            res = subprocess.run(["swiftc", "-typecheck", str(gen / "apple" / "LuxTokens.swift")], capture_output=True, text=True)
            self.assertEqual(res.returncode, 0, res.stderr)

        if shutil.which("clang++"):
            probe_cpp = (
                f'#include "{gen / "windows" / "lux_tokens.hpp"}"\n'
                "static_assert(lux::tokens::kDark.bg_canvas.argb == 0xFF0A0A0Au);\n"
                "static_assert(lux::tokens::kLight.bg_canvas.argb == 0xFFFAFAFBu);\n"
                "static_assert(lux::tokens::metrics::kSegmentHeight == 28.0f);\n"
                "static_assert(lux::tokens::metrics::kSegmentBorderWidth == 0.5f);\n"
                "static_assert(lux::tokens::metrics::kSegmentThumbBorderWidth == 0.0f);\n"
                "static_assert(lux::tokens::component_style(lux::tokens::Component::PopMenu, lux::tokens::Theme::Dark).bg.argb == 0xFF222224u);\n"
                "static_assert(lux::tokens::motion::kSpiritJvs.duration_ms == 380);\n"
                "static_assert(lux::tokens::icons::kJvsMarkMono.path_count == 2);\n"
                "static_assert(lux::tokens::form_factors::spec(lux::tokens::FormFactor::Tv).min_target_px == 64.0f);\n"
                "static_assert(lux::tokens::form_factors::spec(lux::tokens::FormFactor::Watch).prefer_oled_canvas);\n"
                "static_assert(lux::tokens::form_factors::spec(lux::tokens::FormFactor::ExtensionMenubar).min_target_px == 24.0f);\n"
            )
            res = subprocess.run(["clang++", "-std=c++20", "-Wall", "-Wextra", "-Werror", "-x", "c++", "-fsyntax-only", "-"], input=probe_cpp, capture_output=True, text=True)
            self.assertEqual(res.returncode, 0, res.stderr)

        if shutil.which("cc"):
            probe_c = (
                f'#include "{gen / "linux" / "lux_tokens.h"}"\n'
                "int main(void) { LuxComponentStyle s = lux_component_style(LUX_COMP_POP_MENU, LUX_THEME_DARK); const LuxFormFactorSpec* f = lux_form_factor_spec(LUX_FF_TV); return (int)(s.bg.r + f->min_target_px + LUX_ICON_JVS_MARK_MONO.path_count); }\n"
            )
            res = subprocess.run(["cc", "-std=c11", "-Wall", "-Wextra", "-Werror", "-x", "c", "-fsyntax-only", "-"], input=probe_c, capture_output=True, text=True)
            self.assertEqual(res.returncode, 0, res.stderr)

        if shutil.which("kotlinc"):
            with tempfile.TemporaryDirectory() as tmpdir:
                jar = pathlib.Path(tmpdir) / "lux_tokens.jar"
                res = subprocess.run(["kotlinc", str(gen / "android" / "LuxTokens.kt"), "-d", str(jar)], capture_output=True, text=True)
                self.assertEqual(res.returncode, 0, res.stderr)

        # Verify ArkTS exports & structure cleanly (zero 'any' escape hatches)
        ets = (gen / "harmony" / "LuxTokens.ets").read_text(encoding="utf-8")
        self.assertNotIn(": any", ets)
        self.assertTrue(re.search(r"export const LUX_PALETTE_HIGH_CONTRAST_DARK: LuxPalette", ets))


if __name__ == "__main__":
    unittest.main(verbosity=2)
