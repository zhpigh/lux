#pragma once
// Clean-room MIT / Apache-2.0 — 14 Core Lux Components & Interactive State Machines.
// Aligned 1:1 with unified-component-metrics-ssot.md & components-and-overlays.md.

#include "lux_render_cmd.hpp"
#include "lux_tokens.hpp"

#include <cstdint>
#include <string>
#include <vector>

namespace lux {

enum class InteractionState : uint8_t {
    Default = 0,
    Hover = 1,
    Pressed = 2,
    FocusVisible = 3,
    Disabled = 4,
    Loading = 5,
};

enum class ButtonVariant : uint8_t {
    Primary = 0,
    Secondary = 1,
    Ghost = 2,
    Destructive = 3,
};

enum class ButtonSize : uint8_t {
    Xs = 0, // 24px
    Sm = 1, // 28px (toolbar parity with SegmentedControl)
    Md = 2, // 32px (standard buttons & inputs)
    Lg = 3, // 36px (prominent CTA)
};

enum class SwitchSize : uint8_t {
    Standard = 0, // 36x20, knob 16
    Compact = 1,  // 28x16, knob 12
};

enum class StatusTone : uint8_t {
    Success = 0,
    Info = 1,
    Warning = 2,
    Danger = 3,
    Neutral = 4,
};

/// 1. LuxCard — static card (#161616 Dark + 0.5px top highlight / #FFFFFF Light + soft shadow).
struct LuxCard {
    Rect bounds{};
    float radius = tokens::metrics::kCardRadius;
    bool secondary_surface = false;

    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 2. LuxSegmentedControl — .seg & .sb-theme-seg (28px, 0.5px outer hairline, 0px thumb border).
struct LuxSegmentedControl {
    Rect bounds{};
    std::vector<std::string> labels;
    size_t active_index = 0;
    size_t hovered_index = static_cast<size_t>(-1);
    Direction direction = Direction::Ltr;
    uint32_t base_id = 1000;

    bool select(size_t index) noexcept;
    std::vector<Rect> item_rects() const;
    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 3. LuxButton — 24/28/32/36px with full state machine & fixed-width loading zero-CLS.
struct LuxButton {
    uint32_t id = 0;
    Rect bounds{};
    std::string label;
    ButtonVariant variant = ButtonVariant::Secondary;
    ButtonSize size = ButtonSize::Md;
    InteractionState state = InteractionState::Default;

    float fixed_height() const noexcept;
    float corner_radius() const noexcept;
    float horizontal_padding() const noexcept;
    bool can_activate() const noexcept;
    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 4. LuxSwitch — Strategy-B monochrome toggle with RTL mirroring.
struct LuxSwitch {
    uint32_t id = 0;
    float x = 0.0f;
    float y = 0.0f;
    bool checked = false;
    SwitchSize size = SwitchSize::Standard;
    InteractionState state = InteractionState::Default;
    Direction direction = Direction::Ltr;

    bool toggle() noexcept;
    Rect track_rect() const noexcept;
    Rect knob_rect() const noexcept;
    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 5. LuxTextInput — 32px input, subtle 0.5px idle border (zero bright white idle ring).
struct LuxTextInput {
    uint32_t id = 0;
    Rect bounds{};
    std::string value;
    std::string placeholder;
    std::string error_message;
    InteractionState state = InteractionState::Default;

    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 6. LuxStatusDot — 6px / 7px Apple-vivid jewelry indicator.
struct LuxStatusDot {
    float cx = 0.0f;
    float cy = 0.0f;
    StatusTone tone = StatusTone::Success;
    bool large = false;

    float diameter() const noexcept;
    ColorRgba resolve_color(const Palette& pal) const noexcept;
    void emit(RenderList& out, const Palette& pal) const;
};

/// 7. LuxNavItem — 36px sidebar nav item (18px icon, soft hover/active, zero full white block).
struct LuxNavItem {
    uint32_t id = 0;
    Rect bounds{};
    std::string label;
    bool active = false;
    bool hovered = false;
    bool collapsed = false;
    const tokens::VectorIcon* icon = nullptr;

