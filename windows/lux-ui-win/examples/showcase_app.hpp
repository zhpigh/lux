#pragma once
// Clean-room MIT / Apache-2.0 — Lux UI v2.0 Windows 11 4D Showcase Application State & Renderer.
// Zero hardcoded UI strings: consumes lux_strings.hpp (30 locales), lux_icon_tokens.hpp (195 SVGs),
// lux_widgets.hpp (22 widgets), and unified lux_render_bridge.hpp (7 interactive Settings pages).

#include "lux_layout.hpp"
#include "lux_motion.hpp"
#include "lux_render_bridge.hpp"
#include "lux_widgets.hpp"

#include <algorithm>
#include <array>
#include <string>
#include <vector>

namespace lux::showcase {

namespace icons = lux::tokens::icons;

constexpr uint32_t kHitNavBase = 10U;
constexpr uint32_t kHitFeedback = 20U;
constexpr uint32_t kHitSettings = 21U;
constexpr uint32_t kHitCollapsedTheme = 22U;
constexpr uint32_t kHitThemeSegBase = 30U;
constexpr uint32_t kHitLocaleSegBase = 40U;
constexpr uint32_t kHitSearchInput = 102U;
constexpr uint32_t kHitMonoSwitch = 103U;
constexpr uint32_t kHitGreenSwitch = 104U;
constexpr uint32_t kHitEffortSlider = 105U;
constexpr uint32_t kHitFilterBase = 110U;
constexpr uint32_t kHitOpenModalBtn = 120U;
constexpr uint32_t kHitToastBtn = 121U;
constexpr uint32_t kHitFloatingOrb = 200U;

struct ShowcaseApp {
    ThemeMode theme_mode = ThemeMode::Dark;
    LuxLocaleEnv locale{"zh-Hans", "en"};
    bool settings_mode = false;
    uint32_t active_nav = 0U;
    bool mono_switch_on = true;
    bool green_switch_on = true;
    size_t effort_level = 2U;
    size_t active_filter = 0U;
    std::string search_text, ime_comp;
    bool search_focused = false;
    LuxScrollContainer scroll{};
    LuxModal modal{};
    LuxToastStack toasts{};
    LuxSettingsSuite* settings = nullptr;

    ShowcaseApp() {
        settings = lux_settings_create("jvs", true, 2.0f);
        lux_settings_set_language(settings, "zh-Hans");
        lux_settings_ai_add_account(settings, "gemini", "Gemini 2.5 Pro", 9, true);
        lux_settings_ai_add_account(settings, "claude", "Claude Sonnet", 24, false);
        lux_settings_ai_add_account(settings, "openai", "OpenAI Codex", 82, false);
        lux_settings_oplog_push(settings, LUX_ACTOR_HUMAN, "appearance", "light", "dark", true);
        lux_settings_oplog_push(settings, LUX_ACTOR_AI, "aiAutoFailover", "off", "on", true);
    }
    ~ShowcaseApp() { lux_settings_destroy(settings); }
    ShowcaseApp(const ShowcaseApp&) = delete;
    ShowcaseApp& operator=(const ShowcaseApp&) = delete;

    void set_locale(std::string_view code) {
        locale.locale_code = std::string(lux::i18n::normalize_locale(code));
        lux_settings_set_language(settings, locale.locale_code.c_str());
    }
    void set_theme(ThemeMode mode, bool system_dark = true) {
        theme_mode = mode;
        lux_settings_set_theme(settings, static_cast<LuxThemeModeC>(static_cast<uint8_t>(mode)), system_dark);
    }
    std::string tr(std::string_view key) const { return std::string(locale.tr(key)); }

    const tokens::VectorIcon* current_theme_icon() const noexcept {
        if (theme_mode == ThemeMode::System) return &icons::kUiThemeSystem;
        if (theme_mode == ThemeMode::Light) return &icons::kUiThemeLight;
        return &icons::kUiThemeDark;
    }

