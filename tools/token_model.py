#!/usr/bin/env python3
"""Lux-UI v2.0 4D SSOT model and strict validator (tokens + icons + i18n).

Pure Python 3 standard library only (zero external dependencies).
Dual-licensed under MIT OR Apache-2.0.
"""

from __future__ import annotations

import json
import pathlib
import re
from dataclasses import dataclass
from typing import Any

HEX_RE = re.compile(r"^#([0-9A-Fa-f]{6})$")
RGBA_RE = re.compile(
    r"^rgba\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*([0-9]*\.?[0-9]+)\s*\)$"
)

THEMES = ("dark", "light", "darkHighContrast", "lightHighContrast", "oledWatch")
REQUIRED_COMPONENTS = (
    "sidebar", "settingsSidebar", "mainCanvas", "card", "cardSecondary",
    "buttonPrimary", "buttonSecondary", "buttonGhost", "segmentedTrack",
    "segmentedThumb", "toggleSwitch", "toggleSwitchGreen", "popMenu", "modal",
    "sheet", "textInput", "divider", "resizer", "statusDot", "toast",
    "floatingOrb", "dynamicIsland",
)
REQUIRED_BRANDS = ("ori", "emo", "flx", "mgo", "mgo-mirror", "sen", "jvs", "neo")
REQUIRED_FORM_FACTORS = ("desktop", "tablet", "phone", "watch", "tv", "browser")
VALID_INPUT_MODALITIES = ("pointer", "touch", "hybrid", "crown", "dpad", "gaze")
BANNED_I18N_JARGON = (
    "web" + "view2", "ws_ex_noactivate", "hkcu run", "named pipe", "telemetry",
    "\u9065\u6d4b", "0ms \u70ed\u5207", "rtl \u955c\u50cf", "direct2d",
    "elec" + "tron", "daemon", "\u5b88\u62a4\u8fdb\u7a0b",
)


@dataclass(frozen=True)
class Rgba:
    r: int
    g: int
    b: int
    a: float

    @property
    def a_u8(self) -> int:
        return max(0, min(255, int(round(self.a * 255.0))))

    @property
    def argb(self) -> int:
        return (self.a_u8 << 24) | (self.r << 16) | (self.g << 8) | self.b

    @property
    def abgr(self) -> int:
        return (self.a_u8 << 24) | (self.b << 16) | (self.g << 8) | self.r

    @property
    def css(self) -> str:
        if self.a >= 1.0:
            return f"#{self.r:02X}{self.g:02X}{self.b:02X}"
        a_str = f"{self.a:.4f}".rstrip("0").rstrip(".")
        return f"rgba({self.r}, {self.g}, {self.b}, {'0.0' if a_str == '0' else a_str})"


@dataclass(frozen=True)
class IconEntry:
    category: str       # "brand" | "ui" | "thirdParty" | "flag"
    key: str            # canonical catalog key, e.g. "ori.markMono", "home", "openai", "HK"
    ident_pascal: str   # e.g. "OriMarkMono", "UiHome", "ThirdPartyOpenai", "FlagHk"
    ident_camel: str    # e.g. "oriMarkMono", "uiHome", "thirdPartyOpenai", "flagHk"
    ident_const: str    # e.g. "ORI_MARK_MONO", "UI_HOME", "THIRD_PARTY_OPENAI", "FLAG_HK"
    view_box: str
    default_size: float
    mirror_in_rtl: bool
    paths: tuple[dict[str, Any], ...]


def parse_color(value: str) -> Rgba:
    m_hex = HEX_RE.match(value.strip())
    if m_hex:
        h = m_hex.group(1)
        return Rgba(int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 1.0)
    m_rgba = RGBA_RE.match(value.strip())
    if m_rgba:
        r, g, b = int(m_rgba.group(1)), int(m_rgba.group(2)), int(m_rgba.group(3))
        a = float(m_rgba.group(4))
        if not (0 <= r <= 255 and 0 <= g <= 255 and 0 <= b <= 255 and 0.0 <= a <= 1.0):
            raise ValueError(f"Color out of range: {value}")
        return Rgba(r, g, b, a)
    raise ValueError(f"Invalid sRGB color literal: {value}")


