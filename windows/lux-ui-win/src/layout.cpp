#include "lux_layout.hpp"

#include <algorithm>
#include <cmath>

namespace lux {

namespace {
constexpr float kSidebarPadX = 10.0f;
constexpr float kSidebarFooterPadBottom = 10.0f;
constexpr float kSidebarFooterGap = 4.0f;
constexpr float kMinCanvasWidth = 240.0f;
} // namespace

float DpiMetrics::snap_px(float logical_dip) const noexcept {
    const float safe = scale > 0.25f ? scale : 1.0f;
    return std::round(logical_dip * safe) / safe;
}

float DpiMetrics::hairline_dip() const noexcept {
    return tokens::metrics::physical_hairline_dip(scale);
}

float DpiMetrics::css_hairline() const noexcept {
    return tokens::metrics::hairline_px(scale);
}

ShellLayoutState ShellLayoutState::create(AppBrand brand, Direction direction) noexcept {
    ShellLayoutState state{};
    state.brand = brand;
    state.direction = direction;
    state.main_sidebar_width = tokens::metrics::kSidebarMainDefault;
    state.settings_sidebar_width = state.default_settings_width();
    return state;
}

float ShellLayoutState::default_settings_width() const noexcept {
    return brand == AppBrand::Emo
               ? tokens::metrics::kSidebarSettingsEmoDefault
               : tokens::metrics::kSidebarSettingsDefault;
}

float ShellLayoutState::active_sidebar_width() const noexcept {
    if (settings_mode) {
        return std::clamp(
            settings_sidebar_width,
            tokens::metrics::kSidebarSettingsMin,
            tokens::metrics::kSidebarSettingsMax);
    }
    if (sidebar_collapsed) {
        return tokens::metrics::kSidebarMainCollapsed;
    }
    return std::clamp(
        main_sidebar_width,
        tokens::metrics::kSidebarMainMin,
        tokens::metrics::kSidebarMainMax);
}

void ShellLayoutState::toggle_collapse() noexcept {
    if (settings_mode) {
        return;
    }
    sidebar_collapsed = !sidebar_collapsed;
}

void ShellLayoutState::begin_drag(float pointer_x) noexcept {
    dragging = true;
    resizer_state = ResizerVisualState::Dragging;
    drag_anchor_x = pointer_x;
    drag_start_width = active_sidebar_width();
}

void ShellLayoutState::update_drag(float pointer_x, float viewport_width) noexcept {
    if (!dragging) {
        return;
    }
    const float raw_delta = pointer_x - drag_anchor_x;
    const float signed_delta = (direction == Direction::Rtl) ? -raw_delta : raw_delta;
    const float candidate = drag_start_width + signed_delta;
    const float max_by_viewport = std::max(tokens::metrics::kSidebarMainMin, viewport_width - kMinCanvasWidth);

    if (settings_mode) {
        const float max_w = std::min(tokens::metrics::kSidebarSettingsMax, max_by_viewport);
        settings_sidebar_width = std::clamp(candidate, tokens::metrics::kSidebarSettingsMin, max_w);
        return;
    }

    if (candidate < tokens::metrics::kSidebarMainCollapseThreshold) {
        sidebar_collapsed = true;
        return;
    }

    sidebar_collapsed = false;
    const float max_w = std::min(tokens::metrics::kSidebarMainMax, max_by_viewport);
    main_sidebar_width = std::clamp(candidate, tokens::metrics::kSidebarMainMin, max_w);
}

void ShellLayoutState::end_drag() noexcept {
    dragging = false;
    resizer_state = ResizerVisualState::Idle;
}

void ShellLayoutState::double_click_resizer() noexcept {
    if (settings_mode) {
        settings_sidebar_width = default_settings_width();
    } else {
        sidebar_collapsed = false;
        main_sidebar_width = tokens::metrics::kSidebarMainDefault;
    }
}

void ShellLayoutState::set_resizer_hover(bool hovered) noexcept {
    if (dragging) {
        resizer_state = ResizerVisualState::Dragging;
    } else {
        resizer_state = hovered ? ResizerVisualState::Hover : ResizerVisualState::Idle;
    }
}

ShellLayout compute_shell_layout(
    const ShellLayoutState& state,
    float viewport_width,
    float viewport_height,
    float dpi_scale) noexcept {
    const DpiMetrics dpi{dpi_scale};
    const float vw = std::max(viewport_width, 0.0f);
    const float vh = std::max(viewport_height, 0.0f);
    const float sb_w = std::min(state.active_sidebar_width(), vw);
    const float canvas_w = std::max(0.0f, vw - sb_w);
    const float bw = dpi.css_hairline();

    ShellLayout out{};
    out.viewport = {0.0f, 0.0f, vw, vh};
    out.canvas_margin = 0.0f;
    out.canvas_radius = 0.0f;
    out.resizer_cursor = CursorKind::EwResize;
    out.sidebar_collapsed = !state.settings_mode && state.sidebar_collapsed;
    out.settings_mode = state.settings_mode;

    switch (state.resizer_state) {
        case ResizerVisualState::Idle: out.resizer_color = tokens::kResizerIdle; break;
        case ResizerVisualState::Hover: out.resizer_color = tokens::kResizerHover; break;
        case ResizerVisualState::Dragging: out.resizer_color = tokens::kResizerActive; break;
    }

    const float cap_w = tokens::metrics::kCaptionButtonWidth;
    const float cap_h = tokens::metrics::kCaptionButtonHeight;

    if (state.direction == Direction::Ltr) {
        out.sidebar_rect = {0.0f, 0.0f, sb_w, vh};
        out.canvas_rect = {sb_w, 0.0f, canvas_w, vh};
        out.separator_hairline_rect = {sb_w, 0.0f, bw, vh};
        out.resizer_hit_rect = {
            sb_w - tokens::metrics::kResizerHalfOffset,
            0.0f,
            tokens::metrics::kResizerHitWidth,
            vh,
        };
        // Top-right [— □ ×], flush with corner (top=0, right=vw, border-radius=0).
        out.caption.close = {std::max(0.0f, vw - cap_w), 0.0f, cap_w, cap_h};
        out.caption.maximize = {std::max(0.0f, vw - cap_w * 2.0f), 0.0f, cap_w, cap_h};
        out.caption.minimize = {std::max(0.0f, vw - cap_w * 3.0f), 0.0f, cap_w, cap_h};
        out.caption.titlebar_drag = {
            0.0f,
            0.0f,
            std::max(0.0f, vw - cap_w * 3.0f),
            tokens::metrics::kCaptionTitlebarHeight,
        };
    } else {
        // RTL mirror: sidebar on right, full-bleed canvas on left, caption [× □ —] top-left.
        out.canvas_rect = {0.0f, 0.0f, canvas_w, vh};
        out.sidebar_rect = {canvas_w, 0.0f, sb_w, vh};
        out.separator_hairline_rect = {std::max(0.0f, canvas_w - bw), 0.0f, bw, vh};
        out.resizer_hit_rect = {
            canvas_w - tokens::metrics::kResizerHalfOffset,
            0.0f,
            tokens::metrics::kResizerHitWidth,
            vh,
        };
        out.caption.close = {0.0f, 0.0f, cap_w, cap_h};
        out.caption.maximize = {cap_w, 0.0f, cap_w, cap_h};
        out.caption.minimize = {cap_w * 2.0f, 0.0f, cap_w, cap_h};
        out.caption.titlebar_drag = {
            cap_w * 3.0f,
            0.0f,
            std::max(0.0f, vw - cap_w * 3.0f),
            tokens::metrics::kCaptionTitlebarHeight,
        };
    }

    // Main sidebar footer SSOT: Feedback -> Settings -> Theme.
    // Settings sidebar MUST NOT duplicate footer controls.
    out.footer.visible = !state.settings_mode;
    if (out.footer.visible) {
        const float item_h = tokens::metrics::kNavItemHeight;
        const float seg_h = tokens::metrics::kSegHeight;
        const float collapsed_btn = tokens::metrics::kCollapsedThemeBtnSize;
        const float inner_x = out.sidebar_rect.x + kSidebarPadX;
        const float inner_w = std::max(0.0f, out.sidebar_rect.width - kSidebarPadX * 2.0f);

        if (out.sidebar_collapsed) {
            out.footer.show_theme_segmented = false;
            out.footer.show_collapsed_theme_btn = true;
            const float btn_x = out.sidebar_rect.x + (out.sidebar_rect.width - collapsed_btn) * 0.5f;
            const float theme_y = std::max(0.0f, vh - kSidebarFooterPadBottom - collapsed_btn);
            const float settings_y = std::max(0.0f, theme_y - kSidebarFooterGap - item_h);
            const float feedback_y = std::max(0.0f, settings_y - kSidebarFooterGap - item_h);

            out.footer.feedback_rect = {btn_x, feedback_y, collapsed_btn, item_h};
            out.footer.settings_rect = {btn_x, settings_y, collapsed_btn, item_h};
            out.footer.collapsed_theme_btn_rect = {btn_x, theme_y, collapsed_btn, collapsed_btn};
            out.footer.collapsed_theme_offset_x =
                out.footer.collapsed_theme_btn_rect.center_x() - out.sidebar_rect.center_x();
        } else {
            out.footer.show_theme_segmented = true;
            out.footer.show_collapsed_theme_btn = false;
            const float theme_y = std::max(0.0f, vh - kSidebarFooterPadBottom - seg_h);
            const float settings_y = std::max(0.0f, theme_y - kSidebarFooterGap - item_h);
            const float feedback_y = std::max(0.0f, settings_y - kSidebarFooterGap - item_h);

            out.footer.feedback_rect = {inner_x, feedback_y, inner_w, item_h};
            out.footer.settings_rect = {inner_x, settings_y, inner_w, item_h};
            out.footer.theme_seg_rect = {inner_x, theme_y, inner_w, seg_h};
            out.footer.collapsed_theme_offset_x = 0.0f;
        }
    }

    return out;
}

std::vector<Rect> compute_flex_row(
    const Rect& container,
    const std::vector<FlexRowItem>& items,
    float gap,
    Direction direction) noexcept {
    std::vector<Rect> result;
    if (items.empty()) {
        return result;
    }
    result.resize(items.size());

    const float total_gaps = gap * static_cast<float>(items.size() > 1 ? items.size() - 1 : 0);
    const float available = std::max(0.0f, container.width - total_gaps);

    float total_basis = 0.0f;
    float total_grow = 0.0f;
    float total_shrink_weight = 0.0f;
    for (const auto& item : items) {
        total_basis += std::max(0.0f, item.basis);
        total_grow += std::max(0.0f, item.grow);
        total_shrink_weight += std::max(0.0f, item.shrink) * std::max(1.0f, item.basis);
    }

    std::vector<float> widths(items.size(), 0.0f);
    if (total_basis <= available) {
        const float free_space = available - total_basis;
        for (size_t i = 0; i < items.size(); ++i) {
            const float extra = (total_grow > 0.0f) ? free_space * (items[i].grow / total_grow) : 0.0f;
            widths[i] = std::max(items[i].min_width, items[i].basis + extra);
        }
    } else {
        // Shrink cleanly respecting min_width (0.0f protects 175% HiDPI from clipping/overflow).
        const float overflow = total_basis - available;
        for (size_t i = 0; i < items.size(); ++i) {
            const float weight = std::max(0.0f, items[i].shrink) * std::max(1.0f, items[i].basis);
            const float reduction = (total_shrink_weight > 0.0f) ? overflow * (weight / total_shrink_weight) : 0.0f;
            widths[i] = std::max(items[i].min_width, items[i].basis - reduction);
        }
    }

    if (direction == Direction::Ltr) {
        float cursor_x = container.x;
        for (size_t i = 0; i < items.size(); ++i) {
            result[i] = {cursor_x, container.y, widths[i], container.height};
            cursor_x += widths[i] + gap;
        }
    } else {
        float cursor_x = container.right();
        for (size_t i = 0; i < items.size(); ++i) {
            cursor_x -= widths[i];
            result[i] = {cursor_x, container.y, widths[i], container.height};
            cursor_x -= gap;
        }
    }
    return result;
}

void emit_shell_chrome(
    RenderList& out,
    const ShellLayout& layout,
    const Palette& palette,
    bool mica_enabled,
    float dpi_scale) {
    // 1. Clear full window: transparent when Win11 Mica is active so sidebar reveals native Mica.
    RenderCmd clear_cmd{};
    clear_cmd.kind = CmdKind::Clear;
    clear_cmd.rect = layout.viewport;
    clear_cmd.fill = palette.sidebar_surface(mica_enabled);
    out.push_cmd(clear_cmd);

    // 2. Right main canvas: ALWAYS 100% opaque #0A0A0A (Dark) / #FAFAFB (Light), full-bleed radius=0.
    RenderCmd canvas_cmd{};
    canvas_cmd.kind = CmdKind::FillRoundedRect;
    canvas_cmd.rect = layout.canvas_rect;
    canvas_cmd.radius = layout.canvas_radius; // 0.0f
    canvas_cmd.fill = palette.bg_canvas;
    canvas_cmd.opacity = 1.0f;
    out.push_cmd(canvas_cmd);

    // 3. Inline-start vertical hairline separator between sidebar and main canvas.
    RenderCmd sep_cmd{};
    sep_cmd.kind = CmdKind::FillRoundedRect;
    sep_cmd.rect = layout.separator_hairline_rect;
    sep_cmd.fill = palette.border;
    sep_cmd.border.width = tokens::metrics::hairline_px(dpi_scale);
    out.push_cmd(sep_cmd);

    // 4. Resizer visual ribbon (transparent idle, 0.18 hover, 0.28 active).
    if (layout.resizer_color.a > 0) {
        RenderCmd ribbon{};
        ribbon.kind = CmdKind::FillRoundedRect;
        ribbon.rect = layout.resizer_hit_rect;
        ribbon.fill = layout.resizer_color;
        out.push_cmd(ribbon);
    }

    // 5. Hit regions: titlebar drag, caption buttons, and 6px ew-resize splitter.
    out.push_hit({HitTargetKind::TitlebarDrag, 0, layout.caption.titlebar_drag, CursorKind::Arrow});
    out.push_hit({HitTargetKind::CaptionMinimize, 1, layout.caption.minimize, CursorKind::Arrow});
    out.push_hit({HitTargetKind::CaptionMaximize, 2, layout.caption.maximize, CursorKind::Arrow});
    out.push_hit({HitTargetKind::CaptionClose, 3, layout.caption.close, CursorKind::Arrow});
    out.push_hit({
        layout.settings_mode ? HitTargetKind::SettingsResizer : HitTargetKind::SidebarResizer,
        4,
        layout.resizer_hit_rect,
        layout.resizer_cursor,
    });
}

} // namespace lux