    void emit(RenderList& out, const Palette& pal) const;
};

/// 8. LuxProgressBar — 2px slim bar with tabular-nums companion readout.
struct LuxProgressBar {
    Rect bounds{};
    float progress = 0.0f; // 0.0..=1.0
    StatusTone tone = StatusTone::Neutral;

    void emit(RenderList& out, const Palette& pal) const;
};

/// 9. LuxBadge — restrained monochrome or semantic status pill.
struct LuxBadge {
    Rect bounds{};
    std::string label;
    StatusTone tone = StatusTone::Neutral;
    bool tabular_nums = false;

    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 10. LuxPopMenu — 100% opaque (#222224 / #FFFFFF), zero ancestor opacity<1, upward caret, inner scroll.
struct PopMenuItem {
    uint32_t id = 0;
    std::string label;
    std::string shortcut;
    bool destructive = false;
    bool disabled = false;
};

struct LuxPopMenu {
    bool open = false;
    Rect trigger_rect{};
    Rect viewport{};
    std::vector<PopMenuItem> items;
    size_t highlighted_index = 0;
    float scroll_offset = 0.0f;
    float max_height = 280.0f;
    float ancestor_opacity = 1.0f; // SSOT invariant: ALWAYS clamped/enforced to 1.0f.

    void open_for(const Rect& trigger) noexcept;
    void close() noexcept;
    void move_selection(int delta) noexcept;
    Rect compute_outer_rect(float content_width) const noexcept;
    Rect compute_inner_scroll_rect(const Rect& outer) const noexcept;
    float caret_tip_x(const Rect& outer) const noexcept;
    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 11. LuxModal — 100% opaque centered dialog (16px radius, Esc & focus-trap state).
struct LuxModal {
    bool open = false;
    bool confirm_style = false;
    bool dirty_form = false;
    std::string title;
    std::string body;
    std::string cancel_label = "Cancel";
    std::string primary_label = "Confirm";
    bool destructive_primary = false;

    bool handle_escape() noexcept;
    bool handle_scrim_click() noexcept;
    Rect compute_rect(const Rect& viewport) const noexcept;
    void emit(RenderList& out, const Palette& pal, const Rect& viewport, float dpi_scale) const;
};

/// 12. LuxSideDrawer — 100% opaque right-sliding (LTR) / left-sliding (RTL) panel.
struct LuxSideDrawer {
    bool open = false;
    float preferred_width = tokens::metrics::kDrawerDefaultWidth;
    Direction direction = Direction::Ltr;
    std::string title;

    Rect compute_rect(const Rect& viewport) const noexcept;
    void emit(RenderList& out, const Palette& pal, const Rect& viewport, float dpi_scale) const;
};

/// 13. LuxToastStack — fit-content adaptive bubbles (max 3, zero app logo, pause on hover).
struct ToastEntry {
    uint32_t id = 0;
    std::string message;
    StatusTone tone = StatusTone::Neutral;
    uint32_t remaining_ms = tokens::metrics::kToastDefaultTtlMs;
    bool hovered = false;
    bool sticky_error = false;
};

struct LuxToastStack {
    std::vector<ToastEntry> entries;
    bool show_app_logo = false; // SSOT invariant: MUST remain false.

    void push(ToastEntry entry);
    void tick(uint32_t dt_ms);
    void emit(RenderList& out, const Palette& pal, const Rect& viewport, float dpi_scale) const;
};

/// 14. LuxTooltip — 300ms hover delay state machine, 100% opaque, viewport-clamped.
struct LuxTooltip {
    std::string text;
    Rect anchor{};
    bool hovering = false;
    uint32_t hover_elapsed_ms = 0;

    void set_hovering(bool active, const Rect& anchor_rect) noexcept;
    void tick(uint32_t dt_ms) noexcept;
    bool is_visible() const noexcept;
    void emit(RenderList& out, const Palette& pal, const Rect& viewport, float dpi_scale) const;
};

} // namespace lux
