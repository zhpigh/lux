#include "lux_components.hpp"

#include <algorithm>

namespace lux {

namespace {
constexpr float kFocusRingWidth = 1.0f;
constexpr float kDisabledOpacity = 0.5f;
constexpr float kSwitchInset = 2.0f;
constexpr float kInputFontSize = 13.0f;
} // namespace

// ---------------------------------------------------------------------------
// 1. LuxCard
// ---------------------------------------------------------------------------
void LuxCard::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    RenderCmd cmd{};
    cmd.kind = CmdKind::FillRoundedRect;
    cmd.rect = bounds;
    cmd.radius = radius;
    cmd.fill = secondary_surface ? pal.bg_card_2 : pal.bg_card;
    cmd.border = {tokens::metrics::hairline_px(dpi_scale), pal.border};
    if (!secondary_surface) {
        if (pal.theme == ResolvedTheme::Dark) {
            cmd.inset_highlight = {0.0f, 0.5f, 0.0f, pal.card_top_highlight, true};
        } else {
            cmd.shadow = {0.0f, 1.0f, 2.0f, pal.card_shadow, false};
        }
    }
    out.push_cmd(std::move(cmd));
}

// ---------------------------------------------------------------------------
// 2. LuxSegmentedControl (28px height, 0.5px outer hairline on 2x, 0px thumb border)
// ---------------------------------------------------------------------------
bool LuxSegmentedControl::select(size_t index) noexcept {
    if (index >= labels.size() || index == active_index) {
        return false;
    }
    active_index = index;
    return true;
}

std::vector<Rect> LuxSegmentedControl::item_rects() const {
    std::vector<Rect> rects;
    if (labels.empty()) {
        return rects;
    }
    rects.resize(labels.size());
    const float pad = tokens::metrics::kSegPadding;
    const float gap = tokens::metrics::kSegGap;
    const float h = tokens::metrics::kSegHeight;
    const float inner_h = std::max(0.0f, h - pad * 2.0f);
    const float total_gaps = gap * static_cast<float>(labels.size() - 1);
    const float inner_w = std::max(0.0f, bounds.width - pad * 2.0f - total_gaps);
    const float slot_w = inner_w / static_cast<float>(labels.size());

    for (size_t i = 0; i < labels.size(); ++i) {
        const size_t visual_idx = (direction == Direction::Ltr) ? i : (labels.size() - 1 - i);
        const float x = bounds.x + pad + static_cast<float>(visual_idx) * (slot_w + gap);
        rects[i] = {x, bounds.y + pad, slot_w, inner_h};
    }
    return rects;
}

void LuxSegmentedControl::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const Rect track_rect{bounds.x, bounds.y, bounds.width, tokens::metrics::kSegHeight};
    const float outer_bw = tokens::metrics::hairline_px(dpi_scale);

    // Outer recessed track: exact 28px height, 7px radius, 0.5px Retina hairline.
    RenderCmd track{};
    track.kind = CmdKind::FillRoundedRect;
    track.rect = track_rect;
    track.radius = tokens::metrics::kSegOuterRadius;
    track.fill = pal.bg_track;
    track.border = {outer_bw, pal.seg_outer_border};
    out.push_cmd(std::move(track));

    const auto slots = item_rects();
    for (size_t i = 0; i < labels.size(); ++i) {
        const bool is_active = (i == active_index);
        if (is_active) {
            RenderCmd thumb{};
            thumb.kind = CmdKind::FillRoundedRect;
            thumb.rect = slots[i];
            thumb.radius = tokens::metrics::kSegThumbRadius;
            thumb.fill = pal.seg_thumb;
            // SSOT: inner thumb STRICTLY 0px border (no double border).
            thumb.border = {tokens::metrics::kSegThumbBorder, ColorRgba::transparent()};
            thumb.shadow = {0.0f, 1.0f, 2.0f, pal.seg_thumb_shadow, false};
            if (pal.theme == ResolvedTheme::Dark) {
                thumb.inset_highlight = {0.0f, 0.5f, 0.0f, pal.seg_thumb_highlight, true};
            }
            out.push_cmd(std::move(thumb));
        }

        RenderCmd label_cmd{};
        label_cmd.kind = CmdKind::Text;
        label_cmd.rect = slots[i];
        label_cmd.text = labels[i];
        label_cmd.font_size = tokens::metrics::kSegFontSize;
        label_cmd.font_weight = FontWeight::Medium;
        label_cmd.text_align = TextAlign::Center;
        label_cmd.fill = is_active ? pal.text_primary : pal.text_secondary;
        out.push_cmd(std::move(label_cmd));

        out.push_hit({
            HitTargetKind::SegmentedItem,
            base_id + static_cast<uint32_t>(i),
            slots[i],
            CursorKind::Pointer,
        });
    }
}

