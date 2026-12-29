// SPDX-License-Identifier: MIT OR Apache-2.0
#include "lux_d2d_commands.hpp"
#include "lux_suite_tokens.hpp"
#include "lux_win_suite.h"

#include <algorithm>
#include <cstdint>
#include <string>

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <d3d11.h>
#include <dxgi1_3.h>
#include <windows.h>
#endif

using namespace lux::suite_tokens;
using namespace lux::d2d;

namespace {

struct FrameTelemetry {
    uint64_t frame_count = 0;
    uint64_t last_pts_us = 0;
    uint64_t last_decode_us = 0;
    bool has_frame = false;
};

} // namespace

struct LuxDxgiVideoSlot {
    uint32_t surface_w = 1280;
    uint32_t surface_h = 720;
    uint32_t src_w = 1280;
    uint32_t src_h = 720;
    bool is_dark = true;
    uint32_t max_frame_latency = MaterialSpec::kDxgiZeroLatencyFrames;
    bool swapchain_attached = false;
    FrameTelemetry telemetry{};

#ifdef _WIN32
    ID3D11Device* d3d_device = nullptr;
    ID3D11DeviceContext* d3d_context = nullptr;
    IDXGISwapChain1* swap_chain = nullptr;
    HANDLE frame_latency_waitable = nullptr;
#endif

    void release_win32() {
#ifdef _WIN32
        if (frame_latency_waitable) {
            CloseHandle(frame_latency_waitable);
            frame_latency_waitable = nullptr;
        }
        if (swap_chain) {
            swap_chain->Release();
            swap_chain = nullptr;
        }
        if (d3d_context) {
            d3d_context->Release();
            d3d_context = nullptr;
        }
        if (d3d_device) {
            d3d_device->Release();
            d3d_device = nullptr;
        }
#endif
        swapchain_attached = false;
    }

    bool init_dxgi_for_hwnd(void* raw_hwnd) {
        release_win32();
#ifdef _WIN32
        HWND hwnd = static_cast<HWND>(raw_hwnd);
        if (!hwnd) return false;

        D3D_FEATURE_LEVEL level{};
        const D3D_FEATURE_LEVEL levels[] = {D3D_FEATURE_LEVEL_11_1, D3D_FEATURE_LEVEL_11_0};
        HRESULT hr = D3D11CreateDevice(
            nullptr, D3D_DRIVER_TYPE_HARDWARE, nullptr, D3D11_CREATE_DEVICE_BGRA_SUPPORT,
            levels, 2, D3D11_SDK_VERSION, &d3d_device, &level, &d3d_context);
        if (FAILED(hr) || !d3d_device) return false;

        IDXGIDevice* dxgi_device = nullptr;
        IDXGIAdapter* adapter = nullptr;
        IDXGIFactory2* factory = nullptr;
        if (SUCCEEDED(d3d_device->QueryInterface(__uuidof(IDXGIDevice), reinterpret_cast<void**>(&dxgi_device))) &&
            SUCCEEDED(dxgi_device->GetAdapter(&adapter)) &&
            SUCCEEDED(adapter->GetParent(__uuidof(IDXGIFactory2), reinterpret_cast<void**>(&factory)))) {
            DXGI_SWAP_CHAIN_DESC1 desc{};
            desc.Width = surface_w;
            desc.Height = surface_h;
            desc.Format = DXGI_FORMAT_B8G8R8A8_UNORM;
            desc.SampleDesc.Count = 1;
            desc.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT;
            desc.BufferCount = 2;
            desc.Scaling = DXGI_SCALING_STRETCH;
            desc.SwapEffect = DXGI_SWAP_EFFECT_FLIP_DISCARD;
            desc.AlphaMode = DXGI_ALPHA_MODE_IGNORE;
            desc.Flags = DXGI_SWAP_CHAIN_FLAG_FRAME_LATENCY_WAITABLE_OBJECT;

            hr = factory->CreateSwapChainForHwnd(d3d_device, hwnd, &desc, nullptr, nullptr, &swap_chain);
            if (SUCCEEDED(hr) && swap_chain) {
                IDXGISwapChain2* sc2 = nullptr;
                if (SUCCEEDED(swap_chain->QueryInterface(__uuidof(IDXGISwapChain2), reinterpret_cast<void**>(&sc2)))) {
                    (void)sc2->SetMaximumFrameLatency(max_frame_latency);
                    frame_latency_waitable = sc2->GetFrameLatencyWaitableObject();
                    sc2->Release();
                }
                swapchain_attached = true;
            }
        }
        if (factory) factory->Release();
        if (adapter) adapter->Release();
        if (dxgi_device) dxgi_device->Release();
        return swapchain_attached;
#else
        swapchain_attached = (raw_hwnd != nullptr);
        return swapchain_attached;
#endif
    }
};

