#ifdef _WIN32

#include "win32_shell.hpp"
#include "lux_d2d_svg.hpp"

#include <algorithm>
#include <cmath>

namespace lux::win32 {

namespace {
D2D1_COLOR_F to_d2d_color(ColorRgba c, float extra_opacity = 1.0f) noexcept {
    return D2D1::ColorF(c.r_f(), c.g_f(), c.b_f(), c.alpha_f() * std::clamp(extra_opacity, 0.0f, 1.0f));
}

D2D1_RECT_F to_d2d_rect(const Rect& r) noexcept {
    return D2D1::RectF(r.x, r.y, r.right(), r.bottom());
}

DWRITE_FONT_WEIGHT to_dwrite_weight(FontWeight w) noexcept {
    switch (w) {
        case FontWeight::Regular: return DWRITE_FONT_WEIGHT_NORMAL;
        case FontWeight::Medium: return DWRITE_FONT_WEIGHT_MEDIUM;
        case FontWeight::SemiBold: return DWRITE_FONT_WEIGHT_SEMI_BOLD;
        case FontWeight::Bold: return DWRITE_FONT_WEIGHT_BOLD;
    }
    return DWRITE_FONT_WEIGHT_NORMAL;
}

DWRITE_TEXT_ALIGNMENT to_dwrite_align(TextAlign a) noexcept {
    switch (a) {
        case TextAlign::Start: return DWRITE_TEXT_ALIGNMENT_LEADING;
        case TextAlign::Center: return DWRITE_TEXT_ALIGNMENT_CENTER;
        case TextAlign::End: return DWRITE_TEXT_ALIGNMENT_TRAILING;
    }
    return DWRITE_TEXT_ALIGNMENT_LEADING;
}
} // namespace

WarpD2DRenderer::~WarpD2DRenderer() {
    release();
}

bool WarpD2DRenderer::initialize(HWND hwnd) {
    hwnd_ = hwnd;
    // Explicitly preload Windows WARP software rasterizer (0% discrete GPU idle drain).
    if (warp_module_ == nullptr) {
        warp_module_ = LoadLibraryW(L"d3d10warp.dll");
    }

    if (d2d_factory_ == nullptr) {
        const HRESULT hr = D2D1CreateFactory(
            D2D1_FACTORY_TYPE_SINGLE_THREADED,
            __uuidof(ID2D1Factory),
            nullptr,
            reinterpret_cast<void**>(&d2d_factory_));
        if (FAILED(hr) || d2d_factory_ == nullptr) {
            return false;
        }
    }

    if (dwrite_factory_ == nullptr) {
        const HRESULT hr = DWriteCreateFactory(
            DWRITE_FACTORY_TYPE_SHARED,
            __uuidof(IDWriteFactory),
            reinterpret_cast<IUnknown**>(&dwrite_factory_));
        if (FAILED(hr) || dwrite_factory_ == nullptr) {
            return false;
        }
    }

    return ensure_target();
}

bool WarpD2DRenderer::ensure_target() {
    if (target_ != nullptr) {
        return true;
    }
    if (d2d_factory_ == nullptr || hwnd_ == nullptr) {
        return false;
    }

    RECT rc{};
    GetClientRect(hwnd_, &rc);
    width_px_ = static_cast<uint32_t>(std::max<LONG>(1L, rc.right - rc.left));
    height_px_ = static_cast<uint32_t>(std::max<LONG>(1L, rc.bottom - rc.top));

    // Software WARP target with premultiplied alpha so Mica shines cleanly through transparent sidebar.
    D2D1_RENDER_TARGET_PROPERTIES rt_props = D2D1::RenderTargetProperties(
        D2D1_RENDER_TARGET_TYPE_SOFTWARE,
        D2D1::PixelFormat(DXGI_FORMAT_B8G8R8A8_UNORM, D2D1_ALPHA_MODE_PREMULTIPLIED),
        96.0f * dpi_scale_,
        96.0f * dpi_scale_);

    D2D1_HWND_RENDER_TARGET_PROPERTIES hwnd_props = D2D1::HwndRenderTargetProperties(
        hwnd_,
        D2D1::SizeU(width_px_, height_px_),
        D2D1_PRESENT_OPTIONS_NONE);

    const HRESULT hr = d2d_factory_->CreateHwndRenderTarget(rt_props, hwnd_props, &target_);
    if (FAILED(hr) || target_ == nullptr) {
        return false;
    }

    target_->SetTextAntialiasMode(D2D1_TEXT_ANTIALIAS_MODE_GRAYSCALE);
    target_->SetAntialiasMode(D2D1_ANTIALIAS_MODE_PER_PRIMITIVE);

    if (FAILED(target_->CreateSolidColorBrush(D2D1::ColorF(1.0f, 1.0f, 1.0f, 1.0f), &brush_))) {
        return false;
    }
    return true;
}

void WarpD2DRenderer::resize(uint32_t width_px, uint32_t height_px, float dpi_scale) {
    width_px_ = std::max<uint32_t>(1U, width_px);
    height_px_ = std::max<uint32_t>(1U, height_px);
    dpi_scale_ = dpi_scale > 0.25f ? dpi_scale : 1.0f;
    if (target_ != nullptr) {
        target_->SetDpi(96.0f * dpi_scale_, 96.0f * dpi_scale_);
        target_->Resize(D2D1::SizeU(width_px_, height_px_));
    }
}

void WarpD2DRenderer::draw_command(const RenderCmd& cmd) {
    switch (cmd.kind) {
        case CmdKind::SvgIcon:
            if (cmd.icon) {
                brush_->SetColor(to_d2d_color(cmd.fill, cmd.opacity));
                win::draw_svg_icon(target_, brush_, *cmd.icon, {cmd.rect.x, cmd.rect.y, cmd.rect.width, cmd.rect.height});
            }
            break;
        case CmdKind::Clear:
            target_->Clear(to_d2d_color(cmd.fill, cmd.opacity));
            break;

        case CmdKind::FillRoundedRect: {
            const D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(to_d2d_rect(cmd.rect), cmd.radius, cmd.radius);
            if (cmd.fill.a > 0) {
                brush_->SetColor(to_d2d_color(cmd.fill, cmd.opacity));
                target_->FillRoundedRectangle(rr, brush_);
            }
            if (cmd.inset_highlight.inset && cmd.inset_highlight.color.a > 0) {
                brush_->SetColor(to_d2d_color(cmd.inset_highlight.color, cmd.opacity));
                const float y = cmd.rect.y + 0.5f;
                target_->DrawLine(
                    D2D1::Point2F(cmd.rect.x + cmd.radius, y),
                    D2D1::Point2F(cmd.rect.right() - cmd.radius, y),
                    brush_,
                    tokens::metrics::hairline_px(dpi_scale_));
            }
            if (cmd.border.width > 0.0f && cmd.border.color.a > 0) {
                brush_->SetColor(to_d2d_color(cmd.border.color, cmd.opacity));
                target_->DrawRoundedRectangle(rr, brush_, cmd.border.width);
            }
            break;
        }

        case CmdKind::StrokeRoundedRect: {
            if (cmd.border.width > 0.0f && cmd.border.color.a > 0) {
                const D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(to_d2d_rect(cmd.rect), cmd.radius, cmd.radius);
                brush_->SetColor(to_d2d_color(cmd.border.color, cmd.opacity));
                target_->DrawRoundedRectangle(rr, brush_, cmd.border.width);
            }
            break;
        }

        case CmdKind::FillCircle: {
            const D2D1_ELLIPSE ellipse = D2D1::Ellipse(
                D2D1::Point2F(cmd.rect.center_x(), cmd.rect.center_y()),
                cmd.rect.width * 0.5f,
                cmd.rect.height * 0.5f);
            brush_->SetColor(to_d2d_color(cmd.fill, cmd.opacity));
            target_->FillEllipse(ellipse, brush_);
            break;
        }

        case CmdKind::StrokeCircle: {
            const D2D1_ELLIPSE ellipse = D2D1::Ellipse(
                D2D1::Point2F(cmd.rect.center_x(), cmd.rect.center_y()),
                cmd.rect.width * 0.5f,
                cmd.rect.height * 0.5f);
            brush_->SetColor(to_d2d_color(cmd.border.color, cmd.opacity));
            target_->DrawEllipse(ellipse, brush_, std::max(0.5f, cmd.border.width));
            break;
        }

        case CmdKind::Line: {
            brush_->SetColor(to_d2d_color(cmd.border.color, cmd.opacity));
            target_->DrawLine(
                D2D1::Point2F(cmd.rect.x, cmd.rect.y),
                D2D1::Point2F(cmd.rect.right(), cmd.rect.bottom()),
                brush_,
                std::max(0.5f, cmd.border.width));
            break;
        }

        case CmdKind::PopCaret: {
            const float half_w = cmd.rect.width * 0.5f;
            const D2D1_POINT_2F p0 = D2D1::Point2F(cmd.caret_tip_x - half_w, cmd.rect.bottom());
            const D2D1_POINT_2F p1 = D2D1::Point2F(cmd.caret_tip_x, cmd.rect.y);
            const D2D1_POINT_2F p2 = D2D1::Point2F(cmd.caret_tip_x + half_w, cmd.rect.bottom());
            brush_->SetColor(to_d2d_color(cmd.border.color, cmd.opacity));
            target_->DrawLine(p0, p1, brush_, std::max(0.5f, cmd.border.width));
            target_->DrawLine(p1, p2, brush_, std::max(0.5f, cmd.border.width));
            break;
        }

        case CmdKind::Text: {
            if (dwrite_factory_ == nullptr || cmd.text.empty()) {
                break;
            }
            const std::wstring wide = utf8_to_wide(cmd.text);
            const std::wstring family = utf8_to_wide(
                cmd.monospace ? tokens::kFontMono : tokens::kFontPrimary);
            IDWriteTextFormat* fmt = nullptr;
            const HRESULT hr = dwrite_factory_->CreateTextFormat(
                family.c_str(),
                nullptr,
                to_dwrite_weight(cmd.font_weight),
                DWRITE_FONT_STYLE_NORMAL,
                DWRITE_FONT_STRETCH_NORMAL,
                cmd.font_size,
                L"zh-CN",
                &fmt);
            if (SUCCEEDED(hr) && fmt != nullptr) {
                fmt->SetTextAlignment(to_dwrite_align(cmd.text_align));
                fmt->SetParagraphAlignment(DWRITE_PARAGRAPH_ALIGNMENT_CENTER);
                brush_->SetColor(to_d2d_color(cmd.fill, cmd.opacity));
                target_->DrawText(
                    wide.c_str(),
                    static_cast<UINT32>(wide.size()),
                    fmt,
                    to_d2d_rect(cmd.rect),
                    brush_);
                fmt->Release();
            }
            break;
        }

        case CmdKind::PushClip:
            target_->PushAxisAlignedClip(to_d2d_rect(cmd.rect), D2D1_ANTIALIAS_MODE_PER_PRIMITIVE);
            break;

        case CmdKind::PopClip:
            target_->PopAxisAlignedClip();
            break;
    }
}

bool WarpD2DRenderer::render(const RenderList& list) {
    if (!ensure_target()) {
        return false;
    }
    target_->BeginDraw();
    for (const auto& cmd : list.commands) {
        draw_command(cmd);
    }
    const HRESULT hr = target_->EndDraw();
    if (hr == D2DERR_RECREATE_TARGET) {
        if (brush_ != nullptr) {
            brush_->Release();
            brush_ = nullptr;
        }
        if (target_ != nullptr) {
            target_->Release();
            target_ = nullptr;
        }
        return false;
    }
    return SUCCEEDED(hr);
}

void WarpD2DRenderer::release() noexcept {
    if (brush_ != nullptr) {
        brush_->Release();
        brush_ = nullptr;
    }
    if (target_ != nullptr) {
        target_->Release();
        target_ = nullptr;
    }
    if (dwrite_factory_ != nullptr) {
        dwrite_factory_->Release();
        dwrite_factory_ = nullptr;
    }
    if (d2d_factory_ != nullptr) {
        d2d_factory_->Release();
        d2d_factory_ = nullptr;
    }
    if (warp_module_ != nullptr) {
        FreeLibrary(warp_module_);
        warp_module_ = nullptr;
    }
}

} // namespace lux::win32

#endif // _WIN32
