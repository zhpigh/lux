#include "lux_widgets.hpp"

#include <algorithm>
#include <cmath>

namespace lux {

namespace {
constexpr float kKeycapFontSize = 11.0f;
constexpr float kSliderTrackH = 4.0f;
constexpr float kSliderKnobD = 14.0f;
constexpr float kFilterChipH = 26.0f;
constexpr float kFilterGap = 6.0f;
} // namespace

// 15. LuxKeycap
void LuxKeycap::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const Rect r{bounds.x, bounds.y, bounds.width, bounds.height > 0.0f ? bounds.height : 20.0f};
    RenderCmd box{};
    box.kind = CmdKind::FillRoundedRect;
    box.rect = r;
    box.radius = tokens::clamp_corner_radius(tokens::metrics::kBtnXsRadius, r.width, r.height);
    box.fill = pal.bg_card_2;
    box.border = {tokens::metrics::hairline_px(dpi_scale), pal.border_strong};
    out.push_cmd(std::move(box));

    RenderCmd txt{};
    txt.kind = CmdKind::Text;
    txt.rect = r;
    constexpr std::string_view kLri = "\xE2\x81\xA6";
    txt.text = keys.starts_with(kLri) ? keys : LuxLocaleEnv::bidi_isolate_ltr(keys);
    txt.font_size = kKeycapFontSize;
    txt.font_weight = FontWeight::Medium;
    txt.text_align = TextAlign::Center;
    txt.monospace = true;
    txt.tabular_nums = true;
    txt.fill = pal.text_secondary;
    out.push_cmd(std::move(txt));
}

// 16. LuxQuotaRing (3-tier: >30% mono, 11-30% amber, <=10% or 429 red)
StatusTone LuxQuotaRing::resolve_tone() const noexcept {
    if (rate_limited || remaining_pct <= 10) return StatusTone::Danger;
    if (remaining_pct <= 30) return StatusTone::Warning;
    return StatusTone::Neutral;
}

void LuxQuotaRing::emit(RenderList& out, const Palette& pal) const {
    const float pct = static_cast<float>(std::clamp(remaining_pct, 0, 100)) / 100.0f;
    const Rect box{cx - radius, cy - radius, radius * 2.0f, radius * 2.0f};

    RenderCmd track{};
    track.kind = CmdKind::StrokeCircle;
    track.rect = box;
    track.radius = radius;
    track.border = {stroke_width, pal.border_strong};
    out.push_cmd(std::move(track));

    const StatusTone tone = resolve_tone();
    const ColorRgba fg = (tone == StatusTone::Danger)
                             ? pal.status_red
                             : (tone == StatusTone::Warning ? pal.status_yellow : pal.text_primary);
    if (pct > 0.0f) {
        RenderCmd arc{};
        arc.kind = CmdKind::Arc;
        arc.rect = box;
        arc.radius = radius;
        arc.start_deg = -90.0f;
        arc.sweep_deg = 360.0f * pct;
        arc.border = {stroke_width, fg};
        out.push_cmd(std::move(arc));
    }
    if (show_label) {
        RenderCmd lbl{};
        lbl.kind = CmdKind::Text;
        lbl.rect = box;
        lbl.text = LuxLocaleEnv::bidi_isolate_ltr(std::to_string(std::clamp(remaining_pct, 0, 100)) + "%");
        lbl.font_size = std::max(9.0f, radius * 0.62f);
        lbl.font_weight = FontWeight::Medium;
        lbl.text_align = TextAlign::Center;
        lbl.tabular_nums = true;
        lbl.fill = pal.text_primary;
        out.push_cmd(std::move(lbl));
    }
}

// 17. LuxSlider (4-level thinking effort knob, RTL-aware)
size_t LuxSlider::stop_count() const noexcept { return std::max<size_t>(2, stop_labels.size()); }

bool LuxSlider::select_index(size_t idx) noexcept {
    if (idx >= stop_count() || idx == selected_index) return false;
    selected_index = idx;
    return true;
}

bool LuxSlider::select_by_x(float pointer_x) noexcept {
    const size_t n = stop_count();
    if (bounds.width <= 1.0f || n < 2) return false;
    const float pad = kSliderKnobD * 0.5f;
    float ratio = std::clamp((pointer_x - (bounds.x + pad)) / std::max(1.0f, bounds.width - pad * 2.0f), 0.0f, 1.0f);
    if (direction == Direction::Rtl) ratio = 1.0f - ratio;
    return select_index(std::min(static_cast<size_t>(std::lround(ratio * static_cast<float>(n - 1))), n - 1));
}

