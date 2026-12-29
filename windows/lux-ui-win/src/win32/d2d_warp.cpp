#ifdef _WIN32

#include "win32_shell.hpp"
#include "lux_d2d_svg.hpp"

#include <algorithm>
#include <cmath>
#include <numbers>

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

DWRITE_TEXT_ALIGNMENT to_dwrite_align(TextAlign a, bool flip_for_ltr_in_rtl = false) noexcept {
    if (flip_for_ltr_in_rtl) {
        if (a == TextAlign::Start) return DWRITE_TEXT_ALIGNMENT_TRAILING;
        if (a == TextAlign::End) return DWRITE_TEXT_ALIGNMENT_LEADING;
        return DWRITE_TEXT_ALIGNMENT_CENTER;
    }
    switch (a) {
        case TextAlign::Start: return DWRITE_TEXT_ALIGNMENT_LEADING;
        case TextAlign::Center: return DWRITE_TEXT_ALIGNMENT_CENTER;
        case TextAlign::End: return DWRITE_TEXT_ALIGNMENT_TRAILING;
    }
    return DWRITE_TEXT_ALIGNMENT_LEADING;
}

std::wstring prepare_dwrite_text(std::string_view utf8, bool& out_force_ltr) {
    constexpr std::string_view kLri = "\xE2\x81\xA6";
    constexpr std::string_view kPdi = "\xE2\x81\xA9";
    out_force_ltr = false;
    if (utf8.size() >= kLri.size() + kPdi.size() &&
        utf8.starts_with(kLri) && utf8.ends_with(kPdi) &&
        utf8.find(kPdi, kLri.size()) == utf8.size() - kPdi.size()) {
        out_force_ltr = true;
        return utf8_to_wide(utf8.substr(kLri.size(), utf8.size() - kLri.size() - kPdi.size()));
    }
    // Translate embedded Unicode 6.3 LRI/PDI isolates to LRE+LRM / LRM+PDF for DirectWrite DrawText.
    std::wstring wide = utf8_to_wide(utf8);
    if (wide.find(L'\u2066') == std::wstring::npos && wide.find(L'\u2069') == std::wstring::npos) {
        return wide;
    }
    std::wstring fixed;
    fixed.reserve(wide.size() + 8);
    for (wchar_t ch : wide) {
        if (ch == L'\u2066') { fixed.push_back(L'\u202A'); fixed.push_back(L'\u200E'); }
        else if (ch == L'\u2069') { fixed.push_back(L'\u200E'); fixed.push_back(L'\u202C'); }
        else { fixed.push_back(ch); }
    }
    return fixed;
}

std::wstring resolve_dwrite_locale(const RenderList& list, const RenderCmd& cmd) {
    const std::string_view tag = !cmd.locale_bcp47.empty()
                                     ? std::string_view(cmd.locale_bcp47)
                                     : std::string_view(list.locale_bcp47);
    return (tag.empty() || tag == "system") ? L"en-US" : utf8_to_wide(tag);
}

