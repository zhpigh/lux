#pragma once
// Clean-room MIT / Apache-2.0 — Lux UI Windows 11 Native Core (C++20)
// Semantic Token & Component Metrics SSOT (1:1 with tokens/lux-tokens.json,
// jvs-global-visual-standard.md, unified-component-metrics-ssot.md).

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <string_view>
#include "../../../tokens/generated/windows/lux_icon_tokens.hpp"

namespace lux {

enum class AppBrand : uint8_t {
    Ori = 0,
    Emo = 1,
    Flx = 2,
    Mgo = 3,
    MgoMirror = 4,
    Sen = 5,
    Jvs = 6,
    Neo = 7,
};

enum class ThemeMode : uint8_t {
    System = 0,
    Light = 1,
    Dark = 2,
};

enum class ResolvedTheme : uint8_t {
    Dark = 0,
    Light = 1,
};

enum class Direction : uint8_t {
    Ltr = 0,
    Rtl = 1,
};

enum class CursorKind : uint8_t {
    Arrow = 0,
    Pointer = 1,
    IBeam = 2,
    EwResize = 3, // Unified resizer cursor (NEVER col-resize).
    NotAllowed = 4,
};

constexpr ResolvedTheme resolve_theme(ThemeMode mode, bool system_is_dark) noexcept {
    switch (mode) {
        case ThemeMode::System:
            return system_is_dark ? ResolvedTheme::Dark : ResolvedTheme::Light;
        case ThemeMode::Light:
            return ResolvedTheme::Light;
        case ThemeMode::Dark:
            return ResolvedTheme::Dark;
    }
    return ResolvedTheme::Dark;
}

constexpr ThemeMode cycle_theme_mode(ThemeMode mode) noexcept {
    switch (mode) {
        case ThemeMode::System:
            return ThemeMode::Light;
        case ThemeMode::Light:
            return ThemeMode::Dark;
        case ThemeMode::Dark:
            return ThemeMode::System;
    }
    return ThemeMode::System;
}

constexpr std::string_view brand_slug(AppBrand brand) noexcept {
    switch (brand) {
        case AppBrand::Ori: return "ori";
        case AppBrand::Emo: return "emo";
        case AppBrand::Flx: return "flx";
        case AppBrand::Mgo: return "mgo";
        case AppBrand::MgoMirror: return "mgo-mirror";
        case AppBrand::Sen: return "sen";
        case AppBrand::Jvs: return "jvs";
        case AppBrand::Neo: return "neo";
    }
    return "jvs";
}

struct ColorRgba {
    uint8_t r = 0;
    uint8_t g = 0;
    uint8_t b = 0;
    uint8_t a = 255;

    static constexpr ColorRgba rgb(uint8_t red, uint8_t green, uint8_t blue) noexcept {
        return {red, green, blue, 255};
    }

    static constexpr ColorRgba rgba(uint8_t red, uint8_t green, uint8_t blue, uint8_t alpha) noexcept {
        return {red, green, blue, alpha};
    }

    static constexpr ColorRgba transparent() noexcept {
        return {0, 0, 0, 0};
    }

    constexpr bool is_opaque() const noexcept { return a == 255; }
    constexpr float alpha_f() const noexcept { return static_cast<float>(a) / 255.0f; }
    constexpr float r_f() const noexcept { return static_cast<float>(r) / 255.0f; }
    constexpr float g_f() const noexcept { return static_cast<float>(g) / 255.0f; }
    constexpr float b_f() const noexcept { return static_cast<float>(b) / 255.0f; }

    constexpr uint32_t to_colorref() const noexcept {
        return static_cast<uint32_t>(r) |
               (static_cast<uint32_t>(g) << 8U) |
               (static_cast<uint32_t>(b) << 16U);
    }

