#include "lux_components.hpp"

#include <algorithm>

namespace lux {

namespace {
constexpr float kNavFontSize = 13.0f;
constexpr float kBadgeFontSize = 11.5f;
constexpr float kInputFontSize = 13.0f;
} // namespace

// 5. LuxTextInput (32px, subtle 0.5px idle border, focus caret & IME composition)
void LuxTextInput::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const Rect r{bounds.x, bounds.y, bounds.width, tokens::metrics::kInputHeight};
    const float bw = tokens::metrics::hairline_px(dpi_scale);
    const bool has_err = !error_message.empty();
    const bool focused = (state == InteractionState::FocusVisible);

    ColorRgba border_color = has_err ? pal.status_red : (focused ? pal.border_strong : pal.border);
    RenderCmd box{};
    box.kind = CmdKind::FillRoundedRect;
    box.rect = r;
    box.radius = tokens::clamp_corner_radius(tokens::metrics::kInputRadius, r.width, r.height);
    box.fill = pal.bg_card_2;
    box.border = {focused ? std::max(bw, 1.0f) : bw, border_color};
    box.semantic_id = id;
    out.push_cmd(std::move(box));

    float left_pad = 10.0f;
    float right_pad = 10.0f;
    if (leading_icon != nullptr) {
        constexpr float isz = 14.0f;
        const float ix = (direction == Direction::Rtl) ? (r.right() - 10.0f - isz) : (r.x + 10.0f);
        RenderCmd ic{};
        ic.kind = CmdKind::SvgIcon;
        ic.icon = leading_icon;
        ic.rect = {ix, r.center_y() - isz * 0.5f, isz, isz};
        ic.fill = pal.text_muted;
        ic.direction = direction;
        ic.direction_override = true;
        out.push_cmd(std::move(ic));
        if (direction == Direction::Rtl) right_pad = 30.0f;
        else left_pad = 30.0f;
    }

    const std::string display = composition_text.empty() ? value : (value + composition_text);
    const Rect text_rect{r.x + left_pad, r.y, std::max(0.0f, r.width - left_pad - right_pad), r.height};

    RenderCmd txt{};
    txt.kind = CmdKind::Text;
    txt.rect = text_rect;
    txt.text = display.empty() ? placeholder : display;
    txt.font_size = kInputFontSize;
    txt.fill = display.empty() ? pal.text_muted : pal.text_primary;
    txt.direction = direction;
    txt.direction_override = true;
    out.push_cmd(std::move(txt));

    if (focused) {
        const float approx_w = std::min(std::max(0.0f, text_rect.width - 2.0f),
                                        static_cast<float>(display.size()) * 7.0f);
        const float caret_x = (direction == Direction::Rtl) ? (text_rect.right() - approx_w - 1.0f)
                                                            : (text_rect.x + approx_w + 1.0f);
        RenderCmd caret{};
        caret.kind = CmdKind::Line;
        caret.rect = {caret_x, r.y + 7.0f, 0.0f, r.height - 14.0f};
        caret.border = {1.25f, pal.text_primary};
        out.push_cmd(std::move(caret));
    }

    if (has_err) {
        RenderCmd err{};
        err.kind = CmdKind::Text;
        err.rect = {r.x, r.bottom() + 4.0f, r.width, 16.0f};
        err.text = error_message;
        err.font_size = 12.0f;
        err.fill = pal.status_red;
        err.direction = direction;
        err.direction_override = true;
        out.push_cmd(std::move(err));
    }
    out.push_hit({HitTargetKind::TextInput, id, r, CursorKind::IBeam});
}

// 6. LuxStatusDot (6px / 7px jewelry dot)
float LuxStatusDot::diameter() const noexcept {
    return large ? tokens::metrics::kStatusDotMd : tokens::metrics::kStatusDotSm;
}

ColorRgba LuxStatusDot::resolve_color(const Palette& pal) const noexcept {
    switch (tone) {
        case StatusTone::Success: return pal.status_green;
        case StatusTone::Info: return pal.status_blue;
        case StatusTone::Warning: return pal.status_yellow;
        case StatusTone::Danger: return pal.status_red;
        case StatusTone::Neutral: return pal.text_muted;
    }
    return pal.text_muted;
}

void LuxStatusDot::emit(RenderList& out, const Palette& pal) const {
    const float d = diameter();
    RenderCmd dot{};
    dot.kind = CmdKind::FillCircle;
    dot.rect = {cx - d * 0.5f, cy - d * 0.5f, d, d};
    dot.radius = d * 0.5f;
    dot.fill = resolve_color(pal);
    out.push_cmd(std::move(dot));
}

