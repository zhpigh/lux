#include "lux_components.hpp"

#include <algorithm>

namespace lux {

namespace {
constexpr float kFocusRingWidth = 1.0f;
constexpr float kDisabledOpacity = 0.5f;
constexpr float kSwitchInset = 2.0f;
constexpr float kBtnIconSize = 15.0f;
constexpr float kBtnIconGap = 6.0f;
} // namespace

// 1. LuxCard
void LuxCard::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const float bw = tokens::metrics::hairline_px(dpi_scale);
    RenderCmd cmd{};
    cmd.kind = CmdKind::FillRoundedRect;
    cmd.rect = bounds;
    cmd.radius = tokens::clamp_corner_radius(radius, bounds.width, bounds.height);
    cmd.fill = secondary_surface ? pal.bg_card_2 : pal.bg_card;
    cmd.border = {selected ? std::max(bw, 1.0f) : bw, selected ? pal.text_primary : pal.border};
    if (!secondary_surface) {
        if (pal.theme == ResolvedTheme::Dark) cmd.inset_highlight = {0.0f, 0.5f, 0.0f, pal.card_top_highlight, true};
        else cmd.shadow = {0.0f, 1.0f, 2.0f, pal.card_shadow, false};
    }
    out.push_cmd(std::move(cmd));
}

// 2. LuxSegmentedControl (28px, 0.5px outer hairline on 2x, 0px thumb border)
size_t LuxSegmentedControl::item_count() const noexcept {
    return std::max(labels.size(), icons.size());
}

bool LuxSegmentedControl::select(size_t index) noexcept {
    if (index >= item_count() || index == active_index) return false;
    active_index = index;
    return true;
}

std::vector<Rect> LuxSegmentedControl::item_rects() const {
    std::vector<Rect> rects;
    const size_t n = item_count();
    if (n == 0) return rects;
    rects.resize(n);
    const float pad = tokens::metrics::kSegPadding;
    const float gap = tokens::metrics::kSegGap;
    const float inner_h = std::max(0.0f, tokens::metrics::kSegHeight - pad * 2.0f);
    const float inner_w = std::max(0.0f, bounds.width - pad * 2.0f - gap * static_cast<float>(n - 1));
    const float slot_w = inner_w / static_cast<float>(n);
    for (size_t i = 0; i < n; ++i) {
        const size_t vi = (direction == Direction::Ltr) ? i : (n - 1 - i);
        rects[i] = {bounds.x + pad + static_cast<float>(vi) * (slot_w + gap), bounds.y + pad, slot_w, inner_h};
    }
    return rects;
}