void draw_arc(ID2D1RenderTarget* target, ID2D1SolidColorBrush* brush, const RenderCmd& cmd) noexcept {
    if (!target || !brush || std::fabs(cmd.sweep_deg) < 0.1f) return;
    ID2D1Factory* factory = nullptr;
    target->GetFactory(&factory);
    if (!factory) return;

    const float rx = std::max(0.5f, cmd.rect.width * 0.5f);
    const float ry = std::max(0.5f, cmd.rect.height * 0.5f);
    const float cx = cmd.rect.center_x();
    const float cy = cmd.rect.center_y();
    const float sweep = std::clamp(cmd.sweep_deg, -359.5f, 359.5f);
    const float a0 = cmd.start_deg * (std::numbers::pi_v<float> / 180.0f);
    const float a1 = (cmd.start_deg + sweep) * (std::numbers::pi_v<float> / 180.0f);

    ID2D1PathGeometry* geo = nullptr;
    ID2D1GeometrySink* sink = nullptr;
    if (SUCCEEDED(factory->CreatePathGeometry(&geo)) && geo && SUCCEEDED(geo->Open(&sink)) && sink) {
        sink->BeginFigure(D2D1::Point2F(cx + rx * std::cos(a0), cy + ry * std::sin(a0)), D2D1_FIGURE_BEGIN_HOLLOW);
        D2D1_ARC_SEGMENT seg{};
        seg.point = D2D1::Point2F(cx + rx * std::cos(a1), cy + ry * std::sin(a1));
        seg.size = D2D1::SizeF(rx, ry);
        seg.sweepDirection = sweep >= 0.0f ? D2D1_SWEEP_DIRECTION_CLOCKWISE : D2D1_SWEEP_DIRECTION_COUNTER_CLOCKWISE;
        seg.arcSize = std::fabs(sweep) > 180.0f ? D2D1_ARC_SIZE_LARGE : D2D1_ARC_SIZE_SMALL;
        sink->AddArc(seg);
        sink->EndFigure(D2D1_FIGURE_END_OPEN);
        if (SUCCEEDED(sink->Close())) {
            const auto props = D2D1::StrokeStyleProperties(D2D1_CAP_STYLE_ROUND, D2D1_CAP_STYLE_ROUND,
                                                           D2D1_CAP_STYLE_ROUND, D2D1_LINE_JOIN_ROUND);
            ID2D1StrokeStyle* style = nullptr;
            factory->CreateStrokeStyle(props, nullptr, 0, &style);
            brush->SetColor(to_d2d_color(cmd.border.color, cmd.opacity));
            target->DrawGeometry(geo, brush, std::max(0.5f, cmd.border.width), style);
            if (style) style->Release();
        }
    }
    if (sink) sink->Release();
    if (geo) geo->Release();
    factory->Release();
}

void draw_pop_caret(ID2D1RenderTarget* target, ID2D1SolidColorBrush* brush, const RenderCmd& cmd) noexcept {
    ID2D1Factory* factory = nullptr;
    target->GetFactory(&factory);
    const float half_w = cmd.rect.width * 0.5f;
    const D2D1_POINT_2F p0 = D2D1::Point2F(cmd.caret_tip_x - half_w, cmd.rect.bottom());
    const D2D1_POINT_2F p1 = D2D1::Point2F(cmd.caret_tip_x, cmd.rect.y);
    const D2D1_POINT_2F p2 = D2D1::Point2F(cmd.caret_tip_x + half_w, cmd.rect.bottom());
    if (factory != nullptr && cmd.fill.a > 0) {
        ID2D1PathGeometry* geo = nullptr;
        ID2D1GeometrySink* sink = nullptr;
        if (SUCCEEDED(factory->CreatePathGeometry(&geo)) && geo && SUCCEEDED(geo->Open(&sink)) && sink) {
            sink->BeginFigure(p0, D2D1_FIGURE_BEGIN_FILLED);
            sink->AddLine(p1);
            sink->AddLine(p2);
            sink->EndFigure(D2D1_FIGURE_END_CLOSED);
            if (SUCCEEDED(sink->Close())) {
                brush->SetColor(to_d2d_color(cmd.fill, 1.0f));
                target->FillGeometry(geo, brush);
            }
        }
        if (sink) sink->Release();
        if (geo) geo->Release();
    }
    if (factory) factory->Release();
    brush->SetColor(to_d2d_color(cmd.border.color, 1.0f));
    const float bw = std::max(0.5f, cmd.border.width);
    target->DrawLine(p0, p1, brush, bw);
    target->DrawLine(p1, p2, brush, bw);
}

