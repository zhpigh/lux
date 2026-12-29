#!/usr/bin/env python3
"""Clean-room (MIT OR Apache-2.0) validator for lux-ui v2.0 contracts, schemas, and SSOT."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent
REPO_ROOT = ROOT.parent
SCHEMA_DIR = ROOT / "schema"
MAX_LINES = 400
VALID_SCHEMA_URI = "https://json-schema.org/draft/2020-12/schema"
BANNED_JARGON = (
    "web" + "view2", "ws_ex_noactivate", "hkcu run", "named pipe", "telemetry",
    "\u9065\u6d4b", "0ms \u70ed\u5207", "rtl \u955c\u50cf", "direct2d",
    "elec" + "tron", "daemon", "\u5b88\u62a4\u8fdb\u7a0b",
)


class ValidationErrorCollector:
    def __init__(self) -> None:
        self.errors: list[str] = []
        self.checks = 0

    def check(self, cond: bool, msg: str) -> None:
        self.checks += 1
        if not cond:
            self.errors.append(msg)


def load_json(path: Path, v: ValidationErrorCollector) -> dict[str, Any]:
    v.check(path.is_file(), f"Missing schema file: {path}")
    if not path.is_file():
        return {}
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        v.check(False, f"Invalid JSON in {path.name}: {exc}")
        return {}
    v.check(isinstance(data, dict), f"{path.name}: root must be JSON object")
    v.check(data.get("$schema") == VALID_SCHEMA_URI, f"{path.name}: $schema must be Draft 2020-12")
    for key in ("$id", "title", "version", "license", "type", "required", "properties"):
        v.check(key in data, f"{path.name}: missing top-level schema key '{key}'")
    v.check(data.get("license") == "MIT OR Apache-2.0", f"{path.name}: license must be MIT OR Apache-2.0")
    return data


def validate_instance_against_schema(
    instance: dict[str, Any], schema: dict[str, Any], label: str, v: ValidationErrorCollector
) -> None:
    for req in schema.get("required", []):
        v.check(req in instance, f"{label}: missing required key '{req}'")
    props = schema.get("properties", {})
    for key, val in instance.items():
        if key not in props:
            continue
        rule = props[key]
        expected_type = rule.get("type")
        if expected_type == "string":
            v.check(isinstance(val, str), f"{label}.{key}: expected string")
        elif expected_type == "boolean":
            v.check(isinstance(val, bool), f"{label}.{key}: expected boolean")
        elif expected_type == "number":
            v.check(isinstance(val, (int, float)) and not isinstance(val, bool), f"{label}.{key}: expected number")
        elif expected_type == "object":
            v.check(isinstance(val, dict), f"{label}.{key}: expected object")
        if "const" in rule:
            v.check(val == rule["const"], f"{label}.{key}: expected const {rule['const']!r}")
        if "enum" in rule:
            v.check(val in rule["enum"], f"{label}.{key}: {val!r} not in enum")
        if "pattern" in rule and isinstance(val, str):
            v.check(re.match(rule["pattern"], val) is not None, f"{label}.{key}: {val!r} failed pattern")
        if "minimum" in rule and isinstance(val, (int, float)):
            v.check(val >= rule["minimum"], f"{label}.{key}: {val} < minimum {rule['minimum']}")
        if "maximum" in rule and isinstance(val, (int, float)):
            v.check(val <= rule["maximum"], f"{label}.{key}: {val} > maximum {rule['maximum']}")
        if expected_type == "object" and isinstance(val, dict) and "properties" in rule:
            validate_instance_against_schema(val, rule, f"{label}.{key}", v)


def validate_component_api(data: dict[str, Any], v: ValidationErrorCollector) -> None:
    tsot = data.get("tokenSourceOfTruth", {})
    v.check(tsot.get("file") == "tokens/lux-tokens.json", "component-api: tokenSourceOfTruth must be tokens/lux-tokens.json")
    v.check(tsot.get("forbidMagicNumbersInComponents") is True, "component-api: forbidMagicNumbersInComponents must be true")
    stack = data.get("officialNativeUiStack", {})
    v.check(stack.get("apple", {}).get("language") == "Swift", "component-api: apple language must be Swift")
    v.check(stack.get("windows", {}).get("language") == "C++20", "component-api: windows language must be C++20")
    v.check(stack.get("windows", {}).get("rustCoreBridge") == "C ABI", "component-api: windows must expose C ABI")
    v.check(stack.get("android", {}).get("language") == "Kotlin", "component-api: android language must be Kotlin")
    v.check(stack.get("harmony", {}).get("language") == "ArkTS", "component-api: harmony language must be ArkTS")
    v.check(stack.get("linux", {}).get("language") == "GTK4", "component-api: linux language must be GTK4")

    opt = data.get("opticalInvariants", {})
    dark, light = opt.get("dark", {}), opt.get("light", {})
    v.check(dark.get("bgCanvas") == "#0A0A0A" and dark.get("bgCard") == "#161616" and dark.get("bgElevated") == "#222224", "dark core hexes mismatch")
    v.check(dark.get("switchOffKnob") == "#9A9A9A" and light.get("bgCanvas") == "#FAFAFB" and light.get("bgCard") == "#FFFFFF", "light/switch hexes mismatch")
    v.check(opt.get("hairlineWidth2xPx") == 0.5, "2x hairline must be 0.5px")

    shell = data.get("shell", {})
    sb = shell.get("sidebar", {})
    v.check(sb.get("defaultWidthPx") == 156 and sb.get("collapsedWidthPx") == 72, "sidebar must be 156/72px")
    v.check(sb.get("footer", {}).get("lockedOrder") == ["feedback", "settings", "theme_control"], "sb-foot order mismatch")
    v.check(sb.get("footer", {}).get("dualDomPureCss") is True, "sb-foot must enforce dualDomPureCss")
    ssb = shell.get("settingsSidebar", {})
    v.check(ssb.get("minWidthPx") == 156 and ssb.get("maxWidthPx") == 260 and ssb.get("defaultWidthPx") == 184, "settings-sb metrics mismatch")
    v.check(shell.get("mainCanvas", {}).get("opaqueRequired") is True, "mainCanvas must be 100% opaque")
    sip = shell.get("singleInstanceProtocol", {})
    for plat in ("macos", "windows", "linux", "ios", "android", "harmony"):
        v.check(plat in sip, f"singleInstanceProtocol missing '{plat}'")

    comps = {c["id"]: c for c in data.get("components", []) if isinstance(c, dict) and "id" in c}
    for cid in (
        "LuxCard", "LuxSegmentedControl", "LuxButton", "LuxSwitch", "LuxPopMenu",
        "LuxModal", "LuxSheet", "LuxTextInput", "LuxStatusDot", "LuxResizer",
        "LuxToast", "LuxIcon", "LuxBrandMotion", "LuxFloatingOrb", "LuxDynamicIsland",
    ):
        v.check(cid in comps, f"Missing component contract: {cid}")

    seg = comps.get("LuxSegmentedControl", {}).get("metrics", {})
    v.check(seg.get("heightPx") == 28 and seg.get("outerBorderWidth2xPx") == 0.5 and seg.get("innerThumbBorderWidthPx") == 0, "LuxSegmentedControl invariant mismatch")
    v.check(comps.get("LuxButton", {}).get("metrics", {}).get("heightsPx") == {"xs": 24, "sm": 28, "md": 32}, "LuxButton heights mismatch")
    sw = comps.get("LuxSwitch", {}).get("metrics", {})
    v.check(sw.get("sizesPx", {}).get("md", {}).get("width") == 36 and sw.get("sizesPx", {}).get("sm", {}).get("width") == 28, "LuxSwitch sizes mismatch")
    v.check(sw.get("darkOffKnob") == "#9A9A9A" and sw.get("rtlMirror") is True, "LuxSwitch dark OFF + RTL required")
    pop = comps.get("LuxPopMenu", {}).get("metrics", {})
    v.check(pop.get("opaqueRequired") is True and pop.get("topCaret") is True and pop.get("forbidAncestorOpacityLt1") is True, "LuxPopMenu invariants required")
    res = comps.get("LuxResizer", {}).get("metrics", {})
    v.check(res.get("hitWidthPx") == 6 and res.get("cursor") == "ew-resize" and res.get("forbidColResize") is True, "LuxResizer must be 6px ew-resize")
    v.check(len(comps.get("LuxBrandMotion", {}).get("metrics", {}).get("spirits", {})) == 8, "LuxBrandMotion must cover 8 brand assets")
    v.check(len(comps.get("LuxFloatingOrb", {}).get("metrics", {}).get("states", [])) == 6, "LuxFloatingOrb must have 6 states")
    isl = comps.get("LuxDynamicIsland", {}).get("metrics", {})
    v.check(len(isl.get("states", [])) == 5 and isl.get("backgroundHex") == "#000000", "LuxDynamicIsland must have 5 states on #000000")

    validate_instance_against_schema(
        {"shell": "LuxAppShell", "appId": "jvs", "themeMode": "system", "layoutDirection": "ltr", "sidebarWidthPx": 156, "sidebarCollapsed": False, "settingsSidebarWidthPx": 184},
        data, "sample_shell", v,
    )


def validate_settings_7(data: dict[str, Any], v: ValidationErrorCollector) -> None:
    v.check(data.get("tokenSourceOfTruth", {}).get("file") == "tokens/lux-tokens.json", "settings-7-pages: tokenSourceOfTruth mismatch")
    v.check("C++20" in str(data.get("officialNativeUiStack", {}).get("windows", "")), "settings-7-pages: windows must lock C++20")
    pages = data.get("pages", [])
    v.check([p.get("id") for p in pages] == ["general", "ai_models", "mcp_cli", "permissions", "op_log", "advanced", "about"], "settings pages order mismatch")
    by_id = {p["id"]: p for p in pages if "id" in p}
    gen_fields = {f["key"]: f for f in by_id.get("general", {}).get("fields", [])}
    langs = gen_fields.get("language", {}).get("languages", [])
    lang_codes = [l["code"] for l in langs]
    v.check(len(langs) == 30 and len(set(lang_codes)) == 30 and lang_codes[0] == "system", "general languages must be 30 unique codes starting with 'system'")
    v.check([l["code"] for l in langs if l.get("dir") == "rtl"] == ["ar", "fa", "he"], "RTL languages mismatch")
    v.check(data.get("properties", {}).get("general", {}).get("properties", {}).get("language", {}).get("enum") == lang_codes, "schema language enum mismatch")

    ai = by_id.get("ai_models", {}).get("providerSection", {})
    v.check(ai.get("tabs") == ["local_tools", "cloud_models"] and len(ai.get("modelCapabilityIcons", [])) == 6, "ai_models tabs/caps mismatch")
    v.check(len(ai.get("customVendorModal", {}).get("protocols", [])) == 4, "ai_models protocols mismatch")
    th = ai.get("quotaDisplay", {}).get("threeTierThresholds", {})
    v.check(th.get("normalMinExclusivePct") == 30 and th.get("warningRangePct") == [11, 30] and th.get("dangerMaxInclusivePct") == 10, "ai_models 3-tier thresholds mismatch")

    mcp = by_id.get("mcp_cli", {})
    ptab = mcp.get("permissionsTab", {})
    v.check(mcp.get("tabs") == ["mcp", "cli", "permissions"], "mcp_cli tabs mismatch")
    v.check([l["id"] for l in ptab.get("levels", [])] == ["deny_all", "read_only", "ask_approval", "full_access"], "mcp_cli 4 levels mismatch")
    v.check(len(ptab.get("resourceTableColumns", [])) == 4 and ptab.get("selfLockRollbackSec") == 10, "mcp_cli table/rollback mismatch")
    perms = by_id.get("permissions", {})
    v.check(perms.get("coldStartSystemPrompts") == 0 and len(perms.get("osPermissionCatalog", {})) == 6, "permissions contract mismatch")
    oplog = by_id.get("op_log", {})
    v.check(oplog.get("standalonePrimaryNavItem") is True and oplog.get("actions", {}).get("timeMachineRestoreToPoint") is True and oplog.get("actions", {}).get("forbidAiClearLog") is True, "op_log contract mismatch")

    validate_instance_against_schema(
        {"general": {"launchAtLogin": False, "silentLaunchToTray": True, "themeMode": "system", "language": "zh-CN"},
         "ai_models": {"enabled": True, "autoFailover": True, "reasoningDepth": "high"},
         "mcp_cli": {"stdioEnabled": True, "httpEnabled": False, "globalPermission": "ask_approval"},
         "permissions": {}, "op_log": {}, "advanced": {}, "about": {}},
        data, "sample_settings", v,
    )


def validate_exclusive_slots(data: dict[str, Any], md_text: str, v: ValidationErrorCollector) -> None:
    expected_counts = {"ori": 6, "mgo": 7, "jvs": 8, "flx": 9, "sen": 8, "neo": 8, "emo": 8}
    apps = data.get("apps", {})
    v.check(set(apps.keys()) == set(expected_counts.keys()), "exclusive slots apps mismatch")
    host_kinds = set(data.get("hostKinds", []))
    seen_ids: set[str] = set()
    total = 0
    for app, exp in expected_counts.items():
        entry = apps.get(app, {})
        slots = entry.get("slots", [])
        v.check(entry.get("expectedCount") == exp and len(slots) == exp, f"{app}: expected {exp} slots")
        for slot in slots:
            sid = slot.get("id", "")
            v.check(sid.startswith(f"{app}.") and sid not in seen_ids, f"Invalid/duplicate slot id: {sid}")
            seen_ids.add(sid)
            v.check(slot.get("host") in host_kinds and sid in md_text, f"{sid}: invalid host or missing from markdown")
            validate_instance_against_schema({"appId": app, "slotId": sid, "host": slot.get("host")}, data, sid, v)
            total += 1
    v.check(total == 54, f"Total exclusive slots must be 54, got {total}")


def validate_v2_ssot(v: ValidationErrorCollector) -> None:
    tok_p = REPO_ROOT / "tokens" / "lux-tokens.json"
    tok_alias = REPO_ROOT / "tokens" / "tokens.json"
    icon_p = REPO_ROOT / "tokens" / "icons-manifest.json"
    i18n_p = REPO_ROOT / "tokens" / "i18n-universal.json"
    for p in (tok_p, tok_alias, icon_p, i18n_p):
        v.check(p.is_file(), f"Missing v2 SSOT file: {p.relative_to(REPO_ROOT)}")
    if not (tok_p.is_file() and icon_p.is_file() and i18n_p.is_file()):
        return

    v.check(tok_p.read_bytes() == tok_alias.read_bytes(), "tokens/tokens.json must mirror tokens/lux-tokens.json byte-identically")
    tok = json.loads(tok_p.read_text(encoding="utf-8"))
    v.check(tok.get("version") == "2.0.0", "lux-tokens.json version must be 2.0.0")
    palettes = tok.get("colors", {})
    for pal_name in ("dark", "light", "darkHighContrast", "lightHighContrast", "oledWatch"):
        v.check(pal_name in palettes, f"lux-tokens.json missing palette '{pal_name}'")
    oled = palettes.get("oledWatch", {})
    v.check(oled.get("bgCanvas") == "#000000" and oled.get("bgCard") == "#161616" and oled.get("bgElevated") == "#222224" and oled.get("textPrimary") == "#F5F5F5", "oledWatch palette mismatch")

    sw = tok.get("switches", {})
    sg = sw.get("switchSemanticGreen", {})
    sm = sw.get("switchMonochrome", {})
    v.check(sg.get("dark", {}).get("onKnob") == "#FFFFFF" and sg.get("light", {}).get("onKnob") == "#FFFFFF", "switchSemanticGreen knob must always be #FFFFFF")
    v.check(sg.get("dark", {}).get("onTrack") == "#30D158" and sg.get("light", {}).get("onTrack") == "#30D158", "switchSemanticGreen track must be #30D158")
    v.check(sm.get("dark", {}).get("onTrack") == "#F5F5F5" and sm.get("dark", {}).get("onKnob") == "#0A0A0A", "switchMonochrome dark ON mismatch")
    v.check(sm.get("light", {}).get("onTrack") == "#111318" and sm.get("light", {}).get("onKnob") == "#FFFFFF", "switchMonochrome light ON mismatch")

    ffs = tok.get("formFactors", {})
    for ff in ("desktop", "tablet", "phone", "watch", "tv", "browser"):
        v.check(ff in ffs, f"lux-tokens.json missing formFactor '{ff}'")
    v.check(tok.get("inputModalities") == ["pointer", "touch", "hybrid", "crown", "dpad", "gaze"], "inputModalities mismatch")
    br = ffs.get("browser", {})
    v.check(br.get("extensionPopupWidth") == 360 and br.get("extensionPopupMinWidth") == 320 and br.get("extensionPopupMaxWidth") == 400, "browser extension popup metrics mismatch")
    v.check(br.get("extensionSidePanelMinWidth") == 320 and br.get("extensionSidePanelMaxWidth") == 420 and br.get("shadowDomIsolated") is True, "browser extension side panel / shadowDomIsolated mismatch")
    v.check(tok.get("pillRadiusClamp") is True and tok.get("bidiLtrIsolateStart") == "\u2066" and tok.get("bidiLtrIsolateEnd") == "\u2069", "safety flags mismatch")

    icons = json.loads(icon_p.read_text(encoding="utf-8"))
    v.check(icons.get("version") == "2.0.0", "icons-manifest.json version must be 2.0.0")
    total_icons = len(icons.get("brands", {})) * 2 + len(icons.get("ui", {})) + len(icons.get("thirdParty", {})) + len(icons.get("flags", {}))
    v.check(total_icons >= 160, f"icons-manifest.json must have >= 160 icons, got {total_icons}")
    v.check(len(icons.get("ui", {})) >= 80, "icons-manifest.json must have >= 80 UI icons")
    v.check(len(icons.get("thirdParty", {})) >= 53, "icons-manifest.json must have >= 53 thirdParty icons")
    v.check(len(icons.get("flags", {})) == 43, "icons-manifest.json must have 43 flag icons")
    for sec in ("ui", "thirdParty", "flags"):
        for k, entry in icons.get(sec, {}).items():
            v.check(isinstance(entry.get("mirrorInRtl"), bool), f"icons.{sec}.{k} missing boolean mirrorInRtl")
    for dk in ("back", "forward", "chevronLeft", "chevronRight", "sidebarCollapse", "send", "reply", "undo", "redo", "externalLink"):
        v.check(icons.get("ui", {}).get(dk, {}).get("mirrorInRtl") is True, f"directional icon ui.{dk} must have mirrorInRtl=true")

    i18n = json.loads(i18n_p.read_text(encoding="utf-8"))
    v.check(i18n.get("version") == "2.0.0", "i18n-universal.json version must be 2.0.0")
    v.check(i18n.get("fallbackChain") == ["locale", "en", "key"], "i18n fallbackChain must be ['locale', 'en', 'key']")
    locales = i18n.get("locales", [])
    v.check(len(locales) == 30, f"i18n must define 30 locales, got {len(locales)}")
    rtl = [l["code"] for l in locales if l.get("direction") == "rtl"]
    v.check(rtl == ["ar", "fa", "he"], f"i18n RTL locales mismatch: {rtl}")
    keys = i18n.get("keys", [])
    v.check(len(keys) >= 80, f"i18n must have >= 80 universal keys, got {len(keys)}")
    for loc in locales:
        code = loc["code"]
        if code == "system":
            continue
        tbl = i18n.get("strings", {}).get(code, {})
        missing = [k for k in keys if not isinstance(tbl.get(k), str) or not tbl[k].strip()]
        v.check(not missing, f"i18n locale '{code}' missing/empty keys: {missing[:5]}")
        for k, val in tbl.items():
            low = val.lower()
            for banned in BANNED_JARGON:
                if banned in low:
                    v.check(False, f"i18n banned jargon '{banned}' in {code}.{k}")


def validate_files_and_docs(v: ValidationErrorCollector) -> None:
    required_files = [
        ROOT / "LUX_UI_V2_4D_ARCHITECTURE.md",
        ROOT / "SHELL_AND_COMPONENTS.md",
        ROOT / "UNIVERSAL_SETTINGS_7.md",
        ROOT / "EXCLUSIVE_SLOTS_7APPS.md",
        SCHEMA_DIR / "component-api.json",
        SCHEMA_DIR / "settings-7-pages.json",
        SCHEMA_DIR / "exclusive-slots-7apps.json",
        ROOT / "validate_contracts.py",
    ]
    for path in required_files:
        v.check(path.is_file(), f"Missing deliverable: {path.relative_to(ROOT)}")
        if path.is_file():
            line_count = len(path.read_text(encoding="utf-8").splitlines())
            v.check(line_count <= MAX_LINES, f"{path.relative_to(ROOT)} has {line_count} lines (limit <= {MAX_LINES})")

    for md_name in ("LUX_UI_V2_4D_ARCHITECTURE.md", "SHELL_AND_COMPONENTS.md", "UNIVERSAL_SETTINGS_7.md", "EXCLUSIVE_SLOTS_7APPS.md"):
        text = (ROOT / md_name).read_text(encoding="utf-8")
        v.check("C++20" in text, f"{md_name}: must lock Windows C++20")
        v.check("lux-tokens.json" in text, f"{md_name}: must enforce lux-tokens.json zero-magic-numbers rule")
    v2_doc = (ROOT / "LUX_UI_V2_4D_ARCHITECTURE.md").read_text(encoding="utf-8")
    v.check("/Users/" not in v2_doc, "LUX_UI_V2_4D_ARCHITECTURE.md must contain zero personal /Users/ paths")
    for req_term in ("LuxThemeEnv", "LuxLocaleEnv", "LuxDeviceEnv", "LuxHostBridge", "SetWindowExclusionList", "mirrorInRtl", "oledWatch", "semanticGreen"):
        v.check(req_term in v2_doc, f"LUX_UI_V2_4D_ARCHITECTURE.md missing '{req_term}'")


def main() -> int:
    v = ValidationErrorCollector()
    validate_files_and_docs(v)
    comp_schema = load_json(SCHEMA_DIR / "component-api.json", v)
    settings_schema = load_json(SCHEMA_DIR / "settings-7-pages.json", v)
    slots_schema = load_json(SCHEMA_DIR / "exclusive-slots-7apps.json", v)

    if comp_schema:
        validate_component_api(comp_schema, v)
    if settings_schema:
        validate_settings_7(settings_schema, v)
    if slots_schema:
        md_text = (ROOT / "EXCLUSIVE_SLOTS_7APPS.md").read_text(encoding="utf-8")
        validate_exclusive_slots(slots_schema, md_text, v)
    validate_v2_ssot(v)

    if v.errors:
        print(f"FAILED ({len(v.errors)} error(s) across {v.checks} checks):", file=sys.stderr)
        for err in v.errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(f"OK: all {v.checks} contract, schema & v2 SSOT checks passed (0 errors, all files <= {MAX_LINES} lines).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