// 7. LuxNavItem (36px height, soft hover/active, RTL-aware SVG icon + label)
void LuxNavItem::emit(RenderList& out, const Palette& pal) const {
    const Rect r{bounds.x, bounds.y, bounds.width, tokens::metrics::kNavItemHeight};
    const ColorRgba bg = active ? pal.nav_active : (hovered ? pal.nav_hover : ColorRgba::transparent());
    if (bg.a > 0) {
        RenderCmd pill{};
        pill.kind = CmdKind::FillRoundedRect;
        pill.rect = r;
        pill.radius = tokens::clamp_corner_radius(tokens::metrics::kNavItemRadius, r.width, r.height);
        pill.fill = bg;
        pill.semantic_id = id;
        out.push_cmd(std::move(pill));
    }

    const float pad_x = tokens::metrics::kNavItemPadX;
    const float icon_slot = tokens::metrics::kNavIconSize;
    if (icon) {
        const float size = icon->default_size;
        const float ix = collapsed ? (r.center_x() - size * 0.5f)
                                   : (direction == Direction::Rtl ? (r.right() - pad_x - size) : (r.x + pad_x));
        RenderCmd glyph{};
        glyph.kind = CmdKind::SvgIcon;
        glyph.icon = icon;
        glyph.rect = {ix, r.center_y() - size * 0.5f, size, size};
        glyph.fill = active ? pal.text_primary : pal.text_secondary;
        glyph.direction = direction;
        glyph.direction_override = true;
        out.push_cmd(std::move(glyph));
    }

    if (!collapsed) {
        const float text_w = std::max(0.0f, r.width - pad_x * 2.0f - icon_slot - 8.0f);
        const float tx = (direction == Direction::Rtl) ? (r.x + pad_x) : (r.x + pad_x + icon_slot + 8.0f);
        RenderCmd txt{};
        txt.kind = CmdKind::Text;
        txt.rect = {tx, r.y, text_w, r.height};
        txt.text = label;
        txt.font_size = kNavFontSize;
        txt.font_weight = FontWeight::Medium;
        txt.text_align = TextAlign::Start;
        txt.fill = active ? pal.text_primary : pal.text_secondary;
        txt.direction = direction;
        txt.direction_override = true;
        out.push_cmd(std::move(txt));
    }
    out.push_hit({HitTargetKind::NavItem, id, r, CursorKind::Pointer});
}

// 8. LuxProgressBar (2px slim bar with clamped radius & RTL fill direction)
void LuxProgressBar::emit(RenderList& out, const Palette& pal) const {
    const Rect track{bounds.x, bounds.y, bounds.width, tokens::metrics::kProgressBarHeight};
    const float clamped = std::clamp(progress, 0.0f, 1.0f);

    RenderCmd bg{};
    bg.kind = CmdKind::FillRoundedRect;
    bg.rect = track;
    bg.radius = tokens::clamp_corner_radius(tokens::metrics::kRadiusPill, track.width, track.height);
    bg.fill = pal.bg_track;
    out.push_cmd(std::move(bg));

    ColorRgba fill_color = pal.text_secondary;
    if (tone == StatusTone::Success) fill_color = pal.status_green;
    if (tone == StatusTone::Info) fill_color = pal.status_blue;
    if (tone == StatusTone::Warning) fill_color = pal.status_yellow;
    if (tone == StatusTone::Danger) fill_color = pal.status_red;

    const float fill_w = track.width * clamped;
    const float fill_x = (direction == Direction::Rtl) ? (track.right() - fill_w) : track.x;
    RenderCmd fg{};
    fg.kind = CmdKind::FillRoundedRect;
    fg.rect = {fill_x, track.y, fill_w, track.height};
    fg.radius = tokens::clamp_corner_radius(tokens::metrics::kRadiusPill, fill_w, track.height);
    fg.fill = fill_color;
    out.push_cmd(std::move(fg));
}

// 9. LuxBadge
void LuxBadge::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const Rect r{bounds.x, bounds.y, bounds.width, tokens::metrics::kBadgeHeight};
    ColorRgba fg = pal.text_secondary;
    ColorRgba bg = pal.bg_card_2;
    if (tone == StatusTone::Success) { fg = pal.status_green; bg = pal.status_green_soft; }
    if (tone == StatusTone::Info) { fg = pal.status_blue; bg = pal.status_blue_soft; }
    if (tone == StatusTone::Warning) { fg = pal.status_yellow; bg = pal.status_yellow_soft; }
    if (tone == StatusTone::Danger) { fg = pal.status_red; bg = pal.status_red_soft; }

    RenderCmd box{};
    box.kind = CmdKind::FillRoundedRect;
    box.rect = r;
    box.radius = tokens::clamp_corner_radius(tokens::metrics::kBtnXsRadius, r.width, r.height);
    box.fill = bg;
    box.border = {tokens::metrics::hairline_px(dpi_scale), pal.border};
    out.push_cmd(std::move(box));

    RenderCmd txt{};
    txt.kind = CmdKind::Text;
    txt.rect = r;
    txt.text = label;
    txt.font_size = kBadgeFontSize;
    txt.font_weight = FontWeight::Medium;
    txt.text_align = TextAlign::Center;
    txt.tabular_nums = tabular_nums;
    txt.fill = fg;
    out.push_cmd(std::move(txt));
}

} // namespace lux
