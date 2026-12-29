// SPDX-License-Identifier: MIT OR Apache-2.0
#include "lux_d2d_commands.hpp"
#include "lux_suite_tokens.hpp"
#include "lux_win_suite.h"

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <dwmapi.h>
#include <windows.h>
#endif

using namespace lux::suite_tokens;
using namespace lux::d2d;

namespace {

constexpr uint32_t kWsExTopmost = 0x00000008u;
constexpr uint32_t kWsExToolWindow = 0x00000080u;
constexpr uint32_t kWsExLayered = 0x00080000u;
constexpr uint32_t kWsExNoActivate = 0x08000000u;
constexpr uint32_t kOverlayExStyle = kWsExNoActivate | kWsExTopmost | kWsExToolWindow | kWsExLayered;

struct SenAnnotation {
    LuxRectC rect{};
    std::string label;
};

#ifdef _WIN32
LRESULT CALLBACK lux_overlay_wnd_proc(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) {
    if (msg == WM_MOUSEACTIVATE) {
        return MA_NOACTIVATE; // Strictly never steal foreground focus
    }
    return DefWindowProcW(hwnd, msg, wp, lp);
}

void configure_win32_overlay(HWND hwnd, bool is_dark) {
    if (!hwnd) return;
    (void)SetWindowDisplayAffinity(hwnd, MaterialSpec::kWdaExcludeFromCapture);
    const BOOL dark_val = is_dark ? TRUE : FALSE;
    (void)DwmSetWindowAttribute(hwnd, 20 /* DWMWA_USE_IMMERSIVE_DARK_MODE */, &dark_val, sizeof(dark_val));
    const DWORD corner = MaterialSpec::kDwmCornerPreferenceRound;
    (void)DwmSetWindowAttribute(hwnd, 33 /* DWMWA_WINDOW_CORNER_PREFERENCE */, &corner, sizeof(corner));
}
#endif

} // namespace

struct LuxOverlaySlot {
    LuxOverlayRole role = LUX_OVERLAY_ORI_CANDIDATE;
    bool is_dark = true;
    float dpi_scale = 2.0f;
    uint32_t win32_ex_style = kOverlayExStyle;
    uint32_t display_affinity = MaterialSpec::kWdaExcludeFromCapture;

    // ori: 66px candidate bar / voice capsule
    std::vector<std::string> ori_candidates;
    size_t ori_selected = 0;
    bool ori_voice_mode = false;

    // jvs: Body B 6-state floating orb assistant
    LuxOrbState orb_state = LUX_ORB_IDLE;
    float orb_elapsed_ms = 0.0f;
    float orb_audio_level = 0.0f;
    SpringState orb_scale{1.0f, 0.0f};
    float orb_arc_angle_deg = 0.0f;

    // sen: transparent annotation window
    std::vector<SenAnnotation> annotations;
};

LuxOverlaySlot* lux_overlay_create(LuxOverlayRole role, bool is_dark, float dpi_scale) {
    auto* slot = new LuxOverlaySlot{};
    slot->role = role;
    slot->is_dark = is_dark;
    slot->dpi_scale = std::max(1.0f, dpi_scale);
#ifdef _WIN32
    (void)&lux_overlay_wnd_proc;
    configure_win32_overlay(nullptr, is_dark);
#endif
    return slot;
}

void lux_overlay_destroy(LuxOverlaySlot* slot) { delete slot; }

uint32_t lux_overlay_win32_ex_style(const LuxOverlaySlot* slot) {
    return slot ? slot->win32_ex_style : kOverlayExStyle;
}

uint32_t lux_overlay_display_affinity(const LuxOverlaySlot* slot) {
    return slot ? slot->display_affinity : MaterialSpec::kWdaExcludeFromCapture;
}

void lux_overlay_ori_set_candidates(LuxOverlaySlot* slot, const char* const* items,
                                    size_t count, size_t selected, bool voice_mode) {
    if (!slot) return;
    slot->ori_candidates.clear();
    for (size_t i = 0; i < count && items; ++i) {
        slot->ori_candidates.emplace_back(items[i] ? items[i] : "");
    }
    slot->ori_selected = count > 0 ? std::min(selected, count - 1) : 0;
    slot->ori_voice_mode = voice_mode;
}

