// SPDX-License-Identifier: MIT OR Apache-2.0
#pragma once

#include "lux_languages.hpp"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <string_view>

namespace lux::tokens {

struct ColorRgba {
    float r;
    float g;
    float b;
    float a;
    constexpr bool operator==(const ColorRgba&) const = default;
};

constexpr ColorRgba hex(uint32_t rgb, float alpha = 1.0f) {
    return ColorRgba{
        static_cast<float>((rgb >> 16) & 0xFFu) / 255.0f,
        static_cast<float>((rgb >> 8) & 0xFFu) / 255.0f,
        static_cast<float>(rgb & 0xFFu) / 255.0f,
        alpha,
    };
}

constexpr ColorRgba rgba(uint8_t r, uint8_t g, uint8_t b, float a) {
    return ColorRgba{
        static_cast<float>(r) / 255.0f,
        static_cast<float>(g) / 255.0f,
        static_cast<float>(b) / 255.0f,
        a,
    };
}

enum class ThemeMode : uint8_t { System = 0, Light = 1, Dark = 2 };
enum class QuotaTier : uint8_t { Healthy = 0, Warning = 1, Critical = 2 };

struct Palette {
    ColorRgba bg_canvas;
    ColorRgba bg_sidebar;
    ColorRgba bg_sidebar_mica_transparent;
    ColorRgba bg_card;
    ColorRgba bg_card_2;
    ColorRgba bg_card_hover;
    ColorRgba bg_track;
    ColorRgba bg_elevated;
    ColorRgba seg_thumb;
    ColorRgba text_primary;
    ColorRgba text_secondary;
    ColorRgba text_muted;
    ColorRgba text_disabled;
    ColorRgba border;
    ColorRgba border_strong;
    ColorRgba seg_border;
    ColorRgba card_top_catchlight;
    ColorRgba nav_hover;
    ColorRgba nav_active;
    ColorRgba switch_off;
    ColorRgba switch_knob_off;
    ColorRgba pill_active;
    ColorRgba pill_active_text;
    ColorRgba resizer_idle;
    ColorRgba resizer_hover;
    ColorRgba resizer_active;
    ColorRgba status_success;
    ColorRgba status_info;
    ColorRgba status_warning;
    ColorRgba status_danger;
    ColorRgba orb_bg;
    ColorRgba orb_border;
    ColorRgba orb_ripple;
    ColorRgba scrim;
};

struct Metrics {
    // Control heights (SSOT: 24 / 28 / 32 / 36 px)
    static constexpr float kBtnXsHeight = 24.0f;
    static constexpr float kToolbarControlHeight = 28.0f;
    static constexpr float kSegHeight = 28.0f;
    static constexpr float kSegPadding = 2.0f;
    static constexpr float kSegGap = 2.0f;
    static constexpr float kBtnMdHeight = 32.0f;
    static constexpr float kNavItemHeight = 36.0f;
    static constexpr float kRowMinHeight = 44.0f;
    static constexpr float kOpLogRowHeight = 52.0f;

    // Switch geometry
    static constexpr float kSwitchWidth = 36.0f;
    static constexpr float kSwitchHeight = 20.0f;
    static constexpr float kSwitchKnob = 16.0f;
    static constexpr float kSwitchSmWidth = 28.0f;
    static constexpr float kSwitchSmHeight = 16.0f;
    static constexpr float kSwitchSmKnob = 12.0f;

    // Sidebars & splitter (SSOT: main 156/72, settings 184 [156..260])
    static constexpr float kMainSidebarDefault = 156.0f;
    static constexpr float kMainSidebarCollapsed = 72.0f;
    static constexpr float kMainSidebarMin = 118.0f;
    static constexpr float kMainSidebarMax = 240.0f;
    static constexpr float kMainSidebarSnapCollapse = 96.0f;
    static constexpr float kSettingsSidebarDefault = 184.0f;
    static constexpr float kSettingsSidebarMin = 156.0f;
    static constexpr float kSettingsSidebarMax = 260.0f;
    static constexpr float kResizerHotzoneWidth = 6.0f;
    static constexpr float kResizerHalfOverlap = 3.0f;

    // Hairlines, strokes & indicators
    static constexpr float kHairlineRetina = 0.5f;
    static constexpr float kHairlineStandard = 1.0f;
    static constexpr float kMaxInteractiveBorder = 1.49f;
    static constexpr float kProgressBarHeight = 2.0f;
    static constexpr float kStatusDotSize = 6.0f;
    static constexpr float kApprovalDotSize = 8.0f;
    static constexpr float kApprovalCutoutPad = 1.5f;
    static constexpr float kSliderTrackHeight = 8.0f;
    static constexpr float kSliderThumbSize = 18.0f;

    // Radii
    static constexpr float kRadiusXs = 6.0f;
    static constexpr float kRadiusSeg = 7.0f;
    static constexpr float kRadiusSegThumb = 5.0f;
    static constexpr float kRadiusSm = 8.0f;
    static constexpr float kRadiusCard = 12.0f;
    static constexpr float kRadiusModal = 16.0f;
    static constexpr float kRadiusPill = 9999.0f;