    constexpr bool operator==(const ColorRgba&) const noexcept = default;
};

struct Palette {
    ResolvedTheme theme;
    ColorRgba bg_canvas;           // 100% opaque right canvas (#0A0A0A / #FAFAFB)
    ColorRgba bg_sidebar_fallback; // Fallback sidebar (#111111 / #F6F7F9); Win11 Mica uses transparent
    ColorRgba bg_card;             // Static card (#161616 / #FFFFFF)
    ColorRgba card_top_highlight;  // Dark inset 0.5px highlight
    ColorRgba card_shadow;         // Light subtle drop shadow
    ColorRgba bg_card_2;           // Secondary surface / button bg (#1F1F1F / #F4F5F8)
    ColorRgba bg_expand;           // Nested expand surface (#0E0E0E / #F5F6F8)
    ColorRgba btn_hover;           // Secondary button hover (#2A2A2A / #ECEEF2)
    ColorRgba bg_track;            // Recessed segmented track (#0E0E0E / #ECEEF2)
    ColorRgba bg_elevated;         // 100% opaque PopMenu / Modal / Drawer / Toast (#222224 / #FFFFFF)
    ColorRgba seg_thumb;           // Active segmented thumb (#2A2A2A / #FFFFFF)
    ColorRgba seg_outer_border;    // Delicate 0.5px outer hairline on .seg
    ColorRgba seg_thumb_highlight; // Inset highlight on active thumb
    ColorRgba seg_thumb_shadow;    // Subtle shadow on active thumb
    ColorRgba text_primary;        // Crisp primary text (#F5F5F5 / #0F1115)
    ColorRgba text_secondary;      // Clear secondary text (#B5B5B5 / #454B54)
    ColorRgba text_muted;          // Muted metadata text (#888888 / #68707C)
    ColorRgba border;              // Standard hairline border
    ColorRgba border_strong;       // Emphasized hairline border
    ColorRgba nav_hover;           // Sidebar nav hover
    ColorRgba nav_active;          // Sidebar nav active
    ColorRgba switch_off;          // Switch OFF track
    ColorRgba switch_knob_off;     // Switch OFF knob (#9A9A9A / #FFFFFF)
    ColorRgba pill_active;         // Strategy-B primary CTA & ON switch (#F5F5F5 / #111318)
    ColorRgba pill_active_text;    // Strategy-B CTA text & ON knob (#0A0A0A / #FFFFFF)
    ColorRgba status_green;        // Jewelry green (#30D158 / #248A3D)
    ColorRgba status_blue;         // Jewelry blue (#64D2FF / #0071E3)
    ColorRgba status_yellow;       // Jewelry amber (#FFD60A / #B25000)
    ColorRgba status_red;          // Jewelry red (#FF453A / #D70015)
    ColorRgba orb_bg;              // Floating orb background (#141416 / #FFFFFF)
    ColorRgba orb_border;          // Floating orb hairline
    ColorRgba scrim;               // Modal backdrop scrim