void LuxSlider::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const size_t n = stop_count();
    const size_t clamped = std::min(selected_index, n - 1);
    const float pad = kSliderKnobD * 0.5f;
    const float track_y = bounds.y + 10.0f;
    const float track_x = bounds.x + pad;
    const float track_w = std::max(8.0f, bounds.width - pad * 2.0f);
    const float frac = static_cast<float>(clamped) / static_cast<float>(n - 1);
    const float bw = tokens::metrics::hairline_px(dpi_scale);

    RenderCmd track{};
    track.kind = CmdKind::FillRoundedRect;
    track.rect = {track_x, track_y - kSliderTrackH * 0.5f, track_w, kSliderTrackH};
    track.radius = tokens::clamp_corner_radius(tokens::metrics::kRadiusPill, track_w, kSliderTrackH);
    track.fill = pal.bg_track;
    track.border = {bw, pal.border};
    out.push_cmd(std::move(track));

    const float fill_w = track_w * frac;
    RenderCmd fill{};
    fill.kind = CmdKind::FillRoundedRect;
    fill.rect = {(direction == Direction::Rtl) ? (track_x + track_w - fill_w) : track_x,
                 track_y - kSliderTrackH * 0.5f, fill_w, kSliderTrackH};
    fill.radius = tokens::clamp_corner_radius(tokens::metrics::kRadiusPill, fill_w, kSliderTrackH);
    fill.fill = pal.pill_active;
    out.push_cmd(std::move(fill));

    for (size_t i = 0; i < n; ++i) {
        const float t = static_cast<float>(i) / static_cast<float>(n - 1);
        const float sx = track_x + track_w * ((direction == Direction::Rtl) ? (1.0f - t) : t);
        RenderCmd tick{};
        tick.kind = CmdKind::FillCircle;
        tick.rect = {sx - 2.5f, track_y - 2.5f, 5.0f, 5.0f};
        tick.radius = 2.5f;
        tick.fill = (i <= clamped) ? pal.pill_active : pal.border_strong;
        out.push_cmd(std::move(tick));
        if (i < stop_labels.size()) {
            const float lw = track_w / static_cast<float>(n);
            RenderCmd lbl{};
            lbl.kind = CmdKind::Text;
            lbl.rect = {std::clamp(sx - lw * 0.5f, bounds.x, std::max(bounds.x, bounds.right() - lw)),
                        track_y + 10.0f, lw, 16.0f};
            lbl.text = stop_labels[i];
            lbl.font_size = 11.0f;
            lbl.font_weight = (i == clamped) ? FontWeight::Medium : FontWeight::Regular;
            lbl.text_align = TextAlign::Center;
            lbl.fill = (i == clamped) ? pal.text_primary : pal.text_muted;
            out.push_cmd(std::move(lbl));
        }
    }

    const float kx = track_x + track_w * ((direction == Direction::Rtl) ? (1.0f - frac) : frac);
    RenderCmd knob{};
    knob.kind = CmdKind::FillCircle;
    knob.rect = {kx - kSliderKnobD * 0.5f, track_y - kSliderKnobD * 0.5f, kSliderKnobD, kSliderKnobD};
    knob.radius = kSliderKnobD * 0.5f;
    knob.fill = pal.pill_active;
    knob.border = {bw, pal.border_strong};
    out.push_cmd(std::move(knob));
    out.push_hit({HitTargetKind::Slider, id, {bounds.x, bounds.y, bounds.width, 34.0f}, CursorKind::Pointer});
}

// 18. LuxTable & LuxListCard
float LuxTable::total_height() const noexcept {
    return header_height + static_cast<float>(rows.size()) * row_height;
}

