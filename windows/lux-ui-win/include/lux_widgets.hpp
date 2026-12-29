#pragma once
// Clean-room MIT / Apache-2.0 — High-Frequency Shared Widgets (v2.0 4D SSOT).
// Adds LuxKeycap, LuxQuotaRing, LuxSlider (4-level thinking effort), LuxTable / LuxListCard,
// LuxFilterBar, LuxAvatar (with channel badge), LuxQrCode (pure vector), LuxMarkdownView,
// LuxTrayPopover (332px solid popover), and LuxScrollContainer.

#include "lux_components.hpp"

#include <array>
#include <cstdint>
#include <string>
#include <unordered_map>
#include <vector>

namespace lux {

/// 15. LuxKeycap — compact monochrome keyboard shortcut cap (paired with LuxBadge).
struct LuxKeycap {
    Rect bounds{};
    std::string keys;

    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 16. LuxQuotaRing — circular 3-tier quota indicator (>30% mono, 11-30% amber, <=10% red).
struct LuxQuotaRing {
    float cx = 0.0f;
    float cy = 0.0f;
    float radius = 12.0f;
    float stroke_width = 2.2f;
    int remaining_pct = 100;
    bool rate_limited = false;
    bool show_label = false;

    StatusTone resolve_tone() const noexcept;
    void emit(RenderList& out, const Palette& pal) const;
};

/// 17. LuxSlider — 4-level thinking effort / discrete stepped knob slider (RTL-aware).
struct LuxSlider {
    uint32_t id = 0;
    Rect bounds{};
    std::vector<std::string> stop_labels;
    size_t selected_index = 1;
    Direction direction = Direction::Ltr;

    size_t stop_count() const noexcept;
    bool select_index(size_t idx) noexcept;
    bool select_by_x(float pointer_x) noexcept;
    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 18. LuxTable & LuxListCard — multi-column table & structured list card with hairlines.
struct TableColumn {
    std::string header;
    float weight = 1.0f;
    TextAlign align = TextAlign::Start;
    bool tabular_nums = false;
};

struct TableRowData {
    uint32_t id = 0;
    std::vector<std::string> cells;
    const tokens::VectorIcon* leading_icon = nullptr;
    StatusTone status_tone = StatusTone::Neutral;
    bool has_status_dot = false;
};

struct LuxTable {
    Rect bounds{};
    std::vector<TableColumn> columns;
    std::vector<TableRowData> rows;
    float header_height = 32.0f;
    float row_height = 38.0f;
    Direction direction = Direction::Ltr;

    float total_height() const noexcept;
    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

struct ListCardRow {
    uint32_t id = 0;
    std::string title;
    std::string subtitle;
    std::string trailing;
    const tokens::VectorIcon* icon = nullptr;
    StatusTone dot_tone = StatusTone::Neutral;
    bool show_dot = false;
};

struct LuxListCard {
    Rect bounds{};
    std::vector<ListCardRow> rows;
    float row_height = 48.0f;
    Direction direction = Direction::Ltr;

    float total_height() const noexcept;
    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 19. LuxFilterBar — filter chips + optional search input (RTL-aware).
struct LuxFilterBar {
    uint32_t base_id = 5000;
    Rect bounds{};
    std::vector<std::string> chips;
    size_t active_chip = 0;
    bool show_search = false;
    uint32_t search_input_id = 5099;
    std::string search_value;
    std::string search_placeholder;
    bool search_focused = false;
    Direction direction = Direction::Ltr;

    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 20. LuxAvatar — circular monochrome avatar with optional channel SVG badge.
struct LuxAvatar {
    float cx = 0.0f;
    float cy = 0.0f;
    float diameter = 32.0f;
    std::string initials;
    const tokens::VectorIcon* icon = nullptr;
    const tokens::VectorIcon* channel_badge = nullptr;
    StatusTone online_tone = StatusTone::Neutral;
    bool show_online_dot = false;
    Direction direction = Direction::Ltr;

    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 21. LuxQrCode — pure vector QR matrix (deterministic 21x21 finder + data modules).
struct LuxQrCode {
    Rect bounds{};
    std::string payload;

    static constexpr int kGridSize = 21;
    std::array<std::array<bool, kGridSize>, kGridSize> matrix() const noexcept;
    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 22. LuxMarkdownView — read-only structured Markdown renderer (headings/bullets/code/rules).
struct LuxMarkdownView {
    Rect bounds{};
    std::string markdown;
    Direction direction = Direction::Ltr;

    size_t block_count() const;
    float emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 23. LuxTrayPopover — 332px 100% opaque solid popover template with standard footer.
struct LuxTrayPopover {
    Rect bounds{0.0f, 0.0f, tokens::metrics::kTrayPopoverWidth, 240.0f};
    std::string title;
    std::string status_text;
    std::string open_label;
    bool master_enabled = true;
    ThemeMode theme_mode = ThemeMode::System;
    Direction direction = Direction::Ltr;
    const tokens::VectorIcon* brand_icon = &tokens::icons::kFlxMarkMono;
    uint32_t switch_id = 7001;
    uint32_t open_btn_id = 7002;
    uint32_t feedback_btn_id = 7003;
    uint32_t theme_seg_base_id = 7010;
    std::vector<ListCardRow> quick_rows;

    void emit(RenderList& out, const Palette& pal, float dpi_scale) const;
};

/// 24. LuxScrollContainer — route-keyed vertical scroll viewport with smooth wheel support.
struct LuxScrollContainer {
    Rect viewport{};
    float content_height = 0.0f;
    float scroll_top = 0.0f;
    std::unordered_map<uint32_t, float> route_offsets;
    uint32_t active_route = 0;

    void set_route(uint32_t route_id);
    void set_content_height(float h) noexcept;
    bool scroll_by(float delta_y) noexcept;
    float max_scroll() const noexcept;
    void begin_clip(RenderList& out) const;
    void end_clip_and_emit_scrollbar(RenderList& out, const Palette& pal, Direction dir) const;
};

} // namespace lux
