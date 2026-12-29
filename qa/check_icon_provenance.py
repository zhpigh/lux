#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Hard QA Gate: Icon Provenance, Verbatim Geometry & Optical Size Parity Audit.

Enforces for every icon in `tokens/icons-manifest.json`:
  1. Valid non-empty `source` provenance (`design:`, `lucide:`, `simple-icons:`, `lux:`).
  2. Valid `viewBox`, closed filled contours, `strokeWidth` in [1.0, 2.2] for 24x24 strokes.
  3. Zero banned hand-guessed Wave-0 spiky/boxy SVG residues.
  4. Quantitative same-hierarchy optical size parity (spread <= ±12% of tier median,
     center offset <= 1.2 units in 24x24, uniform effective strokeWidth per stroke tier).
Pure Python 3 standard library, 0 external dependencies.
"""

from __future__ import annotations

import argparse
import json
import math
import statistics
import sys
import time
from pathlib import Path
from typing import Any

QA_DIR = Path(__file__).resolve().parent
REPO_ROOT = QA_DIR.parent
TOOLS_DIR = REPO_ROOT / "tools"
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from svg_normalize import sample_layers_geometry  # noqa: E402

VALID_SOURCE_PREFIXES = ("design:", "lucide:", "simple-icons:", "lux:")
BANNED_WAVE0_SNIPPETS = (
    "M12 5.4a6.6 6.6 0 1 0 0 13.2",   # spiky hand-drawn gear
    "M12 3v2.2M12 18.8V21M3 12h2.2",  # spiky gear ticks
    "M3.5 10.5L12 3.5l8.5 7V19",      # boxy hand-drawn house
)
MAX_OPTICAL_DRIFT_PCT = 12.0
MAX_CENTER_OFFSET_24 = 1.2


def _add_v(violations: list[dict[str, Any]], key: str, rule: str, detail: str) -> None:
    violations.append({"file": "tokens/icons-manifest.json", "scope": key, "rule": rule, "detail": detail})


def _check_icon_basic(key: str, entry: dict[str, Any], is_24: bool, violations: list[dict[str, Any]]) -> None:
    src = entry.get("source", "")
    if not isinstance(src, str) or not src.startswith(VALID_SOURCE_PREFIXES) or "#" not in src:
        _add_v(violations, key, "MISSING_OR_INVALID_PROVENANCE", f"Invalid source={src!r}")
    vb = entry.get("viewBox", "")
    parts = vb.split() if isinstance(vb, str) else []
    if len(parts) != 4:
        _add_v(violations, key, "INVALID_VIEWBOX", f"Invalid viewBox={vb!r}")
    paths = entry.get("paths", [])
    if not isinstance(paths, list) or not paths:
        _add_v(violations, key, "EMPTY_PATHS", "Icon has no SVG paths")
        return
    for idx, p in enumerate(paths):
        d = p.get("d", "")
        if not isinstance(d, str) or not d.strip() or d.strip()[0] not in "Mm":
            _add_v(violations, f"{key}[{idx}]", "INVALID_PATH_DATA", f"Path must start with M/m: {d[:32]!r}")
            continue
        if "var(" in d or "var(" in str(p.get("color", "")):
            _add_v(violations, f"{key}[{idx}]", "UNRESOLVED_CSS_VAR", "CSS var() leaked into manifest")
        for bad in BANNED_WAVE0_SNIPPETS:
            if bad in d:
                _add_v(violations, f"{key}[{idx}]", "BANNED_WAVE0_HANDDRAWN_PATTERN", f"Matched banned snippet {bad!r}")
        if p.get("mode") == "fill" and d.strip()[-1] not in "Zz":
            _add_v(violations, f"{key}[{idx}]", "UNCLOSED_FILL_PATH", "Filled SVG path must end with Z/z")
        if p.get("mode") == "stroke" and is_24:
            sw = float(p.get("strokeWidth", 0.0))
            if not (1.0 <= sw <= 2.2):
                _add_v(violations, f"{key}[{idx}]", "STROKE_WIDTH_OUT_OF_RANGE", f"strokeWidth={sw} outside [1.0, 2.2]")


def _check_tier_parity(
    tier_name: str,
    items: list[tuple[str, list[dict[str, Any]]]],
    center: tuple[float, float],
    scale_to_24: float,
    require_uniform_stroke: bool,
    allow_aspect_clamped: bool,
    violations: list[dict[str, Any]],
) -> dict[str, Any]:
    metrics: list[tuple[str, dict[str, float], float, list[float]]] = []
    stroke_set: set[float] = set()
    for key, paths in items:
        g = sample_layers_geometry(paths)
        d_val = math.sqrt(g["w"] * g["h"]) * (g["fill_ratio"] ** 0.18) if tier_name in ("thirdParty", "brands") else g["d_opt"]
        sws = sorted({round(float(p["strokeWidth"]), 2) for p in paths if p.get("mode") == "stroke"})
        stroke_set.update(sws)
        metrics.append((key, g, d_val, sws))

    if require_uniform_stroke and len(stroke_set) != 1:
        _add_v(violations, tier_name, "NON_UNIFORM_TIER_STROKE_WIDTH", f"Tier {tier_name} has mixed strokeWidths={sorted(stroke_set)}")

    d_values = [m[2] for m in metrics]
    med = statistics.median(d_values) if d_values else 1.0
    max_off_24 = 0.0
    max_drift = 0.0

    for key, g, d_val, _ in metrics:
        off_24 = max(abs(g["bbox_cx"] - center[0]), abs(g["bbox_cy"] - center[1])) * scale_to_24
        max_off_24 = max(max_off_24, off_24)
        if off_24 > MAX_CENTER_OFFSET_24:
            _add_v(violations, f"{tier_name}.{key}", "CENTROID_OFFSET_EXCEEDED", f"offset={off_24:.2f} > {MAX_CENTER_OFFSET_24}")

        drift = abs(d_val - med) / max(med, 1e-6) * 100.0
        span_24 = max(g["w"], g["h"]) * scale_to_24
        aspect = max(g["w"], g["h"]) / max(min(g["w"], g["h"]), 1e-4)
        physically_clamped = allow_aspect_clamped and span_24 >= 20.4 and (aspect >= 1.65 or g["fill_ratio"] <= 0.15)
        if not physically_clamped:
            max_drift = max(max_drift, drift)
            if drift > MAX_OPTICAL_DRIFT_PCT:
                _add_v(
                    violations,
                    f"{tier_name}.{key}",
                    "OPTICAL_SIZE_OUTLIER",
                    f"D_opt={d_val:.2f} vs median {med:.2f} ({drift:.1f}% > {MAX_OPTICAL_DRIFT_PCT}%)",
                )

    return {
        "count": len(items),
        "median_d_opt": round(med, 2),
        "max_drift_pct": round(max_drift, 2),
        "max_offset_24": round(max_off_24, 3),
        "stroke_widths": sorted(stroke_set),
    }


def audit(root: Path) -> dict[str, Any]:
    t0 = time.perf_counter()
    root = root.resolve()
    manifest_path = root / "tokens" / "icons-manifest.json"
    violations: list[dict[str, Any]] = []

    if not manifest_path.is_file():
        _add_v(violations, "manifest", "MISSING_MANIFEST", "tokens/icons-manifest.json not found")
        return {"gate": "icon_provenance", "status": "FAIL", "violation_count": len(violations), "elapsed_ms": 0.0, "violations": violations}

    data = json.loads(manifest_path.read_text(encoding="utf-8"))
    total_icons = 0

    for bk, bv in data.get("brands", {}).items():
        src = bv.get("source", "")
        for variant in ("markMono", "trayMono"):
            total_icons += 1
            entry = dict(bv.get(variant, {}))
            entry.setdefault("source", src)
            _check_icon_basic(f"brands.{bk}.{variant}", entry, is_24=False, violations=violations)

    for uk, uv in data.get("ui", {}).items():
        total_icons += 1
        _check_icon_basic(f"ui.{uk}", uv, is_24=True, violations=violations)

    for tk, tv in data.get("thirdParty", {}).items():
        total_icons += 1
        _check_icon_basic(f"thirdParty.{tk}", tv, is_24=True, violations=violations)

    for fk, fv in data.get("flags", {}).items():
        total_icons += 1
        _check_icon_basic(f"flags.{fk}", fv, is_24=False, violations=violations)

    tiers: dict[str, Any] = {}
    tiers["mainNav"] = _check_tier_parity(
        "mainNav",
        [(k, v["paths"]) for k, v in data["ui"].items() if v.get("opticalTier") == "mainNav"],
        (12.0, 12.0), 1.0, True, False, violations,
    )
    tiers["settingsNav"] = _check_tier_parity(
        "settingsNav",
        [(k, v["paths"]) for k, v in data["ui"].items() if v.get("opticalTier") == "settingsNav"],
        (12.0, 12.0), 1.0, True, False, violations,
    )
    tiers["themeBar"] = _check_tier_parity(
        "themeBar",
        [(k, v["paths"]) for k, v in data["ui"].items() if v.get("opticalTier") == "themeBar"],
        (12.0, 12.0), 1.0, True, False, violations,
    )
    tiers["thirdParty"] = _check_tier_parity(
        "thirdParty",
        [(k, v["paths"]) for k, v in data["thirdParty"].items()],
        (12.0, 12.0), 1.0, False, True, violations,
    )
    tiers["brands"] = _check_tier_parity(
        "brands",
        [(k, v["markMono"]["paths"]) for k, v in data["brands"].items()],
        (256.0, 256.0), 24.0 / 512.0, False, False, violations,
    )

    elapsed_ms = round((time.perf_counter() - t0) * 1000.0, 2)
    return {
        "gate": "icon_provenance",
        "status": "PASS" if not violations else "FAIL",
        "root": str(root),
        "total_icons_checked": total_icons,
        "tiers": tiers,
        "violation_count": len(violations),
        "elapsed_ms": elapsed_ms,
        "violations": violations,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="lux-ui icon provenance & optical parity QA gate")
    parser.add_argument("--root", type=Path, default=REPO_ROOT)
    parser.add_argument("--json", action="store_true", help="Emit JSON report only")
    args = parser.parse_args(argv)
    report = audit(args.root)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(
            f"[icon_provenance] {report['status']} | "
            f"icons={report['total_icons_checked']} violations={report['violation_count']} "
            f"({report['elapsed_ms']}ms)"
        )
        for tname, tinfo in report.get("tiers", {}).items():
            print(
                f"  tier={tname:11s} n={tinfo['count']:2d} med={tinfo['median_d_opt']:6.2f} "
                f"max_drift={tinfo['max_drift_pct']:5.2f}% max_off24={tinfo['max_offset_24']:.3f} sw={tinfo['stroke_widths']}"
            )
        for v in report["violations"][:20]:
            print(f"  - {v['scope']} [{v['rule']}] {v['detail']}")
    return 0 if report["status"] == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
