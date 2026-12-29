#!/usr/bin/env python3
"""Zero-dependency 6-runtime native token, vector icon, and i18n code generator.

Reads:
  - tokens/lux-tokens.json
  - tokens/icons-manifest.json
  - tokens/i18n-universal.json
Writes 20 files across 6 runtimes under tokens/generated/:
  - apple/:   LuxTokens.swift, LuxIconCatalog.swift, LuxStrings.swift
  - windows/: lux_tokens.hpp, lux_icon_tokens.hpp, lux_strings.hpp
  - android/: LuxTokens.kt, LuxIconCatalog.kt, LuxStrings.kt
  - harmony/: LuxTokens.ets, LuxIconCatalog.ets, LuxStrings.ets
  - linux/:   lux_tokens.h, lux_tokens.css, lux_icon_tokens.h, lux_strings.h
  - web/:     lux-tokens.css, lux-tokens.ts, lux-icons.ts, lux-strings.ts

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

from emit_android import emit_kotlin_icons, emit_kotlin_strings, emit_kotlin_tokens
from emit_apple import emit_swift_icons, emit_swift_strings, emit_swift_tokens
from emit_harmony import emit_arkts_icons, emit_arkts_strings, emit_arkts_tokens
from emit_linux import emit_linux_css, emit_linux_h, emit_linux_icons_h, emit_linux_strings_h
from emit_web import emit_web_css, emit_web_icons_ts, emit_web_strings_ts, emit_web_tokens_ts
from emit_windows import emit_cpp20_icons, emit_cpp20_strings, emit_cpp20_tokens
from token_model import load_bundle

REPO_ROOT = SCRIPT_DIR.parent


def generate_all(root: pathlib.Path = REPO_ROOT) -> dict[pathlib.Path, str]:
    bundle = load_bundle(root)
    gen = root / "tokens" / "generated"
    return {
        gen / "apple" / "LuxTokens.swift": emit_swift_tokens(bundle),
        gen / "apple" / "LuxIconCatalog.swift": emit_swift_icons(bundle),
        gen / "apple" / "LuxStrings.swift": emit_swift_strings(bundle),
        gen / "windows" / "lux_tokens.hpp": emit_cpp20_tokens(bundle),
        gen / "windows" / "lux_icon_tokens.hpp": emit_cpp20_icons(bundle),
        gen / "windows" / "lux_strings.hpp": emit_cpp20_strings(bundle),
        gen / "android" / "LuxTokens.kt": emit_kotlin_tokens(bundle),
        gen / "android" / "LuxIconCatalog.kt": emit_kotlin_icons(bundle),
        gen / "android" / "LuxStrings.kt": emit_kotlin_strings(bundle),
        gen / "harmony" / "LuxTokens.ets": emit_arkts_tokens(bundle),
        gen / "harmony" / "LuxIconCatalog.ets": emit_arkts_icons(bundle),
        gen / "harmony" / "LuxStrings.ets": emit_arkts_strings(bundle),
        gen / "linux" / "lux_tokens.h": emit_linux_h(bundle),
        gen / "linux" / "lux_tokens.css": emit_linux_css(bundle),
        gen / "linux" / "lux_icon_tokens.h": emit_linux_icons_h(bundle),
        gen / "linux" / "lux_strings.h": emit_linux_strings_h(bundle),
        gen / "web" / "lux-tokens.css": emit_web_css(bundle),
        gen / "web" / "lux-tokens.ts": emit_web_tokens_ts(bundle),
        gen / "web" / "lux-icons.ts": emit_web_icons_ts(bundle),
        gen / "web" / "lux-strings.ts": emit_web_strings_ts(bundle),
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Generate 6-runtime Lux-UI v2.0 tokens, icons, and i18n.")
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