    constexpr ColorRgba sidebar_surface(bool mica_enabled) const noexcept {
        return mica_enabled ? ColorRgba::transparent() : bg_sidebar_fallback;
    }
};

namespace tokens {

inline constexpr Palette kDarkPalette{
    .theme = ResolvedTheme::Dark,
    .bg_canvas = ColorRgba::rgb(0x0A, 0x0A, 0x0A),
    .bg_sidebar_fallback = ColorRgba::rgb(0x11, 0x11, 0x11),
    .bg_card = ColorRgba::rgb(0x16, 0x16, 0x16),
    .card_top_highlight = ColorRgba::rgba(255, 255, 255, 15),
    .card_shadow = ColorRgba::transparent(),
    .bg_card_2 = ColorRgba::rgb(0x1F, 0x1F, 0x1F),
    .bg_expand = ColorRgba::rgb(0x0E, 0x0E, 0x0E),
    .btn_hover = ColorRgba::rgb(0x2A, 0x2A, 0x2A),
    .bg_track = ColorRgba::rgb(0x0E, 0x0E, 0x0E),
    .bg_elevated = ColorRgba::rgb(0x22, 0x22, 0x24),
    .seg_thumb = ColorRgba::rgb(0x2A, 0x2A, 0x2A),
    .seg_outer_border = ColorRgba::rgba(255, 255, 255, 20),
    .seg_thumb_highlight = ColorRgba::rgba(255, 255, 255, 26),
    .seg_thumb_shadow = ColorRgba::rgba(0, 0, 0, 71),
    .text_primary = ColorRgba::rgb(0xF5, 0xF5, 0xF5),
    .text_secondary = ColorRgba::rgb(0xB5, 0xB5, 0xB5),
    .text_muted = ColorRgba::rgb(0x88, 0x88, 0x88),
    .border = ColorRgba::rgba(255, 255, 255, 28),
    .border_strong = ColorRgba::rgba(255, 255, 255, 43),
    .nav_hover = ColorRgba::rgba(255, 255, 255, 15),
    .nav_active = ColorRgba::rgba(255, 255, 255, 28),
    .switch_off = ColorRgba::rgba(255, 255, 255, 56),
    .switch_knob_off = ColorRgba::rgb(0x9A, 0x9A, 0x9A),
    .pill_active = ColorRgba::rgb(0xF5, 0xF5, 0xF5),
    .pill_active_text = ColorRgba::rgb(0x0A, 0x0A, 0x0A),
    .status_green = ColorRgba::rgb(0x30, 0xD1, 0x58),
    .status_blue = ColorRgba::rgb(0x64, 0xD2, 0xFF),
    .status_yellow = ColorRgba::rgb(0xFF, 0xD6, 0x0A),
    .status_red = ColorRgba::rgb(0xFF, 0x45, 0x3A),
    .orb_bg = ColorRgba::rgb(0x14, 0x14, 0x16),
    .orb_border = ColorRgba::rgba(255, 255, 255, 36),
    .scrim = ColorRgba::rgba(0, 0, 0, 128),
};

inline constexpr Palette kLightPalette{
    .theme = ResolvedTheme::Light,
    .bg_canvas = ColorRgba::rgb(0xFA, 0xFA, 0xFB),
    .bg_sidebar_fallback = ColorRgba::rgb(0xF6, 0xF7, 0xF9),
    .bg_card = ColorRgba::rgb(0xFF, 0xFF, 0xFF),
    .card_top_highlight = ColorRgba::transparent(),
    .card_shadow = ColorRgba::rgba(15, 23, 42, 11),
    .bg_card_2 = ColorRgba::rgb(0xF4, 0xF5, 0xF8),
    .bg_expand = ColorRgba::rgb(0xF5, 0xF6, 0xF8),
    .btn_hover = ColorRgba::rgb(0xEC, 0xEE, 0xF2),
    .bg_track = ColorRgba::rgb(0xEC, 0xEE, 0xF2),
    .bg_elevated = ColorRgba::rgb(0xFF, 0xFF, 0xFF),
    .seg_thumb = ColorRgba::rgb(0xFF, 0xFF, 0xFF),
    .seg_outer_border = ColorRgba::rgba(15, 23, 42, 18),
    .seg_thumb_highlight = ColorRgba::transparent(),
    .seg_thumb_shadow = ColorRgba::rgba(15, 23, 42, 18),
    .text_primary = ColorRgba::rgb(0x0F, 0x11, 0x15),
    .text_secondary = ColorRgba::rgb(0x45, 0x4B, 0x54),
    .text_muted = ColorRgba::rgb(0x68, 0x70, 0x7C),
    .border = ColorRgba::rgba(15, 23, 42, 24),
    .border_strong = ColorRgba::rgba(15, 23, 42, 37),
    .nav_hover = ColorRgba::rgba(15, 23, 42, 11),
    .nav_active = ColorRgba::rgba(15, 23, 42, 20),
    .switch_off = ColorRgba::rgba(15, 23, 42, 46),
    .switch_knob_off = ColorRgba::rgb(0xFF, 0xFF, 0xFF),
    .pill_active = ColorRgba::rgb(0x11, 0x13, 0x18),
    .pill_active_text = ColorRgba::rgb(0xFF, 0xFF, 0xFF),
    .status_green = ColorRgba::rgb(0x24, 0x8A, 0x3D),
    .status_blue = ColorRgba::rgb(0x00, 0x71, 0xE3),
    .status_yellow = ColorRgba::rgb(0xB2, 0x50, 0x00),
    .status_red = ColorRgba::rgb(0xD7, 0x00, 0x15),
    .orb_bg = ColorRgba::rgb(0xFF, 0xFF, 0xFF),
    .orb_border = ColorRgba::rgba(15, 23, 42, 26),
    .scrim = ColorRgba::rgba(15, 23, 42, 72),
};

constexpr const Palette& palette_for(ResolvedTheme theme) noexcept {
    return theme == ResolvedTheme::Dark ? kDarkPalette : kLightPalette;
}

inline constexpr ColorRgba kResizerIdle = ColorRgba::transparent();
inline constexpr ColorRgba kResizerHover = ColorRgba::rgba(128, 128, 128, 46);  // 0.18
inline constexpr ColorRgba kResizerActive = ColorRgba::rgba(128, 128, 128, 71); // 0.28

inline constexpr ColorRgba kDestructiveFg = ColorRgba::rgb(0xFF, 0xFF, 0xFF);
inline constexpr ColorRgba kOverlayShadowSoft = ColorRgba::rgba(0, 0, 0, 80);   // Toast elevation
inline constexpr ColorRgba kOverlayShadowMd = ColorRgba::rgba(0, 0, 0, 96);     // PopMenu elevation
inline constexpr ColorRgba kOverlayShadowLg = ColorRgba::rgba(0, 0, 0, 110);    // Modal elevation

inline constexpr std::string_view kFontPrimary = "Segoe UI Variable";
inline constexpr std::string_view kFontCjkFallback = "Microsoft YaHei UI";
inline constexpr std::string_view kFontMono = "Cascadia Mono";

namespace metrics {
inline constexpr float kSidebarMainDefault = 156.0f;
inline constexpr float kSidebarMainMin = 118.0f;
inline constexpr float kSidebarMainMax = 240.0f;
inline constexpr float kSidebarMainCollapseThreshold = 96.0f;
inline constexpr float kSidebarMainCollapsed = 72.0f;

inline constexpr float kSidebarSettingsDefault = 184.0f;
inline constexpr float kSidebarSettingsEmoDefault = 204.0f;
inline constexpr float kSidebarSettingsMin = 156.0f;
inline constexpr float kSidebarSettingsMax = 260.0f;

inline constexpr float kResizerHitWidth = 6.0f;
inline constexpr float kResizerHalfOffset = 3.0f;
inline constexpr float kCaptionButtonWidth = 46.0f;
inline constexpr float kCaptionButtonHeight = 32.0f;
inline constexpr float kCaptionTitlebarHeight = 36.0f;

inline constexpr float kSegHeight = 28.0f;
inline constexpr float kSegPadding = 2.0f;
inline constexpr float kSegGap = 2.0f;
inline constexpr float kSegOuterRadius = 7.0f;
inline constexpr float kSegThumbRadius = 5.0f;
inline constexpr float kSegThumbBorder = 0.0f;
inline constexpr float kSegFontSize = 12.0f;

inline constexpr float kBtnXsHeight = 24.0f;
inline constexpr float kBtnSmHeight = 28.0f;
inline constexpr float kBtnMdHeight = 32.0f;
inline constexpr float kBtnLgHeight = 36.0f;
inline constexpr float kBtnRadius = 7.0f;
inline constexpr float kBtnXsRadius = 6.0f;
inline constexpr float kBtnXsPadX = 8.0f;
inline constexpr float kBtnSmPadX = 10.0f;
inline constexpr float kBtnMdPadX = 12.0f;
inline constexpr float kBtnLgPadX = 14.0f;

inline constexpr float kNavItemHeight = 36.0f;
inline constexpr float kNavItemRadius = 7.0f;
inline constexpr float kNavItemPadX = 10.0f;
inline constexpr float kNavIconSize = 18.0f;
inline constexpr float kNavIconStroke = 1.65f;
inline constexpr float kCollapsedThemeBtnSize = 36.0f;
inline constexpr float kCollapsedThemeIconSize = 17.0f;

inline constexpr float kSwitchStdW = 36.0f;
inline constexpr float kSwitchStdH = 20.0f;
inline constexpr float kSwitchStdKnob = 16.0f;
inline constexpr float kSwitchCompactW = 28.0f;
inline constexpr float kSwitchCompactH = 16.0f;
inline constexpr float kSwitchCompactKnob = 12.0f;

inline constexpr float kPopMenuRadius = 12.0f;
inline constexpr float kPopMenuCompactRadius = 8.0f;
inline constexpr float kPopMenuPadding = 4.0f;
inline constexpr float kPopMenuItemHeight = 32.0f;
inline constexpr float kPopMenuItemRadius = 8.0f;
inline constexpr float kPopMenuCaretHeight = 6.0f;
inline constexpr float kPopMenuCaretWidth = 12.0f;
inline constexpr float kPopMenuTriggerGap = 6.0f;

inline constexpr float kModalRadius = 16.0f;
inline constexpr float kModalConfirmWidth = 420.0f;
inline constexpr float kModalFormWidth = 520.0f;
inline constexpr float kModalMaxHeight = 720.0f;
inline constexpr float kModalMaxViewportRatio = 0.82f;

inline constexpr float kDrawerDefaultWidth = 420.0f;
inline constexpr float kDrawerMinWidth = 380.0f;
inline constexpr float kDrawerMaxWidth = 560.0f;
inline constexpr float kDrawerMaxViewportRatio = 0.45f;

inline constexpr float kCardRadius = 10.0f;
inline constexpr float kInputHeight = 32.0f;
inline constexpr float kInputRadius = 8.0f;
inline constexpr float kStatusDotSm = 6.0f;
inline constexpr float kStatusDotMd = 7.0f;
inline constexpr float kToastMaxWidth = 420.0f;
inline constexpr uint32_t kToastMaxVisible = 3U;
inline constexpr uint32_t kToastDefaultTtlMs = 3500U;
inline constexpr uint32_t kTooltipDelayMs = 300U;
inline constexpr float kProgressBarHeight = 2.0f;
inline constexpr float kBadgeHeight = 22.0f;
inline constexpr float kBadgePadX = 8.0f;
inline constexpr float kFloatingOrbDiameter = 48.0f;
inline constexpr float kFloatingOrbMarkSize = 24.0f;

inline constexpr float kHairlineRetinaThreshold = 2.0f;
inline constexpr float kHairlineRetinaPx = 0.5f;
inline constexpr float kHairlineStandardPx = 1.0f;
inline constexpr float kMaxNonHcBorderPx = 1.5f;

constexpr float hairline_px(float dpi_scale) noexcept {
    return dpi_scale >= kHairlineRetinaThreshold ? kHairlineRetinaPx : kHairlineStandardPx;
}

constexpr float physical_hairline_dip(float dpi_scale) noexcept {
    const float safe = dpi_scale > 0.25f ? dpi_scale : 1.0f;
    return 1.0f / safe;
}

constexpr bool is_valid_control_border(float border_px, bool high_contrast) noexcept {
    return high_contrast || border_px < kMaxNonHcBorderPx;
}
} // namespace metrics

namespace motion {
inline constexpr uint32_t kDurationInstantMs = 90U;
inline constexpr uint32_t kDurationFastMs = 150U;
inline constexpr uint32_t kDurationNormalMs = 200U;
inline constexpr uint32_t kDurationSlowMs = 260U;
inline constexpr uint32_t kDurationPageMaxMs = 320U;
inline constexpr uint32_t kReducedMotionMs = 0U;

inline constexpr float kSpringStiffness = 420.0f;
inline constexpr float kSpringDamping = 34.0f;
inline constexpr float kSpringMass = 0.9f;

inline constexpr uint32_t kSpiritThrottleMs = 1200U;
inline constexpr uint32_t kSpiritWinIconFrames = 10U;
inline constexpr uint32_t kOrbWakeDurationMs = 420U;
inline constexpr uint32_t kOrbWakeScaleDurationMs = 280U;
inline constexpr uint32_t kOrbReplyingRingMs = 480U;
inline constexpr uint32_t kOrbReplyingNodMs = 320U;
inline constexpr uint32_t kOrbApprovalPulseMs = 2400U;
} // namespace motion

} // namespace tokens
} // namespace lux