void draw_single_command(
    ID2D1RenderTarget* target,
    ID2D1SolidColorBrush* brush,
    IDWriteFactory* dwrite_factory,
    const RenderList& list,
    const RenderCmd& cmd,
    float dpi_scale) noexcept {
    const Direction dir = cmd.direction_override ? cmd.direction : list.direction;
    const float op = (static_cast<uint8_t>(cmd.layer) >= static_cast<uint8_t>(RenderLayer::Portal)) ? 1.0f : cmd.opacity;

    switch (cmd.kind) {
        case CmdKind::SvgIcon:
            if (cmd.icon) {
                brush->SetColor(to_d2d_color(cmd.fill, op));
                win::draw_svg_icon(target, brush, *cmd.icon, {cmd.rect.x, cmd.rect.y, cmd.rect.width, cmd.rect.height}, dir);
            }
            break;
        case CmdKind::Clear:
            target->Clear(to_d2d_color(cmd.fill, op));
            break;
        case CmdKind::FillRoundedRect: {
            const float r = tokens::clamp_corner_radius(cmd.radius, cmd.rect.width, cmd.rect.height);
            const D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(to_d2d_rect(cmd.rect), r, r);
            if (cmd.fill.a > 0) {
                brush->SetColor(to_d2d_color(cmd.fill, op));
                target->FillRoundedRectangle(rr, brush);
            }
            if (cmd.inset_highlight.inset && cmd.inset_highlight.color.a > 0 && cmd.rect.width > r * 2.0f) {
                brush->SetColor(to_d2d_color(cmd.inset_highlight.color, op));
                target->DrawLine(D2D1::Point2F(cmd.rect.x + r, cmd.rect.y + 0.5f),
                                 D2D1::Point2F(cmd.rect.right() - r, cmd.rect.y + 0.5f),
                                 brush, tokens::metrics::hairline_px(dpi_scale));
            }
            if (cmd.border.width > 0.0f && cmd.border.color.a > 0) {
                brush->SetColor(to_d2d_color(cmd.border.color, op));
                target->DrawRoundedRectangle(rr, brush, cmd.border.width);
            }
            break;
        }
        case CmdKind::StrokeRoundedRect:
            if (cmd.border.width > 0.0f && cmd.border.color.a > 0) {
                const float r = tokens::clamp_corner_radius(cmd.radius, cmd.rect.width, cmd.rect.height);
                brush->SetColor(to_d2d_color(cmd.border.color, op));
                target->DrawRoundedRectangle(D2D1::RoundedRect(to_d2d_rect(cmd.rect), r, r), brush, cmd.border.width);
            }
            break;
        case CmdKind::FillCircle: {
            const D2D1_ELLIPSE el = D2D1::Ellipse(D2D1::Point2F(cmd.rect.center_x(), cmd.rect.center_y()),
                                                  cmd.rect.width * 0.5f, cmd.rect.height * 0.5f);
            brush->SetColor(to_d2d_color(cmd.fill, op));
            target->FillEllipse(el, brush);
            if (cmd.border.width > 0.0f && cmd.border.color.a > 0) {
                brush->SetColor(to_d2d_color(cmd.border.color, op));
                target->DrawEllipse(el, brush, cmd.border.width);
            }
            break;
        }
        case CmdKind::StrokeCircle: {
            const D2D1_ELLIPSE el = D2D1::Ellipse(D2D1::Point2F(cmd.rect.center_x(), cmd.rect.center_y()),
                                                  cmd.rect.width * 0.5f, cmd.rect.height * 0.5f);
            brush->SetColor(to_d2d_color(cmd.border.color, op));
            target->DrawEllipse(el, brush, std::max(0.5f, cmd.border.width));
            break;
        }
        case CmdKind::Arc:
            draw_arc(target, brush, cmd);
            break;
        case CmdKind::Line: {
            ID2D1StrokeStyle* style = nullptr;
            if (cmd.dashed) {
                ID2D1Factory* factory = nullptr;
                target->GetFactory(&factory);
                if (factory) {
                    const auto props = D2D1::StrokeStyleProperties(
                        D2D1_CAP_STYLE_FLAT, D2D1_CAP_STYLE_FLAT, D2D1_CAP_STYLE_FLAT,
                        D2D1_LINE_JOIN_MITER, 10.0f, D2D1_DASH_STYLE_DASH, 0.0f);
                    factory->CreateStrokeStyle(props, nullptr, 0, &style);
                    factory->Release();
                }
            }
            brush->SetColor(to_d2d_color(cmd.border.color, op));
            target->DrawLine(D2D1::Point2F(cmd.rect.x, cmd.rect.y), D2D1::Point2F(cmd.rect.right(), cmd.rect.bottom()),
                             brush, std::max(0.5f, cmd.border.width), style);
            if (style) style->Release();
            break;
        }
        case CmdKind::PopCaret:
            draw_pop_caret(target, brush, cmd);
            break;
        case CmdKind::Text: {
            if (!dwrite_factory || cmd.text.empty()) break;
            bool force_ltr = false;
            const std::wstring wide = prepare_dwrite_text(cmd.text, force_ltr);
            const bool render_ltr = force_ltr || cmd.monospace;
            const bool use_rtl_reading = (dir == Direction::Rtl) && !render_ltr;
            const bool flip_align = (dir == Direction::Rtl) && render_ltr;
            const std::wstring family = utf8_to_wide(cmd.monospace ? tokens::kFontMono : tokens::kFontPrimary);
            const std::wstring locale = resolve_dwrite_locale(list, cmd);
            IDWriteTextFormat* fmt = nullptr;
            if (SUCCEEDED(dwrite_factory->CreateTextFormat(family.c_str(), nullptr, to_dwrite_weight(cmd.font_weight),
                                                           DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL,
                                                           cmd.font_size, locale.c_str(), &fmt)) && fmt) {
                if (use_rtl_reading) fmt->SetReadingDirection(DWRITE_READING_DIRECTION_RIGHT_TO_LEFT);
                fmt->SetTextAlignment(to_dwrite_align(cmd.text_align, flip_align));
                fmt->SetParagraphAlignment(DWRITE_PARAGRAPH_ALIGNMENT_CENTER);
                fmt->SetWordWrapping(cmd.multiline ? DWRITE_WORD_WRAPPING_WRAP : DWRITE_WORD_WRAPPING_NO_WRAP);
                IDWriteInlineObject* ellipsis = nullptr;
                if (SUCCEEDED(dwrite_factory->CreateEllipsisTrimmingSign(fmt, &ellipsis)) && ellipsis) {
                    const DWRITE_TRIMMING trimming{DWRITE_TRIMMING_GRANULARITY_CHARACTER, 0U, 0U};
                    fmt->SetTrimming(&trimming, ellipsis);
                }
                brush->SetColor(to_d2d_color(cmd.fill, op));
                target->DrawText(wide.c_str(), static_cast<UINT32>(wide.size()), fmt, to_d2d_rect(cmd.rect),
                                 brush, D2D1_DRAW_TEXT_OPTIONS_CLIP);
                if (ellipsis) ellipsis->Release();
                fmt->Release();
            }
            break;
        }
        case CmdKind::PushClip:
            target->PushAxisAlignedClip(to_d2d_rect(cmd.rect), D2D1_ANTIALIAS_MODE_PER_PRIMITIVE);
            break;
        case CmdKind::PopClip:
            target->PopAxisAlignedClip();
            break;
    }
}

} // namespace