// ---------------------------------------------------------------------------
// 3. LuxButton (xs=24, sm=28, md=32, lg=36, full state machine, zero-CLS loading)
// ---------------------------------------------------------------------------
float LuxButton::fixed_height() const noexcept {
    switch (size) {
        case ButtonSize::Xs: return tokens::metrics::kBtnXsHeight;
        case ButtonSize::Sm: return tokens::metrics::kBtnSmHeight;
        case ButtonSize::Md: return tokens::metrics::kBtnMdHeight;
        case ButtonSize::Lg: return tokens::metrics::kBtnLgHeight;
    }
    return tokens::metrics::kBtnMdHeight;
}

float LuxButton::corner_radius() const noexcept {
    return size == ButtonSize::Xs ? tokens::metrics::kBtnXsRadius : tokens::metrics::kBtnRadius;
}

float LuxButton::horizontal_padding() const noexcept {
    switch (size) {
        case ButtonSize::Xs: return tokens::metrics::kBtnXsPadX;
        case ButtonSize::Sm: return tokens::metrics::kBtnSmPadX;
        case ButtonSize::Md: return tokens::metrics::kBtnMdPadX;
        case ButtonSize::Lg: return tokens::metrics::kBtnLgPadX;
    }
    return tokens::metrics::kBtnMdPadX;
}

bool LuxButton::can_activate() const noexcept {
    return state != InteractionState::Disabled && state != InteractionState::Loading;
}

void LuxButton::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const Rect r{bounds.x, bounds.y, bounds.width, fixed_height()};
    const float bw = tokens::metrics::hairline_px(dpi_scale);

    ColorRgba bg = pal.bg_card_2;
    ColorRgba fg = pal.text_primary;
    BorderSpec border{bw, pal.border};

    switch (variant) {
        case ButtonVariant::Primary:
            bg = pal.pill_active;
            fg = pal.pill_active_text;
            border = {0.0f, ColorRgba::transparent()};
            break;
        case ButtonVariant::Secondary:
            bg = (state == InteractionState::Hover || state == InteractionState::Pressed)
                     ? pal.btn_hover
                     : pal.bg_card_2;
            fg = pal.text_primary;
            border = {bw, state == InteractionState::Hover ? pal.border_strong : pal.border};
            break;
        case ButtonVariant::Ghost:
            bg = (state == InteractionState::Hover || state == InteractionState::Pressed)
                     ? pal.nav_hover
                     : ColorRgba::transparent();
            fg = pal.text_primary;
            border = {0.0f, ColorRgba::transparent()};
            break;
        case ButtonVariant::Destructive:
            bg = pal.status_red;
            fg = ColorRgba::rgb(0xFF, 0xFF, 0xFF);
            border = {0.0f, ColorRgba::transparent()};
            break;
    }

    if (state == InteractionState::FocusVisible) {
        border = {kFocusRingWidth, pal.border_strong};
    }

    RenderCmd box{};
    box.kind = CmdKind::FillRoundedRect;
    box.rect = r;
    box.radius = corner_radius();
    box.fill = bg;
    box.border = border;
    box.opacity = (state == InteractionState::Disabled) ? kDisabledOpacity : 1.0f;
    box.semantic_id = id;
    out.push_cmd(std::move(box));

    // Loading state preserves exact button width (zero CLS) with centered indicator.
    RenderCmd txt{};
    txt.kind = CmdKind::Text;
    txt.rect = r;
    txt.text = (state == InteractionState::Loading) ? "..." : label;
    txt.font_size = (size == ButtonSize::Xs) ? 11.5f : (size == ButtonSize::Sm ? 12.0f : 12.5f);
    txt.font_weight = FontWeight::Medium;
    txt.text_align = TextAlign::Center;
    txt.fill = fg;
    txt.opacity = (state == InteractionState::Disabled) ? kDisabledOpacity : 1.0f;
    out.push_cmd(std::move(txt));

    out.push_hit({
        HitTargetKind::Button,
        id,
        r,
        can_activate() ? CursorKind::Pointer : CursorKind::NotAllowed,
    });
}

