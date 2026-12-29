#!/usr/bin/env python3
"""Zero-dependency 5-platform native token & vector icon code generator.

Reads:
  - tokens/lux-tokens.json
  - tokens/icons-manifest.json
Writes:
  - tokens/generated/apple/LuxTokens.swift
  - tokens/generated/windows/lux_tokens.hpp
  - tokens/generated/android/LuxTokens.kt
  - tokens/generated/harmony/LuxTokens.ets
  - tokens/generated/linux/lux_tokens.h
  - tokens/generated/linux/lux_tokens.css

Usage:
  python3 tools/codegen.py
  python3 tools/codegen.py --check
"""

from __future__ import annotations

import argparse
import pathlib
import sys

SCRIPT_DIR = pathlib.Path(__file__).resolve().parent
if str(SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPT_DIR))

from emit_apple import emit_swift
from emit_linux import emit_linux_css, emit_linux_h
from emit_mobile import emit_arkts, emit_kotlin
from emit_windows import emit_cpp20, emit_icon_cpp20
from token_model import load_bundle

REPO_ROOT = SCRIPT_DIR.parent


def generate_all(root: pathlib.Path = REPO_ROOT) -> dict[pathlib.Path, str]:
    bundle = load_bundle(root)
    gen = root / "tokens" / "generated"
    return {
        gen / "apple" / "LuxTokens.swift": emit_swift(bundle),
        gen / "windows" / "lux_tokens.hpp": emit_cpp20(bundle),
        gen / "windows" / "lux_icon_tokens.hpp": emit_icon_cpp20(bundle),
        gen / "android" / "LuxTokens.kt": emit_kotlin(bundle),
        gen / "harmony" / "LuxTokens.ets": emit_arkts(bundle),
        gen / "linux" / "lux_tokens.h": emit_linux_h(bundle),
        gen / "linux" / "lux_tokens.css": emit_linux_css(bundle),
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Generate 5-platform native Lux-UI tokens & icons.")
    parser.add_argument("--check", action="store_true", help="Verify generated files are up to date without writing.")
    args = parser.parse_args(argv)

    outputs = generate_all(REPO_ROOT)
    drifted: list[pathlib.Path] = []
    for path, content in outputs.items():
        if args.check:
            if not path.exists() or path.read_text(encoding="utf-8") != content:
                drifted.append(path)
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content, encoding="utf-8")
            line_count = content.count("\n")
            rel = path.relative_to(REPO_ROOT)
            print(f"[codegen] wrote {rel} ({line_count} lines, {len(content.encode('utf-8'))} bytes)")

    if args.check:
        if drifted:
            for p in drifted:
                print(f"[codegen] OUT OF DATE: {p.relative_to(REPO_ROOT)}", file=sys.stderr)
            return 1
        print(f"[codegen] OK: all {len(outputs)} generated files match SSOT deterministically.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