void LuxTable::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    if (columns.empty()) return;
    const float bw = tokens::metrics::hairline_px(dpi_scale);
    LuxCard{{bounds.x, bounds.y, bounds.width, total_height()}, tokens::metrics::kCardRadius, false, false}
        .emit(out, pal, dpi_scale);

    float total_w = 0.0f;
    for (const auto& col : columns) total_w += std::max(0.1f, col.weight);
    const float inner_w = std::max(0.0f, bounds.width - 24.0f);
    auto col_rect = [&](size_t ci, float y, float rh) -> Rect {
        float off = 0.0f;
        for (size_t c = 0; c < ci; ++c) off += inner_w * (std::max(0.1f, columns[c].weight) / total_w);
        const float cw = inner_w * (std::max(0.1f, columns[ci].weight) / total_w);
        return {(direction == Direction::Rtl) ? (bounds.right() - 12.0f - off - cw) : (bounds.x + 12.0f + off), y, cw, rh};
    };

    for (size_t c = 0; c < columns.size(); ++c) {
        RenderCmd hdr{};
        hdr.kind = CmdKind::Text;
        hdr.rect = col_rect(c, bounds.y, header_height);
        hdr.text = columns[c].header;
        hdr.font_size = 11.5f;
        hdr.font_weight = FontWeight::Medium;
        hdr.text_align = columns[c].align;
        hdr.fill = pal.text_muted;
        hdr.direction = direction;
        hdr.direction_override = true;
        out.push_cmd(std::move(hdr));
    }

    for (size_t r = 0; r < rows.size(); ++r) {
        const float ry = bounds.y + header_height + static_cast<float>(r) * row_height;
        RenderCmd div{};
        div.kind = CmdKind::Line;
        div.rect = {bounds.x + 12.0f, ry, std::max(0.0f, bounds.width - 24.0f), 0.0f};
        div.border = {bw, pal.border};
        out.push_cmd(std::move(div));

        const auto& row = rows[r];
        for (size_t c = 0; c < columns.size() && c < row.cells.size(); ++c) {
            Rect cell = col_rect(c, ry, row_height);
            if (c == 0 && row.leading_icon != nullptr) {
                const float ix = (direction == Direction::Rtl) ? (cell.right() - 14.0f) : cell.x;
                RenderCmd ic{};
                ic.kind = CmdKind::SvgIcon;
                ic.icon = row.leading_icon;
                ic.rect = {ix, cell.center_y() - 7.0f, 14.0f, 14.0f};
                ic.fill = pal.text_secondary;
                ic.direction = direction;
                ic.direction_override = true;
                out.push_cmd(std::move(ic));
                if (direction != Direction::Rtl) cell.x += 20.0f;
                cell.width = std::max(0.0f, cell.width - 20.0f);
            } else if (c == 0 && row.has_status_dot) {
                LuxStatusDot{(direction == Direction::Rtl) ? (cell.right() - 4.0f) : (cell.x + 4.0f),
                             cell.center_y(), row.status_tone, false}.emit(out, pal);
                if (direction != Direction::Rtl) cell.x += 14.0f;
                cell.width = std::max(0.0f, cell.width - 14.0f);
            }
            RenderCmd txt{};
            txt.kind = CmdKind::Text;
            txt.rect = cell;
            txt.text = row.cells[c];
            txt.font_size = 12.5f;
            txt.font_weight = (c == 0) ? FontWeight::Medium : FontWeight::Regular;
            txt.text_align = columns[c].align;
            txt.tabular_nums = columns[c].tabular_nums;
            txt.fill = (c == 0) ? pal.text_primary : pal.text_secondary;
            txt.direction = direction;
            txt.direction_override = true;
            out.push_cmd(std::move(txt));
        }
        out.push_hit({HitTargetKind::TableRow, row.id, {bounds.x, ry, bounds.width, row_height}, CursorKind::Pointer});
    }
}

float LuxListCard::total_height() const noexcept {
    return std::max(row_height, static_cast<float>(rows.size()) * row_height);
}

