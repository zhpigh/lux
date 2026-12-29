// SPDX-License-Identifier: MIT OR Apache-2.0
#include "lux_d2d_commands.hpp"
#include "lux_suite_tokens.hpp"
#include "lux_win_suite.h"

#include <algorithm>
#include <cmath>

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

using namespace lux::suite_tokens;
using namespace lux::d2d;

namespace {

ColorRgba halo_base_color(LuxHaloMode mode, const Palette& p) {
    switch (mode) {
        case LUX_HALO_OBSERVING: return p.status_info;
        case LUX_HALO_ACTING: return p.status_success;
        case LUX_HALO_NEEDS_APPROVAL: return p.status_warning;
        case LUX_HALO_OFF: return p.resizer_idle;
    }
    return p.resizer_idle;
}

} // namespace

struct LuxNativeContentHost {
    bool is_dark = true;
    float dpi_scale = 2.0f;
    // sen 0px full-bleed native content / wgpu surface rectangle
    LuxRectC surface_rect{0.0f, 0.0f, 0.0f, 0.0f};
    LuxHaloMode halo_mode = LUX_HALO_OFF;
    SpringState halo_intensity{0.0f, 0.0f};
    float halo_phase_rad = 0.0f;

#ifdef _WIN32
    HWND child_hwnd = nullptr;
#endif
};

LuxNativeContentHost* lux_content_host_create(bool is_dark, float dpi_scale) {
    auto* host = new LuxNativeContentHost{};
    host->is_dark = is_dark;
    host->dpi_scale = std::max(1.0f, dpi_scale);
    return host;
}

void lux_content_host_destroy(LuxNativeContentHost* host) { delete host; }

void lux_content_host_resize(LuxNativeContentHost* host, float x, float y, float w, float h) {
    if (!host) return;
    // Strict 0px full-bleed margin (SSOT: no rounded outer wrapper frame)
    const float inset = Metrics::kSenFullBleedMargin;
    host->surface_rect = LuxRectC{
        x + inset,
        y + inset,
        std::max(0.0f, w - inset * 2.0f),
        std::max(0.0f, h - inset * 2.0f),
    };
#ifdef _WIN32
    if (host->child_hwnd) {
        (void)SetWindowPos(host->child_hwnd, nullptr,
                           static_cast<int>(std::lround(host->surface_rect.x)),
                           static_cast<int>(std::lround(host->surface_rect.y)),
                           static_cast<int>(std::lround(host->surface_rect.w)),
                           static_cast<int>(std::lround(host->surface_rect.h)),
                           SWP_NOZORDER | SWP_NOACTIVATE);
    }
#endif
}

LuxRectC lux_content_host_surface_rect(const LuxNativeContentHost* host) {
    return host ? host->surface_rect : LuxRectC{0.0f, 0.0f, 0.0f, 0.0f};
}

void lux_content_host_set_halo(LuxNativeContentHost* host, LuxHaloMode mode) {
    if (!host) return;
    host->halo_mode = mode;
    if (mode == LUX_HALO_OFF) {
        host->halo_phase_rad = 0.0f;
    }
}

void lux_content_host_tick(LuxNativeContentHost* host, float dt_sec, bool reduced_motion) {
    if (!host) return;
    const float target = (host->halo_mode == LUX_HALO_OFF) ? 0.0f : 1.0f;
    host->halo_intensity = LuxTokens::spring_step(host->halo_intensity, target, dt_sec, reduced_motion);
    if (host->halo_mode != LUX_HALO_OFF && !reduced_motion && dt_sec > 0.0f) {
        host->halo_phase_rad = std::fmod(host->halo_phase_rad + dt_sec * SpringSpec::kHaloPulseSpeedRad, 6.2831853f);
    }
}

LuxCmdList* lux_content_host_build_d2d(const LuxNativeContentHost* host) {
    CommandBuilder b;
    if (!host || host->surface_rect.w <= 0.0f || host->surface_rect.h <= 0.0f) return wrap_commands(b);
    const Palette p = LuxTokens::palette(host->is_dark);
    const float bw = LuxTokens::hairline(host->dpi_scale);
    const LuxRectC r = host->surface_rect;

    // 0px full-bleed opaque content canvas (wgpu/native child sits flush at r)
    b.fill_rect(r.x, r.y, r.w, r.h, p.bg_canvas, "sen.content.full_bleed");

    // 3-layer AI halo overlay (strictly 0 commands when idle / intensity == 0)
    const float alpha_scale = std::clamp(host->halo_intensity.position, 0.0f, 1.0f);
    if (host->halo_mode == LUX_HALO_OFF && alpha_scale <= 0.001f) {
        return wrap_commands(b);
    }

    const ColorRgba base = halo_base_color(host->halo_mode, p);
    const float pulse = 0.90f + 0.10f * std::sin(host->halo_phase_rad);

    // Layer 1: Inner crisp optical hairline edge
    ColorRgba l1 = base;
    l1.a = std::clamp(Metrics::kHaloLayer1Alpha * alpha_scale * pulse, 0.0f, 1.0f);
    b.halo_layer(r.x, r.y, r.w, r.h, bw, Metrics::kHaloLayer1Stroke, l1, "sen.halo.layer1_crisp");

    // Layer 2: Mid soft diffusion bloom ring
    ColorRgba l2 = base;
    l2.a = std::clamp(Metrics::kHaloLayer2Alpha * alpha_scale * pulse, 0.0f, 1.0f);
    b.halo_layer(r.x, r.y, r.w, r.h, Metrics::kHaloLayer2Spread, Metrics::kHaloLayer2Spread * 0.5f, l2, "sen.halo.layer2_bloom");

    // Layer 3: Outer ambient rim glow
    ColorRgba l3 = base;
    l3.a = std::clamp(Metrics::kHaloLayer3Alpha * alpha_scale * pulse, 0.0f, 1.0f);
    b.halo_layer(r.x, r.y, r.w, r.h, Metrics::kHaloLayer3Spread, Metrics::kHaloLayer3Spread * 0.5f, l3, "sen.halo.layer3_ambient");

    return wrap_commands(b);
}