    void emit_caption_icons(RenderList& out, const ShellLayout& layout, const Palette& pal) const {
        const auto draw_cap = [&](const Rect& r, const tokens::VectorIcon* ic) {
            RenderCmd cmd{};
            cmd.kind = CmdKind::SvgIcon;
            cmd.icon = ic;
            cmd.rect = {r.center_x() - 6.0f, r.center_y() - 6.0f, 12.0f, 12.0f};
            cmd.fill = pal.text_secondary;
            out.push_cmd(std::move(cmd));
        };
        draw_cap(layout.caption.minimize, &icons::kUiMinus);
        draw_cap(layout.caption.maximize, &icons::kUiExpand);
        draw_cap(layout.caption.close, &icons::kUiClose);
    }

    void emit_workspace_canvas(RenderList& out, const Rect& cv, const Palette& pal, float dpi, Direction dir) const {
        const bool is_rtl = (dir == Direction::Rtl);
        const float pad = 20.0f;
        const float cx = cv.x + pad;
        const float cw = (std::max)(240.0f, cv.width - pad * 2.0f);
        const float y0 = 36.0f - scroll.scroll_top;

        const float seg_w = (std::min)(264.0f, cw * 0.42f);
        const float seg_x = is_rtl ? (cx + cw - seg_w) : cx;
        LuxSegmentedControl loc_seg{};
        loc_seg.bounds = {seg_x, y0, seg_w, tokens::metrics::kSegHeight};
        loc_seg.labels = {std::string(i18n::kLocales[1].native_name),
                          std::string(i18n::kLocales[3].native_name),
                          std::string(i18n::kLocales[16].native_name)};
        const auto cur_loc = locale.effective_code();
        loc_seg.active_index = (cur_loc == "en") ? 1U : (cur_loc == "ar" ? 2U : 0U);
        loc_seg.direction = dir;
        loc_seg.base_id = kHitLocaleSegBase;
        loc_seg.emit(out, pal, dpi);

        const float mbtn_x = is_rtl ? (seg_x - 10.0f - 104.0f) : (cx + seg_w + 10.0f);
        LuxButton mbtn{kHitOpenModalBtn, {mbtn_x, y0, 104.0f, 28.0f}, tr("search"),
                       ButtonVariant::Secondary, ButtonSize::Sm, InteractionState::Default, &icons::kUiSearch, dir};
        mbtn.emit(out, pal, dpi);
        const float tbtn_x = is_rtl ? (mbtn_x - 8.0f - 96.0f) : (mbtn.bounds.right() + 8.0f);
        LuxButton tbtn{kHitToastBtn, {tbtn_x, y0, 96.0f, 28.0f}, tr("apply"),
                       ButtonVariant::Primary, ButtonSize::Sm, InteractionState::Default, &icons::kUiCheck, dir};
        tbtn.emit(out, pal, dpi);
        const float kc1_x = is_rtl ? (tbtn_x - 8.0f - 54.0f) : (tbtn.bounds.right() + 8.0f);
        const float kc2_x = is_rtl ? (kc1_x - 6.0f - 54.0f) : (kc1_x + 60.0f);
        LuxKeycap{{kc1_x, y0 + 4.0f, 54.0f, 20.0f}, LuxLocaleEnv::bidi_isolate_ltr("Ctrl+K")}.emit(out, pal, dpi);
        LuxKeycap{{kc2_x, y0 + 4.0f, 54.0f, 20.0f}, LuxLocaleEnv::bidi_isolate_ltr("Ctrl+,")}.emit(out, pal, dpi);

        // Card 1: Core controls + Dual-Semantic Switches + QuotaRing + Avatar + Clamped Progress
        const float y1 = y0 + 38.0f;
        LuxCard{{cx, y1, cw, 146.0f}, tokens::metrics::kCardRadius, false, false}.emit(out, pal, dpi);
        const float av_cx = is_rtl ? (cx + cw - 32.0f) : (cx + 32.0f);
        const float dot_cx = is_rtl ? (cx + cw - 62.0f) : (cx + 62.0f);
        const float b1_x = is_rtl ? (cx + cw - 76.0f - 72.0f) : (cx + 76.0f);
        const float b2_x = is_rtl ? (b1_x - 8.0f - 94.0f) : (cx + 156.0f);
        const float ring_cx = is_rtl ? (cx + 34.0f) : (cx + cw - 34.0f);
        LuxAvatar{av_cx, y1 + 30.0f, 32.0f, "JV", &icons::kJvsMarkMono,
                  &icons::kThirdPartyFeishu, StatusTone::Success, false, dir}.emit(out, pal, dpi);
        LuxStatusDot{dot_cx, y1 + 30.0f, StatusTone::Success, true}.emit(out, pal);
        LuxBadge{{b1_x, y1 + 19.0f, 72.0f, 22.0f}, LuxLocaleEnv::bidi_isolate_ltr("12 ms"),
                 StatusTone::Success, true}.emit(out, pal, dpi);
        LuxBadge{{b2_x, y1 + 19.0f, 94.0f, 22.0f}, LuxLocaleEnv::bidi_isolate_ltr("14.6 MB/s"),
                 StatusTone::Info, true}.emit(out, pal, dpi);
        LuxQuotaRing{ring_cx, y1 + 30.0f, 15.0f, 2.5f, 76, false, true}.emit(out, pal);
        LuxProgressBar{{cx + 16.0f, y1 + 56.0f, (std::max)(120.0f, cw - 32.0f), tokens::metrics::kProgressBarHeight},
                       0.68f, StatusTone::Info, dir}.emit(out, pal);

        const float input_w = (std::min)(240.0f, cw * 0.42f);
        const float input_x = is_rtl ? (cx + cw - 16.0f - input_w) : (cx + 16.0f);
        LuxTextInput input{kHitSearchInput, {input_x, y1 + 68.0f, input_w, tokens::metrics::kInputHeight},
                           search_text, tr("search"), ime_comp, "",
                           search_focused ? InteractionState::FocusVisible : InteractionState::Default,
                           dir, &icons::kUiSearch};
        input.emit(out, pal, dpi);

        const float sw_w = tokens::metrics::kSwitchStdW;
        const float sw1_x = is_rtl ? (input_x - 18.0f - sw_w) : (input.bounds.right() + 18.0f);
        const float sw2_x = is_rtl ? (sw1_x - 14.0f - sw_w) : (sw1_x + sw_w + 14.0f);
        LuxSwitch{kHitMonoSwitch, sw1_x, y1 + 74.0f, mono_switch_on, SwitchSize::Standard,
                  InteractionState::Default, dir, SwitchTone::Monochrome}.emit(out, pal, dpi);
        LuxSwitch{kHitGreenSwitch, sw2_x, y1 + 74.0f, green_switch_on, SwitchSize::Standard,
                  InteractionState::Default, dir, SwitchTone::SemanticGreen}.emit(out, pal, dpi);

        LuxSlider{kHitEffortSlider, {cx + 16.0f, y1 + 108.0f, (std::max)(180.0f, cw - 32.0f), 32.0f},
                  {tr("aiThinkingLow"), tr("aiThinkingMedium"), tr("aiThinkingHigh"), tr("aiThinkingXhigh")},
                  effort_level, dir}.emit(out, pal, dpi);

        // Card 2: Multi-Color Vector Flags + RTL-mirrored directional icons + Vector QR Code (mirrored in RTL)
        const float y2 = y1 + 156.0f;
        const float qr_size = 136.0f;
        const float main_w = (std::max)(240.0f, cw - qr_size - 12.0f);
        const float main_x = is_rtl ? (cx + qr_size + 12.0f) : cx;
        const float qr_x = is_rtl ? cx : (cx + main_w + 12.0f);

        LuxCard{{main_x, y2, main_w, 64.0f}, tokens::metrics::kCardRadius, false, false}.emit(out, pal, dpi);
        const std::array<const tokens::VectorIcon*, 14> kFlags{
            &icons::kFlagCn, &icons::kFlagUs, &icons::kFlagJp, &icons::kFlagSg,
            &icons::kFlagKr, &icons::kFlagIl, &icons::kFlagGb, &icons::kFlagDe,
            &icons::kFlagFr, &icons::kFlagAe, &icons::kFlagBr, &icons::kFlagCa,
            &icons::kFlagAu, &icons::kFlagCh};
        for (size_t i = 0; i < kFlags.size(); ++i) {
            const float step = static_cast<float>(i) * 35.0f;
            const float fx = is_rtl ? (main_x + main_w - 14.0f - 27.0f - step) : (main_x + 14.0f + step);
            if (is_rtl ? (fx < main_x + 10.0f) : (fx + 27.0f > main_x + main_w - 10.0f)) break;
            RenderCmd fl{};
            fl.kind = CmdKind::SvgIcon;
            fl.icon = kFlags[i];
            fl.rect = {fx, y2 + 11.0f, 27.0f, 18.0f};
            fl.fill = pal.text_primary;
            out.push_cmd(std::move(fl));
        }
        const std::array<const tokens::VectorIcon*, 6> kDirIcons{
            &icons::kUiBack, &icons::kUiForward, &icons::kUiSend,
            &icons::kUiReply, &icons::kUiUndo, &icons::kUiExternalLink};
        for (size_t i = 0; i < kDirIcons.size(); ++i) {
            const float step = static_cast<float>(i) * 28.0f;
            const float ix = is_rtl ? (main_x + main_w - 14.0f - 16.0f - step) : (main_x + 14.0f + step);
            RenderCmd ic{};
            ic.kind = CmdKind::SvgIcon;
            ic.icon = kDirIcons[i];
            ic.rect = {ix, y2 + 39.0f, 16.0f, 16.0f};
            ic.fill = pal.text_secondary;
            ic.direction = dir;
            ic.direction_override = true;
            out.push_cmd(std::move(ic));
        }
        LuxQrCode{{qr_x, y2, qr_size, qr_size}, "lux://pair/win11-v2"}.emit(out, pal, dpi);

        LuxFilterBar{kHitFilterBase, {main_x, y2 + 72.0f, main_w, 28.0f},
                     {tr("opLogAll"), tr("opLogHuman"), tr("opLogAi"), tr("opLogHighRisk")},
                     active_filter, false, 0U, "", "", false, dir}.emit(out, pal, dpi);

        LuxTable tbl{};
        tbl.bounds = {main_x, y2 + 108.0f, main_w, 0.0f};
        tbl.header_height = 30.0f;
        tbl.row_height = 34.0f;
        tbl.direction = dir;
        tbl.columns = {{tr("settingsAiModels"), 1.6f, TextAlign::Start, false},
                       {tr("quotaRemaining"), 1.0f, TextAlign::End, true},
                       {tr("tvConnected"), 1.0f, TextAlign::End, false}};
        tbl.rows = {
            {301U, {LuxLocaleEnv::bidi_isolate_ltr("OpenAI · gpt-5.4"), LuxLocaleEnv::bidi_isolate_ltr("82%"), tr("tvConnected")}, &icons::kThirdPartyOpenai, StatusTone::Success, false},
            {302U, {LuxLocaleEnv::bidi_isolate_ltr("Anthropic · Claude"), LuxLocaleEnv::bidi_isolate_ltr("24%"), tr("quotaCooldown")}, &icons::kThirdPartyClaude, StatusTone::Warning, false},
            {303U, {LuxLocaleEnv::bidi_isolate_ltr("Google · Gemini"), LuxLocaleEnv::bidi_isolate_ltr("9%"), tr("quotaRateLimit")}, &icons::kThirdPartyGemini, StatusTone::Danger, false},
        };
        tbl.emit(out, pal, dpi);

        // Row 3: Compact MarkdownView + flx TrayPopover (ends at y=594, leaving >=18px clear above FAB at y=612)
        const float y3 = tbl.bounds.y + tbl.total_height() + 12.0f;
        const float row3_h = 112.0f;
        const float tray_w = tokens::metrics::kTrayPopoverWidth;
        const float md_w = (std::max)(180.0f, cw - tray_w - 16.0f);
        const float md_x = is_rtl ? (cx + tray_w + 16.0f) : cx;
        const float tray_x = is_rtl ? cx : (cx + cw - tray_w);
        LuxMarkdownView{{md_x, y3, md_w, row3_h},
                        "# " + tr("settingsAbout") + "\n- " + tr("aboutPrivacy") + "\n---\n```cpp\nlux::tokens::kVersion\n```",
                        dir}.emit(out, pal, dpi);
        if (cw >= 360.0f) {
            LuxTrayPopover tray{};
            tray.bounds = {tray_x, y3, tray_w, row3_h};
            tray.title = LuxLocaleEnv::bidi_isolate_ltr("flx");
            tray.status_text = LuxLocaleEnv::bidi_isolate_ltr("24 ms · 14.6 MB/s");
            tray.open_label = tr("settings");
            tray.master_enabled = green_switch_on;
            tray.theme_mode = theme_mode;
            tray.direction = dir;
            tray.emit(out, pal, dpi);
        }
    }

