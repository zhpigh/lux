#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Deterministic Verbatim Design-Draft SVG Extractor & Optical Size Equalizer.

Parses the 8 official `<app>-design.html` design drafts, extracts verbatim SVGs
(UI icons, 8 Spirit brands, 53 OFFICIAL_BRAND_SVGS, 14 OFFICIAL_CHANNEL_SVGS,
GitHub/X, plus 43 audited vector flags), normalizes every hierarchy tier for
optical size/weight equality, and writes `tokens/icons-manifest.json`.
"""

from __future__ import annotations

import argparse
import json
import math
import pathlib
import sys
from typing import Any

TOOLS_DIR = pathlib.Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from design_icon_sources import EXTRA_THIRD_PARTY_SVGS, LUCIDE_FALLBACK_UI, load_all_draft_pools
from flag_geometry import build_flags
from svg_normalize import apply_optical_transform, parse_svg_to_layers, sample_layers_geometry

RTL_MIRROR_UI = frozenset({
    "back", "forward", "chevronLeft", "chevronRight", "sidebarCollapse",
    "send", "reply", "undo", "redo", "externalLink",
})

# (manifest_key, pool_name, pool_key, default_size, apple_symbol, tier, keyline_target)
# keyline_target is target max(w, h) for stroke icons (or None to preserve raw 24x24 layout).
UI_RECIPES: list[tuple[str, str, str, float, str, str, float]] = [
    # Brand-in-UI mark
    ("lux", "lux.LOGOS", "lux", 24.0, "", "brandUi", 18.5),
    # Tier A: Main Left Sidebar Nav & Mobile Tab Bar (uniform strokeWidth = 1.40)
    ("home", "flx.navIcon", "home", 19.0, "house", "mainNav", 17.2),
    ("globe", "flx.navIcon", "proxy", 19.0, "globe", "mainNav", 16.6),
    ("mesh", "flx.navIcon", "mesh", 19.0, "network", "mainNav", 17.2),
    ("feedback", "flx.navIcon", "feedback", 19.0, "square.and.pencil", "mainNav", 15.6),
    ("settings", "flx.navIcon", "_default", 19.0, "gearshape", "mainNav", 16.6),
    ("sidebarCollapse", "flx.fn", "sidebar", 18.0, "sidebar.left", "mainNav", 15.6),
    ("chat", "jvs.navIcon", "chat", 19.0, "bubble.left", "mainNav", 17.0),
    ("brief", "jvs.navIcon", "brief", 19.0, "doc.text", "mainNav", 15.4),
    ("spaces", "jvs.navIcon", "spaces", 19.0, "square.grid.2x2", "mainNav", 15.4),
    ("skills", "jvs.navIcon", "skills", 19.0, "bolt", "mainNav", 17.2),
    ("memory", "jvs.navIcon", "memory", 19.0, "lightbulb", "mainNav", 17.2),
    ("devices", "mgo.navIcon", "devices", 19.0, "laptopcomputer.and.iphone", "mainNav", 17.4),
    ("spatial", "mgo.navIcon", "spatial", 19.0, "rectangle.grid.2x2", "mainNav", 17.0),
    ("shares", "mgo.navIcon", "shares", 19.0, "folder.badge.person.crop", "mainNav", 17.2),
    ("ioe", "mgo.navIcon", "ioe", 19.0, "homekit", "mainNav", 17.2),
    ("inbox", "emo.ico", "inbox", 18.0, "tray", "mainNav", 16.6),
    ("contacts", "emo.ico", "people", 18.0, "person.2", "mainNav", 17.2),
    ("translate", "ori.navIcon", "translate", 18.0, "character.book.closed", "mainNav", 17.2),
    ("layers", "sen.svgIcon", "layers", 18.0, "square.3.layers.3d", "mainNav", 17.0),
    ("clock", "lux.ICO", "clock", 18.0, "clock", "mainNav", 16.6),
    ("radar", "mgo.actIcon", "airdrop", 18.0, "dot.radiowaves.left.and.right", "mainNav", 16.8),
    ("browser", "sen.svgIcon", "browse", 18.0, "globe", "mainNav", 16.6),
    # Tier B: Settings 7-Item Sidebar (uniform strokeWidth = 1.45)
    ("settingsGeneral", "flx.settingsTabIcon", "general", 16.0, "slider.horizontal.3", "settingsNav", 16.5),
    ("settingsAi", "flx.settingsTabIcon", "ai", 16.0, "sparkles", "settingsNav", 17.2),
    ("settingsMcp", "flx.settingsTabIcon", "rules", 16.0, "point.3.connected.trianglepath.dotted", "settingsNav", 16.8),
    ("shield", "flx.settingsTabIcon", "permissions", 16.0, "shield", "settingsNav", 16.6),
    ("settingsLogs", "flx.settingsTabIcon", "logs", 16.0, "text.alignleft", "settingsNav", 16.2),
    ("settingsAdvanced", "flx.settingsTabIcon", "advanced", 16.0, "chevron.left.forwardslash.chevron.right", "settingsNav", 17.8),
    ("settingsAbout", "flx.settingsTabIcon", "_default", 16.0, "info.circle", "settingsNav", 16.6),
    # Tier C: Bottom 3-State Theme Bar (uniform strokeWidth = 1.50)
    ("themeSystem", "flx.themeModeIconSvg", "_default", 17.5, "desktopcomputer", "themeBar", 17.0),
    ("themeLight", "flx.themeModeIconSvg", "light", 17.5, "sun.max", "themeBar", 17.2),
    ("themeDark", "flx.themeModeIconSvg", "dark", 17.5, "moon", "themeBar", 16.0),
    # Core controls & chevrons (uiAction)
    ("chevronRight", "flx.svgActIcon", "chevRight", 14.0, "chevron.right", "uiChevron", 13.0),
    ("chevronLeft", "jvs.ico", "chevLeft", 14.0, "chevron.left", "uiChevron", 13.0),
    ("chevronUp", "mgo.actIcon", "chevUp", 14.0, "chevron.up", "uiChevron", 13.0),
    ("chevronDown", "flx.svgActIcon", "chevDown", 14.0, "chevron.down", "uiChevron", 13.0),
    ("back", "neo.I", "back", 15.0, "chevron.left", "uiChevron", 13.0),
    ("forward", "flx.svgActIcon", "chevRight", 15.0, "chevron.right", "uiChevron", 13.0),
    ("check", "mgo.actIcon", "check", 14.0, "checkmark", "uiAction", 15.6),
    ("search", "jvs.ico", "search", 16.0, "magnifyingglass", "uiAction", 16.8),
    ("plus", "flx.svgActIcon", "plus", 16.0, "plus", "uiAction", 15.4),
    ("more", "flx.svgActIcon", "_default", 16.0, "ellipsis", "uiAction", 16.5),
    ("close", "sen.svgIcon", "close", 16.0, "xmark", "uiAction", 14.5),
    ("copy", "jvs.ico", "copy", 16.0, "doc.on.doc", "uiAction", 16.8),
    ("edit", "flx.svgActIcon", "edit", 16.0, "pencil", "uiAction", 16.8),
    ("trash", "mgo.actIcon", "trash", 16.0, "trash", "uiAction", 16.8),
    ("refresh", "flx.svgActIcon", "refresh", 16.0, "arrow.clockwise", "uiAction", 16.8),
    ("download", "mgo.actIcon", "download", 16.0, "arrow.down.to.line", "uiAction", 16.8),
    ("upload", "mgo.actIcon", "upload", 16.0, "arrow.up.to.line", "uiAction", 16.8),
    ("import", "flx.svgActIcon", "fallbackPin", 16.0, "square.and.arrow.down", "uiAction", 16.6),
    ("export", "neo.I", "share", 16.0, "square.and.arrow.up", "uiAction", 16.8),
    ("eye", "jvs.CAP_ICON_META", "视觉", 16.0, "eye", "uiAction", 17.4),
    ("eyeOff", "mgo.actIcon", "eyeOff", 16.0, "eye.slash", "uiAction", 17.2),
    ("mic", "ori.navIcon", "voice", 18.0, "mic", "uiAction", 16.8),
    ("micOff", "ori.ico", "micOff", 18.0, "mic.slash", "uiAction", 16.8),
    ("video", "jvs.CAP_ICON_META", "视频", 18.0, "video", "uiAction", 17.4),
    ("camera", "mgo.actIcon", "camera", 18.0, "camera", "uiAction", 17.2),
    ("keyboard", "ori.navIcon", "typing", 18.0, "keyboard", "uiAction", 17.4),
    ("terminal", "sen.svgIcon", "terminal", 18.0, "terminal", "uiAction", 17.0),
    ("laptop", "flx.deviceTypeIconSvg", "laptop", 18.0, "laptopcomputer", "uiAction", 17.4),
    ("desktop", "flx.deviceTypeIconSvg", "desktop", 18.0, "desktopcomputer", "uiAction", 17.2),
    ("phone", "flx.deviceTypeIconSvg", "phone", 18.0, "iphone", "uiAction", 16.8),
    ("tablet", "flx.deviceTypeIconSvg", "tablet", 18.0, "ipad", "uiAction", 16.8),
    ("server", "sen.svgIcon", "server", 18.0, "server.rack", "uiAction", 17.0),
    ("usb", "lucide", "usb", 18.0, "cable.connector", "uiAction", 16.8),
    ("wifi", "lux.ICO", "wifi", 18.0, "wifi", "uiAction", 17.2),
    ("bluetooth", "lucide", "bluetooth", 18.0, "wave.3.right", "uiAction", 16.8),
    ("history", "jvs.ico", "history", 16.0, "clock.arrow.circlepath", "uiAction", 16.6),
    ("user", "emo.ico", "user", 18.0, "person", "uiAction", 16.6),
    ("aiSpark", "jvs.settingsTabIcon", "ai", 16.0, "sparkles", "uiAction", 17.0),
    ("alertTriangle", "emo.ico", "warn", 16.0, "exclamationmark.triangle", "uiAction", 16.8),
    ("infoCircle", "flx.settingsTabIcon", "_default", 16.0, "info.circle", "uiAction", 16.6),
    ("checkCircle", "lucide", "checkCircle", 16.0, "checkmark.circle", "uiAction", 16.6),
    ("shieldCheck", "emo.ico", "approvals", 16.0, "checkmark.shield", "uiAction", 16.8),
    ("lock", "mgo.actIcon", "lock", 16.0, "lock", "uiAction", 16.8),
    ("unlock", "mgo.actIcon", "unlock", 16.0, "lock.open", "uiAction", 16.8),
    ("star", "sen.svgIcon", "star", 16.0, "star", "uiAction", 17.2),
    ("bookmark", "lucide", "bookmark", 16.0, "bookmark", "uiAction", 16.8),
    ("filter", "lucide", "filter", 16.0, "line.3.horizontal.decrease", "uiAction", 16.8),
    ("sort", "lucide", "sort", 16.0, "arrow.up.arrow.down", "uiAction", 16.8),
    ("sliders", "flx.settingsTabIcon", "general", 16.0, "slider.horizontal.3", "uiAction", 16.5),
    ("send", "neo.I", "sendJvs", 16.0, "paperplane", "uiAction", 16.8),
    ("reply", "lucide", "reply", 16.0, "arrowshape.turn.up.left", "uiAction", 16.8),
    ("undo", "jvs.ico", "undo", 16.0, "arrow.uturn.backward", "uiAction", 16.8),
    ("redo", "mgo.actIcon", "forward", 16.0, "arrow.uturn.forward", "uiAction", 16.8),
    ("externalLink", "mgo.actIcon", "externalLink", 16.0, "arrow.up.right.square", "uiAction", 16.6),
    ("link", "mgo.actIcon", "link", 16.0, "link", "uiAction", 16.8),
    ("qrCode", "mgo.actIcon", "qr", 16.0, "qrcode", "uiAction", 16.6),
    ("qrScan", "flx.svgActIcon", "qrScan", 16.0, "qrcode.viewfinder", "uiAction", 16.8),
    ("scan", "ori.ico", "scan", 16.0, "viewfinder", "uiAction", 16.8),
    ("pause", "sen.svgIcon", "pause", 16.0, "pause", "uiAction", 15.6),
    ("play", "sen.svgIcon", "play", 16.0, "play", "uiAction", 15.0),
    ("stop", "mgo.actIcon", "stop", 16.0, "stop", "uiAction", 15.2),
    ("bolt", "jvs.ico", "bolt", 16.0, "bolt", "uiAction", 17.0),
    ("bell", "mgo.actIcon", "notif", 16.0, "bell", "uiAction", 16.8),
    ("folder", "mgo.actIcon", "folder", 16.0, "folder", "uiAction", 17.0),
    ("file", "mgo.actIcon", "file", 16.0, "doc", "uiAction", 16.8),
    ("code", "sen.svgIcon", "code", 16.0, "chevron.left.forwardslash.chevron.right", "uiAction", 17.2),
    ("image", "flx.svgActIcon", "image", 16.0, "photo", "uiAction", 16.8),
    ("brain", "jvs.CAP_ICON_META", "推理", 16.0, "brain", "uiAction", 17.0),
    ("message", "jvs.navIcon", "chat", 16.0, "message", "uiAction", 16.8),
    ("splitPane", "sen.svgIcon", "split", 16.0, "rectangle.split.2x1", "uiAction", 16.8),
    ("devtools", "lucide", "devtools", 16.0, "wrench", "uiAction", 16.8),
    ("pin", "ori.ico", "pin", 16.0, "pin", "uiAction", 16.8),
    ("collapse", "mgo.actIcon", "exitFullscreen", 16.0, "arrow.down.right.and.arrow.up.left", "uiAction", 16.6),
    ("expand", "mgo.actIcon", "expand", 16.0, "arrow.up.left.and.arrow.down.right", "uiAction", 16.6),
    ("dragHandle", "sen.svgIcon", "grip", 16.0, "line.3.horizontal", "uiAction", 13.0),
    ("volume", "mgo.actIcon", "vol", 16.0, "speaker.wave.2", "uiAction", 17.2),
    ("minus", "mgo.actIcon", "minimize", 16.0, "minus", "uiAction", 15.0),
    ("arrowUp", "emo.ico", "arrowUp", 16.0, "arrow.up", "uiAction", 15.8),
    ("arrowDown", "flx.inline", "scrollDown", 16.0, "arrow.down", "uiAction", 15.8),
    ("sparkles", "flx.settingsTabIcon", "ai", 16.0, "sparkles", "uiAction", 17.2),
    ("watch", "mgo.actIcon", "watch", 18.0, "applewatch", "uiAction", 16.8),
    ("tv", "mgo.actIcon", "tv", 18.0, "tv", "uiAction", 17.4),
]

TIER_STROKE_WIDTH: dict[str, float] = {
    "mainNav": 1.40,
    "settingsNav": 1.45,
    "themeBar": 1.50,
    "uiAction": 1.50,
    "uiChevron": 1.55,
}


def _normalize_stroke_icon(layers: list[dict[str, Any]], tier: str, target_span: float) -> list[dict[str, Any]]:
    m = sample_layers_geometry(layers)
    cur_span = max(m["w"], m["h"])
    sw = TIER_STROKE_WIDTH.get(tier)
    if tier == "brandUi":
        return apply_optical_transform(layers, target_span / max(cur_span, 1e-4), (12.0, 12.0), (24.0, 24.0))
    scale = target_span / max(cur_span, 1e-4)
    return apply_optical_transform(layers, scale, (12.0, 12.0), (24.0, 24.0), lock_stroke_width=sw)


def _normalize_filled_brand(layers: list[dict[str, Any]], target_d_opt: float = 15.6) -> list[dict[str, Any]]:
    m = sample_layers_geometry(layers)
    scale = target_d_opt / max(m["d_opt"], 1e-4)
    max_span = max(m["w"], m["h"]) * scale
    if max_span < 14.6:
        scale *= 14.6 / max(max_span, 1e-4)
    elif max_span > 20.6:
        scale *= 20.6 / max(max_span, 1e-4)
    return apply_optical_transform(layers, scale, (12.0, 12.0), (24.0, 24.0), use_centroid_blend=0.12)


def _normalize_spirit_brand(layers: list[dict[str, Any]], is_tray: bool) -> list[dict[str, Any]]:
    m = sample_layers_geometry(layers)
    d_eff = math.sqrt(m["w"] * m["h"]) * (m["fill_ratio"] ** 0.18)
    target_d = 348.0 if is_tray else 266.0
    lo_span, hi_span = (370.0, 452.0) if is_tray else (284.0, 352.0)
    scale = target_d / max(d_eff, 1e-4)
    max_span = max(m["w"], m["h"]) * scale
    if max_span < lo_span:
        scale *= lo_span / max(max_span, 1e-4)
    elif max_span > hi_span:
        scale *= hi_span / max(max_span, 1e-4)
    return apply_optical_transform(layers, scale, (256.0, 256.0), (512.0, 512.0), use_centroid_blend=0.12)


def build_manifest(repo_root: pathlib.Path) -> tuple[dict[str, Any], dict[str, str]]:
    existing = json.loads((repo_root / "tokens" / "icons-manifest.json").read_text(encoding="utf-8"))
    data = load_all_draft_pools(repo_root)
    pools, obs, ocs = data["pools"], data["official_brands"], data["official_channels"]
    raw_svgs: dict[str, str] = {}

    # 1. Tier E: 8 Spirit Brands (equalized in 0 0 512 512 directly from verbatim lux-design.html LOGOS)
    brands_out: dict[str, Any] = {}
    for bk, bv in existing["brands"].items():
        raw_mark = pools["lux.LOGOS"][bk]
        raw_svgs[f"{bk}.markMono"] = raw_mark
        src_layers = parse_svg_to_layers(raw_mark, (0, 0, 512, 512))
        mark_paths = _normalize_spirit_brand(src_layers, is_tray=False)
        tray_paths = _normalize_spirit_brand(src_layers, is_tray=True)
        brands_out[bk] = {
            "name": bv["name"],
            "spirit": bv["spirit"],
            "source": f"design:lux-design.html#LOGOS.{bk}",
            "markMono": {"viewBox": "0 0 512 512", "paths": mark_paths, "mirrorInRtl": False},
            "trayMono": {"viewBox": "0 0 512 512", "paths": tray_paths, "mirrorInRtl": False},
            "mirrorInRtl": False,
        }

    # 2. Tiers A/B/C + UI utility icons (115 icons)
    ui_out: dict[str, Any] = {}
    for key, pool_name, pool_key, def_sz, apple_sym, tier, target_span in UI_RECIPES:
        if pool_name == "lucide":
            source, svg_str = LUCIDE_FALLBACK_UI[pool_key]
        else:
            svg_str = pools[pool_name][pool_key]
            app = pool_name.split(".")[0]
            fn = pool_name.split(".")[1]
            label_key = "settings" if (fn == "navIcon" and pool_key == "_default") else ("about" if pool_key == "_default" and fn == "settingsTabIcon" else ("system" if pool_key == "_default" and fn == "themeModeIconSvg" else ("more" if pool_key == "_default" else pool_key)))
            source = f"design:{app}-design.html#{fn}.{label_key}"
        raw_svgs[key] = svg_str
        layers = parse_svg_to_layers(svg_str, (0, 0, 24, 24))
        norm = _normalize_stroke_icon(layers, tier, target_span)
        sw_val = next((p["strokeWidth"] for p in norm if p["mode"] == "stroke"), 1.5)
        ui_out[key] = {
            "viewBox": "0 0 24 24",
            "defaultSize": def_sz,
            "strokeWidth": sw_val,
            "appleSymbol": apple_sym,
            "mirrorInRtl": key in RTL_MIRROR_UI,
            "opticalTier": tier,
            "source": source,
            "paths": norm,
        }

    # 3. Tier D: Third-Party Monochrome Filled Brands (all 53 OFFICIAL_BRAND_SVGS + 14 channels + github + x + 8 legacy)
    tp_out: dict[str, Any] = {}

    def add_tp(key: str, svg_str: str, source: str) -> None:
        raw_svgs[f"thirdParty.{key}"] = svg_str
        layers = parse_svg_to_layers(svg_str, (0, 0, 24, 24))
        norm = _normalize_filled_brand(layers, target_d_opt=15.6)
        tp_out[key] = {
            "viewBox": "0 0 24 24",
            "defaultSize": 18.0,
            "mirrorInRtl": False,
            "opticalTier": "thirdParty",
            "source": source,
            "paths": norm,
        }

    # Preserve original 31 order first, then append remaining 46 official icons deterministically
    channel_alias = {"mail": "email"}
    ordered_keys = list(existing["thirdParty"].keys())
    for k in sorted(obs.keys()):
        if k not in ordered_keys:
            ordered_keys.append(k)
    for k in ("imessage", "line", "matrix", "xhs"):
        if k not in ordered_keys:
            ordered_keys.append(k)

    for k in ordered_keys:
        if k in obs:
            add_tp(k, obs[k], f"design:jvs-design.html#OFFICIAL_BRAND_SVGS.{k}")
        elif k in ocs or channel_alias.get(k) in ocs:
            ck = channel_alias.get(k, k)
            entry = ocs[ck]
            svg = f'<svg viewBox="{entry["vb"]}" xmlns="http://www.w3.org/2000/svg">{entry["inner"]}</svg>'
            add_tp(k, svg, f"design:emo-design.html#OFFICIAL_CHANNEL_SVGS.{ck}")
        elif k == "github":
            add_tp(k, pools["sen.svgIcon"]["github"], "design:sen-design.html#svgIcon.github")
        elif k == "x":
            add_tp(k, pools["sen.svgIcon"]["xlogo"], "design:sen-design.html#svgIcon.xlogo")
        elif k in EXTRA_THIRD_PARTY_SVGS:
            src, svg = EXTRA_THIRD_PARTY_SVGS[k]
            add_tp(k, svg, src)
        else:
            raise KeyError(f"Unmapped thirdParty icon key: {k}")

    # 4. Country Flags (43 multi-color vector flags)
    flags_out = build_flags(repo_root / "tokens" / "icons-manifest.json")

    manifest = {
        "version": "2.0.0",
        "brandViewBox": "0 0 512 512",
        "uiViewBox": "0 0 24 24",
        "thirdPartyViewBox": "0 0 24 24",
        "flagViewBox": "0 0 24 16",
        "brands": brands_out,
        "ui": ui_out,
        "thirdParty": tp_out,
        "flags": flags_out,
    }
    return manifest, raw_svgs


def write_compact_manifest(path: pathlib.Path, manifest: dict[str, Any]) -> None:
    """Write icons-manifest.json with 1 icon per line to stay strictly <= 400 lines."""
    lines = [
        "{",
        f'  "version": {json.dumps(manifest["version"])},',
        f'  "brandViewBox": {json.dumps(manifest["brandViewBox"])},',
        f'  "uiViewBox": {json.dumps(manifest["uiViewBox"])},',
        f'  "thirdPartyViewBox": {json.dumps(manifest["thirdPartyViewBox"])},',
        f'  "flagViewBox": {json.dumps(manifest["flagViewBox"])},',
    ]
    sections = ("brands", "ui", "thirdParty", "flags")
    for s_idx, sec in enumerate(sections):
        lines.append(f'  "{sec}": {{')
        items = list(manifest[sec].items())
        for i, (k, v) in enumerate(items):
            comma = "," if i + 1 < len(items) else ""
            lines.append(f'    {json.dumps(k)}: {json.dumps(v, ensure_ascii=False, separators=(", ", ": "))}{comma}')
        s_comma = "," if s_idx + 1 < len(sections) else ""
        lines.append(f"  }}{s_comma}")
    lines.append("}")
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Extract verbatim design-draft SVGs into tokens/icons-manifest.json")
    parser.add_argument("--raw-out", type=pathlib.Path, default=None, help="Optional JSON path to dump raw design SVGs")
    args = parser.parse_args(argv)
    manifest, raw_svgs = build_manifest(REPO_ROOT)
    out_path = REPO_ROOT / "tokens" / "icons-manifest.json"
    write_compact_manifest(out_path, manifest)
    if args.raw_out:
        args.raw_out.parent.mkdir(parents=True, exist_ok=True)
        args.raw_out.write_text(json.dumps(raw_svgs, ensure_ascii=False), encoding="utf-8")
    total = len(manifest["brands"]) * 2 + len(manifest["ui"]) + len(manifest["thirdParty"]) + len(manifest["flags"])
    line_cnt = len(out_path.read_text(encoding="utf-8").splitlines())
    print(f"[extract_design_icons] wrote {out_path.relative_to(REPO_ROOT)} ({total} icons, {line_cnt} lines)")
    print(f"  brands={len(manifest['brands'])*2} ui={len(manifest['ui'])} thirdParty={len(manifest['thirdParty'])} flags={len(manifest['flags'])}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
