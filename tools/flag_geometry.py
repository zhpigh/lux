#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Audited 43-country vector flag geometry generator (0 0 24 16, closed fills).

Zero external dependencies. Dual-licensed under MIT OR Apache-2.0.
Upgrades IL (hollow Star of David), HK (5-petal bauhinia), KR (3-bar trigrams),
and BR (curved globe band), while preserving exact 43-country key parity.
"""

from __future__ import annotations

import json
import math
import pathlib
from typing import Any


def _fn(v: float) -> str:
    s = f"{v:.3f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def _petal_d(cx: float, cy: float, angle_deg: float, length: float = 3.8, width: float = 1.45) -> str:
    """One graceful bauhinia petal pointing outward from (cx, cy)."""
    a = math.radians(angle_deg)
    ca, sa = math.cos(a), math.sin(a)
    px, py = -sa, ca
    # Tip and control points for a curved teardrop petal
    tx, ty = cx + ca * length, cy + sa * length
    c1x, c1y = cx + ca * (length * 0.42) + px * width, cy + sa * (length * 0.42) + py * width
    c2x, c2y = cx + ca * (length * 0.88) + px * (width * 0.72), cy + sa * (length * 0.88) + py * (width * 0.72)
    c3x, c3y = cx + ca * (length * 0.76) - px * (width * 0.35), cy + sa * (length * 0.76) - py * (width * 0.35)
    c4x, c4y = cx + ca * (length * 0.28) - px * (width * 0.42), cy + sa * (length * 0.28) - py * (width * 0.42)
    return (
        f"M{_fn(cx)} {_fn(cy)}"
        f"C{_fn(c1x)} {_fn(c1y)} {_fn(c2x)} {_fn(c2y)} {_fn(tx)} {_fn(ty)}"
        f"C{_fn(c3x)} {_fn(c3y)} {_fn(c4x)} {_fn(c4y)} {_fn(cx)} {_fn(cy)}Z"
    )


def _hk_flag() -> list[dict[str, Any]]:
    petals = "".join(_petal_d(12.0, 8.0, -90.0 + k * 72.0, length=4.35, width=1.65) for k in range(5))
    # Subtle red stamen dots on each petal
    dots = []
    for k in range(5):
        a = math.radians(-90.0 + k * 72.0 + 10.0)
        sx, sy = 12.0 + math.cos(a) * 2.45, 8.0 + math.sin(a) * 2.45
        r = 0.28
        dots.append(f"M{_fn(sx-r)} {_fn(sy)}A{r} {r} 0 1 0 {_fn(sx+r)} {_fn(sy)}A{r} {r} 0 1 0 {_fn(sx-r)} {_fn(sy)}Z")
    return [
        {"d": "M0 0H24V16H0Z", "mode": "fill", "opacity": 1.0, "color": "#DE2910"},
        {"d": petals, "mode": "fill", "opacity": 1.0, "color": "#FFFFFF"},
        {"d": "".join(dots), "mode": "fill", "opacity": 1.0, "color": "#DE2910"},
    ]


def _tri_ring(cx: float, cy: float, r_out: float, r_in: float, rot_deg: float) -> str:
    """Hollow equilateral triangle ring (outer + inner reversed, evenodd)."""
    def tri(rad: float) -> str:
        pts = [
            (cx + rad * math.cos(math.radians(rot_deg + k * 120.0)), cy + rad * math.sin(math.radians(rot_deg + k * 120.0)))
            for k in range(3)
        ]
        return f"M{_fn(pts[0][0])} {_fn(pts[0][1])}L{_fn(pts[1][0])} {_fn(pts[1][1])}L{_fn(pts[2][0])} {_fn(pts[2][1])}Z"
    return tri(r_out) + tri(r_in)


def _il_flag() -> list[dict[str, Any]]:
    # Crisp hollow Star of David (two interlaced hollow triangles)
    return [
        {"d": "M0 0H24V16H0Z", "mode": "fill", "opacity": 1.0, "color": "#FFFFFF"},
        {"d": "M0 1.6H24V3.6H0ZM0 12.4H24V14.4H0Z", "mode": "fill", "opacity": 1.0, "color": "#0038B8"},
        {"d": _tri_ring(12.0, 8.0, 3.35, 2.25, -90.0), "mode": "fill", "opacity": 1.0, "fillRule": "evenodd", "color": "#0038B8"},
        {"d": _tri_ring(12.0, 8.0, 3.35, 2.25, 90.0), "mode": "fill", "opacity": 1.0, "fillRule": "evenodd", "color": "#0038B8"},
    ]


def _kr_trigram(cx: float, cy: float, angle_deg: float, bars: tuple[bool, bool, bool]) -> str:
    """Draw 3-bar Taegeukgi trigram (True=solid, False=broken) centered at (cx, cy)."""
    a = math.radians(angle_deg)
    ux, uy = math.cos(a), math.sin(a)
    vx, vy = -uy, ux
    half_len, half_t, gap = 1.65, 0.24, 0.72
    out: list[str] = []

    def rect(ox: float, oy: float, a0: float, a1: float) -> str:
        p = [
            (ox + ux * a0 - vx * half_t, oy + uy * a0 - vy * half_t),
            (ox + ux * a1 - vx * half_t, oy + uy * a1 - vy * half_t),
            (ox + ux * a1 + vx * half_t, oy + uy * a1 + vy * half_t),
            (ox + ux * a0 + vx * half_t, oy + uy * a0 + vy * half_t),
        ]
        return f"M{_fn(p[0][0])} {_fn(p[0][1])}L{_fn(p[1][0])} {_fn(p[1][1])}L{_fn(p[2][0])} {_fn(p[2][1])}L{_fn(p[3][0])} {_fn(p[3][1])}Z"

    for idx, solid in enumerate(bars):
        off = (idx - 1) * gap
        bx, by = cx + vx * off, cy + vy * off
        if solid:
            out.append(rect(bx, by, -half_len, half_len))
        else:
            out.append(rect(bx, by, -half_len, -0.22))
            out.append(rect(bx, by, 0.22, half_len))
    return "".join(out)


def _kr_flag() -> list[dict[str, Any]]:
    trigrams = (
        _kr_trigram(5.2, 4.1, -34.0, (True, True, True))      # Geon (top-left)
        + _kr_trigram(18.8, 4.1, 34.0, (False, True, False))  # Gam (top-right)
        + _kr_trigram(5.2, 11.9, 34.0, (True, False, True))   # Ri (bottom-left)
        + _kr_trigram(18.8, 11.9, -34.0, (False, False, False))  # Gon (bottom-right)
    )
    return [
        {"d": "M0 0H24V16H0Z", "mode": "fill", "opacity": 1.0, "color": "#FFFFFF"},
        {"d": "M8.4 8A3.6 3.6 0 0 1 15.6 8A1.8 1.8 0 0 1 12 8A1.8 1.8 0 0 0 8.4 8Z", "mode": "fill", "opacity": 1.0, "color": "#CD2E3A"},
        {"d": "M15.6 8A3.6 3.6 0 0 1 8.4 8A1.8 1.8 0 0 1 12 8A1.8 1.8 0 0 0 15.6 8Z", "mode": "fill", "opacity": 1.0, "color": "#0047A0"},
        {"d": trigrams, "mode": "fill", "opacity": 1.0, "color": "#111111"},
    ]


def _br_flag() -> list[dict[str, Any]]:
    return [
        {"d": "M0 0H24V16H0Z", "mode": "fill", "opacity": 1.0, "color": "#009C3B"},
        {"d": "M12 1.8L21.8 8L12 14.2L2.2 8Z", "mode": "fill", "opacity": 1.0, "color": "#FFDF00"},
        {"d": "M8.6 8A3.4 3.4 0 1 0 15.4 8A3.4 3.4 0 1 0 8.6 8Z", "mode": "fill", "opacity": 1.0, "color": "#002776"},
        {"d": "M8.75 7.25Q12.2 6.55 15.32 8.2L15.15 9.05Q12.1 7.45 8.65 8.1Z", "mode": "fill", "opacity": 1.0, "color": "#FFFFFF"},
    ]


UPGRADED_FLAGS = {
    "HK": _hk_flag,
    "IL": _il_flag,
    "KR": _kr_flag,
    "BR": _br_flag,
}


def build_flags(existing_manifest_path: pathlib.Path) -> dict[str, dict[str, Any]]:
    """Load audited 43-country flags, applying geometric upgrades and provenance tags."""
    raw = json.loads(existing_manifest_path.read_text(encoding="utf-8"))
    out: dict[str, dict[str, Any]] = {}
    for code, entry in raw["flags"].items():
        paths = UPGRADED_FLAGS[code]() if code in UPGRADED_FLAGS else entry["paths"]
        source = f"lux:flag-geometry-v2#{code}" if code in UPGRADED_FLAGS else f"lux:flag-geometry-v1#{code}"
        out[code] = {
            "viewBox": "0 0 24 16",
            "defaultSize": float(entry.get("defaultSize", 18.0)),
            "mirrorInRtl": False,
            "source": source,
            "paths": paths,
        }
    return out
