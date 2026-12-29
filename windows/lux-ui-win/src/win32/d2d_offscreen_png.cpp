#ifdef _WIN32

#include "win32_shell.hpp"

#include <objbase.h>
#include <wincodec.h>
#include <wrl/client.h>

#include <algorithm>

namespace lux::win32 {

bool render_list_to_png_file(
    const RenderList& list,
    uint32_t width_px,
    uint32_t height_px,
    float dpi_scale,
    const std::wstring& output_path) noexcept {
    if (width_px == 0U || height_px == 0U || output_path.empty()) {
        return false;
    }
    using Microsoft::WRL::ComPtr;

    const HRESULT co_hr = CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
    const bool need_uninit = SUCCEEDED(co_hr);
    HMODULE warp = LoadLibraryW(L"d3d10warp.dll");

    bool ok = false;
    {
        ComPtr<IWICImagingFactory> wic;
        ComPtr<IWICBitmap> bitmap;
        ComPtr<ID2D1Factory> d2d;
        ComPtr<IDWriteFactory> dwrite;
        ComPtr<ID2D1RenderTarget> target;
        ComPtr<ID2D1SolidColorBrush> brush;

        const float safe_dpi = dpi_scale > 0.25f ? dpi_scale : 1.0f;
        const D2D1_RENDER_TARGET_PROPERTIES props = D2D1::RenderTargetProperties(
            D2D1_RENDER_TARGET_TYPE_SOFTWARE,
            D2D1::PixelFormat(DXGI_FORMAT_B8G8R8A8_UNORM, D2D1_ALPHA_MODE_PREMULTIPLIED),
            96.0f * safe_dpi,
            96.0f * safe_dpi);

        const ColorRgba init_c = tokens::kDarkPalette.text_primary;
        if (SUCCEEDED(CoCreateInstance(CLSID_WICImagingFactory, nullptr, CLSCTX_INPROC_SERVER,
                                       IID_PPV_ARGS(wic.GetAddressOf()))) &&
            SUCCEEDED(wic->CreateBitmap(width_px, height_px, GUID_WICPixelFormat32bppPBGRA,
                                        WICBitmapCacheOnDemand, bitmap.GetAddressOf())) &&
            SUCCEEDED(D2D1CreateFactory(D2D1_FACTORY_TYPE_SINGLE_THREADED,
                                        __uuidof(ID2D1Factory), nullptr,
                                        reinterpret_cast<void**>(d2d.GetAddressOf()))) &&
            SUCCEEDED(DWriteCreateFactory(DWRITE_FACTORY_TYPE_SHARED,
                                          __uuidof(IDWriteFactory),
                                          reinterpret_cast<IUnknown**>(dwrite.GetAddressOf()))) &&
            SUCCEEDED(d2d->CreateWicBitmapRenderTarget(bitmap.Get(), props, target.GetAddressOf())) &&
            SUCCEEDED(target->CreateSolidColorBrush(
                D2D1::ColorF(init_c.r_f(), init_c.g_f(), init_c.b_f(), init_c.alpha_f()),
                brush.GetAddressOf()))) {
            target->SetTextAntialiasMode(D2D1_TEXT_ANTIALIAS_MODE_GRAYSCALE);
            target->SetAntialiasMode(D2D1_ANTIALIAS_MODE_PER_PRIMITIVE);

            target->BeginDraw();
            draw_render_list(target.Get(), brush.Get(), dwrite.Get(), list, safe_dpi);
            if (SUCCEEDED(target->EndDraw())) {
                ComPtr<IWICStream> stream;
                ComPtr<IWICBitmapEncoder> encoder;
                ComPtr<IWICBitmapFrameEncode> frame;
                WICPixelFormatGUID fmt = GUID_WICPixelFormat32bppPBGRA;
                if (SUCCEEDED(wic->CreateStream(stream.GetAddressOf())) &&
                    SUCCEEDED(stream->InitializeFromFilename(output_path.c_str(), GENERIC_WRITE)) &&
                    SUCCEEDED(wic->CreateEncoder(GUID_ContainerFormatPng, nullptr, encoder.GetAddressOf())) &&
                    SUCCEEDED(encoder->Initialize(stream.Get(), WICBitmapEncoderNoCache)) &&
                    SUCCEEDED(encoder->CreateNewFrame(frame.GetAddressOf(), nullptr)) &&
                    SUCCEEDED(frame->Initialize(nullptr)) &&
                    SUCCEEDED(frame->SetSize(width_px, height_px)) &&
                    SUCCEEDED(frame->SetPixelFormat(&fmt)) &&
                    SUCCEEDED(frame->WriteSource(bitmap.Get(), nullptr)) &&
                    SUCCEEDED(frame->Commit()) &&
                    SUCCEEDED(encoder->Commit())) {
                    ok = true;
                }
            }
        }
    }

    if (warp != nullptr) {
        FreeLibrary(warp);
    }
    if (need_uninit) {
        CoUninitialize();
    }
    return ok;
}

} // namespace lux::win32

#endif // _WIN32