void LuxListCard::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const float bw = tokens::metrics::hairline_px(dpi_scale);
    LuxCard{{bounds.x, bounds.y, bounds.width, total_height()}, tokens::metrics::kCardRadius, false, false}
        .emit(out, pal, dpi_scale);

    for (size_t i = 0; i < rows.size(); ++i) {
        const auto& row = rows[i];
        const float ry = bounds.y + static_cast<float>(i) * row_height;
        if (i > 0) {
            RenderCmd div{};
            div.kind = CmdKind::Line;
            div.rect = {bounds.x + 14.0f, ry, std::max(0.0f, bounds.width - 28.0f), 0.0f};
            div.border = {bw, pal.border};
            out.push_cmd(std::move(div));
        }
        float lead = 14.0f;
        if (row.icon != nullptr) {
            const float ix = (direction == Direction::Rtl) ? (bounds.right() - 30.0f) : (bounds.x + 14.0f);
            RenderCmd ic{};
            ic.kind = CmdKind::SvgIcon;
            ic.icon = row.icon;
            ic.rect = {ix, ry + (row_height - 16.0f) * 0.5f, 16.0f, 16.0f};
            ic.fill = pal.text_secondary;
            ic.direction = direction;
            ic.direction_override = true;
            out.push_cmd(std::move(ic));
            lead = 38.0f;
        } else if (row.show_dot) {
            LuxStatusDot{(direction == Direction::Rtl) ? (bounds.right() - 18.0f) : (bounds.x + 18.0f),
                         ry + row_height * 0.5f, row.dot_tone, false}.emit(out, pal);
            lead = 30.0f;
        }
        const float trail_w = row.trailing.empty() ? 14.0f : 96.0f;
        const float tw = std::max(0.0f, bounds.width - lead - trail_w);
        const float tx = (direction == Direction::Rtl) ? (bounds.x + trail_w) : (bounds.x + lead);

        RenderCmd title{};
        title.kind = CmdKind::Text;
        title.rect = {tx, ry + (row.subtitle.empty() ? 0.0f : 6.0f), tw, row.subtitle.empty() ? row_height : 20.0f};
        title.text = row.title;
        title.font_size = 13.0f;
        title.font_weight = FontWeight::Medium;
        title.fill = pal.text_primary;
        title.direction = direction;
        title.direction_override = true;
        out.push_cmd(std::move(title));
        if (!row.subtitle.empty()) {
            RenderCmd sub{};
            sub.kind = CmdKind::Text;
            sub.rect = {tx, ry + 24.0f, tw, 18.0f};
            sub.text = row.subtitle;
            sub.font_size = 11.5f;
            sub.fill = pal.text_muted;
            sub.direction = direction;
            sub.direction_override = true;
            out.push_cmd(std::move(sub));
        }
        if (!row.trailing.empty()) {
            RenderCmd tr{};
            tr.kind = CmdKind::Text;
            tr.rect = {(direction == Direction::Rtl) ? (bounds.x + 14.0f) : (bounds.right() - trail_w), ry, trail_w - 14.0f, row_height};
            tr.text = row.trailing;
            tr.font_size = 12.0f;
            tr.text_align = (direction == Direction::Rtl) ? TextAlign::Start : TextAlign::End;
            tr.tabular_nums = true;
            tr.fill = pal.text_secondary;
            out.push_cmd(std::move(tr));
        }
        out.push_hit({HitTargetKind::TableRow, row.id, {bounds.x, ry, bounds.width, row_height}, CursorKind::Pointer});
    }
}

// 19. LuxFilterBar
void LuxFilterBar::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const float bw = tokens::metrics::hairline_px(dpi_scale);
    float cursor = (direction == Direction::Rtl) ? bounds.right() : bounds.x;
    const float chip_y = bounds.y + std::max(0.0f, (bounds.height - kFilterChipH) * 0.5f);

    for (size_t i = 0; i < chips.size(); ++i) {
        const float w = std::clamp(static_cast<float>(chips[i].size()) * 6.8f + 22.0f, 48.0f, 128.0f);
        const float cx = (direction == Direction::Rtl) ? (cursor - w) : cursor;
        const Rect r{cx, chip_y, w, kFilterChipH};
        const bool active = (i == active_chip);

        RenderCmd pill{};
        pill.kind = CmdKind::FillRoundedRect;
        pill.rect = r;
        pill.radius = tokens::clamp_corner_radius(tokens::metrics::kRadiusPill, r.width, r.height);
        pill.fill = active ? pal.pill_active : pal.bg_card_2;
        pill.border = {active ? 0.0f : bw, pal.border};
        out.push_cmd(std::move(pill));

        RenderCmd txt{};
        txt.kind = CmdKind::Text;
        txt.rect = r;
        txt.text = chips[i];
        txt.font_size = 11.5f;
        txt.font_weight = FontWeight::Medium;
        txt.text_align = TextAlign::Center;
        txt.fill = active ? pal.pill_active_text : pal.text_secondary;
        out.push_cmd(std::move(txt));
        out.push_hit({HitTargetKind::FilterChip, base_id + static_cast<uint32_t>(i), r, CursorKind::Pointer});
        cursor = (direction == Direction::Rtl) ? (cx - kFilterGap) : (cx + w + kFilterGap);
    }

    if (show_search) {
        const float sw = std::min(190.0f, std::max(100.0f, bounds.width * 0.34f));
        LuxTextInput search{search_input_id,
                            {(direction == Direction::Rtl) ? bounds.x : (bounds.right() - sw), bounds.y, sw, tokens::metrics::kInputHeight},
                            search_value, search_placeholder, "", "",
                            search_focused ? InteractionState::FocusVisible : InteractionState::Default,
                            direction, &tokens::icons::kUiSearch};
        search.emit(out, pal, dpi_scale);
    }
}

} // namespace lux
