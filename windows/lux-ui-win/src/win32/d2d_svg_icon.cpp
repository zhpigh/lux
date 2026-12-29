#ifdef _WIN32
#include "lux_d2d_svg.hpp"
#include "lux_ui_win.h"
#include <d2d1.h>
#include <algorithm>
#include <cmath>
#include <limits>
#include <wrl/client.h>

namespace lux::win {
namespace {
using Microsoft::WRL::ComPtr;
D2D1_POINT_2F point(SvgPoint value) {
    return {static_cast<float>(value.x), static_cast<float>(value.y)};
}
}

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
        if (FAILED(factory->CreatePathGeometry(geometry.GetAddressOf())) || FAILED(geometry->Open(sink.GetAddressOf()))) return false;
        sink->SetFillMode(even_odd ? D2D1_FILL_MODE_ALTERNATE : D2D1_FILL_MODE_WINDING);
        bool open = false;
        for (const auto& segment : *segments) {
            switch (segment.op) {
            case SvgOp::MoveTo:
                if (open) sink->EndFigure(D2D1_FIGURE_END_OPEN);
                sink->BeginFigure(point(segment.end), filled ? D2D1_FIGURE_BEGIN_FILLED : D2D1_FIGURE_BEGIN_HOLLOW);
                open = true;
                break;
            case SvgOp::LineTo: sink->AddLine(point(segment.end)); break;
            case SvgOp::CubicTo: sink->AddBezier({point(segment.control1), point(segment.control2), point(segment.end)}); break;
            case SvgOp::Close: sink->EndFigure(D2D1_FIGURE_END_CLOSED); open = false; break;
            }
        }
        if (open) sink->EndFigure(D2D1_FIGURE_END_OPEN);
        if (FAILED(sink->Close())) return false;
        if (filled) {
            target->FillGeometry(geometry.Get(), brush);
        } else {
            const auto props = D2D1::StrokeStyleProperties(D2D1_CAP_STYLE_ROUND, D2D1_CAP_STYLE_ROUND,
                                                           D2D1_CAP_STYLE_ROUND, D2D1_LINE_JOIN_ROUND);
            ComPtr<ID2D1StrokeStyle> style;
            if (FAILED(factory->CreateStrokeStyle(props, nullptr, 0, style.GetAddressOf()))) return false;
            target->DrawGeometry(geometry.Get(), brush, static_cast<float>(width), style.Get());
        }
        return true;
    } catch (...) { return false; }
}

bool draw_svg_icon(ID2D1RenderTarget* target, ID2D1Brush* brush, const tokens::VectorIcon& icon,
                   SvgBox destination) noexcept {
    if (!target || !brush || !icon.paths) return false;
    const SvgBox view{icon.box[0], icon.box[1], icon.box[2], icon.box[3]};
    const float opacity = brush->GetOpacity();
    bool ok = true;
    for (std::size_t index = 0; ok && index < icon.path_count; ++index) {
        const auto& layer = icon.paths[index];
        brush->SetOpacity(opacity * layer.opacity);
        ok = draw_svg_icon(target, brush, layer.d, view, destination, layer.is_fill ? 0 : layer.stroke_width, layer.even_odd);
    }
    brush->SetOpacity(opacity);
    return ok;
}
}

extern "C" bool lux_win_draw_svg_icon(ID2D1RenderTarget* target, ID2D1Brush* brush, const char* path,
                                      LuxRect view, LuxRect dest, float stroke_width, bool even_odd) {
    return path && lux::win::draw_svg_icon(target, brush, path, {view.x, view.y, view.width, view.height},
                                           {dest.x, dest.y, dest.width, dest.height}, stroke_width, even_odd);
}
#endif