def hex_to_argb(hex_color: str | None) -> int:
    if not hex_color:
        return 0
    return parse_color(hex_color).argb


def to_snake(name: str) -> str:
    s = name.replace("-", "_").replace(".", "_")
    return re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", s).lower()


def to_pascal(name: str) -> str:
    parts = re.split(r"[-_.]", name)
    return "".join(p[0].upper() + p[1:] for p in parts if p)


def to_camel(name: str) -> str:
    p = to_pascal(name)
    return p[0].lower() + p[1:] if p else p


def fmt_float(val: float) -> str:
    s = f"{float(val):.4f}".rstrip("0").rstrip(".")
    return f"{s}.0" if "." not in s else s


def escape_str(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def escape_sq(s: str) -> str:
    return s.replace("\\", "\\\\").replace("'", "\\'").replace("\n", "\\n")


def iter_all_icons(raw_icons: dict[str, Any]) -> list[IconEntry]:
    entries: list[IconEntry] = []
    for bk, bv in raw_icons["brands"].items():
        for vk, suf_p, suf_c in (("markMono", "MarkMono", "MARK_MONO"), ("trayMono", "TrayMono", "TRAY_MONO")):
            v = bv[vk]
            p_name = f"{to_pascal(bk)}{suf_p}"
            c_name = f"{to_camel(bk)}{suf_p}"
            k_name = f"{to_snake(bk).upper()}_{suf_c}"
            entries.append(IconEntry("brand", f"{bk}.{vk}", p_name, c_name, k_name, v["viewBox"], 24.0, bool(v.get("mirrorInRtl", False)), tuple(v["paths"])))
    for uk, uv in raw_icons["ui"].items():
        up = uk[0].upper() + uk[1:]
        entries.append(IconEntry("ui", uk, f"Ui{up}", f"ui{up}", f"UI_{to_snake(uk).upper()}", uv["viewBox"], float(uv["defaultSize"]), bool(uv["mirrorInRtl"]), tuple(uv["paths"])))
    for tk, tv in raw_icons["thirdParty"].items():
        tp = to_pascal(tk)
        entries.append(IconEntry("thirdParty", f"thirdParty.{tk}", f"ThirdParty{tp}", f"thirdParty{tp}", f"THIRD_PARTY_{to_snake(tk).upper()}", tv["viewBox"], float(tv["defaultSize"]), bool(tv["mirrorInRtl"]), tuple(tv["paths"])))
    for fk, fv in raw_icons["flags"].items():
        fp = fk[0].upper() + fk[1:].lower()
        entries.append(IconEntry("flag", f"flag.{fk}", f"Flag{fp}", f"flag{fp}", f"FLAG_{fk.upper()}", fv["viewBox"], float(fv["defaultSize"]), bool(fv["mirrorInRtl"]), tuple(fv["paths"])))
    return entries


@dataclass(frozen=True)
class TokenBundle:
    raw_tokens: dict[str, Any]
    raw_icons: dict[str, Any]
    raw_i18n: dict[str, Any]
    color_keys: tuple[str, ...]
    palettes: dict[str, dict[str, Rgba]]
    switches: dict[str, Any]
    components: dict[str, dict[str, Any]]
    metrics: dict[str, float]
    typography: dict[str, Any]
    shadows: dict[str, dict[str, float]]
    z_index: dict[str, int]
    motion: dict[str, Any]
    materials: dict[str, Any]
    form_factors: dict[str, dict[str, Any]]
    icons: tuple[IconEntry, ...]


def load_bundle(root: pathlib.Path) -> TokenBundle:
    raw_tokens = json.loads((root / "tokens" / "lux-tokens.json").read_text(encoding="utf-8"))
    raw_icons = json.loads((root / "tokens" / "icons-manifest.json").read_text(encoding="utf-8"))
    raw_i18n = json.loads((root / "tokens" / "i18n-universal.json").read_text(encoding="utf-8"))

    colors_raw = raw_tokens["colors"]
    for t in THEMES:
        if t not in colors_raw:
            raise ValueError(f"Missing theme palette: {t}")
    color_keys = tuple(colors_raw["dark"].keys())
    palettes: dict[str, dict[str, Rgba]] = {}
    for t in THEMES:
        if tuple(colors_raw[t].keys()) != color_keys:
            raise ValueError(f"Theme '{t}' keys do not match 'dark' palette")
        palettes[t] = {k: parse_color(colors_raw[t][k]) for k in color_keys}

    components = raw_tokens["components"]
    for comp in REQUIRED_COMPONENTS:
        if comp not in components:
            raise ValueError(f"Missing required component: {comp}")
        spec = components[comp]
        for field in ("bg", "fg", "border", "hoverBg", "activeBg", "focusRing"):
            if spec[field] not in palettes["dark"]:
                raise ValueError(f"Component '{comp}.{field}' references unknown token '{spec[field]}'")

    for brand in REQUIRED_BRANDS:
        if brand not in raw_icons["brands"]:
            raise ValueError(f"Missing brand icon: {brand}")
        for variant in ("markMono", "trayMono"):
            if not raw_icons["brands"][brand][variant]["paths"]:
                raise ValueError(f"Empty paths for {brand}.{variant}")
    if len(raw_icons.get("ui", {})) < 80:
        raise ValueError(f"Expected >= 80 UI icons, got {len(raw_icons.get('ui', {}))}")
    if len(raw_icons.get("thirdParty", {})) < 53:
        raise ValueError(f"Expected >= 53 thirdParty icons, got {len(raw_icons.get('thirdParty', {}))}")
    if len(raw_icons.get("flags", {})) != 43:
        raise ValueError(f"Expected 43 flag icons, got {len(raw_icons.get('flags', {}))}")

    form_factors = raw_tokens["formFactors"]
    for ff in REQUIRED_FORM_FACTORS:
        if ff not in form_factors:
            raise ValueError(f"Missing required formFactor: {ff}")
        if form_factors[ff]["inputModality"] not in VALID_INPUT_MODALITIES:
            raise ValueError(f"FormFactor '{ff}' has invalid inputModality")

    locales = raw_i18n.get("locales", [])
    if len(locales) != 30:
        raise ValueError(f"Expected 30 locales in i18n-universal.json, got {len(locales)}")
    keys = raw_i18n.get("keys", [])
    for loc in locales:
        code = loc["code"]
        if code == "system":
            continue
        table = raw_i18n["strings"].get(code, {})
        for k in keys:
            val = table.get(k, "")
            if not isinstance(val, str) or not val.strip():
                raise ValueError(f"Missing/empty i18n string: {code}.{k}")
            low = val.lower()
            for banned in BANNED_I18N_JARGON:
                if banned in low:
                    raise ValueError(f"Banned jargon '{banned}' in {code}.{k}")

    return TokenBundle(
        raw_tokens=raw_tokens,
        raw_icons=raw_icons,
        raw_i18n=raw_i18n,
        color_keys=color_keys,
        palettes=palettes,
        switches=raw_tokens["switches"],
        components=components,
        metrics={k: float(v) for k, v in raw_tokens["metrics"].items()},
        typography=raw_tokens["typography"],
        shadows=raw_tokens["shadows"],
        z_index={k: int(v) for k, v in raw_tokens["zIndex"].items()},
        motion=raw_tokens["motion"],
        materials=raw_tokens["materials"],
        form_factors=form_factors,
        icons=tuple(iter_all_icons(raw_icons)),
    )
