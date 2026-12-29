#pragma once

#ifdef _WIN32
#include "lux_svg_path.hpp"
#include "../../../tokens/generated/windows/lux_icon_tokens.hpp"

struct ID2D1RenderTarget;
struct ID2D1Brush;

namespace lux::win {
bool draw_svg_icon(ID2D1RenderTarget* target, ID2D1Brush* brush, std::string_view path,
                   SvgBox view, SvgBox destination, double stroke_width = 0, bool even_odd = false) noexcept;
bool draw_svg_icon(ID2D1RenderTarget* target, ID2D1Brush* brush, const tokens::VectorIcon& icon,
                   SvgBox destination) noexcept;
}
#endif
