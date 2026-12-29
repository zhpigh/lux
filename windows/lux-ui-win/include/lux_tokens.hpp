#pragma once
// Clean-room MIT / Apache-2.0 — Lux UI Windows 11 Native Core (C++20)
// Semantic Token, 4D Environment & Component Metrics SSOT (derived from
// tokens/generated/windows/{lux_tokens.hpp,lux_icon_tokens.hpp,lux_strings.hpp}).

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <string>
#include <string_view>

#include "../../../tokens/generated/windows/lux_tokens.hpp"
#if defined(__GNUC__) && !defined(__clang__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wmisleading-indentation"
#endif
#include "../../../tokens/generated/windows/lux_strings.hpp"
#if defined(__GNUC__) && !defined(__clang__)
#pragma GCC diagnostic pop
#endif

namespace lux {

using SwitchTone = tokens::SwitchTone;

enum class AppBrand : uint8_t { Ori = 0, Emo = 1, Flx = 2, Mgo = 3, MgoMirror = 4, Sen = 5, Jvs = 6, Neo = 7 };
enum class ThemeMode : uint8_t { System = 0, Light = 1, Dark = 2 };
enum class ResolvedTheme : uint8_t { Dark = 0, Light = 1 };
enum class Direction : uint8_t { Ltr = 0, Rtl = 1 };
enum class CursorKind : uint8_t { Arrow = 0, Pointer = 1, IBeam = 2, EwResize = 3, NotAllowed = 4 };

constexpr ResolvedTheme resolve_theme(ThemeMode mode, bool system_is_dark) noexcept {
    if (mode == ThemeMode::Light) return ResolvedTheme::Light;
    if (mode == ThemeMode::Dark) return ResolvedTheme::Dark;
    return system_is_dark ? ResolvedTheme::Dark : ResolvedTheme::Light;
}

constexpr ThemeMode cycle_theme_mode(ThemeMode mode) noexcept {
    switch (mode) {
        case ThemeMode::System: return ThemeMode::Light;
        case ThemeMode::Light: return ThemeMode::Dark;
        case ThemeMode::Dark: return ThemeMode::System;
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

    static constexpr ColorRgba rgb(uint8_t red, uint8_t green, uint8_t blue) noexcept { return {red, green, blue, 255}; }
    static constexpr ColorRgba rgba(uint8_t red, uint8_t green, uint8_t blue, uint8_t alpha) noexcept { return {red, green, blue, alpha}; }
    static constexpr ColorRgba from_token(tokens::Rgba c) noexcept { return {c.r, c.g, c.b, c.a_u8}; }
    static constexpr ColorRgba from_argb(uint32_t argb) noexcept {
        return {static_cast<uint8_t>((argb >> 16U) & 0xFFU), static_cast<uint8_t>((argb >> 8U) & 0xFFU),
                static_cast<uint8_t>(argb & 0xFFU), static_cast<uint8_t>((argb >> 24U) & 0xFFU)};
    }
    static constexpr ColorRgba transparent() noexcept { return {0, 0, 0, 0}; }

    constexpr bool is_opaque() const noexcept { return a == 255; }
    constexpr float alpha_f() const noexcept { return static_cast<float>(a) / 255.0f; }
    constexpr float r_f() const noexcept { return static_cast<float>(r) / 255.0f; }
    constexpr float g_f() const noexcept { return static_cast<float>(g) / 255.0f; }
    constexpr float b_f() const noexcept { return static_cast<float>(b) / 255.0f; }
    constexpr uint32_t to_colorref() const noexcept {
        return static_cast<uint32_t>(r) | (static_cast<uint32_t>(g) << 8U) | (static_cast<uint32_t>(b) << 16U);
    }
    constexpr bool operator==(const ColorRgba&) const noexcept = default;
};

struct Palette {
    ResolvedTheme theme;
    ColorRgba bg_canvas, bg_sidebar_fallback, bg_card, card_top_highlight, card_shadow;
    ColorRgba bg_card_2, bg_expand, btn_hover, bg_track, bg_elevated;
    ColorRgba seg_thumb, seg_outer_border, seg_thumb_highlight, seg_thumb_shadow;
    ColorRgba text_primary, text_secondary, text_muted, text_disabled;
    ColorRgba border, border_strong, nav_hover, nav_active, focus_ring;
    ColorRgba switch_off, switch_knob_off;
    ColorRgba switch_mono_on_track, switch_mono_on_knob, switch_mono_off_track, switch_mono_off_knob;
    ColorRgba switch_green_on_track, switch_green_on_knob;
    ColorRgba pill_active, pill_active_text;
    ColorRgba status_green, status_blue, status_yellow, status_red;
    ColorRgba status_green_soft, status_blue_soft, status_yellow_soft, status_red_soft;
    ColorRgba orb_bg, orb_border, scrim;

    constexpr ColorRgba sidebar_surface(bool mica_enabled) const noexcept {
        return mica_enabled ? ColorRgba::transparent() : bg_sidebar_fallback;
    }
};

namespace tokens {

constexpr lux::Palette from_generated_palette(ResolvedTheme resolved, const tokens::Palette& p) noexcept {
    auto ft = [](Rgba c) constexpr noexcept { return ColorRgba::from_token(c); };
    return lux::Palette{
        resolved, ft(p.bg_canvas), ft(p.bg_sidebar), ft(p.bg_card), ft(p.card_catchlight),
        resolved == ResolvedTheme::Light ? ft(p.shadow_ambient) : ColorRgba::transparent(),
        ft(p.bg_card_secondary), ft(p.bg_expand), ft(p.bg_card_secondary_hover), ft(p.bg_track), ft(p.bg_elevated),
        ft(p.seg_thumb), ft(p.seg_border), ft(p.seg_thumb_catchlight), ft(p.shadow_ambient),
        ft(p.text_primary), ft(p.text_secondary), ft(p.text_muted), ft(p.text_disabled),
        ft(p.border), ft(p.border_strong), ft(p.nav_hover), ft(p.nav_active), ft(p.focus_ring),
        ft(p.switch_off_track), ft(p.switch_off_knob),
        ft(p.switch_mono_on_track), ft(p.switch_mono_on_knob), ft(p.switch_mono_off_track), ft(p.switch_mono_off_knob),
        ft(p.switch_green_on_track), ft(p.switch_green_on_knob),
        ft(p.pill_active_bg), ft(p.pill_active_text),
        ft(p.status_success), ft(p.status_info), ft(p.status_warning), ft(p.status_danger),
        ft(p.status_success_soft), ft(p.status_info_soft), ft(p.status_warning_soft), ft(p.status_danger_soft),
        ft(p.orb_surface), ft(p.orb_border), ft(p.scrim),
    };
}

inline constexpr lux::Palette kDarkPalette = from_generated_palette(ResolvedTheme::Dark, kDark);
inline constexpr lux::Palette kLightPalette = from_generated_palette(ResolvedTheme::Light, kLight);
inline constexpr lux::Palette kDarkHighContrastPalette = from_generated_palette(ResolvedTheme::Dark, kDarkHighContrast);
inline constexpr lux::Palette kLightHighContrastPalette = from_generated_palette(ResolvedTheme::Light, kLightHighContrast);
inline constexpr lux::Palette kOledWatchPalette = from_generated_palette(ResolvedTheme::Dark, kOledWatch);

constexpr const lux::Palette& palette_for(ResolvedTheme theme, bool high_contrast = false) noexcept {
    if (high_contrast) return theme == ResolvedTheme::Dark ? kDarkHighContrastPalette : kLightHighContrastPalette;
    return theme == ResolvedTheme::Dark ? kDarkPalette : kLightPalette;
}

inline constexpr ColorRgba kResizerIdle = ColorRgba::transparent();
inline constexpr ColorRgba kResizerHover = ColorRgba::from_token(kDark.resizer_hover);
inline constexpr ColorRgba kResizerActive = ColorRgba::from_token(kDark.resizer_active);
inline constexpr ColorRgba kDestructiveFg = ColorRgba::from_token(kDark.text_on_oled);
inline constexpr ColorRgba kOverlayShadowSoft = ColorRgba::rgba(0, 0, 0, 80);
inline constexpr ColorRgba kOverlayShadowMd = ColorRgba::rgba(0, 0, 0, 96);
inline constexpr ColorRgba kOverlayShadowLg = ColorRgba::rgba(0, 0, 0, 110);

inline constexpr std::string_view kFontPrimary = "Segoe UI Variable";
inline constexpr std::string_view kFontCjkFallback = "Microsoft YaHei UI";
inline constexpr std::string_view kFontMono = "Cascadia Mono";

namespace metrics {
inline constexpr float kSidebarMainDefault = kSidebarDefaultWidth;
inline constexpr float kSidebarMainMin = kSidebarMinWidth;
inline constexpr float kSidebarMainMax = kSidebarMaxWidth;
inline constexpr float kSidebarMainCollapseThreshold = kSidebarCollapseThreshold;
inline constexpr float kSidebarMainCollapsed = kSidebarCollapsedWidth;
inline constexpr float kSidebarSettingsDefault = kSettingsSidebarDefaultWidth;
inline constexpr float kSidebarSettingsEmoDefault = kSettingsSidebarEmoWidth;
inline constexpr float kSidebarSettingsMin = kSettingsSidebarMinWidth;
inline constexpr float kSidebarSettingsMax = kSettingsSidebarMaxWidth;
inline constexpr float kResizerHalfOffset = 3.0f;
inline constexpr float kCaptionButtonWidth = 46.0f;
inline constexpr float kCaptionButtonHeight = 32.0f;
inline constexpr float kCaptionTitlebarHeight = 36.0f;

inline constexpr float kSegHeight = kSegmentHeight;
inline constexpr float kSegPadding = kSegmentPadding;
inline constexpr float kSegGap = kSegmentGap;
inline constexpr float kSegOuterRadius = kSegmentRadius;
inline constexpr float kSegThumbRadius = kSegmentThumbRadius;
inline constexpr float kSegThumbBorder = kSegmentThumbBorderWidth;
inline constexpr float kSegFontSize = 12.0f;

inline constexpr float kBtnXsHeight = kButtonXsHeight;
inline constexpr float kBtnSmHeight = kButtonSmHeight;
inline constexpr float kBtnMdHeight = kButtonMdHeight;
inline constexpr float kBtnLgHeight = 36.0f;
inline constexpr float kBtnRadius = kButtonMdRadius;
inline constexpr float kBtnXsRadius = kButtonXsRadius;
inline constexpr float kBtnXsPadX = kButtonXsPaddingX;
inline constexpr float kBtnSmPadX = kButtonSmPaddingX;
inline constexpr float kBtnMdPadX = kButtonMdPaddingX;
inline constexpr float kBtnLgPadX = 14.0f;

inline constexpr float kNavItemPadX = kNavItemPaddingX;
inline constexpr float kNavIconSize = kSidebarIconSize;
inline constexpr float kNavIconStroke = kSidebarIconStroke;
inline constexpr float kCollapsedThemeBtnSize = 36.0f;

inline constexpr float kSwitchStdW = kSwitchWidth;
inline constexpr float kSwitchStdH = kSwitchHeight;
inline constexpr float kSwitchStdKnob = kSwitchKnob;
inline constexpr float kSwitchCompactW = kSwitchCompactWidth;
inline constexpr float kSwitchCompactH = kSwitchCompactHeight;

inline constexpr float kPopMenuRadius = kRadiusMd;
inline constexpr float kPopMenuCompactRadius = kRadiusSm;
inline constexpr float kPopMenuPadding = kSpace1;
inline constexpr float kPopMenuItemHeight = 32.0f;
inline constexpr float kPopMenuItemRadius = kRadiusSm;
inline constexpr float kPopMenuCaretHeight = 6.0f;
inline constexpr float kPopMenuCaretWidth = 12.0f;
inline constexpr float kPopMenuTriggerGap = 6.0f;

inline constexpr float kModalRadius = kRadiusLg;
inline constexpr float kModalConfirmWidth = 420.0f;
inline constexpr float kModalFormWidth = 520.0f;
inline constexpr float kModalMaxHeight = 720.0f;
inline constexpr float kModalMaxViewportRatio = 0.82f;

inline constexpr float kDrawerDefaultWidth = kDrawerMaxWidth;
inline constexpr float kDrawerMinWidthStd = 380.0f;
inline constexpr float kDrawerMaxWidthStd = 560.0f;
inline constexpr float kDrawerMaxViewportRatio = 0.45f;

inline constexpr float kCardRadius = 10.0f;
inline constexpr float kInputHeight = 32.0f;
inline constexpr float kInputRadius = kRadiusSm;
inline constexpr float kStatusDotSm = kStatusDotSize;
inline constexpr float kStatusDotMd = kStatusDotMaxSize;
inline constexpr float kToastMaxWidth = 420.0f;
inline constexpr uint32_t kToastMaxVisible = 3U;
inline constexpr uint32_t kToastDefaultTtlMs = 3500U;
inline constexpr uint32_t kTooltipDelayMs = 300U;
inline constexpr float kBadgeHeight = 22.0f;
inline constexpr float kBadgePadX = kSpace2;
inline constexpr float kFloatingOrbDiameter = kOrbDiameter;
inline constexpr float kFloatingOrbMarkSize = kOrbMarkSize;

inline constexpr float kHairlineRetinaThreshold = 2.0f;
inline constexpr float kHairlineRetinaPx = kHairline2x;
inline constexpr float kHairlineStandardPx = kHairline1x;
inline constexpr float kMaxNonHcBorderPx = kMaxNonHcBorderWidth;

constexpr float hairline_px(float dpi_scale) noexcept {
    return dpi_scale >= kHairlineRetinaThreshold ? kHairlineRetinaPx : kHairlineStandardPx;
}
constexpr float physical_hairline_dip(float dpi_scale) noexcept {
    return 1.0f / (dpi_scale > 0.25f ? dpi_scale : 1.0f);
}
constexpr bool is_valid_control_border(float border_px, bool high_contrast) noexcept {
    return high_contrast || border_px < kMaxNonHcBorderPx;
}
} // namespace metrics

namespace motion {
inline constexpr uint32_t kDurationInstantMs = static_cast<uint32_t>(kInstantMs);
inline constexpr uint32_t kDurationFastMs = static_cast<uint32_t>(kFastMs);
inline constexpr uint32_t kDurationNormalMs = static_cast<uint32_t>(kNormalMs);
inline constexpr uint32_t kDurationSlowMs = static_cast<uint32_t>(kSlowMs);
inline constexpr uint32_t kDurationPageMaxMs = static_cast<uint32_t>(kPageMs);
inline constexpr uint32_t kReducedMotionMs = 0U;
inline constexpr float kSpringStiffness = kSpring120Hz.stiffness;
inline constexpr float kSpringDamping = kSpring120Hz.damping;
inline constexpr float kSpringMass = kSpring120Hz.mass;
inline constexpr uint32_t kSpiritWinIconFrames = 10U;
inline constexpr uint32_t kOrbWakeDurationMs = static_cast<uint32_t>(kOrbWakeMs);
inline constexpr uint32_t kOrbWakeScaleDurationMs = static_cast<uint32_t>(kOrbPressMs);
inline constexpr uint32_t kOrbReplyingRingMs = static_cast<uint32_t>(kOrbReplyFlashMs);
inline constexpr uint32_t kOrbReplyingNodMs = 320U;
inline constexpr uint32_t kOrbApprovalPulseMs = static_cast<uint32_t>(kOrbApprovalBreathMs);
} // namespace motion

} // namespace tokens

struct LuxThemeEnv {
    ThemeMode theme_mode = ThemeMode::System;
    ResolvedTheme resolved = ResolvedTheme::Dark;
    bool high_contrast = false;
    bool reduced_motion = false;
    const Palette& palette() const noexcept { return tokens::palette_for(resolved, high_contrast); }
};

struct LuxLocaleEnv {
    std::string locale_code = "en";
    std::string system_fallback = "en";

    std::string_view effective_code() const noexcept {
        return (locale_code == "system" || locale_code.empty())
                   ? i18n::normalize_locale(system_fallback)
                   : i18n::normalize_locale(locale_code);
    }
    std::string_view bcp47_tag() const noexcept {
        const auto code = effective_code();
        for (const auto& loc : i18n::kLocales) {
            if (loc.code == code) return loc.bcp47;
        }
        return "en";
    }
    Direction direction() const noexcept { return i18n::is_rtl(effective_code()) ? Direction::Rtl : Direction::Ltr; }
    std::string_view tr(std::string_view key) const noexcept { return i18n::lookup(effective_code(), key); }
    static std::string bidi_isolate_ltr(std::string_view text) { return i18n::bidi_isolate_ltr(text); }
};

} // namespace lux
