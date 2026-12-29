// SPDX-License-Identifier: MIT OR Apache-2.0
#include "lux_d2d_commands.hpp"
#include "lux_suite_tokens.hpp"
#include "lux_win_suite.h"

#include <algorithm>
#include <array>
#include <string>

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <dwmapi.h>
#include <shellapi.h>
#include <windows.h>
#endif

using namespace lux::suite_tokens;
using namespace lux::d2d;

namespace {

#ifdef _WIN32
void configure_win32_tray_popover(HWND hwnd, bool is_dark) {
    if (!hwnd) return;
    const BOOL dark_val = is_dark ? TRUE : FALSE;
    (void)DwmSetWindowAttribute(hwnd, 20 /* DWMWA_USE_IMMERSIVE_DARK_MODE */, &dark_val, sizeof(dark_val));
    const DWORD corner = MaterialSpec::kDwmCornerPreferenceRound;
    (void)DwmSetWindowAttribute(hwnd, 33 /* DWMWA_WINDOW_CORNER_PREFERENCE */, &corner, sizeof(corner));
}
#endif

} // namespace

struct LuxTrayPopoverHost {
    LuxTrayAppKind kind = LUX_TRAY_FLX;
    bool is_dark = true;
    float dpi_scale = 2.0f;
    LuxThemeModeC theme_mode = LUX_THEME_SYSTEM;
    float popover_width = Metrics::kFlxTrayPopoverWidth;
    std::string title = "flx";
    std::string status_text = "Ready";
    bool active_toggle = false;
};

LuxTrayPopoverHost* lux_tray_popover_create(LuxTrayAppKind kind, bool is_dark, float dpi_scale) {
    auto* host = new LuxTrayPopoverHost{};
    host->kind = kind;
    host->is_dark = is_dark;
    host->dpi_scale = std::max(1.0f, dpi_scale);
    host->popover_width = (kind == LUX_TRAY_FLX)
                              ? Metrics::kFlxTrayPopoverWidth
                              : Metrics::kEmoTrayPopoverWidth;
    host->title = (kind == LUX_TRAY_FLX) ? "flx" : "emo";
#ifdef _WIN32
    configure_win32_tray_popover(nullptr, is_dark);
#endif
    return host;
}

void lux_tray_popover_destroy(LuxTrayPopoverHost* host) { delete host; }

float lux_tray_popover_width(const LuxTrayPopoverHost* host) {
    return host ? host->popover_width : Metrics::kFlxTrayPopoverWidth;
}

void lux_tray_popover_set_theme(LuxTrayPopoverHost* host, LuxThemeModeC mode, bool system_dark) {
    if (!host) return;
    host->theme_mode = mode;
    host->is_dark = (mode == LUX_THEME_DARK) || (mode == LUX_THEME_SYSTEM && system_dark);
}

void lux_tray_popover_set_summary(LuxTrayPopoverHost* host, const char* title,
                                  const char* status_text, bool active_toggle) {
    if (!host) return;
    if (title) host->title = title;
    if (status_text) host->status_text = status_text;
    host->active_toggle = active_toggle;
}

LuxRectC lux_tray_popover_anchor_rect(const LuxTrayPopoverHost* host, float anchor_x, float anchor_y,
                                      float work_w, float work_h, float pop_h) {
    const float w = host ? host->popover_width : Metrics::kFlxTrayPopoverWidth;
    const float h = std::max(Metrics::kTrayPopoverFooterHeight * 2.0f, pop_h);
    const float margin = Metrics::kTrayPopoverScreenMargin;
    const float max_x = std::max(margin, work_w - w - margin);
    const float max_y = std::max(margin, work_h - h - margin);
    const float x = std::clamp(anchor_x - w * 0.5f, margin, max_x);
    // Anchor above Windows taskbar when near bottom work area
    const float preferred_y = (anchor_y - h - margin >= margin)
                                  ? (anchor_y - h - margin)
                                  : (anchor_y + margin);
    const float y = std::clamp(preferred_y, margin, max_y);
    return LuxRectC{x, y, w, h};
}

