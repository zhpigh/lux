#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Generate 1:1 Side-by-Side Icon Visual Contact Sheet & Render 2x Retina PNGs.

Reads `tokens/icons-manifest.json` and raw design draft SVGs to generate:
  - qa/visual-proofs/icon-contact-sheet.html (interactive dark/light + ?theme=light)
  - qa/visual-proofs/icon-contact-sheet-dark.png (2x Retina PNG on #111111)
  - qa/visual-proofs/icon-contact-sheet-light.png (2x Retina PNG on #FFFFFF)
"""

from __future__ import annotations

import argparse
import html
import json
import pathlib
import re
import subprocess
import sys
from typing import Any

TOOLS_DIR = pathlib.Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from extract_design_icons import build_manifest  # noqa: E402

CHROME_CANDIDATES = (
    "/Applications/ego lite.app/Contents/MacOS/ego lite",
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/Applications/Chromium.app/Contents/MacOS/Chromium",
)

CORE_SIDE_BY_SIDE = (
    "home", "globe", "mesh", "feedback", "settings", "sidebarCollapse",
    "chat", "brief", "spaces", "skills", "memory", "devices", "spatial", "shares", "ioe",
    "settingsGeneral", "settingsAi", "settingsMcp", "shield", "settingsLogs", "settingsAdvanced", "settingsAbout",
    "themeSystem", "themeLight", "themeDark",
    "search", "back", "chevronRight", "check", "plus", "close", "copy", "edit", "trash", "refresh",
    "more", "eye", "eyeOff", "mic", "camera", "video", "keyboard", "terminal", "laptop", "desktop",
    "phone", "tablet", "server", "wifi", "clock", "send", "undo", "externalLink", "qrScan",
)


def _render_manifest_svg(entry: dict[str, Any], w: float, h: float | None = None) -> str:
    vb = entry["viewBox"]
    hh = h if h is not None else w
    parts: list[str] = []
    for p in entry["paths"]:
        op = p.get("opacity", 1.0)
        col = p.get("color") or "currentColor"
        if p["mode"] == "fill":
            fr = p.get("fillRule", "nonzero")
            op_attr = f' fill-opacity="{op}"' if op < 0.999 else ""
            parts.append(f'<path d="{p["d"]}" fill="{col}" fill-rule="{fr}"{op_attr}/>')
        else:
            sw = p.get("strokeWidth", 1.5)
            op_attr = f' stroke-opacity="{op}"' if op < 0.999 else ""
            parts.append(
                f'<path d="{p["d"]}" fill="none" stroke="{col}" stroke-width="{sw}" '
                f'stroke-linecap="round" stroke-linejoin="round"{op_attr}/>'
            )
    return f'<svg width="{w}" height="{hh}" viewBox="{vb}" fill="none" xmlns="http://www.w3.org/2000/svg">{"".join(parts)}</svg>'


def _sanitize_raw_svg(raw: str, sz: int) -> str:
    s = re.sub(r'var\(--[^)]+\)', 'var(--card-bg)', raw)
    s = re.sub(r'\bwidth="[^"]*"', f'width="{sz}"', s, count=1)
    s = re.sub(r'\bheight="[^"]*"', f'height="{sz}"', s, count=1)
    if "width=" not in s.split(">")[0]:
        s = s.replace("<svg", f'<svg width="{sz}" height="{sz}"', 1)
    return s


def _hierarchy_section(manifest: dict[str, Any]) -> str:
    ui, tp, br = manifest["ui"], manifest["thirdParty"], manifest["brands"]
    nav_items = [
        ("home", "首页"), ("globe", "代理"), ("mesh", "组网"), ("chat", "对话"), ("brief", "简报"),
        ("spaces", "空间"), ("skills", "技能"), ("memory", "记忆"), ("feedback", "反馈"), ("settings", "设置"),
    ]
    set_items = [
        ("settingsGeneral", "通用"), ("settingsAi", "AI 与模型"), ("settingsMcp", "开放接入"),
        ("shield", "系统权限"), ("settingsLogs", "操作日志"), ("settingsAdvanced", "高级"), ("settingsAbout", "关于"),
    ]
    theme_items = [("themeSystem", "系统"), ("themeLight", "浅色"), ("themeDark", "深色")]
    tp_items = [
        ("openai", "OpenAI"), ("anthropic", "Anthropic"), ("claude", "Claude"), ("claudecode", "Claude Code"),
        ("gemini", "Gemini"), ("deepseek", "DeepSeek"), ("qwen", "Qwen"), ("ollama", "Ollama"),
        ("cursor", "Cursor"), ("github", "GitHub"), ("wechat", "WeChat"), ("feishu", "Feishu"),
        ("slack", "Slack"), ("telegram", "Telegram"),
    ]
    nav_html = "".join(
        f'<div class="sb-row"><span class="guide-box">{_render_manifest_svg(ui[k], 18)}</span><span>{lb}</span></div>'
        for k, lb in nav_items
    )
    set_html = "".join(
        f'<div class="sb-row sb-set"><span class="guide-box g16">{_render_manifest_svg(ui[k], 16)}</span><span>{lb}</span></div>'
        for k, lb in set_items
    )
    theme_html = "".join(
        f'<div class="seg-item"><span class="guide-box g17">{_render_manifest_svg(ui[k], 17)}</span><span>{lb}</span></div>'
        for k, lb in theme_items
    )
    tp_html = "".join(
        f'<div class="row-chip"><span class="guide-box">{_render_manifest_svg(tp[k], 18)}</span><span>{lb}</span></div>'
        for k, lb in tp_items
    )
    sp_html = "".join(
        f'<div class="row-chip"><span class="guide-box g22">{_render_manifest_svg(br[k]["markMono"], 22)}</span><span>{k}</span></div>'
        for k in br.keys()
    )
    return f"""
    <section class="panel">
      <h2>1. Same-Hierarchy Optical Equalization Proof (Real UI Scale + Alignment Guides)</h2>
      <div class="hier-grid">
        <div class="hier-box">
          <h3>Tier A · Left Sidebar Nav (18px · sw=1.40)</h3>
          <div class="sb-col">{nav_html}</div>
        </div>
        <div class="hier-box">
          <h3>Tier B · Settings 7-Item Sidebar (16px · sw=1.45)</h3>
          <div class="sb-col">{set_html}</div>
        </div>
        <div class="hier-box hier-wide">
          <h3>Tier C · Bottom 3-State Theme Bar (17px · sw=1.50)</h3>
          <div class="seg-bar">{theme_html}</div>
          <h3 style="margin-top:14px">Tier D · AI Providers &amp; IM Channels Row (18px · optical D_opt=15.6)</h3>
          <div class="chip-row">{tp_html}</div>
          <h3 style="margin-top:14px">Tier E · 8 Sovereign Spirit Brands Row (22px · 512×512)</h3>
          <div class="chip-row">{sp_html}</div>
        </div>
      </div>
    </section>
    """


def build_contact_sheet_html(manifest: dict[str, Any], raw_svgs: dict[str, str], default_theme: str = "dark") -> str:
    ui, tp, br, fl = manifest["ui"], manifest["thirdParty"], manifest["brands"], manifest["flags"]
    total = len(br) * 2 + len(ui) + len(tp) + len(fl)

    sbs_cards = []
    for k in CORE_SIDE_BY_SIDE:
        if k not in ui:
            continue
        raw = raw_svgs.get(k, "")
        r24 = _sanitize_raw_svg(raw, 24) if raw else "-"
        r48 = _sanitize_raw_svg(raw, 48) if raw else "-"
        m24 = _render_manifest_svg(ui[k], 24)
        m48 = _render_manifest_svg(ui[k], 48)
        src = html.escape(ui[k].get("source", ""))
        sbs_cards.append(
            f'<div class="sbs-card"><div class="k">{k} <span class="sw">sw={ui[k]["strokeWidth"]}</span></div>'
            f'<div class="pair"><div><div class="lbl">Design 24</div>{r24}</div><div><div class="lbl">Manifest 24</div>{m24}</div>'
            f'<div><div class="lbl">Design 48</div>{r48}</div><div><div class="lbl">Manifest 48</div>{m48}</div></div>'
            f'<div class="src">{src}</div></div>'
        )

    brand_cards = "".join(
        f'<div class="tile"><div class="dual">{_render_manifest_svg(bv["markMono"], 34)}{_render_manifest_svg(bv["trayMono"], 34)}</div>'
        f'<div class="k">{bk}</div><div class="src">{html.escape(bv.get("source", ""))}</div></div>'
        for bk, bv in br.items()
    )
    tp_cards = "".join(
        f'<div class="tile"><div class="dual">{_render_manifest_svg(tv, 24)}{_render_manifest_svg(tv, 36)}</div>'
        f'<div class="k">{tk}</div><div class="src">{html.escape(tv.get("source", "").split("#")[-1])}</div></div>'
        for tk, tv in tp.items()
    )
    ui_cards = "".join(
        f'<div class="tile"><div class="dual">{_render_manifest_svg(uv, 20)}</div>'
        f'<div class="k">{uk}</div><div class="src">sw={uv["strokeWidth"]} · {uv.get("opticalTier","")}</div></div>'
        for uk, uv in ui.items()
    )
    flag_cards = "".join(
        f'<div class="tile"><div class="flag-box">{_render_manifest_svg(fv, 36, 24)}</div>'
        f'<div class="k">{fk}</div></div>'
        for fk, fv in fl.items()
    )

    return f"""<!DOCTYPE html>
<html lang="en" data-theme="{default_theme}">
<head>
<meta charset="utf-8"/>
<title>Lux-UI v2.0 Verbatim Icon Contact Sheet ({total} Icons)</title>
<style>
  :root {{ --bg:#111111; --card-bg:#18181A; --fg:#F5F5F5; --sub:#9A9A9A; --bd:rgba(255,255,255,0.10); --guide:rgba(100,210,255,0.28); }}
  html[data-theme="light"] {{ --bg:#FFFFFF; --card-bg:#F6F7F9; --fg:#0F1115; --sub:#5F6672; --bd:rgba(15,17,21,0.12); --guide:rgba(0,113,227,0.25); }}
  * {{ box-sizing:border-box; margin:0; padding:0; }}
  body {{ background:var(--bg); color:var(--fg); font:12px/1.4 -apple-system,BlinkMacSystemFont,"SF Pro Text",system-ui,sans-serif; padding:20px; }}
  header {{ display:flex; justify-content:space-between; align-items:center; margin-bottom:16px; border-bottom:1px solid var(--bd); padding-bottom:10px; }}
  h1 {{ font-size:17px; font-weight:600; }}
  h2 {{ font-size:13px; font-weight:600; margin-bottom:10px; color:var(--fg); }}
  h3 {{ font-size:11px; font-weight:600; color:var(--sub); margin-bottom:6px; text-transform:uppercase; letter-spacing:0.03em; }}
  .btn {{ padding:5px 10px; border-radius:6px; border:1px solid var(--bd); background:var(--card-bg); color:var(--fg); cursor:pointer; font-size:11px; }}
  .panel {{ background:var(--card-bg); border:1px solid var(--bd); border-radius:10px; padding:14px; margin-bottom:16px; }}
  .hier-grid {{ display:grid; grid-template-columns:190px 190px 1fr; gap:14px; }}
  .hier-box {{ background:var(--bg); border:1px solid var(--bd); border-radius:8px; padding:10px; }}
  .sb-col {{ display:flex; flex-direction:column; gap:2px; }}
  .sb-row {{ display:flex; align-items:center; gap:9px; height:30px; padding:0 8px; border-radius:6px; font-size:12.5px; }}
  .sb-set {{ height:28px; font-size:12px; }}
  .guide-box {{ width:18px; height:18px; display:inline-flex; align-items:center; justify-content:center; outline:1px dashed var(--guide); position:relative; flex-shrink:0; }}
  .guide-box.g16 {{ width:16px; height:16px; }}
  .guide-box.g17 {{ width:17px; height:17px; }}
  .guide-box.g22 {{ width:22px; height:22px; }}
  .seg-bar {{ display:inline-flex; gap:4px; padding:3px; border-radius:8px; border:1px solid var(--bd); background:var(--card-bg); }}
  .seg-item {{ display:inline-flex; align-items:center; gap:6px; padding:4px 10px; border-radius:6px; font-size:12px; }}
  .chip-row {{ display:flex; flex-wrap:wrap; gap:8px; }}
  .row-chip {{ display:inline-flex; align-items:center; gap:6px; padding:5px 9px; border-radius:7px; border:1px solid var(--bd); background:var(--card-bg); font-size:11.5px; }}
  .sbs-grid {{ display:grid; grid-template-columns:repeat(auto-fill, minmax(238px, 1fr)); gap:8px; }}
  .sbs-card {{ background:var(--bg); border:1px solid var(--bd); border-radius:8px; padding:8px; }}
  .pair {{ display:grid; grid-template-columns:1fr 1fr 1fr 1fr; gap:4px; align-items:center; text-align:center; margin:6px 0; }}
  .pair svg {{ display:block; margin:2px auto; }}
  .lbl {{ font-size:9px; color:var(--sub); }}
  .grid {{ display:grid; grid-template-columns:repeat(auto-fill, minmax(110px, 1fr)); gap:7px; }}
  .tile {{ background:var(--bg); border:1px solid var(--bd); border-radius:7px; padding:7px 5px; text-align:center; }}
  .dual {{ display:flex; align-items:center; justify-content:center; gap:8px; min-height:38px; }}
  .flag-box svg {{ border-radius:3px; box-shadow:0 0 0 0.5px var(--bd); display:block; margin:4px auto; }}
  .k {{ font-size:10.5px; font-weight:600; margin-top:4px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }}
  .sw {{ font-weight:400; color:var(--sub); }}
  .src {{ font-size:9px; color:var(--sub); white-space:nowrap; overflow:hidden; text-overflow:ellipsis; margin-top:2px; }}
</style>
</head>
<body>
<header>
  <div>
    <h1>Lux-UI v2.0 Verbatim Icon Visual Contact Sheet · {total} Icons (SSOT)</h1>
    <div style="color:var(--sub);font-size:11px">8 Spirit Brands (×2) · {len(ui)} UI Icons · {len(tp)} Official Third-Party Brands · {len(fl)} Vector Flags · Optical Equalized</div>
  </div>
  <button class="btn" onclick="document.documentElement.dataset.theme=document.documentElement.dataset.theme==='light'?'dark':'light'">Toggle Dark / Light</button>
</header>
{_hierarchy_section(manifest)}
<section class="panel">
  <h2>2. 1:1 Side-by-Side Core UI Proof (Design Draft Raw SVG vs icons-manifest.json at 24px &amp; 48px)</h2>
  <div class="sbs-grid">{"".join(sbs_cards)}</div>
</section>
<section class="panel">
  <h2>3. 8 Sovereign Spirit Brands (markMono + trayMono · 0 0 512 512)</h2>
  <div class="grid">{brand_cards}</div>
</section>
<section class="panel">
  <h2>4. All {len(tp)} Official Third-Party Monochrome Brands (24px &amp; 36px · Optical D_opt Equalized)</h2>
  <div class="grid">{tp_cards}</div>
</section>
<section class="panel">
  <h2>5. All {len(ui)} UI Icons</h2>
  <div class="grid">{ui_cards}</div>
</section>
<section class="panel">
  <h2>6. All {len(fl)} Multi-Color Vector Country Flags (0 0 24 16)</h2>
  <div class="grid">{flag_cards}</div>
</section>
<script>
  const t = new URLSearchParams(location.search).get('theme');
  if (t === 'light' || t === 'dark') document.documentElement.dataset.theme = t;
</script>
</body>
</html>
"""


def _find_chrome() -> str | None:
    for c in CHROME_CANDIDATES:
        if pathlib.Path(c).is_file():
            return c
    return None


def render_png(chrome: str, html_path: pathlib.Path, out_png: pathlib.Path, theme: str) -> None:
    # Write a tiny theme-pinned HTML wrapper or pass file URL with query string
    url = f"file://{html_path}?theme={theme}"
    cmd = [
        chrome, "--headless=new", "--disable-gpu", "--no-sandbox",
        "--force-device-scale-factor=2", "--window-size=1600,4800",
        "--hide-scrollbars", f"--screenshot={out_png}", url,
    ]
    res = subprocess.run(cmd, capture_output=True, text=True, timeout=30)
    if res.returncode != 0 or not out_png.is_file():
        raise RuntimeError(f"Headless screenshot failed ({res.returncode}): {res.stderr[:300]}")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Generate Lux-UI icon visual contact sheet HTML + 2x PNGs")
    parser.add_argument("--skip-png", action="store_true", help="Only write HTML without headless browser PNG render")
    args = parser.parse_args(argv)

    manifest, raw_svgs = build_manifest(REPO_ROOT)
    proof_dir = REPO_ROOT / "qa" / "visual-proofs"
    proof_dir.mkdir(parents=True, exist_ok=True)
    html_path = proof_dir / "icon-contact-sheet.html"
    html_path.write_text(build_contact_sheet_html(manifest, raw_svgs, "dark"), encoding="utf-8")
    print(f"[contact-sheet] wrote {html_path.relative_to(REPO_ROOT)} ({html_path.stat().st_size} bytes)")

    if not args.skip_png:
        chrome = _find_chrome()
        if not chrome:
            print("[contact-sheet] WARNING: no headless Chromium binary found; skipping PNG render", file=sys.stderr)
            return 1
        for theme in ("dark", "light"):
            out_png = proof_dir / f"icon-contact-sheet-{theme}.png"
            render_png(chrome, html_path, out_png, theme)
            print(f"[contact-sheet] rendered {out_png.relative_to(REPO_ROOT)} ({out_png.stat().st_size} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
