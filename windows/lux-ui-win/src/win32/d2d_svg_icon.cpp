#ifdef _WIN32
#include "lux_d2d_svg.hpp"
#include "lux_ui_win.h"

#include <d2d1.h>
#include <wrl/client.h>

#include <algorithm>
#include <cmath>
#include <limits>

namespace lux::win {
namespace {
using Microsoft::WRL::ComPtr;

D2D1_POINT_2F point(SvgPoint value) noexcept {
    return {static_cast<float>(value.x), static_cast<float>(value.y)};
}

D2D1_COLOR_F argb_to_d2d(uint32_t argb, float opacity_scale) noexcept {
    const ColorRgba c = ColorRgba::from_argb(argb);
    return D2D1::ColorF(c.r_f(), c.g_f(), c.b_f(),
                        c.alpha_f() * std::clamp(opacity_scale, 0.0f, 1.0f));
}

bool is_multicolor_flag(const tokens::VectorIcon& icon, const SvgBox& view) noexcept {
    if (view.width != 24.0 || view.height != 16.0 || !icon.paths) return false;
    for (std::size_t i = 0; i < icon.path_count; ++i) {
        if (icon.paths[i].color_argb != 0U) return true;
    }
    return false;
}

D2D1_ROUNDED_RECT fitted_flag_rounded_rect(const SvgBox& view, const SvgBox& dest) noexcept {
    const double scale = (std::min)(dest.width / view.width, dest.height / view.height);
    const float fw = static_cast<float>(view.width * scale);
    const float fh = static_cast<float>(view.height * scale);
    const float fx = static_cast<float>(dest.x + (dest.width - view.width * scale) * 0.5);
    const float fy = static_cast<float>(dest.y + (dest.height - view.height * scale) * 0.5);
    const float radius = tokens::clamp_corner_radius(2.0f, fw, fh);
    return D2D1::RoundedRect(D2D1::RectF(fx, fy, fx + fw, fy + fh), radius, radius);
}
} // namespace

bool draw_svg_icon(ID2D1RenderTarget* target, ID2D1Brush* brush, std::string_view path,
                   SvgBox view, SvgBox destination, double stroke_width, bool even_odd) noexcept {
    if (!target || !brush || !std::isfinite(stroke_width) || stroke_width < 0) return false;
    try {
        const auto segments = parse_svg_path(path, view, destination);
        if (!segments) return false;
        if (segments->empty()) return true;
        const bool filled = stroke_width == 0;
        const double width = stroke_width * (std::min)(destination.width / view.width, destination.height / view.height);
        if (!std::isfinite(width) || width > (std::numeric_limits<float>::max)()) return false;

        ComPtr<ID2D1Factory> factory;
        target->GetFactory(factory.GetAddressOf());
        ComPtr<ID2D1PathGeometry> geometry;
        ComPtr<ID2D1GeometrySink> sink;
        if (FAILED(factory->CreatePathGeometry(geometry.GetAddressOf())) ||
            FAILED(geometry->Open(sink.GetAddressOf()))) {
            return false;
        }
        sink->SetFillMode(even_odd ? D2D1_FILL_MODE_ALTERNATE : D2D1_FILL_MODE_WINDING);
        bool open = false;
        for (const auto& segment : *segments) {
            switch (segment.op) {
                case SvgOp::MoveTo:
                    if (open) sink->EndFigure(D2D1_FIGURE_END_OPEN);
                    sink->BeginFigure(point(segment.end),
                                      filled ? D2D1_FIGURE_BEGIN_FILLED : D2D1_FIGURE_BEGIN_HOLLOW);
                    open = true;
                    break;
                case SvgOp::LineTo:
                    sink->AddLine(point(segment.end));
                    break;
                case SvgOp::CubicTo:
                    sink->AddBezier({point(segment.control1), point(segment.control2), point(segment.end)});
                    break;
                case SvgOp::Close:
                    sink->EndFigure(D2D1_FIGURE_END_CLOSED);
                    open = false;
                    break;
            }
        }
        if (open) sink->EndFigure(D2D1_FIGURE_END_OPEN);
        if (FAILED(sink->Close())) return false;

        if (filled) {
            target->FillGeometry(geometry.Get(), brush);
        } else {
            const auto props = D2D1::StrokeStyleProperties(
                D2D1_CAP_STYLE_ROUND, D2D1_CAP_STYLE_ROUND,
                D2D1_CAP_STYLE_ROUND, D2D1_LINE_JOIN_ROUND);
            ComPtr<ID2D1StrokeStyle> style;
            if (FAILED(factory->CreateStrokeStyle(props, nullptr, 0, style.GetAddressOf()))) return false;
            target->DrawGeometry(geometry.Get(), brush, static_cast<float>(width), style.Get());
        }
        return true;
    } catch (...) {
        return false;
    }
}

bool draw_svg_icon(ID2D1RenderTarget* target, ID2D1Brush* brush, const tokens::VectorIcon& icon,
                   SvgBox destination, Direction direction) noexcept {
    if (!target || !brush || !icon.paths) return false;
    const SvgBox view{icon.box[0], icon.box[1], icon.box[2], icon.box[3]};
    const float base_opacity = brush->GetOpacity();

    D2D1_MATRIX_3X2_F saved_transform{};
    const bool flip_rtl = (direction == Direction::Rtl && icon.mirror_in_rtl);
    if (flip_rtl) {
        target->GetTransform(&saved_transform);
        const D2D1_POINT_2F center = D2D1::Point2F(
            static_cast<float>(destination.x + destination.width * 0.5),
            static_cast<float>(destination.y + destination.height * 0.5));
        target->SetTransform(D2D1::Matrix3x2F::Scale(-1.0f, 1.0f, center) * saved_transform);
    }

    const bool flag_mode = is_multicolor_flag(icon, view);
    D2D1_ROUNDED_RECT flag_rr{};
    ComPtr<ID2D1RoundedRectangleGeometry> flag_clip;
    ComPtr<ID2D1Layer> flag_layer;
    bool pushed_layer = false;
    if (flag_mode) {
        flag_rr = fitted_flag_rounded_rect(view, destination);
        ComPtr<ID2D1Factory> factory;
        target->GetFactory(factory.GetAddressOf());
        if (factory &&
            SUCCEEDED(factory->CreateRoundedRectangleGeometry(flag_rr, flag_clip.GetAddressOf())) &&
            SUCCEEDED(target->CreateLayer(flag_layer.GetAddressOf()))) {
            target->PushLayer(D2D1::LayerParameters(flag_rr.rect, flag_clip.Get()), flag_layer.Get());
            pushed_layer = true;
        }
    }

    bool ok = true;
    for (std::size_t index = 0; ok && index < icon.path_count; ++index) {
        const auto& layer = icon.paths[index];
        const double sw = layer.is_fill ? 0.0 : static_cast<double>(layer.stroke_width);
        if (layer.color_argb != 0U) {
            ComPtr<ID2D1SolidColorBrush> color_brush;
            const D2D1_COLOR_F col = argb_to_d2d(layer.color_argb, base_opacity * layer.opacity);
            if (SUCCEEDED(target->CreateSolidColorBrush(col, color_brush.GetAddressOf())) && color_brush) {
                ok = draw_svg_icon(target, color_brush.Get(), layer.d, view, destination, sw, layer.even_odd);
            } else {
                ok = false;
            }
        } else {
            brush->SetOpacity(base_opacity * layer.opacity);
            ok = draw_svg_icon(target, brush, layer.d, view, destination, sw, layer.even_odd);
        }
    }

    if (pushed_layer) {
        target->PopLayer();
    }

    if (flag_mode && ok) {
        // Subtle neutral hairline frame so white-field flags (JP/SG/KR/IL) stay crisp on #FFFFFF and #111111.
        const ColorRgba frame_c = tokens::kResizerActive;
        ComPtr<ID2D1SolidColorBrush> border_brush;
        const D2D1_COLOR_F col = D2D1::ColorF(
            frame_c.r_f(), frame_c.g_f(), frame_c.b_f(),
            frame_c.alpha_f() * std::clamp(base_opacity, 0.0f, 1.0f));
        if (SUCCEEDED(target->CreateSolidColorBrush(col, border_brush.GetAddressOf())) && border_brush) {
            target->DrawRoundedRectangle(flag_rr, border_brush.Get(), 0.65f);
        }
    }

    brush->SetOpacity(base_opacity);
    if (flip_rtl) {
        target->SetTransform(saved_transform);
    }
    return ok;
}

} // namespace lux::win

extern "C" bool lux_win_draw_svg_icon(ID2D1RenderTarget* target, ID2D1Brush* brush, const char* path,
                                      LuxRect view, LuxRect dest, float stroke_width, bool even_odd) {
    return path && lux::win::draw_svg_icon(target, brush, path,
                                           {view.x, view.y, view.width, view.height},
                                           {dest.x, dest.y, dest.width, dest.height},
                                           stroke_width, even_odd);
}
#endif
