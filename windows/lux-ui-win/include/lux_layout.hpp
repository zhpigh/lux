#pragma once
// Clean-room MIT / Apache-2.0 — Zero-CLS Pure C++20 Layout Engine.
// Enforces SSOT sidebar widths, ew-resize 6px hit zone, double-click reset,
// RTL mirroring, 175% HiDPI min-width:0 protection, and persistent collapsed theme button.

#include "lux_render_cmd.hpp"
#include "lux_tokens.hpp"

#include <cstdint>

namespace lux {

enum class ResizerVisualState : uint8_t {
    Idle = 0,
    Hover = 1,
    Dragging = 2,
};

struct DpiMetrics {
    float scale = 1.0f;

    float snap_px(float logical_dip) const noexcept;
    float hairline_dip() const noexcept;
    float css_hairline() const noexcept;
};

struct FlexRowItem {
    float basis = 0.0f;
    float grow = 0.0f;
    float shrink = 1.0f;
    float min_width = 0.0f; // Critical for 175% HiDPI zero-overflow protection.
};

struct SidebarFooterLayout {
    bool visible = true;
    bool show_theme_segmented = true;
    bool show_collapsed_theme_btn = false;
    Rect feedback_rect{};
    Rect settings_rect{};
    Rect theme_seg_rect{};
    Rect collapsed_theme_btn_rect{};
    float collapsed_theme_offset_x = 0.0f; // Must be 0.0f (strictly centered).
    float nav_icon_size = tokens::metrics::kNavIconSize;
    float collapsed_theme_icon_size = tokens::metrics::kCollapsedThemeIconSize;
};

struct CaptionButtonsLayout {
    Rect minimize{};
    Rect maximize{};
    Rect close{};
    Rect titlebar_drag{};
};

struct ShellLayoutState {
    AppBrand brand = AppBrand::Jvs;
    Direction direction = Direction::Ltr;
    bool settings_mode = false;
    bool sidebar_collapsed = false;
    float main_sidebar_width = tokens::metrics::kSidebarMainDefault;
    float settings_sidebar_width = tokens::metrics::kSidebarSettingsDefault;
    ResizerVisualState resizer_state = ResizerVisualState::Idle;
    bool dragging = false;
    float drag_anchor_x = 0.0f;
    float drag_start_width = tokens::metrics::kSidebarMainDefault;

    static ShellLayoutState create(AppBrand brand, Direction direction = Direction::Ltr) noexcept;
    float default_settings_width() const noexcept;
    float active_sidebar_width() const noexcept;
    bool transitions_disabled() const noexcept { return dragging; }

    void toggle_collapse() noexcept;
    void begin_drag(float pointer_x) noexcept;
    void update_drag(float pointer_x, float viewport_width) noexcept;
    void end_drag() noexcept;
    void double_click_resizer() noexcept;
    void set_resizer_hover(bool hovered) noexcept;
};

struct ShellLayout {
    Rect viewport{};
    Rect sidebar_rect{};
    Rect resizer_hit_rect{};
    Rect separator_hairline_rect{};
    Rect canvas_rect{}; // Full-bleed margin=0 radius=0 100% opaque canvas.
    float canvas_margin = 0.0f;
    float canvas_radius = 0.0f;
    CursorKind resizer_cursor = CursorKind::EwResize;
    ColorRgba resizer_color = tokens::kResizerIdle;
    SidebarFooterLayout footer{};
    CaptionButtonsLayout caption{};
    bool sidebar_collapsed = false;
    bool settings_mode = false;
};

/// Computes the exact full-window shell geometry for LTR or RTL and any DPI scale.
ShellLayout compute_shell_layout(
    const ShellLayoutState& state,
    float viewport_width,
    float viewport_height,
    float dpi_scale) noexcept;

/// Computes horizontal flex row widths with `min-width: 0` HiDPI shrink guard so
/// 175% / 200% DPI narrow viewports never clip or overflow adjacent controls.
std::vector<Rect> compute_flex_row(
    const Rect& container,
    const std::vector<FlexRowItem>& items,
    float gap,
    Direction direction) noexcept;

/// Emits the shell background, Mica transparent sidebar region, vertical hairline,
/// resizer hit zone, and opaque right canvas into `RenderList`.
void emit_shell_chrome(
    RenderList& out,
    const ShellLayout& layout,
    const Palette& palette,
    bool mica_enabled,
    float dpi_scale);

} // namespace lux
