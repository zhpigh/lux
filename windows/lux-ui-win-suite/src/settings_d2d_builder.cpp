// SPDX-License-Identifier: MIT OR Apache-2.0
// Unified Direct2D / RenderList Settings Builder: Sidebar + Page 1 (General) + Page Dispatch.

#include "lux_render_bridge.hpp"
#include "settings_internal.hpp"

#include <algorithm>
#include <array>
#include <string>

namespace lux::suite::detail {
void emit_ai_models_page(const LuxSettingsSuite* suite, lux::RenderList& out, const lux::Palette& pal,
                         float cx, float y, float cw, float dpi, lux::Direction dir);
void emit_mcp_cli_page(const LuxSettingsSuite* suite, lux::RenderList& out, const lux::Palette& pal,
                       float cx, float y, float cw, float dpi, lux::Direction dir);
void emit_settings_page_extra(const LuxSettingsSuite* suite, lux::RenderList& out, const lux::Palette& pal,
                              float cx, float body_y, float cw, float dpi, lux::Direction dir);
} // namespace lux::suite::detail

namespace lux::suite {

namespace {

using namespace lux::settings;
namespace icons = lux::tokens::icons;

void emit_row_text(lux::RenderList& out, const lux::Palette& pal, float x, float y, float w,
                   const std::string& title, const std::string& subtitle, lux::Direction dir) {
    lux::RenderCmd t{};
    t.kind = lux::CmdKind::Text;
    t.rect = {x, y + 6.0f, w, 20.0f};
    t.text = title;
    t.font_size = 13.5f;
    t.font_weight = lux::FontWeight::Medium;
    t.fill = pal.text_primary;
    t.direction = dir;
    t.direction_override = true;
    out.push_cmd(std::move(t));

    lux::RenderCmd s{};
    s.kind = lux::CmdKind::Text;
    s.rect = {x, y + 26.0f, w, 18.0f};
    s.text = subtitle;
    s.font_size = 11.5f;
    s.fill = pal.text_muted;
    s.direction = dir;
    s.direction_override = true;
    out.push_cmd(std::move(s));
}

void emit_divider(lux::RenderList& out, const lux::Palette& pal, float x, float y, float w, float dpi) {
    lux::RenderCmd d{};
    d.kind = lux::CmdKind::Line;
    d.rect = {x, y, w, 0.0f};
    d.border = {lux::tokens::metrics::hairline_px(dpi), pal.border};
    out.push_cmd(std::move(d));
}

std::string active_language_label(const LuxSettingsSuite* suite) {
    if (suite->lang_code.empty() || suite->lang_code == "system") {
        return tr_str(suite->lang_code, "languageSystem");
    }
    const auto norm = lux::i18n::normalize_locale(suite->lang_code);
    for (const auto& loc : lux::i18n::kLocales) {
        if (loc.code == norm) return std::string(loc.native_name);
    }
    return tr_str(suite->lang_code, "languageSystem");
}

void emit_general_page(const LuxSettingsSuite* suite, lux::RenderList& out, const lux::Palette& pal,
                       float cx, float y, float cw, float dpi, lux::Direction dir, const lux::Rect& viewport) {
    constexpr float kRowH = 54.0f;
    lux::LuxCard{{cx, y, cw, kRowH * 4.0f}, lux::tokens::metrics::kCardRadius, false, false}.emit(out, pal, dpi);

    const float pad = 16.0f;
    const float sw_w = lux::tokens::metrics::kSwitchStdW;
    const float sw_x = (dir == lux::Direction::Rtl) ? (cx + pad) : (cx + cw - pad - sw_w);
    const float tx_sw = (dir == lux::Direction::Rtl) ? (cx + pad + sw_w + 12.0f) : (cx + pad);
    const float tw_sw = std::max(0.0f, cw - pad * 2.0f - sw_w - 12.0f);

    emit_row_text(out, pal, tx_sw, y, tw_sw, tr_str(suite->lang_code, "launchAtLogin"),
                  tr_str(suite->lang_code, "launchAtLoginDesc"), dir);
    lux::LuxSwitch{kHitLaunchSwitch, sw_x, y + 17.0f, suite->launch_at_login, lux::SwitchSize::Standard,
                   lux::InteractionState::Default, dir, lux::SwitchTone::Monochrome}.emit(out, pal, dpi);

    emit_divider(out, pal, cx + pad, y + kRowH, cw - pad * 2.0f, dpi);
    emit_row_text(out, pal, tx_sw, y + kRowH, tw_sw, tr_str(suite->lang_code, "silentLaunchToTray"),
                  tr_str(suite->lang_code, "silentLaunchToTrayDesc"), dir);
    lux::LuxSwitch{kHitSilentTraySwitch, sw_x, y + kRowH + 17.0f, suite->silent_tray, lux::SwitchSize::Standard,
                   lux::InteractionState::Default, dir, lux::SwitchTone::Monochrome}.emit(out, pal, dpi);

    emit_divider(out, pal, cx + pad, y + kRowH * 2.0f, cw - pad * 2.0f, dpi);
    const float seg_w = std::min(210.0f, cw * 0.42f);
    const float seg_x = (dir == lux::Direction::Rtl) ? (cx + pad) : (cx + cw - pad - seg_w);
    emit_row_text(out, pal, (dir == lux::Direction::Rtl) ? (cx + pad + seg_w + 12.0f) : (cx + pad),
                  y + kRowH * 2.0f, std::max(0.0f, cw - pad * 2.0f - seg_w - 12.0f),
                  tr_str(suite->lang_code, "appearance"), tr_str(suite->lang_code, "appearanceDesc"), dir);
    lux::LuxSegmentedControl theme_seg{};
    theme_seg.bounds = {seg_x, y + kRowH * 2.0f + 13.0f, seg_w, lux::tokens::metrics::kSegHeight};
    theme_seg.labels = {tr_str(suite->lang_code, "themeSystem"), tr_str(suite->lang_code, "themeLight"),
                        tr_str(suite->lang_code, "themeDark")};
    theme_seg.active_index = static_cast<size_t>(suite->theme_mode);
    theme_seg.direction = dir;
    theme_seg.base_id = kHitThemeSegBase;
    theme_seg.emit(out, pal, dpi);

    emit_divider(out, pal, cx + pad, y + kRowH * 3.0f, cw - pad * 2.0f, dpi);
    const float lang_w = std::min(186.0f, cw * 0.38f);
    const float lang_x = (dir == lux::Direction::Rtl) ? (cx + pad) : (cx + cw - pad - lang_w);
    emit_row_text(out, pal, (dir == lux::Direction::Rtl) ? (cx + pad + lang_w + 12.0f) : (cx + pad),
                  y + kRowH * 3.0f, std::max(0.0f, cw - pad * 2.0f - lang_w - 12.0f),
                  tr_str(suite->lang_code, "language"), tr_str(suite->lang_code, "languageDesc"), dir);

    const lux::Rect trigger{lang_x, y + kRowH * 3.0f + 11.0f, lang_w, lux::tokens::metrics::kBtnMdHeight};
    lux::LuxButton{kHitLangTrigger, trigger, active_language_label(suite), lux::ButtonVariant::Secondary,
                   lux::ButtonSize::Md, lux::InteractionState::Default, &icons::kUiGlobe, dir}.emit(out, pal, dpi);

    if (suite->lang_menu_open) {
        lux::LuxPopMenu menu{};
        menu.viewport = viewport;
        menu.direction = dir;
        menu.max_height = 280.0f;
        const auto cur = lux::i18n::normalize_locale(suite->lang_code);
        for (size_t i = 0; i < lux::i18n::kLocales.size(); ++i) {
            const auto& loc = lux::i18n::kLocales[i];
            menu.items.push_back({kHitLangMenuBase + static_cast<uint32_t>(i),
                                  (i == 0) ? tr_str(suite->lang_code, "languageSystem") : std::string(loc.native_name),
                                  "", false, false, loc.code == cur, nullptr});
        }
        menu.open_for(trigger);
        menu.scroll_offset = suite->lang_menu_scroll;
        menu.emit(out, pal, dpi);
    }
}

} // namespace

void build_settings_render_list(const LuxSettingsSuite* suite, lux::RenderList& out,
                                float width, float height, bool mica_enabled) {
    if (!suite || width <= 0.0f || height <= 0.0f) return;

    const lux::Direction dir = suite->is_rtl ? lux::Direction::Rtl : lux::Direction::Ltr;
    const lux::Palette& pal = lux::tokens::palette_for(
        suite->is_dark ? lux::ResolvedTheme::Dark : lux::ResolvedTheme::Light);
    const float dpi = suite->dpi_scale;
    const float bw = lux::tokens::metrics::hairline_px(dpi);

    lux::LuxLocaleEnv loc_env{suite->lang_code, "en"};
    out.set_locale(loc_env);
    out.direction = dir;

    const float sb_w = std::clamp(suite->sidebar_width, kSettingsSidebarMinW, kSettingsSidebarMaxW);
    const float sb_x = suite->is_rtl ? (width - sb_w) : 0.0f;
    const float main_x = suite->is_rtl ? 0.0f : sb_w;
    const float main_w = std::max(0.0f, width - sb_w);
    const float seam_x = suite->is_rtl ? (width - sb_w) : sb_w;

    lux::RenderCmd sb_bg{};
    sb_bg.kind = lux::CmdKind::FillRoundedRect;
    sb_bg.rect = {sb_x, 0.0f, sb_w, height};
    sb_bg.fill = pal.sidebar_surface(mica_enabled);
    sb_bg.tag = "settings.sidebar.mica";
    out.push_cmd(std::move(sb_bg));

    lux::RenderCmd canvas{};
    canvas.kind = lux::CmdKind::FillRoundedRect;
    canvas.rect = {main_x, 0.0f, main_w, height};
    canvas.fill = pal.bg_canvas;
    canvas.opacity = 1.0f;
    canvas.tag = "settings.main.canvas";
    out.push_cmd(std::move(canvas));

    lux::RenderCmd div{};
    div.kind = lux::CmdKind::Line;
    div.rect = {seam_x, 0.0f, 0.0f, height};
    div.border = {bw, pal.border};
    div.tag = "settings.sidebar.divider";
    out.push_cmd(std::move(div));

    const lux::Rect resizer_r{seam_x - kResizerHalfOverlapW, 0.0f, kResizerHalfOverlapW * 2.0f, height};
    if (suite->resizer_dragging || suite->resizer_hovered) {
        lux::RenderCmd res{};
        res.kind = lux::CmdKind::FillRoundedRect;
        res.rect = resizer_r;
        res.fill = suite->resizer_dragging ? lux::tokens::kResizerActive : lux::tokens::kResizerHover;
        res.tag = "settings.sidebar.resizer";
        out.push_cmd(std::move(res));
    }
    out.push_hit({lux::HitTargetKind::SettingsResizer, 4U, resizer_r, lux::CursorKind::EwResize});

    // Left-aligned (RTL right-aligned) "< Back" button (zero duplicate footer!)
    lux::LuxButton{kHitBackBtn, {sb_x + 10.0f, 14.0f, sb_w - 20.0f, lux::tokens::metrics::kBtnMdHeight},
                   tr_str(suite->lang_code, "back"), lux::ButtonVariant::Ghost, lux::ButtonSize::Md,
                   lux::InteractionState::Default, &icons::kUiBack, dir}.emit(out, pal, dpi);

    constexpr std::array<LuxSettingsPageId, 7> kPages{
        LUX_PAGE_GENERAL, LUX_PAGE_AI_MODELS, LUX_PAGE_MCP_CLI, LUX_PAGE_PERMISSIONS,
        LUX_PAGE_OPLOG, LUX_PAGE_ADVANCED, LUX_PAGE_ABOUT};
    const std::array<const lux::tokens::VectorIcon*, 7> kPageIcons{
        &icons::kUiSettingsGeneral, &icons::kUiSettingsAi, &icons::kUiSettingsMcp,
        &icons::kUiShield, &icons::kUiSettingsLogs, &icons::kUiSettingsAdvanced, &icons::kUiSettingsAbout};
    for (size_t i = 0; i < kPages.size(); ++i) {
        lux::LuxNavItem{kHitNavBase + static_cast<uint32_t>(i),
                        {sb_x + 10.0f, 56.0f + static_cast<float>(i) * 40.0f, sb_w - 20.0f, 36.0f},
                        tr_str(suite->lang_code, page_title_key(kPages[i])),
                        kPages[i] == suite->active_page, false, false, kPageIcons[i], dir}.emit(out, pal);
    }

    const float pad = 24.0f;
    const float cx = main_x + pad;
    const float cw = std::min(lux::tokens::metrics::kContentMaxWidth, std::max(0.0f, main_w - pad * 2.0f));
    const float top_y = 20.0f - suite->page_scroll_top;

    lux::RenderCmd title{};
    title.kind = lux::CmdKind::Text;
    title.rect = {cx, top_y, cw, 28.0f};
    title.text = tr_str(suite->lang_code, page_title_key(suite->active_page));
    title.font_size = 20.0f;
    title.font_weight = lux::FontWeight::SemiBold;
    title.fill = pal.text_primary;
    title.direction = dir;
    title.direction_override = true;
    title.tag = "settings.header.title";
    out.push_cmd(std::move(title));

    lux::RenderCmd sub{};
    sub.kind = lux::CmdKind::Text;
    sub.rect = {cx, top_y + 28.0f, cw, 20.0f};
    sub.text = tr_str(suite->lang_code, page_subtitle_key(suite->active_page));
    sub.font_size = 12.5f;
    sub.fill = pal.text_muted;
    sub.direction = dir;
    sub.direction_override = true;
    out.push_cmd(std::move(sub));

    const float body_y = top_y + 60.0f;
    if (suite->active_page == LUX_PAGE_GENERAL) {
        emit_general_page(suite, out, pal, cx, body_y, cw, dpi, dir, {0.0f, 0.0f, width, height});
    } else if (suite->active_page == LUX_PAGE_AI_MODELS) {
        detail::emit_ai_models_page(suite, out, pal, cx, body_y, cw, dpi, dir);
    } else if (suite->active_page == LUX_PAGE_MCP_CLI) {
        detail::emit_mcp_cli_page(suite, out, pal, cx, body_y, cw, dpi, dir);
    } else {
        detail::emit_settings_page_extra(suite, out, pal, cx, body_y, cw, dpi, dir);
    }
}

} // namespace lux::suite
