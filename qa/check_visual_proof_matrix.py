#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Gate 6 (v2 Readiness): Showcase 2x Retina Visual Proof Matrix Validator.

Validates the required 2x Showcase screenshots under qa/visual-proofs/:
  - Wave 1 (60 PNGs): 10 (OS x Device) targets x 6 required visual states
  - Wave 2 (42 PNGs, optional --include-wave2): 7 Browser/Watch/TV targets x 6 states
Checks both file existence and genuine PNG IHDR 2x Retina pixel dimensions.
Pure Python 3 standard library, 0 external dependencies.
"""

from __future__ import annotations

import argparse
import json
import struct
import sys
import time
from pathlib import Path
from typing import Any

PNG_SIG = b"\x89PNG\r\n\x1a\n"

REQUIRED_STATES: tuple[str, ...] = (
    "dark-zh",
    "light-zh",
    "dark-en",
    "light-en",
    "dark-ar-rtl",
    "settings-dark",
)

# Target -> (formFactor, min_2x_width_px, min_2x_height_px)
WAVE1_TARGETS: dict[str, tuple[str, int, int]] = {
    "macos-desktop":   ("desktop", 1560, 1080),
    "ipados-tablet":   ("tablet",  1536, 1024),
    "ios-phone":       ("phone",    750, 1334),
    "win11-desktop":   ("desktop", 1560, 1080),
    "android-phone":   ("phone",    720, 1280),
    "android-tablet":  ("tablet",  1536, 1024),
    "harmony-pc":      ("desktop", 1560, 1080),
    "harmony-tablet":  ("tablet",  1536, 1024),
    "harmony-phone":   ("phone",    720, 1280),
    "linux-desktop":   ("desktop", 1560, 1080),
}

WAVE2_TARGETS: dict[str, tuple[str, int, int]] = {
    "web-browser":     ("browser", 1560, 1080),
    "watchos":         ("watch",    320,  320),
    "wearos":          ("watch",    320,  320),
    "harmony-watch":   ("watch",    320,  320),
    "tvos":            ("tv",      1920, 1080),
    "android-tv":      ("tv",      1920, 1080),
    "harmony-tv":      ("tv",      1920, 1080),
}


def read_png_dimensions(path: Path) -> tuple[int, int] | None:
    try:
        header = path.read_bytes()[:24]
    except OSError:
        return None
    if len(header) < 24 or header[:8] != PNG_SIG or header[12:16] != b"IHDR":
        return None
    w, h = struct.unpack(">II", header[16:24])
    return int(w), int(h)


def audit(root: Path, include_wave2: bool = False) -> dict[str, Any]:
    t0 = time.perf_counter()
    root = root.resolve()
    proofs_dir = root / "qa" / "visual-proofs"

    targets = dict(WAVE1_TARGETS)
    if include_wave2:
        targets.update(WAVE2_TARGETS)

    required_total = len(targets) * len(REQUIRED_STATES)
    present_valid = 0
    violations: list[dict[str, Any]] = []

    for target, (form_factor, min_w, min_h) in targets.items():
        for state in REQUIRED_STATES:
            rel_path = f"qa/visual-proofs/{target}/{state}.png"
            fpath = proofs_dir / target / f"{state}.png"
            if not fpath.is_file():
                violations.append({
                    "scope": target,
                    "file": rel_path,
                    "rule": "MISSING_VISUAL_PROOF_PNG",
                    "detail": f"Missing {form_factor} 2x proof ({min_w}x{min_h} min)",
                })
                continue
            dims = read_png_dimensions(fpath)
            if dims is None:
                violations.append({
                    "scope": target,
                    "file": rel_path,
                    "rule": "INVALID_PNG_HEADER",
                    "detail": "File is not a valid PNG with IHDR chunk",
                })
                continue
            w, h = dims
            # Accept either portrait or landscape orientation satisfying both min dimensions
            ok_portrait = w >= min_w and h >= min_h
            ok_landscape = w >= min_h and h >= min_w
            if not (ok_portrait or ok_landscape):
                violations.append({
                    "scope": target,
                    "file": rel_path,
                    "rule": "BELOW_RETINA_2X_RESOLUTION",
                    "detail": f"PNG is {w}x{h}, below {form_factor} 2x minimum {min_w}x{min_h}",
                })
                continue
            present_valid += 1

    elapsed_ms = round((time.perf_counter() - t0) * 1000.0, 2)
    return {
        "gate": "visual_proof_matrix",
        "status": "PASS" if not violations else "FAIL",
        "root": str(root),
        "include_wave2": include_wave2,
        "required_total": required_total,
        "present_valid": present_valid,
        "missing_or_invalid": len(violations),
        "violation_count": len(violations),
        "elapsed_ms": elapsed_ms,
        "violations": violations,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="lux-ui v2 2x visual proof matrix gate")
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument("--include-wave2", action="store_true", help="Also require 42 Wave-2 Browser/Watch/TV PNGs")
    parser.add_argument("--json", action="store_true", help="Print JSON output only")
    args = parser.parse_args(argv)
    report = audit(args.root, include_wave2=args.include_wave2)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(
            f"[visual_proof_matrix] {report['status']} | "
            f"valid={report['present_valid']}/{report['required_total']} "
            f"violations={report['violation_count']} ({report['elapsed_ms']}ms)"
        )
        for v in report["violations"][:12]:
            print(f"  - {v['file']} [{v['rule']}] {v['detail']}")
    return 0 if report["status"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
