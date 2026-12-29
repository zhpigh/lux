#include "lux_svg_path.hpp"
#include "../../../tokens/generated/windows/lux_tokens.hpp"

#include <cmath>
#include <cstdlib>
#include <iostream>
#include <limits>
#include <numbers>

namespace {
using namespace lux::win;
using Op = SvgOp;
constexpr SvgBox unit{0, 0, 24, 24};
void require(bool value, std::string_view detail) {
    if (!value) { std::cerr << "SVG test failed: " << detail << '\n'; std::exit(1); }
}
auto parse(std::string_view data) {
    auto result = parse_svg_path(data, unit, unit);
    require(result.has_value(), data);
    return *result;
}
void near(SvgPoint point, double x, double y) {
    require(std::abs(point.x - x) < 1e-8 && std::abs(point.y - y) < 1e-8, "point mismatch");
}
SvgPoint sample(SvgPoint start, const SvgSegment& curve, double time) {
    const double rest = 1 - time;
    auto axis = [&](double first, double handle1, double handle2, double last) {
        return rest * rest * rest * first + 3 * rest * rest * time * handle1 +
               3 * rest * time * time * handle2 + time * time * time * last;
    };
    return {axis(start.x, curve.control1.x, curve.control2.x, curve.end.x),
            axis(start.y, curve.control1.y, curve.control2.y, curve.end.y)};
}

void grammar() {
    auto path = parse("m.5.5 1e1-2E+0H5h-1V3v+1Zl1,2z");
    require(path.size() == 10 && path[0].op == Op::MoveTo && path[1].op == Op::LineTo &&
            path[6].op == Op::Close && path[7].op == Op::MoveTo, "implicit commands and close");
    near(path[1].end, 10.5, -1.5); near(path[5].end, 4, 4); near(path[8].end, 1.5, 2.5);
    auto curves = parse("M0 0c1 2 3 4 5 6s2 3 4 5L1 2S0 0 4 5q3 6 9 0t9 0T32 5");
    near(curves[2].control1, 7, 8); near(curves[2].control2, 7, 9); near(curves[2].end, 9, 11);
    near(curves[4].control1, 1, 2); near(curves[5].control1, 6, 9); near(curves[5].control2, 9, 9);
    near(curves[6].control1, 17, 1); near(curves[7].end, 32, 5);
    auto smooth = parse("M2 2Q4 5 6 2l1 0t2 0C1 2 3 4 5 6 3 2 1 0 4 5");
    near(smooth[3].control1, 7, 2); near(smooth.back().end, 4, 5);
    auto fit = parse_svg_path("M-5 10L15 20", {-5, 10, 20, 10}, {7, 9, 100, 100});
    require(fit && fit->size() == 2, "fit"); near(fit->front().end, 7, 34); near(fit->back().end, 107, 84);
    for (auto invalid : {"L1 1", "M", "M,1 2", "M1,,2", "M1 2,", "M1 2,L3 4", "M. .", "M+e1 0",
                         "M1e 3", "M1e999 1", "M0 0x1 1", "M0 0Z1 2", "M0 0 A2 3 0 21 4 5", "M0 0 A2 3 0 1"}) {
        require(!parse_svg_path(invalid, unit, unit), invalid);
    }
    require(!parse_svg_path("M0 0", {0, 0, 0, 1}, unit), "zero viewBox");
    require(!parse_svg_path("M0 0", unit, {0, 0, 1, std::numeric_limits<double>::infinity()}), "infinite viewport");
}

void arcs() {
    auto quarter = parse("M10 0A10 10 0 010 10");
    require(quarter.size() == 2 && quarter[1].op == Op::CubicTo, "compact arc flags");
    const double handle = 40.0 / 3 * std::tan(std::numbers::pi / 8);
    near(quarter[1].control1, 10, handle); near(quarter[1].control2, handle, 10);
    for (int index = 0; index <= 100; ++index) {
        auto point = sample(quarter[0].end, quarter[1], index / 100.0);
        require(std::abs(std::hypot(point.x, point.y) - 10) < 0.0028, "quarter circle radial error");
    }
    auto rotated = parse("M0 10 a10 5 90 11 -5 -10");
    require(rotated.size() == 4, "large rotated arc"); near(rotated.back().end, -5, 0);
    auto ellipse = parse("M0 10 A10 5 90 01 -5 0");
    auto middle = sample(ellipse[0].end, ellipse[1], 0.5);
    near(middle, -5 / std::sqrt(2.0), 10 / std::sqrt(2.0));
    auto reverse = parse("M0 0a1 1 0 0010 0");
    require(reverse.size() == 3, "radii correction"); near(reverse[1].end, 5, 5);
    auto degenerate = parse("M1 1A2 2 0 1 1 1 1a0 2 0 0 1 2 0");
    require(degenerate.size() == 2 && degenerate[1].op == Op::LineTo, "degenerate arcs");
}

void catalog() {
    std::size_t layers = 0;
    for (auto* icon : lux::tokens::icons::kCatalog) {
        const SvgBox view{icon->box[0], icon->box[1], icon->box[2], icon->box[3]};
        for (std::size_t index = 0; index < icon->path_count; ++index) {
            ++layers;
            const auto& layer = icon->paths[index];
            auto result = parse_svg_path(layer.d, view, view);
            require(result && result->size() >= 2 && result->front().op == Op::MoveTo, layer.d);
            auto bounded = [&](SvgPoint point) {
                require(point.x >= view.x && point.y >= view.y && point.x <= view.x + view.width &&
                        point.y <= view.y + view.height, layer.d);
            };
            bool open = false;
            SvgPoint current{}, origin{};
            for (const auto& segment : *result) {
                bounded(segment.end);
                if (segment.op == Op::MoveTo) {
                    require(!layer.is_fill || !open, "unclosed filled contour"); open = true; origin = segment.end;
                } else {
                    require(open, "segment outside figure");
                    if (segment.op == Op::CubicTo) {
                        bounded(segment.control1); bounded(segment.control2);
                        for (int step = 1; step < 16; ++step) bounded(sample(current, segment, step / 16.0));
                    }
                    if (segment.op == Op::Close) { near(segment.end, origin.x, origin.y); open = false; }
                }
                current = segment.end;
            }
            require(!layer.is_fill || !open, "unclosed last filled contour");
        }
    }
    std::cout << lux::tokens::icons::kCatalog.size() << " catalog entries, " << layers << " paths passed\n";
}
}

int main() { grammar(); arcs(); catalog(); }
