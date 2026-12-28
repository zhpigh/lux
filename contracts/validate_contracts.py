#!/usr/bin/env python3
"""Clean-room (MIT OR Apache-2.0) validator for lux-ui contracts & schemas."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent
SCHEMA_DIR = ROOT / "schema"
MAX_LINES = 400
VALID_SCHEMA_URI = "https://json-schema.org/draft/2020-12/schema"
ALLOWED_APPS = ["ori", "emo", "flx", "mgo", "sen", "jvs", "neo"]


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
    dark = opt.get("dark", {})
    light = opt.get("light", {})
    v.check(dark.get("bgCanvas") == "#0A0A0A", "dark bgCanvas must be #0A0A0A")
    v.check(dark.get("bgCard") == "#161616", "dark bgCard must be #161616")
    v.check(dark.get("bgElevated") == "#222224", "dark bgElevated must be #222224")
    v.check(dark.get("switchOffKnob") == "#9A9A9A", "dark switchOffKnob must be #9A9A9A")
    v.check(light.get("bgCanvas") == "#FAFAFB", "light bgCanvas must be #FAFAFB")
    v.check(light.get("bgCard") == "#FFFFFF", "light bgCard must be #FFFFFF")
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
    expected_comps = [
        "LuxCard", "LuxSegmentedControl", "LuxButton", "LuxSwitch", "LuxPopMenu",
        "LuxModal", "LuxSheet", "LuxTextInput", "LuxStatusDot", "LuxResizer",
        "LuxToast", "LuxIcon", "LuxBrandMotion", "LuxFloatingOrb", "LuxDynamicIsland",
    ]
    for cid in expected_comps:
        v.check(cid in comps, f"Missing component contract: {cid}")

    seg = comps.get("LuxSegmentedControl", {}).get("metrics", {})
    v.check(seg.get("heightPx") == 28 and seg.get("outerBorderWidth2xPx") == 0.5 and seg.get("innerThumbBorderWidthPx") == 0, "LuxSegmentedControl must be 28px / 0.5px outer / 0px inner")
    btn = comps.get("LuxButton", {}).get("metrics", {}).get("heightsPx", {})
    v.check(btn == {"xs": 24, "sm": 28, "md": 32}, "LuxButton heights must be 24/28/32px")
    sw = comps.get("LuxSwitch", {}).get("metrics", {})
    v.check(sw.get("sizesPx", {}).get("md", {}).get("width") == 36 and sw.get("sizesPx", {}).get("sm", {}).get("width") == 28, "LuxSwitch sizes must be 36x20 & 28x16")
    v.check(sw.get("darkOffKnob") == "#9A9A9A" and sw.get("rtlMirror") is True, "LuxSwitch dark OFF #9A9A9A + RTL required")
    pop = comps.get("LuxPopMenu", {}).get("metrics", {})
    v.check(pop.get("opaqueRequired") is True and pop.get("topCaret") is True and pop.get("forbidAncestorOpacityLt1") is True, "LuxPopMenu solid+caret+no-ancestor-opacity required")
    res = comps.get("LuxResizer", {}).get("metrics", {})
    v.check(res.get("hitWidthPx") == 6 and res.get("cursor") == "ew-resize" and res.get("forbidColResize") is True, "LuxResizer must be 6px ew-resize")
    bm = comps.get("LuxBrandMotion", {}).get("metrics", {})
    v.check(len(bm.get("spirits", {})) == 8, "LuxBrandMotion must cover all 8 official brand assets (7 apps + mgo-mirror)")
    orb = comps.get("LuxFloatingOrb", {}).get("metrics", {})
    v.check(len(orb.get("states", [])) == 6, "LuxFloatingOrb must have 6 states")
    isl = comps.get("LuxDynamicIsland", {}).get("metrics", {})
    v.check(len(isl.get("states", [])) == 5 and isl.get("backgroundHex") == "#000000", "LuxDynamicIsland must have 5 states on #000000 OLED black")

    sample_shell = {
        "shell": "LuxAppShell", "appId": "jvs", "themeMode": "system",
        "layoutDirection": "ltr", "sidebarWidthPx": 156, "sidebarCollapsed": False, "settingsSidebarWidthPx": 184,
    }
    validate_instance_against_schema(sample_shell, data, "sample_shell", v)


def validate_settings_7(data: dict[str, Any], v: ValidationErrorCollector) -> None:
    tsot = data.get("tokenSourceOfTruth", {})
    v.check(tsot.get("file") == "tokens/lux-tokens.json", "settings-7-pages: tokenSourceOfTruth mismatch")
    v.check("C++20" in str(data.get("officialNativeUiStack", {}).get("windows", "")), "settings-7-pages: windows must lock C++20")

    pages = data.get("pages", [])
    expected_ids = ["general", "ai_models", "mcp_cli", "permissions", "op_log", "advanced", "about"]
    actual_ids = [p.get("id") for p in pages]
    v.check(actual_ids == expected_ids, f"settings pages order mismatch: {actual_ids}")
    by_id = {p["id"]: p for p in pages if "id" in p}

    gen_fields = {f["key"]: f for f in by_id.get("general", {}).get("fields", [])}
    langs = gen_fields.get("language", {}).get("languages", [])
    v.check(len(langs) == 30, f"general language list must have 30 entries, got {len(langs)}")
    lang_codes = [l["code"] for l in langs]
    v.check(len(set(lang_codes)) == 30 and lang_codes[0] == "system", "general languages must be 30 unique codes starting with 'system'")
    rtl_codes = [l["code"] for l in langs if l.get("dir") == "rtl"]
    v.check(rtl_codes == ["ar", "fa", "he"], f"RTL languages mismatch: {rtl_codes}")
    schema_lang_enum = data.get("properties", {}).get("general", {}).get("properties", {}).get("language", {}).get("enum", [])
    v.check(schema_lang_enum == lang_codes, "schema language enum must match general.languages 1:1")

    ai = by_id.get("ai_models", {}).get("providerSection", {})
    v.check(ai.get("tabs") == ["local_tools", "cloud_models"], "ai_models tabs mismatch")
    v.check(len(ai.get("modelCapabilityIcons", [])) == 6, "ai_models must define 6 capability icons")
    v.check(len(ai.get("customVendorModal", {}).get("protocols", [])) == 4, "ai_models must define 4 custom protocols")
    th = ai.get("quotaDisplay", {}).get("threeTierThresholds", {})
    v.check(th.get("normalMinExclusivePct") == 30 and th.get("warningRangePct") == [11, 30] and th.get("dangerMaxInclusivePct") == 10, "ai_models 3-tier thresholds mismatch")

    mcp = by_id.get("mcp_cli", {})
    v.check(mcp.get("tabs") == ["mcp", "cli", "permissions"], "mcp_cli must have 3 tabs")
    ptab = mcp.get("permissionsTab", {})
    v.check([l["id"] for l in ptab.get("levels", [])] == ["deny_all", "read_only", "ask_approval", "full_access"], "mcp_cli 4 permission levels mismatch")
    v.check(len(ptab.get("resourceTableColumns", [])) == 4, "mcp_cli resource table must have 4 columns")
    v.check(ptab.get("selfLockRollbackSec") == 10, "mcp_cli rollback must be 10s")

    perms = by_id.get("permissions", {})
    v.check(perms.get("coldStartSystemPrompts") == 0, "permissions coldStartSystemPrompts must be 0")
    v.check(len(perms.get("osPermissionCatalog", {})) == 6, "permissions must cover 6 OS families")

    oplog = by_id.get("op_log", {})
    v.check(oplog.get("standalonePrimaryNavItem") is True and oplog.get("actions", {}).get("timeMachineRestoreToPoint") is True, "op_log time-machine required")
    v.check(oplog.get("actions", {}).get("forbidAiClearLog") is True, "op_log must forbid AI clear")

    sample_settings = {
        "general": {"launchAtLogin": False, "silentLaunchToTray": True, "themeMode": "system", "language": "zh-CN"},
        "ai_models": {"enabled": True, "autoFailover": True, "reasoningDepth": "high"},
        "mcp_cli": {"stdioEnabled": True, "httpEnabled": False, "globalPermission": "ask_approval"},
        "permissions": {}, "op_log": {}, "advanced": {}, "about": {},
    }
    validate_instance_against_schema(sample_settings, data, "sample_settings", v)


def validate_exclusive_slots(data: dict[str, Any], md_text: str, v: ValidationErrorCollector) -> None:
    expected_counts = {"ori": 6, "mgo": 7, "jvs": 8, "flx": 9, "sen": 8, "neo": 8, "emo": 8}
    apps = data.get("apps", {})
    v.check(set(apps.keys()) == set(expected_counts.keys()), f"exclusive slots apps mismatch: {sorted(apps.keys())}")
    host_kinds = set(data.get("hostKinds", []))
    seen_ids: set[str] = set()
    total = 0

    for app, exp in expected_counts.items():
        entry = apps.get(app, {})
        slots = entry.get("slots", [])
        v.check(entry.get("expectedCount") == exp, f"{app}: expectedCount != {exp}")
        v.check(len(slots) == exp, f"{app}: got {len(slots)} slots, expected {exp}")
        for slot in slots:
            sid = slot.get("id", "")
            v.check(sid.startswith(f"{app}."), f"{sid}: must be prefixed with '{app}.'")
            v.check(sid not in seen_ids, f"Duplicate slot id: {sid}")
            seen_ids.add(sid)
            v.check(slot.get("host") in host_kinds, f"{sid}: invalid host {slot.get('host')!r}")
            v.check(sid in md_text, f"{sid}: missing from EXCLUSIVE_SLOTS_7APPS.md")
            validate_instance_against_schema({"appId": app, "slotId": sid, "host": slot.get("host")}, data, sid, v)
            total += 1
    v.check(total == 54, f"Total exclusive slots must be 54 (6+7+8+9+8+8+8), got {total}")


def validate_files_and_docs(v: ValidationErrorCollector) -> None:
    required_files = [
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

    for md_name in ("SHELL_AND_COMPONENTS.md", "UNIVERSAL_SETTINGS_7.md", "EXCLUSIVE_SLOTS_7APPS.md"):
        text = (ROOT / md_name).read_text(encoding="utf-8")
        v.check("C++20" in text, f"{md_name}: must lock Windows C++20")
        v.check("lux-tokens.json" in text, f"{md_name}: must enforce lux-tokens.json zero-magic-numbers rule")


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

    if v.errors:
        print(f"FAILED ({len(v.errors)} error(s) across {v.checks} checks):", file=sys.stderr)
        for err in v.errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(f"OK: all {v.checks} contract & schema checks passed (0 errors, all files <= {MAX_LINES} lines).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
