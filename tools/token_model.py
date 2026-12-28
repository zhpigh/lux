#!/usr/bin/env python3
"""Lux-UI Layer 0 token & icon manifest model and strict validator.

Pure Python 3 standard library only (zero external dependencies).
Dual-licensed under MIT or Apache-2.0.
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

THEMES = ("dark", "light", "highContrastDark", "highContrastLight")
REQUIRED_COMPONENTS = (
    "sidebar", "settingsSidebar", "mainCanvas", "card", "cardSecondary",
    "buttonPrimary", "buttonSecondary", "buttonGhost", "segmentedTrack",
    "segmentedThumb", "toggleSwitch", "popMenu", "modal", "sheet",
    "textInput", "divider", "resizer", "statusDot", "toast",
    "floatingOrb", "dynamicIsland",
)
REQUIRED_BRANDS = ("ori", "emo", "flx", "mgo", "mgo-mirror", "sen", "jvs", "neo")
REQUIRED_FORM_FACTORS = ("watch", "phone", "tablet", "desktop", "tv", "extensionMenubar")
VALID_INPUT_MODES = ("crown", "touch", "splitTouch", "pointer", "remoteFocus", "compactPointer")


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
        if a_str == "0":
            a_str = "0.0"
        return f"rgba({self.r}, {self.g}, {self.b}, {a_str})"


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


def to_snake(name: str) -> str:
    s = name.replace("-", "_")
    return re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", s).lower()


def to_pascal(name: str) -> str:
    parts = re.split(r"[-_]", name)
    out = []
    for p in parts:
        if p:
            out.append(p[0].upper() + p[1:])
    return "".join(out)


def to_camel(name: str) -> str:
    p = to_pascal(name)
    return p[0].lower() + p[1:] if p else p


def fmt_float(val: float) -> str:
    s = f"{float(val):.4f}".rstrip("0").rstrip(".")
    return f"{s}.0" if "." not in s else s


def escape_str(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"')


@dataclass(frozen=True)
class TokenBundle:
    raw_tokens: dict[str, Any]
    raw_icons: dict[str, Any]
    color_keys: tuple[str, ...]
    palettes: dict[str, dict[str, Rgba]]
    components: dict[str, dict[str, Any]]
    metrics: dict[str, float]
    typography: dict[str, Any]
    shadows: dict[str, dict[str, float]]
    z_index: dict[str, int]
    motion: dict[str, Any]
    materials: dict[str, Any]
    form_factors: dict[str, dict[str, Any]]


def load_bundle(root: pathlib.Path) -> TokenBundle:
    tokens_path = root / "tokens" / "lux-tokens.json"
    icons_path = root / "tokens" / "icons-manifest.json"
    raw_tokens = json.loads(tokens_path.read_text(encoding="utf-8"))
    raw_icons = json.loads(icons_path.read_text(encoding="utf-8"))

    colors_raw = raw_tokens["colors"]
    for t in THEMES:
        if t not in colors_raw:
            raise ValueError(f"Missing theme palette: {t}")

    color_keys = tuple(colors_raw["dark"].keys())
    palettes: dict[str, dict[str, Rgba]] = {}
    for t in THEMES:
        t_keys = tuple(colors_raw[t].keys())
        if t_keys != color_keys:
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
        if spec["material"] not in ("translucentMicaVibrancy", "mandatoryOpaqueSolid", "surface"):
            raise ValueError(f"Component '{comp}' has invalid material '{spec['material']}'")

    for brand in REQUIRED_BRANDS:
        if brand not in raw_icons["brands"]:
            raise ValueError(f"Missing brand icon: {brand}")
        for variant in ("markMono", "trayMono"):
            if not raw_icons["brands"][brand][variant]["paths"]:
                raise ValueError(f"Empty paths for {brand}.{variant}")

    form_factors = raw_tokens["formFactors"]
    for ff in REQUIRED_FORM_FACTORS:
        if ff not in form_factors:
            raise ValueError(f"Missing required formFactor: {ff}")
        spec = form_factors[ff]
        if spec["inputMode"] not in VALID_INPUT_MODES:
            raise ValueError(f"FormFactor '{ff}' has invalid inputMode '{spec['inputMode']}'")
        for num_field in ("fontScale", "minTargetPx", "spacingScale", "radiusScale", "focusRingWidthPx", "motionDurationScale"):
            if float(spec[num_field]) <= 0.0:
                raise ValueError(f"FormFactor '{ff}.{num_field}' must be > 0")
        if int(spec["motionMaxMs"]) <= 0 or int(spec["motionMaxMs"]) > 350:
            raise ValueError(f"FormFactor '{ff}.motionMaxMs' must be in (0, 350]")

    return TokenBundle(
        raw_tokens=raw_tokens,
        raw_icons=raw_icons,
        color_keys=color_keys,
        palettes=palettes,
        components=components,
        metrics={k: float(v) for k, v in raw_tokens["metrics"].items()},
        typography=raw_tokens["typography"],
        shadows=raw_tokens["shadows"],
        z_index={k: int(v) for k, v in raw_tokens["zIndex"].items()},
        motion=raw_tokens["motion"],
        materials=raw_tokens["materials"],
        form_factors=form_factors,
    )
