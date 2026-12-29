#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""SVG XML-to-layers converter and geometric optical size equalizer.

Zero external dependencies. Dual-licensed under MIT OR Apache-2.0.
"""

from __future__ import annotations

import math
import re
import xml.etree.ElementTree as ET
from typing import Any

from svg_path_math import (
    NUM_RE,
    Affine,
    ellipse_to_d,
    fmt_n,
    parse_path_commands,
    parse_transform,
    rect_to_d,
    transform_and_serialize,
)


def _split_line_around_circles(
    x1: float, y1: float, x2: float, y2: float, holes: list[tuple[float, float, float]]
) -> list[tuple[float, float, float, float]]:
    segs = [(x1, y1, x2, y2)]
    for cx, cy, r in holes:
        nxt: list[tuple[float, float, float, float]] = []
        for ax, ay, bx, by in segs:
            if abs(ay - by) < 1e-4 and abs(ay - cy) < 1e-4 and min(ax, bx) < cx - r and max(ax, bx) > cx + r:
                lo, hi = min(ax, bx), max(ax, bx)
                nxt.extend([(lo, ay, cx - r, ay), (cx + r, ay, hi, ay)])
            elif abs(ax - bx) < 1e-4 and abs(ax - cx) < 1e-4 and min(ay, by) < cy - r and max(ay, by) > cy + r:
                lo, hi = min(ay, by), max(ay, by)
                nxt.extend([(ax, lo, ax, cy - r), (ax, cy + r, ax, hi)])
            else:
                nxt.append((ax, ay, bx, by))
        segs = nxt
    return segs


def _merge_identical_stroke_layers(layers: list[dict[str, Any]]) -> list[dict[str, Any]]:
    merged: list[dict[str, Any]] = []
    for layer in layers:
        if (
            layer["mode"] == "stroke"
            and merged
            and merged[-1]["mode"] == "stroke"
            and merged[-1].get("opacity") == layer.get("opacity")
            and merged[-1].get("strokeWidth") == layer.get("strokeWidth")
            and merged[-1].get("color") == layer.get("color")
        ):
            merged[-1]["d"] = merged[-1]["d"] + layer["d"]
        else:
            merged.append(dict(layer))
    return merged


def parse_svg_to_layers(svg_text: str, target_vb: tuple[float, float, float, float] = (0, 0, 24, 24)) -> list[dict[str, Any]]:
    """Extract visible geometry from an SVG string into normalized path layers."""
    cleaned = re.sub(r'style="[^"]*"', "", svg_text)
    root = ET.fromstring(cleaned)
    vb_parts = [float(x) for x in root.attrib.get("viewBox", "0 0 24 24").split()]
    vx, vy, vw, vh = vb_parts if len(vb_parts) == 4 else (0.0, 0.0, 24.0, 24.0)
    tx, ty, tw, th = target_vb
    bs = min(tw / vw, th / vh)
    base_mat = Affine(bs, 0, 0, bs, tx - vx * bs + (tw - vw * bs) * 0.5, ty - vy * bs + (th - vh * bs) * 0.5)

    circle_holes: list[tuple[float, float, float]] = []
    for el in root.iter():
        if el.tag.split("}")[-1] == "circle" and "var(" in el.attrib.get("fill", ""):
            circle_holes.append((float(el.attrib["cx"]), float(el.attrib["cy"]), float(el.attrib["r"])))

    raw_layers: list[dict[str, Any]] = []
    cutout_paths: list[str] = []

    def walk(node: ET.Element, mat: Affine, inh: dict[str, Any]) -> None:
        tag = node.tag.split("}")[-1]
        if tag in ("defs", "clipPath", "title", "desc", "mask", "style"):
            return
        cur_mat = mat.mul(parse_transform(node.attrib.get("transform")))
        cur = dict(inh)
        for k in ("fill", "stroke", "stroke-width", "opacity", "fill-opacity", "fill-rule", "clip-rule"):
            if k in node.attrib:
                cur[k] = node.attrib[k]
        if tag in ("svg", "g"):
            for child in node:
                walk(child, cur_mat, cur)
            return

        fill_attr, stroke_attr = str(cur.get("fill", "none")).strip(), str(cur.get("stroke", "none")).strip()
        is_var_cutout = "var(" in fill_attr
        if "fill" in node.attrib and fill_attr != "none" and not is_var_cutout and "stroke" not in node.attrib:
            stroke_attr = "none"
        op = float(cur.get("opacity", 1.0)) * float(cur.get("fill-opacity", 1.0))
        sw = float(cur.get("stroke-width", 1.5)) * cur_mat.uniform_scale
        frule = cur.get("fill-rule") or cur.get("clip-rule") or "nonzero"

        d_list: list[str] = []
        if tag == "path" and node.attrib.get("d"):
            d_list = [node.attrib["d"]]
        elif tag == "circle":
            r = float(node.attrib["r"])
            d_list = [ellipse_to_d(float(node.attrib.get("cx", 0)), float(node.attrib.get("cy", 0)), r, r)]
        elif tag == "ellipse":
            d_list = [ellipse_to_d(float(node.attrib.get("cx", 0)), float(node.attrib.get("cy", 0)), float(node.attrib["rx"]), float(node.attrib["ry"]))]
        elif tag == "rect":
            d_list = [rect_to_d(float(node.attrib.get("x", 0)), float(node.attrib.get("y", 0)), float(node.attrib["width"]), float(node.attrib["height"]), float(node.attrib.get("rx", 0)), float(node.attrib.get("ry", 0)))]
        elif tag == "line":
            x1, y1, x2, y2 = (float(node.attrib.get(k, 0)) for k in ("x1", "y1", "x2", "y2"))
            d_list = [f"M{fmt_n(ax)} {fmt_n(ay)}L{fmt_n(bx)} {fmt_n(by)}" for ax, ay, bx, by in _split_line_around_circles(x1, y1, x2, y2, circle_holes)]
        elif tag in ("polyline", "polygon"):
            nums = [float(x) for x in NUM_RE.findall(node.attrib.get("points", ""))]
            if len(nums) >= 4:
                segs = [f"M{fmt_n(nums[0])} {fmt_n(nums[1])}"] + [f"L{fmt_n(nums[i])} {fmt_n(nums[i+1])}" for i in range(2, len(nums) - 1, 2)]
                if tag == "polygon":
                    segs.append("Z")
                d_list = ["".join(segs)]

        for raw_d in d_list:
            cmds = parse_path_commands(raw_d)
            if not cmds:
                continue
            if is_var_cutout and stroke_attr == "none":
                cutout_paths.append(transform_and_serialize(cmds, cur_mat, close_fill=True))
                continue
            if fill_attr != "none" and not is_var_cutout:
                layer: dict[str, Any] = {"d": transform_and_serialize(cmds, cur_mat, close_fill=True), "mode": "fill", "opacity": round(op, 3), "fillRule": frule}
                if fill_attr.startswith("#"):
                    layer["color"] = fill_attr.upper()
                raw_layers.append(layer)
            if stroke_attr != "none":
                raw_layers.append({"d": transform_and_serialize(cmds, cur_mat, close_fill=False), "mode": "stroke", "opacity": round(op, 3), "strokeWidth": round(sw, 2)})

    walk(root, base_mat, {"fill": "none", "stroke": "none", "stroke-width": "1.5", "opacity": "1.0", "fill-opacity": "1.0"})
    if cutout_paths and raw_layers and raw_layers[0]["mode"] == "fill":
        raw_layers[0]["d"] = raw_layers[0]["d"] + "".join(cutout_paths)
        raw_layers[0]["fillRule"] = "evenodd"
    return _merge_identical_stroke_layers(raw_layers)


def _scanline_fill_metrics(polys: list[list[tuple[float, float]]], min_y: float, max_y: float, rows: int = 40) -> tuple[float, float, float]:
    """Exact even-odd scanline area and ink centroid for multi-contour filled shapes."""
    h = max_y - min_y
    if h <= 1e-6 or not polys:
        return (0.0, 0.0, 0.0)
    dy = h / rows
    area = cx_sum = cy_sum = 0.0
    for r in range(rows):
        y = min_y + (r + 0.5) * dy
        xs: list[float] = []
        for poly in polys:
            for i in range(len(poly) - 1):
                x1, y1 = poly[i]
                x2, y2 = poly[i + 1]
                if (y1 <= y < y2) or (y2 <= y < y1):
                    xs.append(x1 + (y - y1) * (x2 - x1) / (y2 - y1))
        xs.sort()
        for i in range(0, len(xs) - 1, 2):
            span = xs[i + 1] - xs[i]
            if span > 0:
                seg_a = span * dy
                area += seg_a
                cx_sum += ((xs[i] + xs[i + 1]) * 0.5) * seg_a
                cy_sum += y * seg_a
    if area <= 1e-6:
        return (0.0, 0.0, 0.0)
    return (area, cx_sum / area, cy_sum / area)


def sample_layers_geometry(layers: list[dict[str, Any]]) -> dict[str, float]:
    """Sample all paths to compute tight ink bbox, true scanline fill ratio, centroid, and D_opt."""
    min_x = min_y = ctrl_min_x = ctrl_min_y = 1e9
    max_x = max_y = ctrl_max_x = ctrl_max_y = -1e9
    fill_polys: list[list[tuple[float, float]]] = []
    stroke_area = sw_cx = sw_cy = sw_w = 0.0
    has_fill = any(p["mode"] == "fill" for p in layers)
    has_stroke = any(p["mode"] == "stroke" for p in layers)

    for layer in layers:
        cmds = parse_path_commands(layer["d"])
        pad = float(layer.get("strokeWidth", 0.0)) * 0.5 if layer["mode"] == "stroke" else 0.0
        subpaths: list[list[tuple[float, float]]] = []
        cur_poly: list[tuple[float, float]] = []
        cx = cy = 0.0
        for op, args in cmds:
            if op == "M":
                if cur_poly:
                    subpaths.append(cur_poly)
                cx, cy = args
                cur_poly = [(cx, cy)]
            elif op == "L":
                cx, cy = args
                cur_poly.append((cx, cy))
            elif op == "C":
                x1, y1, x2, y2, x3, y3 = args
                for px, py in ((x1, y1), (x2, y2), (x3, y3)):
                    ctrl_min_x, ctrl_max_x = min(ctrl_min_x, px), max(ctrl_max_x, px)
                    ctrl_min_y, ctrl_max_y = min(ctrl_min_y, py), max(ctrl_max_y, py)
                for step in range(1, 13):
                    t, u = step / 12.0, 1.0 - step / 12.0
                    cur_poly.append((u**3 * cx + 3 * u**2 * t * x1 + 3 * u * t**2 * x2 + t**3 * x3, u**3 * cy + 3 * u**2 * t * y1 + 3 * u * t**2 * y2 + t**3 * y3))
                cx, cy = x3, y3
            elif op == "Q":
                x1, y1, x2, y2 = args
                for px, py in ((x1, y1), (x2, y2)):
                    ctrl_min_x, ctrl_max_x = min(ctrl_min_x, px), max(ctrl_max_x, px)
                    ctrl_min_y, ctrl_max_y = min(ctrl_min_y, py), max(ctrl_max_y, py)
                for step in range(1, 11):
                    t, u = step / 10.0, 1.0 - step / 10.0
                    cur_poly.append((u**2 * cx + 2 * u * t * x1 + t**2 * x2, u**2 * cy + 2 * u * t * y1 + t**2 * y2))
                cx, cy = x2, y2
            elif op == "Z" and cur_poly:
                cur_poly.append(cur_poly[0])
        if cur_poly:
            subpaths.append(cur_poly)

        for poly in subpaths:
            for px, py in poly:
                min_x, max_x = min(min_x, px - pad), max(max_x, px + pad)
                min_y, max_y = min(min_y, py - pad), max(max_y, py + pad)
                ctrl_min_x, ctrl_max_x = min(ctrl_min_x, px), max(ctrl_max_x, px)
                ctrl_min_y, ctrl_max_y = min(ctrl_min_y, py), max(ctrl_max_y, py)
            if layer["mode"] == "fill" and len(poly) >= 3:
                fill_polys.append(poly)
            else:
                sw = float(layer.get("strokeWidth", 1.45))
                for i in range(len(poly) - 1):
                    dl = math.hypot(poly[i + 1][0] - poly[i][0], poly[i + 1][1] - poly[i][1])
                    stroke_area += dl * sw
                    sw_cx += (poly[i][0] + poly[i + 1][0]) * 0.5 * dl
                    sw_cy += (poly[i][1] + poly[i + 1][1]) * 0.5 * dl
                    sw_w += dl

    w, h = max(1e-4, max_x - min_x), max(1e-4, max_y - min_y)
    bbox_cx, bbox_cy = (min_x + max_x) * 0.5, (min_y + max_y) * 0.5
    f_area, f_cx, f_cy = _scanline_fill_metrics(fill_polys, min_y, max_y) if fill_polys else (0.0, bbox_cx, bbox_cy)
    total_area = f_area + stroke_area
    if has_fill and not has_stroke and f_area > 1e-6:
        cent_x, cent_y = f_cx, f_cy
    elif sw_w > 1e-6:
        cent_x, cent_y = sw_cx / sw_w, sw_cy / sw_w
    else:
        cent_x, cent_y = bbox_cx, bbox_cy
    fill_ratio = max(0.08, min(1.0, total_area / max(w * h, 1e-4)))
    d_opt = math.sqrt(w * h) * (fill_ratio ** 0.18) if (has_fill and not has_stroke) else math.sqrt(w * h)
    return {
        "min_x": min_x, "min_y": min_y, "max_x": max_x, "max_y": max_y,
        "ctrl_min_x": ctrl_min_x, "ctrl_min_y": ctrl_min_y, "ctrl_max_x": ctrl_max_x, "ctrl_max_y": ctrl_max_y,
        "w": w, "h": h, "bbox_cx": bbox_cx, "bbox_cy": bbox_cy, "cent_x": cent_x, "cent_y": cent_y,
        "ink_area": total_area, "fill_ratio": fill_ratio, "d_opt": d_opt,
    }


def apply_optical_transform(
    layers: list[dict[str, Any]],
    scale: float,
    target_center: tuple[float, float],
    bounds: tuple[float, float] = (24.0, 24.0),
    lock_stroke_width: float | None = None,
    use_centroid_blend: float = 0.0,
) -> list[dict[str, Any]]:
    """Scale & center layers around target_center, clamping control points safely inside bounds."""
    m = sample_layers_geometry(layers)
    src_cx = m["bbox_cx"] * (1.0 - use_centroid_blend) + m["cent_x"] * use_centroid_blend
    src_cy = m["bbox_cy"] * (1.0 - use_centroid_blend) + m["cent_y"] * use_centroid_blend
    bw, bh = bounds
    margin = 0.18 if bw <= 32.0 else 6.0
    half_x = max(abs(m["ctrl_min_x"] - src_cx), abs(m["ctrl_max_x"] - src_cx), 1e-6)
    half_y = max(abs(m["ctrl_min_y"] - src_cy), abs(m["ctrl_max_y"] - src_cy), 1e-6)
    s = min(scale, (min(target_center[0], bw - target_center[0]) - margin) / half_x, (min(target_center[1], bh - target_center[1]) - margin) / half_y)

    mat = Affine(s, 0, 0, s, target_center[0] - src_cx * s, target_center[1] - src_cy * s)
    out: list[dict[str, Any]] = []
    for layer in layers:
        nl = dict(layer)
        nl["d"] = transform_and_serialize(parse_path_commands(layer["d"]), mat, close_fill=(layer["mode"] == "fill"))
        if nl["mode"] == "stroke":
            nl["strokeWidth"] = round(lock_stroke_width if lock_stroke_width is not None else float(nl.get("strokeWidth", 1.5)) * s, 2)
        out.append(nl)
    return out