// ---------------------------------------------------------------------------
// 4. LuxSwitch (Standard 36x20 / Compact 28x16, Strategy-B + RTL mirroring)
// ---------------------------------------------------------------------------
bool LuxSwitch::toggle() noexcept {
    if (state == InteractionState::Disabled) {
        return false;
    }
    checked = !checked;
    return true;
}

Rect LuxSwitch::track_rect() const noexcept {
    const float w = size == SwitchSize::Standard ? tokens::metrics::kSwitchStdW : tokens::metrics::kSwitchCompactW;
    const float h = size == SwitchSize::Standard ? tokens::metrics::kSwitchStdH : tokens::metrics::kSwitchCompactH;
    return {x, y, w, h};
}

Rect LuxSwitch::knob_rect() const noexcept {
    const Rect track = track_rect();
    const float k = size == SwitchSize::Standard ? tokens::metrics::kSwitchStdKnob : tokens::metrics::kSwitchCompactKnob;
    const bool knob_on_right = (direction == Direction::Ltr) ? checked : !checked;
    const float kx = knob_on_right ? (track.right() - kSwitchInset - k) : (track.x + kSwitchInset);
    const float ky = track.y + (track.height - k) * 0.5f;
    return {kx, ky, k, k};
}

void LuxSwitch::emit(RenderList& out, const Palette& pal, float /*dpi_scale*/) const {
    const Rect track = track_rect();
    const Rect knob = knob_rect();

    RenderCmd track_cmd{};
    track_cmd.kind = CmdKind::FillRoundedRect;
    track_cmd.rect = track;
    track_cmd.radius = track.height * 0.5f;
    track_cmd.fill = checked ? pal.pill_active : pal.switch_off;
    track_cmd.opacity = (state == InteractionState::Disabled) ? kDisabledOpacity : 1.0f;
    track_cmd.semantic_id = id;
    out.push_cmd(std::move(track_cmd));

    RenderCmd knob_cmd{};
    knob_cmd.kind = CmdKind::FillCircle;
    knob_cmd.rect = knob;
    knob_cmd.radius = knob.width * 0.5f;
    knob_cmd.fill = checked ? pal.pill_active_text : pal.switch_knob_off;
    knob_cmd.opacity = (state == InteractionState::Disabled) ? kDisabledOpacity : 1.0f;
    out.push_cmd(std::move(knob_cmd));

    out.push_hit({
        HitTargetKind::Switch,
        id,
        track,
        state == InteractionState::Disabled ? CursorKind::NotAllowed : CursorKind::Pointer,
    });
}

// ---------------------------------------------------------------------------
// 5. LuxTextInput (32px, subtle 0.5px idle border, never harsh white idle ring)
// ---------------------------------------------------------------------------
void LuxTextInput::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const Rect r{bounds.x, bounds.y, bounds.width, tokens::metrics::kInputHeight};
    const float bw = tokens::metrics::hairline_px(dpi_scale);
    const bool has_err = !error_message.empty();
    const bool focused = (state == InteractionState::FocusVisible);

    ColorRgba border_color = pal.border;
    if (has_err) {
        border_color = pal.status_red;
    } else if (focused) {
        border_color = pal.border_strong;
    }

    RenderCmd box{};
    box.kind = CmdKind::FillRoundedRect;
    box.rect = r;
    box.radius = tokens::metrics::kInputRadius;
    box.fill = pal.bg_card_2;
    box.border = {bw, border_color};
    box.semantic_id = id;
    out.push_cmd(std::move(box));

    RenderCmd txt{};
    txt.kind = CmdKind::Text;
    txt.rect = {r.x + 10.0f, r.y, std::max(0.0f, r.width - 20.0f), r.height};
    txt.text = value.empty() ? placeholder : value;
    txt.font_size = kInputFontSize;
    txt.fill = value.empty() ? pal.text_muted : pal.text_primary;
    out.push_cmd(std::move(txt));

    if (has_err) {
        RenderCmd err{};
        err.kind = CmdKind::Text;
        err.rect = {r.x, r.bottom() + 4.0f, r.width, 16.0f};
        err.text = error_message;
        err.font_size = 12.0f;
        err.fill = pal.status_red;
        out.push_cmd(std::move(err));
    }

    out.push_hit({HitTargetKind::TextInput, id, r, CursorKind::IBeam});
}

} // namespace lux
