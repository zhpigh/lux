#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Pure-Python SVG path parser, arc-to-cubic converter, and 2D affine math.

Zero external dependencies. Dual-licensed under MIT OR Apache-2.0.
"""

from __future__ import annotations

import math
import re
from dataclasses import dataclass

NUM_RE = re.compile(r"[+-]?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?")
TOKEN_RE = re.compile(r"[MmZzLlHhVvCcSsQqTtAa]|[+-]?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?")
TRANSFORM_RE = re.compile(r"(translate|scale|matrix)\s*\(([^)]*)\)")


def fmt_n(v: float) -> str:
    if abs(v) < 5e-4:
        return "0"
    s = f"{v:.3f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


@dataclass(frozen=True)
class Affine:
    a: float = 1.0
    b: float = 0.0
    c: float = 0.0
    d: float = 1.0
    e: float = 0.0
    f: float = 0.0

    def mul(self, o: Affine) -> Affine:
        return Affine(
            self.a * o.a + self.c * o.b,
            self.b * o.a + self.d * o.b,
            self.a * o.c + self.c * o.d,
            self.b * o.c + self.d * o.d,
            self.a * o.e + self.c * o.f + self.e,
            self.b * o.e + self.d * o.f + self.f,
        )

    def pt(self, x: float, y: float) -> tuple[float, float]:
        return (self.a * x + self.c * y + self.e, self.b * x + self.d * y + self.f)

    @property
    def uniform_scale(self) -> float:
        return math.sqrt(max(1e-12, abs(self.a * self.d - self.b * self.c)))


def parse_transform(attr: str | None) -> Affine:
    mat = Affine()
    if not attr:
        return mat
    for fn, raw_args in TRANSFORM_RE.findall(attr):
        nums = [float(x) for x in NUM_RE.findall(raw_args)]
        if fn == "translate" and nums:
            tx, ty = nums[0], nums[1] if len(nums) > 1 else 0.0
            mat = mat.mul(Affine(1, 0, 0, 1, tx, ty))
        elif fn == "scale" and nums:
            sx, sy = nums[0], nums[1] if len(nums) > 1 else nums[0]
            mat = mat.mul(Affine(sx, 0, 0, sy, 0, 0))
        elif fn == "matrix" and len(nums) == 6:
            mat = mat.mul(Affine(*nums))
    return mat


def _arc_to_cubics(
    x1: float, y1: float, rx: float, ry: float, phi_deg: float, large: int, sweep: int, x2: float, y2: float
) -> list[tuple[float, float, float, float, float, float]]:
    if abs(x1 - x2) < 1e-9 and abs(y1 - y2) < 1e-9:
        return []
    rx, ry = abs(rx), abs(ry)
    if rx < 1e-9 or ry < 1e-9:
        return [(x1, y1, x2, y2, x2, y2)]
    phi = math.radians(phi_deg % 360.0)
    cp, sp = math.cos(phi), math.sin(phi)
    dx2, dy2 = (x1 - x2) * 0.5, (y1 - y2) * 0.5
    x1p, y1p = cp * dx2 + sp * dy2, -sp * dx2 + cp * dy2
    lam = (x1p * x1p) / (rx * rx) + (y1p * y1p) / (ry * ry)
    if lam > 1.0:
        s = math.sqrt(lam)
        rx, ry = rx * s, ry * s
    num = max(0.0, rx * rx * ry * ry - rx * rx * y1p * y1p - ry * ry * x1p * x1p)
    den = rx * rx * y1p * y1p + ry * ry * x1p * x1p
    coef = (math.sqrt(num / den) if den > 1e-12 else 0.0) * (-1.0 if large == sweep else 1.0)
    cxp, cyp = coef * (rx * y1p / ry), coef * (-ry * x1p / rx)
    cx, cy = cp * cxp - sp * cyp + (x1 + x2) * 0.5, sp * cxp + cp * cyp + (y1 + y2) * 0.5

    def vec_ang(ux: float, uy: float, vx: float, vy: float) -> float:
        ang = math.acos(max(-1.0, min(1.0, (ux * vx + uy * vy) / max(math.hypot(ux, uy) * math.hypot(vx, vy), 1e-12))))
        return -ang if (ux * vy - uy * vx) < 0 else ang

    t1 = vec_ang(1.0, 0.0, (x1p - cxp) / rx, (y1p - cyp) / ry)
    dt = vec_ang((x1p - cxp) / rx, (y1p - cyp) / ry, (-x1p - cxp) / rx, (-y1p - cyp) / ry)
    if sweep == 0 and dt > 0:
        dt -= 2.0 * math.pi
    elif sweep == 1 and dt < 0:
        dt += 2.0 * math.pi
    segs = max(1, int(math.ceil(abs(dt) / (math.pi * 0.5))))
    delta = dt / segs
    alpha = (4.0 / 3.0) * math.tan(delta * 0.25)
    out: list[tuple[float, float, float, float, float, float]] = []
    for k in range(segs):
        a1, a2 = t1 + k * delta, t1 + (k + 1) * delta
        c1, s1, c2, s2 = math.cos(a1), math.sin(a1), math.cos(a2), math.sin(a2)
        p1x, p1y, p2x, p2y = rx * c1, ry * s1, rx * c2, ry * s2
        pts = []
        for px, py in ((p1x - alpha * rx * s1, p1y + alpha * ry * c1), (p2x + alpha * rx * s2, p2y - alpha * ry * c2), (p2x, p2y)):
            pts.extend((cp * px - sp * py + cx, sp * px + cp * py + cy))
        out.append((pts[0], pts[1], pts[2], pts[3], pts[4], pts[5]))
    return out


def parse_path_commands(d: str) -> list[tuple[str, tuple[float, ...]]]:
    """Parse any SVG path string into absolute (M, L, C, Q, Z) commands."""
    raw = TOKEN_RE.findall(d)
    idx, n = 0, len(raw)
    cmd = ""
    cx = cy = sx = sy = 0.0
    prev_c: tuple[float, float] | None = None
    prev_q: tuple[float, float] | None = None
    out: list[tuple[str, tuple[float, ...]]] = []

    def next_f() -> float:
        nonlocal idx
        val = float(raw[idx])
        idx += 1
        return val

    def next_flag() -> int:
        nonlocal idx
        tok = raw[idx]
        if len(tok) > 1 and tok[0] in "01":
            raw[idx] = tok[1:]
            return int(tok[0])
        idx += 1
        return int(float(tok))

    while idx < n:
        if raw[idx].isalpha():
            cmd = raw[idx]
            idx += 1
            if cmd in "Zz":
                out.append(("Z", ()))
                cx, cy = sx, sy
                prev_c = prev_q = None
                continue
        rel, up = cmd.islower(), cmd.upper()
        if up == "M":
            x, y = next_f(), next_f()
            if rel:
                x, y = x + cx, y + cy
            cx, cy, sx, sy = x, y, x, y
            out.append(("M", (x, y)))
            cmd = "l" if rel else "L"
            prev_c = prev_q = None
        elif up == "L":
            x, y = next_f(), next_f()
            if rel:
                x, y = x + cx, y + cy
            cx, cy = x, y
            out.append(("L", (x, y)))
            prev_c = prev_q = None
        elif up == "H":
            cx = next_f() + (cx if rel else 0.0)
            out.append(("L", (cx, cy)))
            prev_c = prev_q = None
        elif up == "V":
            cy = next_f() + (cy if rel else 0.0)
            out.append(("L", (cx, cy)))
            prev_c = prev_q = None
        elif up == "C":
            x1, y1, x2, y2, x, y = (next_f() for _ in range(6))
            if rel:
                x1, y1, x2, y2, x, y = x1 + cx, y1 + cy, x2 + cx, y2 + cy, x + cx, y + cy
            out.append(("C", (x1, y1, x2, y2, x, y)))
            prev_c, prev_q, cx, cy = (x2, y2), None, x, y
        elif up == "S":
            x2, y2, x, y = (next_f() for _ in range(4))
            if rel:
                x2, y2, x, y = x2 + cx, y2 + cy, x + cx, y + cy
            x1, y1 = (2 * cx - prev_c[0], 2 * cy - prev_c[1]) if prev_c else (cx, cy)
            out.append(("C", (x1, y1, x2, y2, x, y)))
            prev_c, prev_q, cx, cy = (x2, y2), None, x, y
        elif up == "Q":
            x1, y1, x, y = (next_f() for _ in range(4))
            if rel:
                x1, y1, x, y = x1 + cx, y1 + cy, x + cx, y + cy
            out.append(("Q", (x1, y1, x, y)))
            prev_q, prev_c, cx, cy = (x1, y1), None, x, y
        elif up == "T":
            x, y = next_f(), next_f()
            if rel:
                x, y = x + cx, y + cy
            x1, y1 = (2 * cx - prev_q[0], 2 * cy - prev_q[1]) if prev_q else (cx, cy)
            out.append(("Q", (x1, y1, x, y)))
            prev_q, prev_c, cx, cy = (x1, y1), None, x, y
        elif up == "A":
            rx, ry, rot = next_f(), next_f(), next_f()
            laf, swf = next_flag(), next_flag()
            x, y = next_f(), next_f()
            if rel:
                x, y = x + cx, y + cy
            for cub in _arc_to_cubics(cx, cy, rx, ry, rot, laf, swf, x, y):
                out.append(("C", cub))
            cx, cy, prev_c, prev_q = x, y, None, None
        else:
            break
    return out


def transform_and_serialize(cmds: list[tuple[str, tuple[float, ...]]], mat: Affine, close_fill: bool) -> str:
    """Apply affine transform to parsed commands and emit compact canonical SVG path `d`."""
    parts: list[str] = []
    open_fig = False
    for op, args in cmds:
        if op == "M":
            if close_fill and open_fig:
                parts.append("Z")
            x, y = mat.pt(args[0], args[1])
            parts.append(f"M{fmt_n(x)} {fmt_n(y)}")
            open_fig = True
        elif op == "L":
            x, y = mat.pt(args[0], args[1])
            parts.append(f"L{fmt_n(x)} {fmt_n(y)}")
        elif op == "C":
            p1, p2, p3 = mat.pt(args[0], args[1]), mat.pt(args[2], args[3]), mat.pt(args[4], args[5])
            parts.append(f"C{fmt_n(p1[0])} {fmt_n(p1[1])} {fmt_n(p2[0])} {fmt_n(p2[1])} {fmt_n(p3[0])} {fmt_n(p3[1])}")
        elif op == "Q":
            p1, p2 = mat.pt(args[0], args[1]), mat.pt(args[2], args[3])
            parts.append(f"Q{fmt_n(p1[0])} {fmt_n(p1[1])} {fmt_n(p2[0])} {fmt_n(p2[1])}")
        elif op == "Z" and open_fig:
            parts.append("Z")
            open_fig = False
    if close_fill and open_fig:
        parts.append("Z")
    return "".join(parts)


def rect_to_d(x: float, y: float, w: float, h: float, rx: float = 0.0, ry: float = 0.0) -> str:
    rx = min(rx, w * 0.5)
    ry = min(ry if ry > 0 else rx, h * 0.5)
    if rx <= 1e-6 or ry <= 1e-6:
        return f"M{fmt_n(x)} {fmt_n(y)}H{fmt_n(x+w)}V{fmt_n(y+h)}H{fmt_n(x)}Z"
    return (
        f"M{fmt_n(x+rx)} {fmt_n(y)}H{fmt_n(x+w-rx)}A{fmt_n(rx)} {fmt_n(ry)} 0 0 1 {fmt_n(x+w)} {fmt_n(y+ry)}"
        f"V{fmt_n(y+h-ry)}A{fmt_n(rx)} {fmt_n(ry)} 0 0 1 {fmt_n(x+w-rx)} {fmt_n(y+h)}"
        f"H{fmt_n(x+rx)}A{fmt_n(rx)} {fmt_n(ry)} 0 0 1 {fmt_n(x)} {fmt_n(y+h-ry)}"
        f"V{fmt_n(y+ry)}A{fmt_n(rx)} {fmt_n(ry)} 0 0 1 {fmt_n(x+rx)} {fmt_n(y)}Z"
    )


def ellipse_to_d(cx: float, cy: float, rx: float, ry: float) -> str:
    return (
        f"M{fmt_n(cx-rx)} {fmt_n(cy)}A{fmt_n(rx)} {fmt_n(ry)} 0 1 0 {fmt_n(cx+rx)} {fmt_n(cy)}"
        f"A{fmt_n(rx)} {fmt_n(ry)} 0 1 0 {fmt_n(cx-rx)} {fmt_n(cy)}Z"
    )