void lux_overlay_jvs_set_state(LuxOverlaySlot* slot, LuxOrbState state, float audio_level) {
    if (!slot) return;
    if (slot->orb_state != state) {
        slot->orb_state = state;
        slot->orb_elapsed_ms = 0.0f;
        if (state == LUX_ORB_WAKE) {
            slot->orb_scale = SpringState{Metrics::kJvsOrbWakePressScale, 0.0f};
        }
    }
    slot->orb_audio_level = std::clamp(audio_level, 0.0f, 1.0f);
}

bool lux_overlay_jvs_tick(LuxOverlaySlot* slot, float dt_sec, bool reduced_motion) {
    if (!slot) return false;
    // 0% background CPU in Idle state (SSOT)
    if (slot->orb_state == LUX_ORB_IDLE) {
        slot->orb_elapsed_ms = 0.0f;
        slot->orb_scale = SpringState{1.0f, 0.0f};
        return false;
    }

    const float dt_ms = std::max(0.0f, dt_sec) * 1000.0f;
    slot->orb_elapsed_ms += dt_ms;
    slot->orb_scale = LuxTokens::spring_step(slot->orb_scale, 1.0f, dt_sec, reduced_motion);

    if (slot->orb_state == LUX_ORB_WAKE) {
        if (reduced_motion || slot->orb_elapsed_ms >= SpringSpec::kOrbWakeMs) {
            slot->orb_state = LUX_ORB_IDLE;
            slot->orb_elapsed_ms = 0.0f;
            return false;
        }
        return true;
    }
    if (slot->orb_state == LUX_ORB_REPLYING) {
        if (reduced_motion || slot->orb_elapsed_ms >= SpringSpec::kOrbReplyingMs) {
            slot->orb_state = LUX_ORB_IDLE;
            slot->orb_elapsed_ms = 0.0f;
            return false;
        }
        return true;
    }
    if (slot->orb_state == LUX_ORB_WORKING) {
        if (!reduced_motion) {
            slot->orb_arc_angle_deg = std::fmod(
                slot->orb_arc_angle_deg + (360.0f * dt_ms / SpringSpec::kOrbWorkingPeriodMs), 360.0f);
        }
        return true;
    }
    return true; // Listening & NeedsApproval remain active until dismissed
}

void lux_overlay_sen_add_annotation(LuxOverlaySlot* slot, LuxRectC rect, const char* label) {
    if (!slot) return;
    slot->annotations.push_back(SenAnnotation{rect, label ? label : ""});
}