    // Spacing rhythm (4 / 8 px grid)
    static constexpr float kSpace1 = 4.0f;
    static constexpr float kSpace2 = 8.0f;
    static constexpr float kSpace3 = 12.0f;
    static constexpr float kSpace4 = 16.0f;
    static constexpr float kSpace5 = 20.0f;
    static constexpr float kSpace6 = 24.0f;
    static constexpr float kBtnMinPadX = 12.0f;

    // Icons
    static constexpr float kSidebarIconSize = 18.0f;
    static constexpr float kCollapsedThemeIconSize = 17.5f;
    static constexpr float kIconStrokeWidth = 1.65f;
    static constexpr float kCapIconSize = 14.0f;

    // Native slot SSOT dimensions
    static constexpr float kOriCandidateBarHeight = 66.0f;
    static constexpr float kOriCandidateBarMinWidth = 360.0f;
    static constexpr float kOriCandidateChipWidth = 72.0f;
    static constexpr float kJvsOrbDiameter = 48.0f;
    static constexpr float kJvsOrbIconSize = 24.0f;
    static constexpr float kJvsOrbRingWidth = 1.5f;
    static constexpr float kJvsOrbWorkingSweepDeg = 220.0f;
    static constexpr float kJvsOrbWakePressScale = 0.93f;
    static constexpr float kJvsOrbWakeRippleExpand = 0.48f;
    static constexpr float kJvsOrbAudioBarWidth = 2.5f;
    static constexpr float kJvsOrbAudioBarMinH = 5.0f;
    static constexpr float kJvsOrbAudioBarRangeH = 9.0f;
    static constexpr float kJvsOrbAudioBarStepX = 5.0f;
    static constexpr float kJvsOrbDotOffsetFactor = 0.72f;
    static constexpr float kFlxTrayPopoverWidth = 332.0f;
    static constexpr float kEmoTrayPopoverWidth = 360.0f;
    static constexpr float kTrayPopoverFooterHeight = 44.0f;
    static constexpr float kTrayPopoverScreenMargin = 8.0f;
    static constexpr float kTrayFooterThemeSegWidth = 90.0f;
    static constexpr float kTrayFooterOpenBtnWidth = 96.0f;
    static constexpr float kSenFullBleedMargin = 0.0f;
    static constexpr float kSenAnnotationFillMaxAlpha = 0.06f;

    // 3-layer AI halo tokens (sen)
    static constexpr float kHaloLayer1Stroke = 1.5f;
    static constexpr float kHaloLayer1Alpha = 0.85f;
    static constexpr float kHaloLayer2Spread = 6.0f;
    static constexpr float kHaloLayer2Alpha = 0.28f;
    static constexpr float kHaloLayer3Spread = 16.0f;
    static constexpr float kHaloLayer3Alpha = 0.12f;

    // Topology & analytics tokens (flx/mgo/neo)
    static constexpr float kTopoEdgeSolid = 0.85f;
    static constexpr float kTopoEdgeDashed = 0.65f;
    static constexpr float kTopoEdgeInactive = 0.5f;
    static constexpr float kTopoZoomMin = 0.25f;
    static constexpr float kTopoZoomMax = 3.0f;
    static constexpr float kTopoZoomDefault = 1.0f;
    static constexpr float kTopoNodeWidth = 120.0f;
    static constexpr float kComposerMaxHeight = 120.0f;
    static constexpr float kNeoSparklineHeight = 40.0f;
    static constexpr uint32_t kLongPasteCharThreshold = 400u;
    static constexpr uint32_t kLongPasteLineThreshold = 10u;
    static constexpr float kThumbSize = 48.0f;
};

struct Typography {
    static constexpr std::string_view kFontSansWin = "Segoe UI Variable";
    static constexpr std::string_view kFontCjkWin = "Microsoft YaHei UI";
    static constexpr std::string_view kFontMonoWin = "Cascadia Mono";
    static constexpr float kDisplay = 28.0f;
    static constexpr float kPageTitle = 20.0f;
    static constexpr float kSectionTitle = 16.0f;
    static constexpr float kBody = 14.0f;
    static constexpr float kNavLabel = 13.0f;
    static constexpr float kCaption = 12.0f;
    static constexpr float kMicro = 11.0f;
    static constexpr bool kTabularNumsDefault = true;
};

struct MaterialSpec {
    static constexpr uint32_t kDwmSystemBackdropMica = 2u;
    static constexpr uint32_t kDwmCornerPreferenceRound = 2u;
    static constexpr uint32_t kWdaExcludeFromCapture = 0x11u;
    static constexpr float kPopupRequiredOpacity = 1.0f;
    static constexpr uint32_t kDxgiZeroLatencyFrames = 1u;
};

struct SpringSpec {
    static constexpr float kStiffness = 420.0f;
    static constexpr float kDamping = 34.0f;
    static constexpr float kMass = 0.9f;
    static constexpr float kFrameDt120Hz = 1.0f / 120.0f;
    static constexpr float kDurationInstantMs = 90.0f;
    static constexpr float kDurationFastMs = 150.0f;
    static constexpr float kDurationNormalMs = 200.0f;
    static constexpr float kDurationSlowMs = 260.0f;
    static constexpr float kDurationPageMaxMs = 320.0f;
    static constexpr float kIconClickMs = 380.0f;
    static constexpr float kIconThrottleMs = 1200.0f;
    static constexpr float kOrbWakeMs = 420.0f;
    static constexpr float kOrbReplyingMs = 480.0f;
    static constexpr float kOrbWorkingPeriodMs = 1600.0f;
    static constexpr float kOrbApprovalBreathMs = 2400.0f;
    static constexpr float kHaloPulseSpeedRad = 2.6f;
    static constexpr uint32_t kMcpRollbackSeconds = 10u;
    static constexpr uint32_t kDeadManRollbackSeconds = 15u;
};

struct SpringState {
    float position = 0.0f;
    float velocity = 0.0f;
};

class LuxTokens {
public:
    static constexpr Palette dark() {
        return Palette{
            hex(0x0A0A0A), hex(0x111111), rgba(0, 0, 0, 0.0f), hex(0x161616), hex(0x1F1F1F),
            hex(0x2A2A2A), hex(0x0E0E0E), hex(0x222224), hex(0x2A2A2A), hex(0xF5F5F5),
            hex(0xB5B5B5), hex(0x888888), hex(0x555555), rgba(255, 255, 255, 0.11f),
            rgba(255, 255, 255, 0.17f), rgba(255, 255, 255, 0.08f), rgba(255, 255, 255, 0.06f),
            rgba(255, 255, 255, 0.06f), rgba(255, 255, 255, 0.11f), rgba(255, 255, 255, 0.22f),
            hex(0x9A9A9A), hex(0xF5F5F5), hex(0x0A0A0A), rgba(128, 128, 128, 0.0f),
            rgba(128, 128, 128, 0.18f), rgba(128, 128, 128, 0.28f), hex(0x30D158), hex(0x64D2FF),
            hex(0xFFD60A), hex(0xFF453A), hex(0x141416), rgba(255, 255, 255, 0.14f),
            rgba(245, 245, 245, 0.32f), rgba(0, 0, 0, 0.58f),
        };
    }

