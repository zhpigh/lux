#include "lux_components.hpp"

#include <algorithm>

namespace lux {

namespace {
constexpr float kNavFontSize = 13.0f;
constexpr float kBadgeFontSize = 11.5f;
} // namespace

// ---------------------------------------------------------------------------
// 6. LuxStatusDot (6px / 7px jewelry dot)
// ---------------------------------------------------------------------------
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

// ---------------------------------------------------------------------------
// 7. LuxNavItem (36px height, soft hover/active, zero inverted white block)
// ---------------------------------------------------------------------------
void LuxNavItem::emit(RenderList& out, const Palette& pal) const {
    const Rect r{bounds.x, bounds.y, bounds.width, tokens::metrics::kNavItemHeight};
    ColorRgba bg = ColorRgba::transparent();
    if (active) {
        bg = pal.nav_active;
    } else if (hovered) {
        bg = pal.nav_hover;
    }

    if (bg.a > 0) {
        RenderCmd pill{};
        pill.kind = CmdKind::FillRoundedRect;
        pill.rect = r;
        pill.radius = tokens::metrics::kNavItemRadius;
        pill.fill = bg;
        pill.semantic_id = id;
        out.push_cmd(std::move(pill));
    }

    if (icon) {
        const float size = icon->default_size;
        RenderCmd glyph{};
        glyph.kind = CmdKind::SvgIcon;
        glyph.icon = icon;
        glyph.rect = {collapsed ? r.center_x() - size / 2 : r.x + tokens::metrics::kNavItemPadX,
                      r.center_y() - size / 2, size, size};
        glyph.fill = active ? pal.text_primary : pal.text_secondary;
        out.push_cmd(std::move(glyph));
    }
    if (!collapsed) {
        RenderCmd txt{};
        txt.kind = CmdKind::Text;
        txt.rect = {
            r.x + tokens::metrics::kNavItemPadX + tokens::metrics::kNavIconSize + 8.0f,
            r.y,
            std::max(0.0f, r.width - tokens::metrics::kNavItemPadX * 2.0f - tokens::metrics::kNavIconSize - 8.0f),
            r.height,
        };
        txt.text = label;
        txt.font_size = kNavFontSize;
        txt.font_weight = FontWeight::Medium;
        txt.fill = active ? pal.text_primary : pal.text_secondary;
        out.push_cmd(std::move(txt));
    }

    out.push_hit({HitTargetKind::NavItem, id, r, CursorKind::Pointer});
}

// ---------------------------------------------------------------------------
// 8. LuxProgressBar (2px slim bar)
// ---------------------------------------------------------------------------
void LuxProgressBar::emit(RenderList& out, const Palette& pal) const {
    const Rect track{bounds.x, bounds.y, bounds.width, tokens::metrics::kProgressBarHeight};
    const float clamped = std::clamp(progress, 0.0f, 1.0f);

    RenderCmd bg{};
    bg.kind = CmdKind::FillRoundedRect;
    bg.rect = track;
    bg.radius = tokens::metrics::kProgressBarHeight * 0.5f;
    bg.fill = pal.bg_track;
    out.push_cmd(std::move(bg));

    ColorRgba fill_color = pal.text_secondary;
    if (tone == StatusTone::Success) fill_color = pal.status_green;
    if (tone == StatusTone::Info) fill_color = pal.status_blue;
    if (tone == StatusTone::Warning) fill_color = pal.status_yellow;
    if (tone == StatusTone::Danger) fill_color = pal.status_red;

    RenderCmd fg{};
    fg.kind = CmdKind::FillRoundedRect;
    fg.rect = {track.x, track.y, track.width * clamped, track.height};
    fg.radius = tokens::metrics::kProgressBarHeight * 0.5f;
    fg.fill = fill_color;
    out.push_cmd(std::move(fg));
}

// ---------------------------------------------------------------------------
// 9. LuxBadge
// ---------------------------------------------------------------------------
void LuxBadge::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const Rect r{bounds.x, bounds.y, bounds.width, tokens::metrics::kBadgeHeight};
    ColorRgba fg = pal.text_secondary;
    if (tone == StatusTone::Success) fg = pal.status_green;
    if (tone == StatusTone::Info) fg = pal.status_blue;
    if (tone == StatusTone::Warning) fg = pal.status_yellow;
    if (tone == StatusTone::Danger) fg = pal.status_red;

    RenderCmd box{};
    box.kind = CmdKind::FillRoundedRect;
    box.rect = r;
    box.radius = tokens::metrics::kBtnXsRadius;
    box.fill = pal.bg_card_2;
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
