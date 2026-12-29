#pragma once

#include <optional>
#include <string_view>
#include <vector>

namespace lux::win {

struct SvgBox { double x, y, width, height; };
struct SvgPoint { double x{}, y{}; };
enum class SvgOp { MoveTo, LineTo, CubicTo, Close };
struct SvgSegment {
    SvgOp op;
    SvgPoint end, control1{}, control2{};
};

std::optional<std::vector<SvgSegment>> parse_svg_path(std::string_view path, SvgBox view, SvgBox target);

}