    static constexpr Palette light() {
        return Palette{
            hex(0xFAFAFB), hex(0xF6F7F9), rgba(0, 0, 0, 0.0f), hex(0xFFFFFF), hex(0xF4F5F8),
            hex(0xECEEF2), hex(0xECEEF2), hex(0xFFFFFF), hex(0xFFFFFF), hex(0x0F1115),
            hex(0x454B54), hex(0x68707C), hex(0xA0A8B4), rgba(15, 23, 42, 0.095f),
            rgba(15, 23, 42, 0.145f), rgba(15, 23, 42, 0.07f), rgba(255, 255, 255, 0.0f),
            rgba(15, 23, 42, 0.045f), rgba(15, 23, 42, 0.08f), rgba(15, 23, 42, 0.18f),
            hex(0xFFFFFF), hex(0x111318), hex(0xFFFFFF), rgba(128, 128, 128, 0.0f),
            rgba(128, 128, 128, 0.18f), rgba(128, 128, 128, 0.28f), hex(0x248A3D), hex(0x0071E3),
            hex(0xB25000), hex(0xD70015), hex(0xFFFFFF), rgba(15, 23, 42, 0.10f),
            rgba(15, 23, 42, 0.22f), rgba(15, 23, 42, 0.28f),
        };
    }

    static constexpr Palette palette(bool is_dark) { return is_dark ? dark() : light(); }

    static constexpr float hairline(float dpi_scale) {
        return dpi_scale >= 2.0f ? Metrics::kHairlineRetina : Metrics::kHairlineStandard;
    }

    static constexpr QuotaTier quota_tier(int remaining_pct, bool rate_limited_429) {
        if (rate_limited_429 || remaining_pct <= 10) return QuotaTier::Critical;
        if (remaining_pct <= 30) return QuotaTier::Warning;
        return QuotaTier::Healthy;
    }

    static constexpr ColorRgba quota_color(int remaining_pct, bool rate_limited_429, bool is_dark) {
        const Palette p = palette(is_dark);
        switch (quota_tier(remaining_pct, rate_limited_429)) {
            case QuotaTier::Critical: return p.status_danger;
            case QuotaTier::Warning: return p.status_warning;
            case QuotaTier::Healthy: return p.text_primary;
        }
        return p.text_primary;
    }

    static inline SpringState spring_step(SpringState state, float target, float dt, bool reduced_motion) {
        if (reduced_motion || dt <= 0.0f) return SpringState{target, 0.0f};
        const float clamped_dt = std::min(dt, 0.05f);
        const float accel = (-SpringSpec::kStiffness * (state.position - target) -
                             SpringSpec::kDamping * state.velocity) / SpringSpec::kMass;
        state.velocity += accel * clamped_dt;
        state.position += state.velocity * clamped_dt;
        if (std::fabs(state.position - target) < 0.0005f && std::fabs(state.velocity) < 0.0005f) {
            return SpringState{target, 0.0f};
        }
        return state;
    }
};

} // namespace lux::tokens