LuxDxgiVideoSlot* lux_dxgi_video_create(uint32_t width, uint32_t height, bool is_dark) {
    auto* slot = new LuxDxgiVideoSlot{};
    slot->surface_w = std::max(1u, width);
    slot->surface_h = std::max(1u, height);
    slot->src_w = slot->surface_w;
    slot->src_h = slot->surface_h;
    slot->is_dark = is_dark;
    return slot;
}

void lux_dxgi_video_destroy(LuxDxgiVideoSlot* slot) {
    if (!slot) return;
    slot->release_win32();
    delete slot;
}

bool lux_dxgi_video_attach_hwnd(LuxDxgiVideoSlot* slot, void* hwnd) {
    return slot ? slot->init_dxgi_for_hwnd(hwnd) : false;
}

bool lux_dxgi_video_submit_frame(LuxDxgiVideoSlot* slot, uint32_t src_w, uint32_t src_h,
                                 uint64_t pts_us, uint64_t decode_us) {
    if (!slot || src_w == 0 || src_h == 0) return false;
    slot->src_w = src_w;
    slot->src_h = src_h;
    slot->telemetry.frame_count += 1;
    slot->telemetry.last_pts_us = pts_us;
    slot->telemetry.last_decode_us = decode_us;
    slot->telemetry.has_frame = true;

#ifdef _WIN32
    if (slot->frame_latency_waitable) {
        (void)WaitForSingleObjectEx(slot->frame_latency_waitable, 16, TRUE);
    }
    if (slot->swap_chain) {
        (void)slot->swap_chain->Present(0, 0);
    }
#endif
    return true;
}

LuxRectC lux_dxgi_video_fit_rect(const LuxDxgiVideoSlot* slot, float view_w, float view_h) {
    if (!slot || view_w <= 0.0f || view_h <= 0.0f) return LuxRectC{0.0f, 0.0f, 0.0f, 0.0f};
    const float src_aspect = static_cast<float>(slot->src_w) / static_cast<float>(std::max(1u, slot->src_h));
    const float view_aspect = view_w / view_h;
    if (src_aspect > view_aspect) {
        const float h = view_w / src_aspect;
        return LuxRectC{0.0f, (view_h - h) * 0.5f, view_w, h};
    }
    const float w = view_h * src_aspect;
    return LuxRectC{(view_w - w) * 0.5f, 0.0f, w, view_h};
}

uint32_t lux_dxgi_video_max_frame_latency(const LuxDxgiVideoSlot* slot) {
    return slot ? slot->max_frame_latency : MaterialSpec::kDxgiZeroLatencyFrames;
}

LuxCmdList* lux_dxgi_video_build_d2d(const LuxDxgiVideoSlot* slot, float view_w, float view_h) {
    CommandBuilder b;
    if (!slot || view_w <= 0.0f || view_h <= 0.0f) return wrap_commands(b);
    const Palette p = LuxTokens::palette(slot->is_dark);

    // 100% opaque full-bleed backdrop (SSOT: zero translucent wallpaper bleed)
    b.fill_rect(0.0f, 0.0f, view_w, view_h, p.bg_canvas, "mgo.dxgi.backdrop");
    const LuxRectC fit = lux_dxgi_video_fit_rect(slot, view_w, view_h);
    if (slot->telemetry.has_frame) {
        b.present_video(fit.x, fit.y, fit.w, fit.h, "mgo.dxgi.surface");
    } else {
        b.draw_text(Metrics::kSpace6, view_h * 0.5f - Metrics::kBtnMdHeight * 0.5f,
                    std::max(0.0f, view_w - Metrics::kSpace6 * 2.0f), Metrics::kBtnMdHeight,
                    "Waiting for device stream", Typography::kBody, p.text_muted, false, false,
                    "mgo.dxgi.empty");
    }
    return wrap_commands(b);
}
