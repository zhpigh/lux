# Drawing SVG icons

Link `lux_ui_win` and draw between the render target's `BeginDraw` and `EndDraw`. Supply a brush owned by the target. The destination is `{x, y, width, height}` in DIPs; the full viewBox is centered with uniform scaling. For example, in C++20:

```cpp
#include "lux_d2d_svg.hpp"

lux::win::draw_svg_icon(target, brush, lux::tokens::icons::kFlxMarkMono, {8, 8, 32, 32});
lux::win::draw_svg_icon(target, brush, path_d, {0, 0, 24, 24}, {8, 8, 32, 32}, 1.5);
```

The first overload applies each generated layer's opacity, fill rule, and stroke width. The raw path overload defaults to nonzero fill; use a positive stroke width (in source units) for a round stroke. The final optional `even_odd` argument selects even-odd filling.

In C, include `lux_ui_win.h` and use the Windows-only ABI:

```c
bool ok = lux_win_draw_svg_icon(target, brush, path_d, (LuxRect){0, 0, 24, 24}, (LuxRect){8, 8, 32, 32}, 1.5f, false);
```

The helper returns false for invalid paths or geometry creation failures. Check the caller's `EndDraw` result for deferred Direct2D errors. `CmdKind::SvgIcon` retains a pointer to the catalog descriptor, so custom descriptors and their layers must outlive render list playback.