LuxCmdList* lux_overlay_build_d2d(const LuxOverlaySlot* slot, float width, float height) {
    CommandBuilder b;
    if (!slot || width <= 0.0f || height <= 0.0f) return wrap_commands(b);
    const Palette p = LuxTokens::palette(slot->is_dark);
    const float bw = LuxTokens::hairline(slot->dpi_scale);

    if (slot->role == LUX_OVERLAY_ORI_CANDIDATE) {
        const float bar_h = Metrics::kOriCandidateBarHeight;
        const float bar_w = std::max(width, Metrics::kOriCandidateBarMinWidth);
        b.fill_rounded(0.0f, 0.0f, bar_w, bar_h, Metrics::kRadiusCard, p.bg_elevated, "ori.capsule.bg");
        b.stroke_rounded(0.0f, 0.0f, bar_w, bar_h, Metrics::kRadiusCard, bw, p.border_strong, "ori.capsule.border");
        if (slot->ori_voice_mode) {
            const float mid_y = bar_h * 0.5f;
            for (int i = 0; i < 3; ++i) {
                const float bx = Metrics::kSpace4 + static_cast<float>(i) * Metrics::kSpace2;
                const float bh = Metrics::kSpace2 + static_cast<float>(i + 1) * Metrics::kSpace1;
                b.fill_rounded(bx, mid_y - bh * 0.5f, Metrics::kSpace1, bh, bw, p.status_info, "ori.voice.bar");
            }
        } else {
            const float chip_w = Metrics::kOriCandidateChipWidth;
            for (size_t i = 0; i < slot->ori_candidates.size(); ++i) {
                const float cx = Metrics::kSpace3 + static_cast<float>(i) * (chip_w + Metrics::kSpace2);
                const float cy = (bar_h - Metrics::kBtnMdHeight) * 0.5f;
                const bool sel = (i == slot->ori_selected);
                if (sel) {
                    b.fill_rounded(cx, cy, chip_w, Metrics::kBtnMdHeight, Metrics::kRadiusSm,
                                   p.nav_active, "ori.cand.selected");
                }
                b.draw_text(cx + Metrics::kSpace2, cy, chip_w - Metrics::kSpace3, Metrics::kBtnMdHeight,
                            slot->ori_candidates[i], Typography::kBody,
                            sel ? p.text_primary : p.text_secondary, sel, false, "ori.cand.text");
            }
        }
    } else if (slot->role == LUX_OVERLAY_JVS_ORB) {
        const float cx = width * 0.5f;
        const float cy = height * 0.5f;
        const float r = (Metrics::kJvsOrbDiameter * 0.5f) * slot->orb_scale.position;
        b.circle(cx, cy, r, 0.0f, p.orb_bg, "jvs.orb.body");
        b.circle(cx, cy, r, bw, p.orb_border, "jvs.orb.border");

        if (slot->orb_state == LUX_ORB_WAKE) {
            const float progress = std::clamp(slot->orb_elapsed_ms / SpringSpec::kOrbWakeMs, 0.0f, 1.0f);
            ColorRgba rip = p.orb_ripple;
            rip.a *= (1.0f - progress);
            b.circle(cx, cy, r * (1.0f + Metrics::kJvsOrbWakeRippleExpand * progress), bw, rip, "jvs.orb.wake_ripple");
        } else if (slot->orb_state == LUX_ORB_LISTENING) {
            b.circle(cx, cy, r + Metrics::kJvsOrbRingWidth, Metrics::kJvsOrbRingWidth, p.status_info, "jvs.orb.listen_ring");
            for (int i = 0; i < 3; ++i) {
                const float bh = Metrics::kJvsOrbAudioBarMinH +
                                 Metrics::kJvsOrbAudioBarRangeH *
                                     std::clamp(slot->orb_audio_level + static_cast<float>(i) * 0.1f, 0.0f, 1.0f);
                b.fill_rounded(cx + r + Metrics::kSpace2 + static_cast<float>(i) * Metrics::kJvsOrbAudioBarStepX,
                               cy - bh * 0.5f, Metrics::kJvsOrbAudioBarWidth, bh,
                               Metrics::kJvsOrbAudioBarWidth * 0.5f, p.status_info, "jvs.orb.audio_bar");
            }
        } else if (slot->orb_state == LUX_ORB_WORKING) {
            b.arc(cx, cy, r + Metrics::kJvsOrbRingWidth, slot->orb_arc_angle_deg, Metrics::kJvsOrbWorkingSweepDeg,
                  Metrics::kJvsOrbRingWidth, p.text_primary, "jvs.orb.working_arc");
        } else if (slot->orb_state == LUX_ORB_REPLYING) {
            b.circle(cx, cy, r + Metrics::kJvsOrbRingWidth, Metrics::kJvsOrbRingWidth,
                     p.status_success, "jvs.orb.reply_ring");
        } else if (slot->orb_state == LUX_ORB_NEEDS_APPROVAL) {
            const float dot_r = Metrics::kApprovalDotSize * 0.5f;
            const float off = r * Metrics::kJvsOrbDotOffsetFactor;
            b.circle(cx + off, cy - off, dot_r + Metrics::kApprovalCutoutPad, 0.0f, p.bg_canvas, "jvs.orb.approval_cutout");
            b.circle(cx + off, cy - off, dot_r, 0.0f, p.status_warning, "jvs.orb.approval_dot");
        }
    } else if (slot->role == LUX_OVERLAY_SEN_ANNOTATION) {
        for (const auto& ann : slot->annotations) {
            ColorRgba fill = p.text_primary;
            fill.a = Metrics::kSenAnnotationFillMaxAlpha; // Strictly <= 6% interior alpha per SSOT
            b.fill_rounded(ann.rect.x, ann.rect.y, ann.rect.w, ann.rect.h, Metrics::kRadiusSm,
                           fill, "sen.annotation.fill");
            b.stroke_rounded(ann.rect.x, ann.rect.y, ann.rect.w, ann.rect.h, Metrics::kRadiusSm,
                             bw, p.border_strong, "sen.annotation.stroke");
            if (!ann.label.empty()) {
                b.draw_text(ann.rect.x, std::max(0.0f, ann.rect.y - Metrics::kBtnXsHeight),
                            ann.rect.w, Metrics::kBtnXsHeight, ann.label, Typography::kCaption,
                            p.text_primary, true, false, "sen.annotation.label");
            }
        }
    }
    return wrap_commands(b);
}
