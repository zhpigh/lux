// SPDX-License-Identifier: MIT OR Apache-2.0
#include "lux_render_bridge.hpp"
#include "settings_internal.hpp"

#include <algorithm>
#include <cmath>

namespace lux::suite::detail {
LuxCmdList* create_empty_cmd_list();
void append_cmd_view(LuxCmdList* list, const LuxD2DCmdView& v);
} // namespace lux::suite::detail

namespace lux::suite {

namespace {

lux::ColorRgba from_c_rgba(const LuxColorC& c) noexcept {
    auto to_u8 = [](float f) -> uint8_t {
        return static_cast<uint8_t>(std::lround(std::clamp(f, 0.0f, 1.0f) * 255.0f));
    };
    return lux::ColorRgba{to_u8(c.r), to_u8(c.g), to_u8(c.b), to_u8(c.a)};
}

LuxColorC to_c_rgba(const lux::ColorRgba& c) noexcept {
    return LuxColorC{c.r_f(), c.g_f(), c.b_f(), c.alpha_f()};
}

} // namespace

void bridge_cmd_list_to_render_list(const LuxCmdList* src, lux::RenderList& dst) {
    if (!src) return;
    const size_t count = lux_cmd_list_count(src);
    for (size_t i = 0; i < count; ++i) {
        LuxD2DCmdView v{};
        if (!lux_cmd_list_get(src, i, &v)) continue;
        const lux::ColorRgba col = from_c_rgba(v.color);
        lux::RenderCmd cmd{};
        cmd.tag = v.tag ? v.tag : "";

        switch (v.kind) {
            case 0: // FillRect
                cmd.kind = lux::CmdKind::FillRoundedRect;
                cmd.rect = {v.x, v.y, v.w, v.h};
                cmd.radius = 0.0f;
                cmd.fill = col;
                break;
            case 1: // StrokeRect
                cmd.kind = lux::CmdKind::StrokeRoundedRect;
                cmd.rect = {v.x, v.y, v.w, v.h};
                cmd.radius = 0.0f;
                cmd.border = {std::max(0.5f, v.stroke_width), col};
                break;
            case 2: // FillRoundedRect
                cmd.kind = lux::CmdKind::FillRoundedRect;
                cmd.rect = {v.x, v.y, v.w, v.h};
                cmd.radius = lux::tokens::clamp_corner_radius(v.radius, v.w, v.h);
                cmd.fill = col;
                break;
            case 3: // StrokeRoundedRect
                cmd.kind = lux::CmdKind::StrokeRoundedRect;
                cmd.rect = {v.x, v.y, v.w, v.h};
                cmd.radius = lux::tokens::clamp_corner_radius(v.radius, v.w, v.h);
                cmd.border = {std::max(0.5f, v.stroke_width), col};
                break;
            case 4: // Line (x1,y1 -> x2=w,y2=h)
                cmd.kind = lux::CmdKind::Line;
                cmd.rect = {v.x, v.y, v.w - v.x, v.h - v.y};
                cmd.border = {std::max(0.5f, v.stroke_width), col};
                cmd.dashed = v.dashed;
                break;
            case 5: // Circle (cx,cy,radius)
                cmd.kind = (v.stroke_width > 0.0f) ? lux::CmdKind::StrokeCircle : lux::CmdKind::FillCircle;
                cmd.rect = {v.x - v.radius, v.y - v.radius, v.radius * 2.0f, v.radius * 2.0f};
                cmd.radius = v.radius;
                if (v.stroke_width > 0.0f) cmd.border = {v.stroke_width, col};
                else cmd.fill = col;
                break;
            case 6: // Arc
                cmd.kind = lux::CmdKind::Arc;
                cmd.rect = {v.x - v.radius, v.y - v.radius, v.radius * 2.0f, v.radius * 2.0f};
                cmd.radius = v.radius;
                cmd.start_deg = v.start_deg;
                cmd.sweep_deg = v.sweep_deg;
                cmd.border = {std::max(0.5f, v.stroke_width), col};
                break;
            case 7: // DrawText
                cmd.kind = lux::CmdKind::Text;
                cmd.rect = {v.x, v.y, v.w, v.h};
                cmd.text = v.text ? v.text : "";
                cmd.font_size = v.font_size > 0.0f ? v.font_size : 13.0f;
                cmd.font_weight = v.bold ? lux::FontWeight::SemiBold : lux::FontWeight::Regular;
                cmd.tabular_nums = v.tabular_nums;
                cmd.fill = col;
                break;
            case 8: // PushClip
                cmd.kind = lux::CmdKind::PushClip;
                cmd.rect = {v.x, v.y, v.w, v.h};
                break;
            case 9: // PopClip
                cmd.kind = lux::CmdKind::PopClip;
                break;
            case 10: // HaloLayer -> stroked rounded inset halo ring
                cmd.kind = lux::CmdKind::StrokeRoundedRect;
                cmd.rect = {v.x + v.radius * 0.5f, v.y + v.radius * 0.5f,
                            std::max(0.0f, v.w - v.radius), std::max(0.0f, v.h - v.radius)};
                cmd.radius = 0.0f;
                cmd.border = {std::max(0.5f, v.stroke_width), col};
                break;
            case 11: // PresentVideo
                cmd.kind = lux::CmdKind::FillRoundedRect;
                cmd.rect = {v.x, v.y, v.w, v.h};
                cmd.fill = lux::ColorRgba::transparent();
                break;
            default:
                continue;
        }
        dst.push_cmd(std::move(cmd));
    }
}

bool handle_settings_hit(
    LuxSettingsSuite* suite,
    const lux::HitRegion& hit,
    float pointer_x_dip,
    bool* out_back_requested) {
    if (out_back_requested) *out_back_requested = false;
    if (!suite) return false;

    if (hit.kind == lux::HitTargetKind::PopMenuItem &&
        hit.id >= kHitLangMenuBase && hit.id < kHitLangMenuBase + lux::i18n::kLocales.size()) {
        const size_t idx = static_cast<size_t>(hit.id - kHitLangMenuBase);
        lux_settings_set_language(suite, lux::i18n::kLocales[idx].code.data());
        suite->lang_menu_open = false;
        return true;
    }

    if (suite->lang_menu_open && hit.id != kHitLangTrigger) {
        suite->lang_menu_open = false;
        return true;
    }

    if (hit.kind == lux::HitTargetKind::Button && hit.id == kHitBackBtn) {
        if (out_back_requested) *out_back_requested = true;
        return true;
    }
    if (hit.kind == lux::HitTargetKind::NavItem && hit.id >= kHitNavBase && hit.id < kHitNavBase + 7U) {
        lux_settings_set_page(suite, static_cast<LuxSettingsPageId>(hit.id - kHitNavBase));
        return true;
    }
    if (hit.kind == lux::HitTargetKind::Switch) {
        if (hit.id == kHitLaunchSwitch) { suite->launch_at_login = !suite->launch_at_login; return true; }
        if (hit.id == kHitSilentTraySwitch) { suite->silent_tray = !suite->silent_tray; return true; }
        if (hit.id == kHitAiMasterSwitch) { suite->ai_enabled = !suite->ai_enabled; return true; }
        if (hit.id == kHitAiFailoverSwitch) { suite->ai_auto_fallback = !suite->ai_auto_fallback; return true; }
        if (hit.id == kHitMcpStdioSwitch) { suite->mcp_stdio_enabled = !suite->mcp_stdio_enabled; return true; }
        if (hit.id == kHitMcpHttpSwitch) { suite->mcp_http_enabled = !suite->mcp_http_enabled; return true; }
        if (hit.id >= kHitAiAccountSwitchBase && hit.id < kHitAiAccountSwitchBase + suite->accounts.size()) {
            const size_t idx = static_cast<size_t>(hit.id - kHitAiAccountSwitchBase);
            lux_settings_ai_set_account_enabled(suite, idx, !suite->accounts[idx].enabled);
            return true;
        }
    }
    if (hit.kind == lux::HitTargetKind::SegmentedItem) {
        if (hit.id >= kHitThemeSegBase && hit.id < kHitThemeSegBase + 3U) {
            lux_settings_set_theme(suite, static_cast<LuxThemeModeC>(hit.id - kHitThemeSegBase), suite->is_dark);
            return true;
        }
        if (hit.id >= kHitAiTabSegBase && hit.id < kHitAiTabSegBase + 2U) {
            lux_settings_ai_set_tab(suite, (hit.id - kHitAiTabSegBase) == 1U);
            return true;
        }
        if (hit.id >= kHitMcpTabSegBase && hit.id < kHitMcpTabSegBase + 3U) {
            lux_settings_mcp_set_tab(suite, static_cast<LuxMcpTab>(hit.id - kHitMcpTabSegBase));
            return true;
        }
    }
    if (hit.kind == lux::HitTargetKind::Button) {
        if (hit.id == kHitLangTrigger) { suite->lang_menu_open = !suite->lang_menu_open; return true; }
        if (hit.id >= kHitMcpPermCardBase && hit.id < kHitMcpPermCardBase + 4U) {
            lux_settings_mcp_set_global_perm(suite, static_cast<LuxPermissionLevel>(hit.id - kHitMcpPermCardBase));
            lux_settings_mcp_confirm_perm(suite);
            return true;
        }
        if (hit.id >= kHitPermOpenBtnBase && hit.id < kHitPermOpenBtnBase + suite->permissions.size()) {
            auto& perm = suite->permissions[hit.id - kHitPermOpenBtnBase];
            perm.granted = !perm.granted;
            suite->sort_permissions_ungranted_first();
            return true;
        }
        if (hit.id >= kHitOpLogUndoBase && hit.id < kHitOpLogUndoBase + suite->oplog.size() + 1U) {
            return lux_settings_oplog_undo(suite, static_cast<size_t>(hit.id - kHitOpLogUndoBase));
        }
        if (hit.id == kHitOpLogClear) { suite->oplog.clear(); return true; }
        if (hit.id == kHitAdvResetBtn) { lux_settings_advanced_reset_defaults(suite); return true; }
        if (hit.id == kHitAboutCheckUpdate) { suite->update_checked = true; return true; }
    }
    if (hit.kind == lux::HitTargetKind::Slider && hit.id == kHitAiEffortSlider) {
        lux::LuxSlider slider{};
        slider.bounds = hit.rect;
        slider.stop_labels = {"0", "1", "2", "3"};
        slider.direction = suite->is_rtl ? lux::Direction::Rtl : lux::Direction::Ltr;
        slider.selected_index = static_cast<size_t>(suite->thinking_effort);
        if (slider.select_by_x(pointer_x_dip)) {
            suite->thinking_effort = static_cast<LuxThinkingEffort>(slider.selected_index);
            return true;
        }
    }
    if (hit.kind == lux::HitTargetKind::FilterChip &&
        hit.id >= kHitOpLogFilterBase && hit.id < kHitOpLogFilterBase + 5U) {
        suite->oplog_filter = static_cast<LuxOpActorFilter>(hit.id - kHitOpLogFilterBase);
        return true;
    }
    if (hit.kind == lux::HitTargetKind::TextInput && hit.id == kHitOpLogSearch) {
        suite->oplog_search_focused = true;
        return true;
    }
    suite->oplog_search_focused = false;
    return false;
}

bool handle_settings_wheel(LuxSettingsSuite* suite, float delta_y_dip) {
    if (!suite) return false;
    if (suite->lang_menu_open) {
        const float max_s = std::max(0.0f, static_cast<float>(lux::i18n::kLocales.size()) * 32.0f - 272.0f);
        suite->lang_menu_scroll = std::clamp(suite->lang_menu_scroll + delta_y_dip, 0.0f, max_s);
        return true;
    }
    suite->page_scroll_top = std::clamp(suite->page_scroll_top + delta_y_dip, 0.0f, 480.0f);
    return true;
}

bool handle_settings_escape(LuxSettingsSuite* suite) {
    if (!suite) return false;
    if (suite->lang_menu_open) {
        suite->lang_menu_open = false;
        return true;
    }
    return false;
}

std::string_view get_settings_language(const LuxSettingsSuite* suite) noexcept {
    return suite ? std::string_view(suite->lang_code) : std::string_view("en");
}

lux::ThemeMode get_settings_theme_mode(const LuxSettingsSuite* suite) noexcept {
    return suite ? static_cast<lux::ThemeMode>(static_cast<uint8_t>(suite->theme_mode))
                 : lux::ThemeMode::System;
}

void sync_settings_display(LuxSettingsSuite* suite, bool is_dark, float dpi_scale) noexcept {
    if (!suite) return;
    suite->is_dark = is_dark;
    suite->dpi_scale = std::max(1.0f, dpi_scale);
}

} // namespace lux::suite