void draw_render_list(ID2D1RenderTarget* target, ID2D1SolidColorBrush* brush, IDWriteFactory* dwrite_factory,
                      const RenderList& list, float dpi_scale) noexcept {
    if (!target || !brush) return;
    for (int layer = 0; layer <= static_cast<int>(RenderLayer::Tooltip); ++layer) {
        const auto cur = static_cast<RenderLayer>(layer);
        for (const auto& cmd : list.commands) {
            if (cmd.layer == cur) draw_single_command(target, brush, dwrite_factory, list, cmd, dpi_scale);
        }
    }
}

WarpD2DRenderer::~WarpD2DRenderer() { release(); }

bool WarpD2DRenderer::initialize(HWND hwnd) {
    hwnd_ = hwnd;
    if (!warp_module_) warp_module_ = LoadLibraryW(L"d3d10warp.dll");
    if (!d2d_factory_) {
        if (FAILED(D2D1CreateFactory(D2D1_FACTORY_TYPE_SINGLE_THREADED, __uuidof(ID2D1Factory), nullptr,
                                     reinterpret_cast<void**>(&d2d_factory_))) || !d2d_factory_) return false;
    }
    if (!dwrite_factory_) {
        if (FAILED(DWriteCreateFactory(DWRITE_FACTORY_TYPE_SHARED, __uuidof(IDWriteFactory),
                                       reinterpret_cast<IUnknown**>(&dwrite_factory_))) || !dwrite_factory_) return false;
    }
    return ensure_target();
}

