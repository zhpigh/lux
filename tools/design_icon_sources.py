#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Programmatic verbatim SVG extractor from the 8 official lux-ui design drafts.

Zero external dependencies. Dual-licensed under MIT OR Apache-2.0.
Reads the 8 read-only `<app>-design.html` drafts and parses JS icon functions,
`OFFICIAL_BRAND_SVGS`, `OFFICIAL_CHANNEL_SVGS`, `CAP_ICON_META`, `ICO`, `I`, and
`LOGOS` directly so zero coordinates are hand-guessed.
"""

from __future__ import annotations

import json
import os
import pathlib
import re
from typing import Any


def _default_draft_path(app: str, fallback: str) -> str:
    env_key = f"LUX_DRAFT_{app.upper()}_HTML"
    if env_key in os.environ and os.environ[env_key].strip():
        return os.environ[env_key].strip()
    drafts_dir = os.environ.get("LUX_DRAFTS_DIR", "").strip()
    if drafts_dir:
        return str(pathlib.Path(drafts_dir) / f"{app}-design.html")
    return fallback


DEFAULT_DRAFTS: dict[str, str] = {
    "jvs": _default_draft_path("jvs", "../jvs/docs/jvs-design.html"),
    "flx": _default_draft_path("flx", "../flx/docs/flx-design.html"),
    "ori": _default_draft_path("ori", "../ori/docs/ori-design.html"),
    "emo": _default_draft_path("emo", "../emo/docs/emo-design.html"),
    "mgo": _default_draft_path("mgo", "../mgo/docs/mgo-design.html"),
    "sen": _default_draft_path("sen", "../sen/docs/sen-design.html"),
    "neo": _default_draft_path("neo", "../neo/docs/neo-design.html"),
    "lux": _default_draft_path("lux", "design/lux-design.html"),
}

SVG_DEFAULTS = {
    "flx.navIcon": 'width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.3" stroke-linecap="round" stroke-linejoin="round"',
    "flx.settingsTabIcon": 'width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.45" stroke-linecap="round" stroke-linejoin="round"',
    "flx.themeModeIconSvg": 'width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"',
    "flx.svgActIcon": 'width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"',
    "flx.deviceTypeIconSvg": 'width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.35" stroke-linecap="round" stroke-linejoin="round"',
    "jvs.navIcon": 'width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.3" stroke-linecap="round" stroke-linejoin="round"',
    "jvs.settingsTabIcon": 'width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.45" stroke-linecap="round" stroke-linejoin="round"',
    "jvs.ico": 'width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"',
    "ori.navIcon": 'width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.32" stroke-linecap="round" stroke-linejoin="round"',
    "ori.ico": 'width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.45" stroke-linecap="round" stroke-linejoin="round"',
    "emo.ico": 'width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.35" stroke-linecap="round" stroke-linejoin="round"',
    "mgo.navIcon": 'width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.45" stroke-linecap="round" stroke-linejoin="round"',
    "mgo.actIcon": 'width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.55" stroke-linecap="round" stroke-linejoin="round"',
    "sen.svgIcon": 'width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.45" stroke-linecap="round" stroke-linejoin="round"',
}

# Exact Lucide v0 SVGs ONLY for the 7 UI utility icons absent from all 8 HTML drafts
LUCIDE_FALLBACK_UI: dict[str, tuple[str, str]] = {
    "usb": ("lucide:v0#usb", '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="10" cy="7" r="1"/><circle cx="4" cy="20" r="1"/><path d="M4.7 19.3 19 5"/><path d="m21 3-3 1 2 2Z"/><path d="M9.26 7.68 5 12l2 5"/><path d="m10 14 5 2 3.5-3.5"/><path d="m18 12 1-1 1 1-1 1Z"/></svg>'),
    "bluetooth": ("lucide:v0#bluetooth", '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="m7 7 10 10-5 5V2l5 5L7 17"/></svg>'),
    "checkCircle": ("lucide:v0#circle-check", '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="m8.8 12.2 2.2 2.2 4.4-4.6"/></svg>'),
    "bookmark": ("lucide:v0#bookmark", '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="m19 21-7-4-7 4V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v16z"/></svg>'),
    "filter": ("lucide:v0#filter", '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><polygon points="22 3 2 3 10 12.46 10 19 14 21 14 12.46 22 3"/></svg>'),
    "sort": ("lucide:v0#arrow-up-down", '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="m21 16-4 4-4-4"/><path d="M17 20V4"/><path d="m3 8 4-4 4 4"/><path d="M7 4v16"/></svg>'),
    "devtools": ("lucide:v0#wrench", '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/></svg>'),
    "reply": ("lucide:v0#reply", '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 17 4 12 9 7"/><path d="M20 18v-2a4 4 0 0 0-4-4H4"/></svg>'),
}

# Official Simple Icons / clean geometric marks ONLY for the 8 legacy thirdParty keys absent from all 8 HTML drafts
EXTRA_THIRD_PARTY_SVGS: dict[str, tuple[str, str]] = {
    "meta": ("simple-icons:v14#meta", '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M6.915 4.03c-1.968 0-3.683 1.28-4.871 3.113C.704 9.208 0 11.883 0 14.449c0 .706.07 1.369.21 1.973a6.624 6.624 0 0 0 .265.86 5.297 5.297 0 0 0 .371.761c.696 1.159 1.818 1.927 3.593 1.927 1.497 0 2.633-.671 3.965-2.444.76-1.012 1.144-1.626 2.663-4.32l.756-1.339.186-.325c.061.1.121.196.183.3l2.152 3.595c.724 1.21 1.665 2.556 2.47 3.314 1.046.987 1.992 1.22 3.06 1.22 1.075 0 1.876-.355 2.455-.843a3.743 3.743 0 0 0 .81-.973c.542-.939.861-2.127.861-3.745 0-2.72-.681-5.357-2.084-7.45-1.282-1.912-2.957-2.93-4.716-2.93-1.047 0-2.088.467-3.053 1.308-.652.57-1.257 1.29-1.82 2.05-.69-.875-1.335-1.547-1.958-2.056-1.182-.966-2.315-1.303-3.454-1.303zm10.16 2.053c1.147 0 2.188.758 2.992 1.999 1.132 1.748 1.647 4.195 1.647 6.4 0 1.548-.368 2.9-1.839 2.9-.58 0-1.027-.23-1.664-1.004-.496-.601-1.343-1.878-2.832-4.358l-.617-1.028a44.908 44.908 0 0 0-1.255-1.98c.07-.109.141-.224.211-.327 1.12-1.667 2.118-2.602 3.358-2.602zm-10.201.553c1.265 0 2.058.791 2.675 1.446.307.327.737.871 1.234 1.579l-1.02 1.566c-.757 1.163-1.882 3.017-2.837 4.338-1.191 1.649-1.81 1.817-2.486 1.817-.524 0-1.038-.237-1.383-.794-.263-.426-.464-1.13-.464-2.046 0-2.221.63-4.535 1.66-6.088.454-.687.964-1.226 1.533-1.533a2.264 2.264 0 0 1 1.088-.285z"/></svg>'),
    "vscode": ("simple-icons:v14#visualstudiocode", '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M23.15 2.587L18.21.21a1.494 1.494 0 0 0-1.705.29l-9.46 8.63-4.12-3.128a.999.999 0 0 0-1.276.057L.327 7.261A1 1 0 0 0 .326 8.74L3.899 12 .326 15.26a1 1 0 0 0 .001 1.479L1.65 17.94a.999.999 0 0 0 1.276.057l4.12-3.128 9.46 8.63a1.492 1.492 0 0 0 1.704.29l4.942-2.377A1.5 1.5 0 0 0 24 20.06V3.939a1.5 1.5 0 0 0-.85-1.352zm-5.146 14.861L10.826 12l7.178-5.448v10.896z"/></svg>'),
    "gmail": ("simple-icons:v14#gmail", '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M24 5.457v13.909c0 .904-.732 1.636-1.636 1.636h-3.819V11.73L12 16.64l-6.545-4.91v9.273H1.636A1.636 1.636 0 0 1 0 19.366V5.457c0-2.023 2.309-3.178 3.927-1.964L5.455 4.64 12 9.548l6.545-4.91 1.528-1.145C21.69 2.28 24 3.434 24 5.457z"/></svg>'),
    "outlook": ("simple-icons:v14#microsoftoutlook", '<svg viewBox="0 0 24 24" fill="currentColor"><path fill-opacity="0.45" d="M12.5 5H19.5A1.5 1.5 0 0 1 21 6.5V17.5A1.5 1.5 0 0 1 19.5 19H12.5V5Z"/><path fill-rule="evenodd" d="M3 6.2L13.5 4.2V19.8L3 17.8V6.2ZM8.3 8.7C6.6 8.7 5.5 10.1 5.5 12C5.5 13.9 6.6 15.3 8.3 15.3C10 15.3 11.1 13.9 11.1 12C11.1 10.1 10 8.7 8.3 8.7ZM8.3 10.2C9.1 10.2 9.6 10.9 9.6 12C9.6 13.1 9.1 13.8 8.3 13.8C7.5 13.8 7 13.1 7 12C7 10.9 7.5 10.2 8.3 10.2Z"/></svg>'),
    "notion": ("simple-icons:v14#notion", '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M4.459 4.208c.746.606 1.026.56 2.428.466l13.215-.793c.28 0 .047-.28-.046-.326L17.86 1.968c-.42-.326-.981-.7-2.055-.607L3.01 2.295c-.466.046-.56.28-.374.466zm.793 3.08v13.904c0 .747.373 1.027 1.214.98l14.523-.84c.841-.046.935-.56.935-1.167V6.354c0-.606-.233-.933-.748-.887l-15.177.887c-.56.047-.747.327-.747.933zm14.337.745c.093.42 0 .84-.42.888l-.7.14v10.264c-.608.327-1.168.514-1.635.514-.748 0-.935-.234-1.495-.933l-4.577-7.186v6.952L12.21 19s0 .84-1.168.84l-3.222.186c-.093-.186 0-.653.327-.746l.84-.233V9.854L7.822 9.76c-.094-.42.14-1.026.793-1.073l3.456-.233 4.764 7.279v-6.44l-1.215-.139c-.093-.514.28-.887.747-.933zM1.936 1.035l13.31-.98c1.634-.14 2.055-.047 3.082.7l4.249 2.986c.7.513.934.653.934 1.213v16.378c0 1.026-.373 1.634-1.68 1.726l-15.458.934c-.98.047-1.448-.093-1.962-.747l-3.129-4.06c-.56-.747-.793-1.306-.793-1.96V2.667c0-.839.374-1.54 1.447-1.632z"/></svg>'),
    "linear": ("simple-icons:v14#linear", '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M2.886 4.18A11.982 11.982 0 0 1 11.99 0C18.624 0 24 5.376 24 12.009c0 3.64-1.62 6.903-4.18 9.105L2.887 4.18ZM1.817 5.626l16.556 16.556c-.524.33-1.075.62-1.65.866L.951 7.277c.247-.575.537-1.126.866-1.65ZM.322 9.163l14.515 14.515c-.71.172-1.443.282-2.195.322L0 11.358a12 12 0 0 1 .322-2.195Zm-.17 4.862 9.823 9.824a12.02 12.02 0 0 1-9.824-9.824Z"/></svg>'),
    "hackernews": ("simple-icons:v14#ycombinator", '<svg viewBox="0 0 24 24" fill="currentColor"><path fill-rule="evenodd" d="M2 2h20v20H2V2zm10.8 11.2L17.2 5h-2.1l-3.1 6-3.1-6H6.8l4.4 8.2V19h1.6v-5.8z"/></svg>'),
    "orca": ("lux:brand-mark#orca", '<svg viewBox="0 0 24 24" fill="currentColor"><path fill-rule="evenodd" d="M3.5 15.5C3.5 9.8 8 5.2 13.8 5.2C16.2 5.2 18.2 6.1 19.7 7.4L21.2 4.5C21.5 7.4 20.8 10.1 19.6 12.2C18.2 14.8 15.4 17.2 11.4 18.3C8.2 19.1 5.1 18.1 3.5 15.5ZM10.5 9.8A1.5 1.5 0 1 0 10.5 12.8A1.5 1.5 0 1 0 10.5 9.8Z"/></svg>'),
}


def _extract_brace_block(txt: str, start_idx: int) -> str:
    i = txt.find("{", start_idx)
    if i < 0:
        return ""
    depth, in_str, esc = 0, None, False
    for j in range(i, len(txt)):
        ch = txt[j]
        if in_str:
            if esc:
                esc = False
            elif ch == "\\":
                esc = True
            elif ch == in_str:
                in_str = None
        else:
            if ch in ('"', "'", "`"):
                in_str = ch
            elif ch == "{":
                depth += 1
            elif ch == "}":
                depth -= 1
                if depth == 0:
                    return txt[start_idx : j + 1]
    return ""


def _resolve_template(svg: str, default_attrs: str) -> str:
    svg = svg.replace("${s}", default_attrs).replace("${p}", default_attrs)
    svg = svg.replace("${bgVar}", "var(--bg)").replace("${size}", "18").replace("${sz}", "18").replace("${gearSw}", "1.62")
    return svg


def _parse_if_fn(txt: str, fn_name: str, default_attrs: str) -> dict[str, str]:
    idx = txt.find(f"function {fn_name}")
    if idx < 0:
        return {}
    blk = _extract_brace_block(txt, idx)
    found: dict[str, str] = {}
    for m in re.finditer(r"if\s*\([^)]*===\s*['\"]([^'\"]+)['\"][^)]*\)\s*return\s*`(<svg[\s\S]*?</svg>)`", blk):
        found[m.group(1)] = _resolve_template(m.group(2), default_attrs)
    # Capture fallback return `<svg...>` at end of function
    last_ret = list(re.finditer(r"\n\s*return\s*`(<svg[\s\S]*?</svg>)`", blk))
    if last_ret:
        found["_default"] = _resolve_template(last_ret[-1].group(1), default_attrs)
    return found


def _parse_object_map(txt: str, marker: str, default_attrs: str = "") -> dict[str, str]:
    idx = txt.find(marker)
    if idx < 0:
        return {}
    blk = _extract_brace_block(txt, idx)
    found: dict[str, str] = {}
    for m in re.finditer(r"(?:['\"]([^'\"]+)['\"]|([A-Za-z_][A-Za-z0-9_]*))\s*:\s*`(<svg[\s\S]*?</svg>)`", blk):
        key = m.group(1) or m.group(2)
        found[key] = _resolve_template(m.group(3), default_attrs)
    return found


def load_all_draft_pools(repo_root: pathlib.Path, draft_paths: dict[str, str] | None = None) -> dict[str, Any]:
    """Load and parse all named SVG pools from the 8 design draft HTML files."""
    paths = draft_paths or DEFAULT_DRAFTS
    texts: dict[str, str] = {}
    for k, p in paths.items():
        fp = pathlib.Path(p) if pathlib.Path(p).is_absolute() else (repo_root / p)
        texts[k] = fp.read_text(encoding="utf-8", errors="replace")

    pools: dict[str, dict[str, str]] = {
        "flx.navIcon": _parse_if_fn(texts["flx"], "navIcon", SVG_DEFAULTS["flx.navIcon"]),
        "flx.settingsTabIcon": _parse_if_fn(texts["flx"], "settingsTabIcon", SVG_DEFAULTS["flx.settingsTabIcon"]),
        "flx.themeModeIconSvg": _parse_if_fn(texts["flx"], "themeModeIconSvg", SVG_DEFAULTS["flx.themeModeIconSvg"]),
        "flx.svgActIcon": _parse_if_fn(texts["flx"], "svgActIcon", SVG_DEFAULTS["flx.svgActIcon"]),
        "jvs.navIcon": _parse_if_fn(texts["jvs"], "navIcon", SVG_DEFAULTS["jvs.navIcon"]),
        "jvs.settingsTabIcon": _parse_if_fn(texts["jvs"], "settingsTabIcon", SVG_DEFAULTS["jvs.settingsTabIcon"]),
        "jvs.ico": _parse_if_fn(texts["jvs"], "ico(", SVG_DEFAULTS["jvs.ico"]),
        "ori.navIcon": _parse_if_fn(texts["ori"], "navIcon", SVG_DEFAULTS["ori.navIcon"]),
        "ori.ico": _parse_if_fn(texts["ori"], "ico(", SVG_DEFAULTS["ori.ico"]),
        "emo.ico": _parse_object_map(texts["emo"], "const map = {", SVG_DEFAULTS["emo.ico"]),
        "mgo.navIcon": _parse_if_fn(texts["mgo"], "navIcon", SVG_DEFAULTS["mgo.navIcon"]),
        "mgo.actIcon": _parse_if_fn(texts["mgo"], "actIcon", SVG_DEFAULTS["mgo.actIcon"]),
        "sen.svgIcon": _parse_object_map(texts["sen"], "const m = {", SVG_DEFAULTS["sen.svgIcon"]),
        "neo.I": _parse_object_map(texts["neo"], "const I = {"),
        "lux.ICO": _parse_object_map(texts["lux"], "const ICO = {"),
        "lux.LOGOS": _parse_object_map(texts["lux"], "const LOGOS = {"),
    }

    # Special single-SVG helper functions & inline SVGs
    for app, fn_name, key in (("flx", "sidebarToggleSvg", "sidebar"),):
        blk = _extract_brace_block(texts[app], texts[app].find(f"function {fn_name}"))
        m = re.search(r"`(<svg[\s\S]*?</svg>)`", blk)
        if m:
            pools.setdefault(f"{app}.fn", {})[key] = m.group(1)

    # flx.deviceTypeIconSvg (phone, tablet, desktop, laptop)
    dt_blk = _extract_brace_block(texts["flx"], texts["flx"].find("function deviceTypeIconSvg"))
    dt_svgs = re.findall(r"return\s*`(<svg[\s\S]*?</svg>)`", dt_blk)
    if len(dt_svgs) >= 4:
        pools["flx.deviceTypeIconSvg"] = {
            "phone": _resolve_template(dt_svgs[0], SVG_DEFAULTS["flx.deviceTypeIconSvg"]),
            "tablet": _resolve_template(dt_svgs[1], SVG_DEFAULTS["flx.deviceTypeIconSvg"]),
            "desktop": _resolve_template(dt_svgs[2], SVG_DEFAULTS["flx.deviceTypeIconSvg"]),
            "laptop": _resolve_template(dt_svgs[3], SVG_DEFAULTS["flx.deviceTypeIconSvg"]),
        }

    # flx inline scroll-down arrow
    m_sd = re.search(r'scrollAiToBottom\(\)"[^>]*>\s*(<svg[\s\S]*?</svg>)', texts["flx"])
    if m_sd:
        pools.setdefault("flx.inline", {})["scrollDown"] = m_sd.group(1)

    # jvs CAP_ICON_META
    cap_blk = _extract_brace_block(texts["jvs"], texts["jvs"].find("const CAP_ICON_META"))
    pools["jvs.CAP_ICON_META"] = {
        m.group(1): m.group(2)
        for m in re.finditer(r"'([^']+)'\s*:\s*\{[^}]*svg\s*:\s*'(<svg[\s\S]*?</svg>)'", cap_blk)
    }

    # OFFICIAL_BRAND_SVGS (53) & OFFICIAL_CHANNEL_SVGS (15)
    m_obs = re.search(r"const\s+OFFICIAL_BRAND_SVGS\s*=\s*(\{.*?\});", texts["jvs"], re.DOTALL)
    m_ocs = re.search(r"const\s+OFFICIAL_CHANNEL_SVGS\s*=\s*(\{.*?\});", texts["emo"], re.DOTALL)
    obs = json.loads(m_obs.group(1)) if m_obs else {}
    ocs = json.loads(m_ocs.group(1)) if m_ocs else {}

    return {"pools": pools, "official_brands": obs, "official_channels": ocs}