void LuxSegmentedControl::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const Rect track_rect{bounds.x, bounds.y, bounds.width, tokens::metrics::kSegHeight};
    RenderCmd track{};
    track.kind = CmdKind::FillRoundedRect;
    track.rect = track_rect;
    track.radius = tokens::clamp_corner_radius(tokens::metrics::kSegOuterRadius, track_rect.width, track_rect.height);
    track.fill = pal.bg_track;
    track.border = {tokens::metrics::hairline_px(dpi_scale), pal.seg_outer_border};
    out.push_cmd(std::move(track));

    const auto slots = item_rects();
    for (size_t i = 0; i < slots.size(); ++i) {
        const bool is_active = (i == active_index);
        if (is_active) {
            RenderCmd thumb{};
            thumb.kind = CmdKind::FillRoundedRect;
            thumb.rect = slots[i];
            thumb.radius = tokens::clamp_corner_radius(tokens::metrics::kSegThumbRadius, slots[i].width, slots[i].height);
            thumb.fill = pal.seg_thumb;
            thumb.border = {tokens::metrics::kSegThumbBorder, ColorRgba::transparent()};
            thumb.shadow = {0.0f, 1.0f, 2.0f, pal.seg_thumb_shadow, false};
            if (pal.theme == ResolvedTheme::Dark) thumb.inset_highlight = {0.0f, 0.5f, 0.0f, pal.seg_thumb_highlight, true};
            out.push_cmd(std::move(thumb));
        } else if (i == hovered_index) {
            RenderCmd hv{};
            hv.kind = CmdKind::FillRoundedRect;
            hv.rect = slots[i];
            hv.radius = tokens::clamp_corner_radius(tokens::metrics::kSegThumbRadius, slots[i].width, slots[i].height);
            hv.fill = pal.nav_hover;
            out.push_cmd(std::move(hv));
        }

        if (i < icons.size() && icons[i] != nullptr) {
            const float sz = std::min(15.0f, slots[i].height - 6.0f);
            RenderCmd glyph{};
            glyph.kind = CmdKind::SvgIcon;
            glyph.icon = icons[i];
            glyph.rect = {slots[i].center_x() - sz * 0.5f, slots[i].center_y() - sz * 0.5f, sz, sz};
            glyph.fill = is_active ? pal.text_primary : pal.text_secondary;
            glyph.direction = direction;
            glyph.direction_override = true;
            out.push_cmd(std::move(glyph));
        } else if (i < labels.size()) {
            RenderCmd lbl{};
            lbl.kind = CmdKind::Text;
            lbl.rect = slots[i];
            lbl.text = labels[i];
            lbl.font_size = tokens::metrics::kSegFontSize;
            lbl.font_weight = FontWeight::Medium;
            lbl.text_align = TextAlign::Center;
            lbl.fill = is_active ? pal.text_primary : pal.text_secondary;
            out.push_cmd(std::move(lbl));
        }
        out.push_hit({HitTargetKind::SegmentedItem, base_id + static_cast<uint32_t>(i), slots[i], CursorKind::Pointer});
    }
}

// 3. LuxButton (xs=24, sm=28, md=32, lg=36, optional SVG icon, zero-CLS loading)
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

    if (variant == ButtonVariant::Primary) {
        bg = pal.pill_active; fg = pal.pill_active_text; border = {0.0f, ColorRgba::transparent()};
    } else if (variant == ButtonVariant::Secondary) {
        bg = (state == InteractionState::Hover || state == InteractionState::Pressed) ? pal.btn_hover : pal.bg_card_2;
        border = {bw, state == InteractionState::Hover ? pal.border_strong : pal.border};
    } else if (variant == ButtonVariant::Ghost) {
        bg = (state == InteractionState::Hover || state == InteractionState::Pressed) ? pal.nav_hover : ColorRgba::transparent();
        border = {0.0f, ColorRgba::transparent()};
    } else if (variant == ButtonVariant::Destructive) {
        bg = pal.status_red; fg = tokens::kDestructiveFg; border = {0.0f, ColorRgba::transparent()};
    }
    if (state == InteractionState::FocusVisible) border = {kFocusRingWidth, pal.border_strong};

    const float op = (state == InteractionState::Disabled) ? kDisabledOpacity : 1.0f;
    RenderCmd box{};
    box.kind = CmdKind::FillRoundedRect;
    box.layer = layer;
    box.rect = r;
    box.radius = tokens::clamp_corner_radius(corner_radius(), r.width, r.height);
    box.fill = bg;
    box.border = border;
    box.opacity = op;
    box.semantic_id = id;
    out.push_cmd(std::move(box));

    Rect text_rect = r;
    if (icon != nullptr && state != InteractionState::Loading) {
        const float isz = std::min(kBtnIconSize, r.height - 8.0f);
        const float pad = horizontal_padding();
        const bool icon_only = label.empty();
        const float ix = icon_only ? (r.center_x() - isz * 0.5f)
                                   : (direction == Direction::Rtl ? (r.right() - pad - isz) : (r.x + pad));
        RenderCmd glyph{};
        glyph.kind = CmdKind::SvgIcon;
        glyph.layer = layer;
        glyph.icon = icon;
        glyph.rect = {ix, r.center_y() - isz * 0.5f, isz, isz};
        glyph.fill = fg;
        glyph.opacity = op;
        glyph.direction = direction;
        glyph.direction_override = true;
        out.push_cmd(std::move(glyph));
        if (!icon_only) {
            const float inset = pad + isz + kBtnIconGap;
            text_rect = (direction == Direction::Rtl)
                            ? Rect{r.x + pad, r.y, std::max(0.0f, r.width - inset - pad), r.height}
                            : Rect{r.x + inset, r.y, std::max(0.0f, r.width - inset - pad), r.height};
        }
    }

    if (!label.empty() || state == InteractionState::Loading) {
        RenderCmd txt{};
        txt.kind = CmdKind::Text;
        txt.layer = layer;
        txt.rect = text_rect;
        txt.text = (state == InteractionState::Loading) ? "..." : label;
        txt.font_size = (size == ButtonSize::Xs) ? 11.5f : (size == ButtonSize::Sm ? 12.0f : 12.5f);
        txt.font_weight = FontWeight::Medium;
        txt.text_align = (icon != nullptr) ? TextAlign::Start : TextAlign::Center;
        txt.fill = fg;
        txt.opacity = op;
        txt.direction = direction;
        txt.direction_override = true;
        out.push_cmd(std::move(txt));
    }
    out.push_hit({HitTargetKind::Button, id, r, can_activate() ? CursorKind::Pointer : CursorKind::NotAllowed, layer});
}

