#include "lux_svg_path.hpp"

#include <algorithm>
#include <charconv>
#include <cmath>
#include <limits>
#include <locale>
#include <numbers>
#include <sstream>
#include <utility>

namespace lux::win {
namespace {
using Point = SvgPoint;
using Op = SvgOp;
Point operator+(Point lhs, Point rhs) { return {lhs.x + rhs.x, lhs.y + rhs.y}; }
Point operator-(Point lhs, Point rhs) { return {lhs.x - rhs.x, lhs.y - rhs.y}; }
Point operator*(Point point, double factor) { return {point.x * factor, point.y * factor}; }
bool digit(char ch) { return ch >= '0' && ch <= '9'; }
struct Invalid {};

template<typename Number>
Number decimal(std::string_view token) {
    Number value{};
    if constexpr (requires { std::from_chars(token.data(), token.data() + token.size(), value); }) {
        if (token.front() == '+') token.remove_prefix(1);
        const auto* end = token.data() + token.size();
        const auto parsed = std::from_chars(token.data(), end, value);
        if (parsed.ec != std::errc{} || parsed.ptr != end) throw Invalid{};
    } else {
        std::istringstream stream{std::string(token)};
        stream.imbue(std::locale::classic());
        if (!(stream >> value)) throw Invalid{};
    }
    if (!std::isfinite(value)) throw Invalid{};
    return value;
}

class Scanner {
    std::string_view input;
    bool comma_allowed = false;
    char peek() const { return input.empty() ? '\0' : input.front(); }
    void advance() { input.remove_prefix(1); }
    void space() { while (!input.empty() && std::string_view(" \t\n\r").find(peek()) != input.npos) advance(); }
    void separator() {
        space();
        if (comma_allowed && peek() == ',') { advance(); space(); }
        comma_allowed = true;
    }
public:
    explicit Scanner(std::string_view data) : input(data) {}
    bool done() { space(); return input.empty(); }
    char command(char repeated) {
        if (std::string_view("MmLlHhVvCcSsQqTtAaZz").find(peek()) == input.npos) return repeated;
        const char cmd = peek();
        advance();
        comma_allowed = false;
        return cmd;
    }
    bool flag() {
        separator();
        const char ch = peek();
        if (ch != '0' && ch != '1') throw Invalid{};
        advance();
        return ch == '1';
    }
    double number() {
        separator();
        const auto start = input;
        if (peek() == '+' || peek() == '-') advance();
        bool digits = digit(peek());
        while (digit(peek())) advance();
        if (peek() == '.') {
            advance();
            digits = digits || digit(peek());
            while (digit(peek())) advance();
        }
        if (!digits) throw Invalid{};
        if (peek() == 'e' || peek() == 'E') {
            advance();
            if (peek() == '+' || peek() == '-') advance();
            if (!digit(peek())) throw Invalid{};
            while (digit(peek())) advance();
        }
        return decimal<double>(start.substr(0, start.size() - input.size()));
    }
};

void arc(std::vector<SvgSegment>& out, Point start, Point end, double rx, double ry,
         double rotation, bool large, bool sweep) {
    if (start.x == end.x && start.y == end.y) return;
    if (rx == 0 || ry == 0) { out.push_back({Op::LineTo, end}); return; }
    constexpr double pi = std::numbers::pi;
    const double phi = std::remainder(rotation, 360.0) * pi / 180;
    const double cosine = std::cos(phi), sine = std::sin(phi);
    const Point half = (start - end) * 0.5;
    double ux = (cosine * half.x + sine * half.y) / rx;
    double uy = (-sine * half.x + cosine * half.y) / ry;
    double chord = std::hypot(ux, uy);
    if (!(chord > 0) || !std::isfinite(chord)) throw Invalid{};
    if (chord > 1) {
        rx *= chord; ry *= chord; ux /= chord; uy /= chord; chord = 1;
    }
    const double offset = (large == sweep ? -1 : 1) * std::sqrt((1 - chord) * (1 + chord));
    const Point center{uy / chord * offset, -ux / chord * offset};
    const double angle = std::atan2(uy - center.y, ux - center.x);
    const double small_angle = 2 * std::asin(chord);
    const double span = (sweep ? 1 : -1) * (large ? 2 * pi - small_angle : small_angle);
    const double quadrants = std::abs(span) / (pi / 2);
    const int count = std::max(1, static_cast<int>(std::ceil(quadrants - 8 * std::numeric_limits<double>::epsilon())));
    const double step = span / count, handle = 4.0 / 3 * std::tan(step / 4);
    auto ellipse = [&](Point unit) -> Point {
        return {rx * cosine * unit.x - ry * sine * unit.y, rx * sine * unit.x + ry * cosine * unit.y};
    };
    const Point origin = (start + end) * 0.5 + ellipse(center);
    for (int index = 0; index < count; ++index) {
        const double from = angle + step * index, to = from + step;
        const Point next = index + 1 == count ? end : origin + ellipse({std::cos(to), std::sin(to)});
        out.push_back({Op::CubicTo, next, start + ellipse({-std::sin(from), std::cos(from)}) * handle,
                       next - ellipse({-std::sin(to), std::cos(to)}) * handle});
        start = next;
    }
}

std::vector<SvgSegment> read(std::string_view data) {
    Scanner scanner(data);
    std::vector<SvgSegment> out;
    Point current{}, origin{}, control{};
    char repeat = 0, previous = 0;
    while (!scanner.done()) {
        const char cmd = scanner.command(repeat);
        const bool relative = cmd >= 'a' && cmd <= 'z';
        const char kind = relative ? static_cast<char>(cmd - 'a' + 'A') : cmd;
        if (out.empty() && kind != 'M') throw Invalid{};
        if (previous == 'Z' && kind != 'M' && kind != 'Z') out.push_back({Op::MoveTo, current});
        auto point = [&]() {
            Point result{scanner.number(), scanner.number()};
            return relative ? current + result : result;
        };
        Point end = current;
        repeat = cmd;
        switch (kind) {
        case 'M':
            origin = end = point(); out.push_back({Op::MoveTo, end}); repeat = relative ? 'l' : 'L'; break;
        case 'L': end = point(); out.push_back({Op::LineTo, end}); break;
        case 'H': end.x = scanner.number() + (relative ? current.x : 0); out.push_back({Op::LineTo, end}); break;
        case 'V': end.y = scanner.number() + (relative ? current.y : 0); out.push_back({Op::LineTo, end}); break;
        case 'C': case 'S': {
            const Point first = kind == 'C' ? point() : (previous == 'S' || previous == 'C' ? current * 2 - control : current);
            control = point(); end = point(); out.push_back({Op::CubicTo, end, first, control}); break;
        }
        case 'Q': case 'T': {
            control = kind == 'Q' ? point() : (previous == 'T' || previous == 'Q' ? current * 2 - control : current);
            end = point();
            out.push_back({Op::CubicTo, end, current + (control - current) * (2.0 / 3), end + (control - end) * (2.0 / 3)});
            break;
        }
        case 'A': {
            const double rx = scanner.number(), ry = scanner.number(), rotation = scanner.number();
            if (rx < 0 || ry < 0) throw Invalid{};
            const bool large = scanner.flag(), sweep = scanner.flag();
            end = point(); arc(out, current, end, rx, ry, rotation, large, sweep); break;
        }
        case 'Z':
            end = origin; if (previous != 'Z') out.push_back({Op::Close, end}); repeat = 0; break;
        default: throw Invalid{};
        }
        current = end; previous = kind;
    }
    return out;
}
}

std::optional<std::vector<SvgSegment>> parse_svg_path(std::string_view path, SvgBox view, SvgBox target) {
    auto valid = [](SvgBox box) {
        return std::isfinite(box.x) && std::isfinite(box.y) && std::isfinite(box.width) && box.width > 0 &&
               std::isfinite(box.height) && box.height > 0;
    };
    if (!valid(view) || !valid(target)) return std::nullopt;
    const double scale = std::min(target.width / view.width, target.height / view.height);
    const Point offset{target.x + (target.width - view.width * scale) / 2,
                       target.y + (target.height - view.height * scale) / 2};
    try {
        auto segments = read(path);
        auto map = [&](Point& point) {
            point = offset + (point - Point{view.x, view.y}) * scale;
            constexpr double limit = std::numeric_limits<float>::max();
            if (!(std::abs(point.x) <= limit && std::abs(point.y) <= limit)) throw Invalid{};
        };
        for (auto& segment : segments) {
            map(segment.end);
            if (segment.op == Op::CubicTo) { map(segment.control1); map(segment.control2); }
        }
        return segments;
    } catch (const Invalid&) { return std::nullopt; }
}
}