    void build_frame(RenderList& out, const ShellLayout& layout, const Palette& pal,
                     float dpi_scale, const FloatingOrbSnapshot& orb_snap) {
        out.set_locale(locale);
        const Direction dir = locale.direction();
        out.direction = dir;

        if (settings_mode && settings != nullptr) {
            lux::suite::sync_settings_display(settings, pal.theme == ResolvedTheme::Dark, dpi_scale);
            lux::suite::build_settings_render_list(settings, out, layout.viewport.width, layout.viewport.height, true);
            emit_caption_icons(out, layout, pal);
            return;
        }

        const Rect& sb = layout.sidebar_rect;
        const Rect& cv = layout.canvas_rect;
        const float mark_x = layout.sidebar_collapsed ? (sb.center_x() - 14.0f)
                                                      : (dir == Direction::Rtl ? (sb.right() - 38.0f) : (sb.x + 10.0f));
        RenderCmd brand_mark{};
        brand_mark.kind = CmdKind::SvgIcon;
        brand_mark.icon = &icons::kJvsMarkMono;
        brand_mark.rect = {mark_x, 14.0f, 28.0f, 28.0f};
        brand_mark.fill = pal.text_primary;
        out.push_cmd(brand_mark);
        out.push_hit({HitTargetKind::BrandLogo, 1U, brand_mark.rect, CursorKind::Pointer});

        if (!layout.sidebar_collapsed) {
            RenderCmd brand_txt{};
            brand_txt.kind = CmdKind::Text;
            brand_txt.rect = {(dir == Direction::Rtl) ? (sb.x + 10.0f) : (mark_x + 34.0f), 14.0f,
                              std::max(0.0f, sb.width - 52.0f), 28.0f};
            brand_txt.text = LuxLocaleEnv::bidi_isolate_ltr("jvs");
            brand_txt.font_size = 15.0f;
            brand_txt.font_weight = FontWeight::SemiBold;
            brand_txt.fill = pal.text_primary;
            brand_txt.direction = dir;
            brand_txt.direction_override = true;
            out.push_cmd(brand_txt);
        }

        const std::array<std::string_view, 4> kNavKeys{"settingsGeneral", "settingsAiModels", "settingsMcpCli", "settingsAdvanced"};
        const std::array<const tokens::VectorIcon*, 4> kNavIcons{&icons::kUiHome, &icons::kUiAiSpark, &icons::kUiMesh, &icons::kUiSettingsAdvanced};
        for (uint32_t i = 0; i < 4U; ++i) {
            LuxNavItem{kHitNavBase + i, {sb.x + 8.0f, 54.0f + static_cast<float>(i) * 40.0f, sb.width - 16.0f, 36.0f},
                       tr(kNavKeys[i]), i == active_nav, false, layout.sidebar_collapsed, kNavIcons[i], dir}.emit(out, pal);
        }

        if (layout.footer.visible) {
            LuxNavItem{kHitFeedback, layout.footer.feedback_rect, tr("feedback"), false, false,
                       layout.sidebar_collapsed, &icons::kUiFeedback, dir}.emit(out, pal);
            LuxNavItem{kHitSettings, layout.footer.settings_rect, tr("settings"), false, false,
                       layout.sidebar_collapsed, &icons::kUiSettings, dir}.emit(out, pal);
            if (layout.footer.show_theme_segmented) {
                LuxSegmentedControl tseg{};
                tseg.bounds = layout.footer.theme_seg_rect;
                tseg.icons = {&icons::kUiThemeSystem, &icons::kUiThemeLight, &icons::kUiThemeDark};
                tseg.active_index = static_cast<size_t>(theme_mode);
                tseg.direction = dir;
                tseg.base_id = kHitThemeSegBase;
                tseg.emit(out, pal, dpi_scale);
            } else if (layout.footer.show_collapsed_theme_btn) {
                const Rect& cr = layout.footer.collapsed_theme_btn_rect;
                RenderCmd bg{};
                bg.kind = CmdKind::FillRoundedRect;
                bg.rect = cr;
                bg.radius = tokens::clamp_corner_radius(tokens::metrics::kNavItemRadius, cr.width, cr.height);
                bg.fill = pal.nav_hover;
                out.push_cmd(std::move(bg));
                const float isz = tokens::metrics::kCollapsedThemeIconSize;
                RenderCmd glyph{};
                glyph.kind = CmdKind::SvgIcon;
                glyph.icon = current_theme_icon();
                glyph.rect = {cr.center_x() - isz * 0.5f, cr.center_y() - isz * 0.5f, isz, isz};
                glyph.fill = pal.text_primary;
                out.push_cmd(std::move(glyph));
                out.push_hit({HitTargetKind::CollapsedThemeBtn, kHitCollapsedTheme, cr, CursorKind::Pointer});
            }
        }

        scroll.viewport = cv;
        scroll.set_content_height(612.0f);
        scroll.begin_clip(out);
        emit_workspace_canvas(out, cv, pal, dpi_scale, dir);
        scroll.end_clip_and_emit_scrollbar(out, pal, dir);

        const float orb_d = tokens::metrics::kFloatingOrbDiameter * orb_snap.orb_scale;
        const Rect orb_rect{(dir == Direction::Rtl) ? (cv.x + 20.0f) : (cv.right() - orb_d - 20.0f),
                            cv.bottom() - orb_d - 16.0f, orb_d, orb_d};
        RenderCmd orb_cmd{};
        orb_cmd.kind = CmdKind::FillCircle;
        orb_cmd.rect = orb_rect;
        orb_cmd.radius = orb_d * 0.5f;
        orb_cmd.fill = pal.orb_bg;
        orb_cmd.border = {tokens::metrics::hairline_px(dpi_scale), pal.orb_border};
        out.push_cmd(std::move(orb_cmd));
        RenderCmd orb_mark{};
        orb_mark.kind = CmdKind::SvgIcon;
        orb_mark.icon = &icons::kJvsMarkMono;
        orb_mark.rect = {orb_rect.center_x() - 12.0f, orb_rect.center_y() - 12.0f, 24.0f, 24.0f};
        orb_mark.fill = pal.text_primary;
        out.push_cmd(std::move(orb_mark));
        out.push_hit({HitTargetKind::FloatingOrb, kHitFloatingOrb, orb_rect, CursorKind::Pointer});

        emit_caption_icons(out, layout, pal);
        modal.direction = dir;
        modal.emit(out, pal, layout.viewport, dpi_scale);
        toasts.emit(out, pal, layout.viewport, dpi_scale);
    }
};

} // namespace lux::showcase