// 4. LuxSwitch (Dual-Semantic: Monochrome default | SemanticGreen master power)
bool LuxSwitch::toggle() noexcept {
    if (state == InteractionState::Disabled) return false;
    checked = !checked;
    return true;
}

Rect LuxSwitch::track_rect() const noexcept {
    return {x, y,
            size == SwitchSize::Standard ? tokens::metrics::kSwitchStdW : tokens::metrics::kSwitchCompactW,
            size == SwitchSize::Standard ? tokens::metrics::kSwitchStdH : tokens::metrics::kSwitchCompactH};
}

Rect LuxSwitch::knob_rect() const noexcept {
    const Rect track = track_rect();
    const float k = size == SwitchSize::Standard ? tokens::metrics::kSwitchStdKnob : tokens::metrics::kSwitchCompactKnob;
    const bool on_right = (direction == Direction::Ltr) ? checked : !checked;
    return {on_right ? (track.right() - kSwitchInset - k) : (track.x + kSwitchInset),
            track.y + (track.height - k) * 0.5f, k, k};
}

ColorRgba LuxSwitch::track_color(const Palette& pal) const noexcept {
    if (!checked) return pal.switch_mono_off_track;
    return tone == SwitchTone::SemanticGreen ? pal.switch_green_on_track : pal.switch_mono_on_track;
}

ColorRgba LuxSwitch::knob_color(const Palette& pal) const noexcept {
    if (!checked) return pal.switch_mono_off_knob;
    return tone == SwitchTone::SemanticGreen ? pal.switch_green_on_knob : pal.switch_mono_on_knob;
}

void LuxSwitch::emit(RenderList& out, const Palette& pal, float /*dpi_scale*/) const {
    const Rect track = track_rect();
    const Rect knob = knob_rect();
    const float op = (state == InteractionState::Disabled) ? kDisabledOpacity : 1.0f;

    RenderCmd tc{};
    tc.kind = CmdKind::FillRoundedRect;
    tc.rect = track;
    tc.radius = tokens::clamp_corner_radius(tokens::metrics::kRadiusPill, track.width, track.height);
    tc.fill = track_color(pal);
    tc.opacity = op;
    tc.semantic_id = id;
    out.push_cmd(std::move(tc));

    RenderCmd kc{};
    kc.kind = CmdKind::FillCircle;
    kc.rect = knob;
    kc.radius = tokens::clamp_corner_radius(knob.width * 0.5f, knob.width, knob.height);
    kc.fill = knob_color(pal);
    kc.opacity = op;
    out.push_cmd(std::move(kc));

    out.push_hit({HitTargetKind::Switch, id, track,
                  state == InteractionState::Disabled ? CursorKind::NotAllowed : CursorKind::Pointer});
}

} // namespace lux