LuxCmdList* lux_tray_popover_build_d2d(const LuxTrayPopoverHost* host, float height) {
    CommandBuilder b;
    if (!host || height <= 0.0f) return wrap_commands(b);
    const Palette p = LuxTokens::palette(host->is_dark);
    const float bw = LuxTokens::hairline(host->dpi_scale);
    const float w = host->popover_width;

    // 100% opaque solid popover surface (SSOT: alpha == 1.0, never translucent text bleed)
    ColorRgba bg = p.bg_elevated;
    bg.a = MaterialSpec::kPopupRequiredOpacity;
    b.fill_rounded(0.0f, 0.0f, w, height, Metrics::kRadiusCard, bg, "tray.popover.surface");
    b.stroke_rounded(0.0f, 0.0f, w, height, Metrics::kRadiusCard, bw, p.border_strong, "tray.popover.border");

    // Header row: title + status + master monochrome switch (Strategy B)
    const float pad = Metrics::kSpace4;
    b.draw_text(pad, pad, w - pad * 2.0f - Metrics::kSwitchWidth, Metrics::kBtnXsHeight,
                host->title, Typography::kSectionTitle, p.text_primary, true, false, "tray.header.title");
    b.draw_text(pad, pad + Metrics::kBtnXsHeight, w - pad * 2.0f - Metrics::kSwitchWidth, Metrics::kBtnXsHeight,
                host->status_text, Typography::kCaption, p.text_secondary, false, true, "tray.header.status");

    const float sw_x = w - pad - Metrics::kSwitchWidth;
    const float sw_y = pad + Metrics::kSpace1;
    b.fill_rounded(sw_x, sw_y, Metrics::kSwitchWidth, Metrics::kSwitchHeight, Metrics::kRadiusPill,
                   host->active_toggle ? p.pill_active : p.switch_off, "tray.switch.track");
    const float knob_x = host->active_toggle
                             ? (sw_x + Metrics::kSwitchWidth - Metrics::kSwitchKnob - Metrics::kSegPadding)
                             : (sw_x + Metrics::kSegPadding);
    b.fill_rounded(knob_x, sw_y + Metrics::kSegPadding, Metrics::kSwitchKnob, Metrics::kSwitchKnob,
                   Metrics::kRadiusPill,
                   host->active_toggle ? p.pill_active_text : p.switch_knob_off, "tray.switch.knob");

    // Standard .mb-foot footer (SSOT: Left Open Main Window + Feedback | Right 28px 3-state theme seg)
    const float foot_y = std::max(pad * 3.0f, height - Metrics::kTrayPopoverFooterHeight);
    b.line(0.0f, foot_y, w, foot_y, bw, p.border, false, "tray.footer.divider");

    const float item_y = foot_y + (Metrics::kTrayPopoverFooterHeight - Metrics::kToolbarControlHeight) * 0.5f;
    b.draw_text(pad, item_y, Metrics::kTrayFooterOpenBtnWidth, Metrics::kToolbarControlHeight, "Open",
                Typography::kCaption, p.text_secondary, false, false, "tray.footer.open_main");
    b.fill_rounded(pad + Metrics::kTrayFooterOpenBtnWidth + Metrics::kSpace1, item_y,
                   Metrics::kToolbarControlHeight, Metrics::kToolbarControlHeight,
                   Metrics::kRadiusSeg, p.nav_hover, "tray.footer.feedback_btn");

    // 3-state theme segmented control (height === 28px, 0.5px outer border, borderless active thumb)
    const float seg_w = Metrics::kTrayFooterThemeSegWidth;
    const float seg_x = w - pad - seg_w;
    b.fill_rounded(seg_x, item_y, seg_w, Metrics::kSegHeight, Metrics::kRadiusSeg,
                   p.bg_track, "tray.footer.theme_seg");
    b.stroke_rounded(seg_x, item_y, seg_w, Metrics::kSegHeight, Metrics::kRadiusSeg,
                     bw, p.seg_border, "tray.footer.theme_seg.border");

    const float inner_w = (seg_w - Metrics::kSegPadding * 2.0f - Metrics::kSegGap * 2.0f) / 3.0f;
    const float inner_h = Metrics::kSegHeight - Metrics::kSegPadding * 2.0f;
    const int active_idx = static_cast<int>(host->theme_mode);
    const float thumb_x = seg_x + Metrics::kSegPadding + static_cast<float>(active_idx) * (inner_w + Metrics::kSegGap);
    b.fill_rounded(thumb_x, item_y + Metrics::kSegPadding, inner_w, inner_h,
                   Metrics::kRadiusSegThumb, p.seg_thumb, "tray.footer.theme_seg.thumb");

    return wrap_commands(b);
}