bool WarpD2DRenderer::ensure_target() {
    if (target_) return true;
    if (!d2d_factory_ || !hwnd_) return false;
    RECT rc{};
    GetClientRect(hwnd_, &rc);
    width_px_ = static_cast<uint32_t>(std::max<LONG>(1L, rc.right - rc.left));
    height_px_ = static_cast<uint32_t>(std::max<LONG>(1L, rc.bottom - rc.top));

    const auto rt_props = D2D1::RenderTargetProperties(
        D2D1_RENDER_TARGET_TYPE_SOFTWARE,
        D2D1::PixelFormat(DXGI_FORMAT_B8G8R8A8_UNORM, D2D1_ALPHA_MODE_PREMULTIPLIED),
        96.0f * dpi_scale_, 96.0f * dpi_scale_);
    const auto hwnd_props = D2D1::HwndRenderTargetProperties(hwnd_, D2D1::SizeU(width_px_, height_px_), D2D1_PRESENT_OPTIONS_NONE);
    if (FAILED(d2d_factory_->CreateHwndRenderTarget(rt_props, hwnd_props, &target_)) || !target_) return false;
    target_->SetTextAntialiasMode(D2D1_TEXT_ANTIALIAS_MODE_GRAYSCALE);
    target_->SetAntialiasMode(D2D1_ANTIALIAS_MODE_PER_PRIMITIVE);
    return SUCCEEDED(target_->CreateSolidColorBrush(to_d2d_color(tokens::kDarkPalette.text_primary), &brush_));
}

void WarpD2DRenderer::resize(uint32_t width_px, uint32_t height_px, float dpi_scale) {
    width_px_ = std::max<uint32_t>(1U, width_px);
    height_px_ = std::max<uint32_t>(1U, height_px);
    dpi_scale_ = dpi_scale > 0.25f ? dpi_scale : 1.0f;
    if (target_) {
        target_->SetDpi(96.0f * dpi_scale_, 96.0f * dpi_scale_);
        target_->Resize(D2D1::SizeU(width_px_, height_px_));
    }
}

bool WarpD2DRenderer::render(const RenderList& list) {
    if (!ensure_target()) return false;
    target_->BeginDraw();
    draw_render_list(target_, brush_, dwrite_factory_, list, dpi_scale_);
    const HRESULT hr = target_->EndDraw();
    if (hr == D2DERR_RECREATE_TARGET) {
        if (brush_) { brush_->Release(); brush_ = nullptr; }
        if (target_) { target_->Release(); target_ = nullptr; }
        return false;
    }
    return SUCCEEDED(hr);
}

void WarpD2DRenderer::release() noexcept {
    if (brush_) { brush_->Release(); brush_ = nullptr; }
    if (target_) { target_->Release(); target_ = nullptr; }
    if (dwrite_factory_) { dwrite_factory_->Release(); dwrite_factory_ = nullptr; }
    if (d2d_factory_) { d2d_factory_->Release(); d2d_factory_ = nullptr; }
    if (warp_module_) { FreeLibrary(warp_module_); warp_module_ = nullptr; }
}

} // namespace lux::win32

#endif // _WIN32