extern "C" LuxCmdList* lux_settings_build_d2d(const LuxSettingsSuite* suite, float width, float height) {
    LuxCmdList* out = lux::suite::detail::create_empty_cmd_list();
    if (!suite || width <= 0.0f || height <= 0.0f) return out;

    lux::RenderList rl{};
    lux::suite::build_settings_render_list(suite, rl, width, height, true);

    for (const auto& cmd : rl.commands) {
        LuxD2DCmdView v{};
        v.x = cmd.rect.x; v.y = cmd.rect.y; v.w = cmd.rect.width; v.h = cmd.rect.height;
        v.radius = cmd.radius;
        v.stroke_width = cmd.border.width;
        v.start_deg = cmd.start_deg;
        v.sweep_deg = cmd.sweep_deg;
        v.font_size = cmd.font_size;
        v.bold = (cmd.font_weight == lux::FontWeight::SemiBold || cmd.font_weight == lux::FontWeight::Bold);
        v.tabular_nums = cmd.tabular_nums;
        v.dashed = cmd.dashed;
        v.text = cmd.text.c_str();
        v.tag = cmd.tag.c_str();

        switch (cmd.kind) {
            case lux::CmdKind::Clear:
            case lux::CmdKind::FillRoundedRect:
                v.kind = (cmd.radius > 0.0f) ? 2 : 0;
                v.color = lux::suite::to_c_rgba(cmd.fill);
                break;
            case lux::CmdKind::StrokeRoundedRect:
                v.kind = (cmd.radius > 0.0f) ? 3 : 1;
                v.color = lux::suite::to_c_rgba(cmd.border.color);
                break;
            case lux::CmdKind::FillCircle:
            case lux::CmdKind::StrokeCircle:
                v.kind = 5;
                v.x = cmd.rect.center_x(); v.y = cmd.rect.center_y(); v.radius = cmd.rect.width * 0.5f;
                v.color = lux::suite::to_c_rgba(cmd.kind == lux::CmdKind::FillCircle ? cmd.fill : cmd.border.color);
                break;
            case lux::CmdKind::Arc:
                v.kind = 6;
                v.x = cmd.rect.center_x(); v.y = cmd.rect.center_y(); v.radius = cmd.rect.width * 0.5f;
                v.color = lux::suite::to_c_rgba(cmd.border.color);
                break;
            case lux::CmdKind::Line:
                v.kind = 4;
                v.w = cmd.rect.right(); v.h = cmd.rect.bottom();
                v.color = lux::suite::to_c_rgba(cmd.border.color);
                break;
            case lux::CmdKind::Text:
                v.kind = 7;
                v.color = lux::suite::to_c_rgba(cmd.fill);
                break;
            case lux::CmdKind::PushClip: v.kind = 8; break;
            case lux::CmdKind::PopClip: v.kind = 9; break;
            case lux::CmdKind::SvgIcon:
            case lux::CmdKind::PopCaret:
                v.kind = 2;
                v.color = lux::suite::to_c_rgba(cmd.fill);
                break;
        }
        lux::suite::detail::append_cmd_view(out, v);
    }
    return out;
}
