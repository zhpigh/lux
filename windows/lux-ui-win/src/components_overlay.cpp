#include "lux_components.hpp"

#include <algorithm>

namespace lux {

namespace {
constexpr float kViewportEdgeMargin = 16.0f;
constexpr float kToastPadX = 14.0f;
constexpr float kToastHeight = 36.0f;
constexpr float kToastGap = 8.0f;
constexpr float kApproxCharWidth = 7.2f;
constexpr float kTooltipHeight = 28.0f;
constexpr float kTooltipPadX = 10.0f;
constexpr float kModalHeaderHeight = 52.0f;
constexpr float kModalFooterHeight = 56.0f;
} // namespace

// 10. LuxPopMenu — 100% opaque Portal (#222224 / #FFFFFF), upward caret, inner scroll
void LuxPopMenu::open_for(const Rect& trigger) noexcept {
    trigger_rect = trigger;
    open = true;
    highlighted_index = 0;
    scroll_offset = 0.0f;
    ancestor_opacity = 1.0f;
}

void LuxPopMenu::close() noexcept { open = false; }

void LuxPopMenu::move_selection(int delta) noexcept {
    if (items.empty()) return;
    const int count = static_cast<int>(items.size());
    int next = (static_cast<int>(highlighted_index) + delta) % count;
    if (next < 0) next += count;
    highlighted_index = static_cast<size_t>(next);
}

void LuxPopMenu::scroll_by(float delta_y) noexcept {
    const float total_h = static_cast<float>(items.size()) * tokens::metrics::kPopMenuItemHeight;
    const float inner_h = std::max(0.0f, max_height - tokens::metrics::kPopMenuPadding * 2.0f);
    scroll_offset = std::clamp(scroll_offset + delta_y, 0.0f, std::max(0.0f, total_h - inner_h));
}

Rect LuxPopMenu::compute_outer_rect(float content_width) const noexcept {
    const float pad = tokens::metrics::kPopMenuPadding;
    const float h = std::min(pad * 2.0f + static_cast<float>(items.size()) * tokens::metrics::kPopMenuItemHeight, max_height);
    const float w = std::max(140.0f, std::min(content_width, std::max(140.0f, viewport.width - 16.0f)));
    const float x = std::clamp(trigger_rect.center_x() - w * 0.5f, 8.0f, std::max(8.0f, viewport.width - w - 8.0f));
    float y = trigger_rect.bottom() + tokens::metrics::kPopMenuTriggerGap;
    if (viewport.height > 0.0f && y + h > viewport.height - 8.0f) {
        y = std::max(8.0f, trigger_rect.y - tokens::metrics::kPopMenuTriggerGap - h);
    }
    return {x, y, w, h};
}

Rect LuxPopMenu::compute_inner_scroll_rect(const Rect& outer) const noexcept {
    const float pad = tokens::metrics::kPopMenuPadding;
    return {outer.x + pad, outer.y + pad, std::max(0.0f, outer.width - pad * 2.0f), std::max(0.0f, outer.height - pad * 2.0f)};
}

float LuxPopMenu::caret_tip_x(const Rect& outer) const noexcept {
    const float margin = tokens::metrics::kPopMenuRadius + tokens::metrics::kPopMenuCaretWidth * 0.5f;
    return std::clamp(trigger_rect.center_x(), outer.x + margin, std::max(outer.x + margin, outer.right() - margin));
}

void LuxPopMenu::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    if (!open || items.empty()) return;
    const float bw = tokens::metrics::hairline_px(dpi_scale);
    float max_chars = 14.0f;
    for (const auto& item : items) {
        max_chars = std::max(max_chars, static_cast<float>(item.label.size() + item.shortcut.size() + 6));
    }
    const Rect outer = compute_outer_rect(max_chars * kApproxCharWidth + 36.0f);
    const Rect inner = compute_inner_scroll_rect(outer);

    RenderCmd panel{};
    panel.kind = CmdKind::FillRoundedRect;
    panel.layer = RenderLayer::Portal;
    panel.rect = outer;
    panel.radius = tokens::clamp_corner_radius(tokens::metrics::kPopMenuRadius, outer.width, outer.height);
    panel.fill = pal.bg_elevated;
    panel.border = {bw, pal.border_strong};
    panel.shadow = {0.0f, 8.0f, 24.0f, tokens::kOverlayShadowMd, false};
    if (pal.theme == ResolvedTheme::Dark) panel.inset_highlight = {0.0f, 0.5f, 0.0f, pal.card_top_highlight, true};
    panel.backdrop_blur = false;
    panel.opacity = 1.0f;
    out.push_cmd(std::move(panel));

    RenderCmd caret{};
    caret.kind = CmdKind::PopCaret;
    caret.layer = RenderLayer::Portal;
    caret.rect = {caret_tip_x(outer) - tokens::metrics::kPopMenuCaretWidth * 0.5f,
                  outer.y - tokens::metrics::kPopMenuCaretHeight,
                  tokens::metrics::kPopMenuCaretWidth, tokens::metrics::kPopMenuCaretHeight};
    caret.caret_tip_x = caret_tip_x(outer);
    caret.fill = pal.bg_elevated;
    caret.border = {bw, pal.border_strong};
    caret.opacity = 1.0f;
    out.push_cmd(std::move(caret));

    RenderCmd push_clip{};
    push_clip.kind = CmdKind::PushClip;
    push_clip.layer = RenderLayer::Portal;
    push_clip.rect = inner;
    out.push_cmd(std::move(push_clip));

    for (size_t i = 0; i < items.size(); ++i) {
        const auto& item = items[i];
        const Rect row{inner.x, inner.y + static_cast<float>(i) * tokens::metrics::kPopMenuItemHeight - scroll_offset,
                       inner.width, tokens::metrics::kPopMenuItemHeight};
        if (row.bottom() < inner.y || row.y > inner.bottom()) continue;
        if ((i == highlighted_index || item.selected) && !item.disabled) {
            RenderCmd hl{};
            hl.kind = CmdKind::FillRoundedRect;
            hl.layer = RenderLayer::Portal;
            hl.rect = row;
            hl.radius = tokens::clamp_corner_radius(tokens::metrics::kPopMenuItemRadius, row.width, row.height);
            hl.fill = item.selected ? pal.nav_active : pal.nav_hover;
            out.push_cmd(std::move(hl));
        }
        if (item.selected) {
            const float cx = (direction == Direction::Rtl) ? (row.x + 10.0f) : (row.right() - 24.0f);
            RenderCmd check{};
            check.kind = CmdKind::SvgIcon;
            check.layer = RenderLayer::Portal;
            check.icon = &tokens::icons::kUiCheck;
            check.rect = {cx, row.center_y() - 7.0f, 14.0f, 14.0f};
            check.fill = pal.text_primary;
            out.push_cmd(std::move(check));
        }
        RenderCmd txt{};
        txt.kind = CmdKind::Text;
        txt.layer = RenderLayer::Portal;
        txt.rect = {row.x + 12.0f, row.y, std::max(0.0f, row.width - 34.0f), row.height};
        txt.text = item.label;
        txt.font_size = 13.0f;
        txt.fill = item.destructive ? pal.status_red : (item.disabled ? pal.text_muted : pal.text_primary);
        txt.direction = direction;
        txt.direction_override = true;
        out.push_cmd(std::move(txt));
        out.push_hit({HitTargetKind::PopMenuItem, item.id, row,
                      item.disabled ? CursorKind::NotAllowed : CursorKind::Pointer, RenderLayer::Portal});
    }

    RenderCmd pop_clip{};
    pop_clip.kind = CmdKind::PopClip;
    pop_clip.layer = RenderLayer::Portal;
    out.push_cmd(std::move(pop_clip));
}

// 11. LuxModal — 100% opaque centered Portal dialog
bool LuxModal::handle_escape() noexcept {
    if (!open) return false;
    open = false;
    return true;
}

bool LuxModal::handle_scrim_click() noexcept {
    if (!open || dirty_form || destructive_primary) return false;
    open = false;
    return true;
}

Rect LuxModal::compute_rect(const Rect& viewport) const noexcept {
    const float target_w = confirm_style ? tokens::metrics::kModalConfirmWidth : tokens::metrics::kModalFormWidth;
    const float w = std::min(target_w, std::max(280.0f, viewport.width - 32.0f));
    const float h = std::min(240.0f, std::min(tokens::metrics::kModalMaxHeight,
                                              viewport.height * tokens::metrics::kModalMaxViewportRatio));
    return {viewport.x + (viewport.width - w) * 0.5f, viewport.y + (viewport.height - h) * 0.5f, w, h};
}

void LuxModal::emit(RenderList& out, const Palette& pal, const Rect& viewport, float dpi_scale) const {
    if (!open) return;
    const Rect r = compute_rect(viewport);
    const float bw = tokens::metrics::hairline_px(dpi_scale);

    RenderCmd scrim{};
    scrim.kind = CmdKind::FillRoundedRect;
    scrim.layer = RenderLayer::Portal;
    scrim.rect = viewport;
    scrim.fill = pal.scrim;
    out.push_cmd(std::move(scrim));
    out.push_hit({HitTargetKind::ModalScrim, 0, viewport, CursorKind::Arrow, RenderLayer::Portal});

    RenderCmd card{};
    card.kind = CmdKind::FillRoundedRect;
    card.layer = RenderLayer::Portal;
    card.rect = r;
    card.radius = tokens::clamp_corner_radius(tokens::metrics::kModalRadius, r.width, r.height);
    card.fill = pal.bg_elevated;
    card.border = {bw, pal.border_strong};
    card.shadow = {0.0f, 16.0f, 40.0f, tokens::kOverlayShadowLg, false};
    card.backdrop_blur = false;
    card.opacity = 1.0f;
    out.push_cmd(std::move(card));

    RenderCmd heading{};
    heading.kind = CmdKind::Text;
    heading.layer = RenderLayer::Portal;
    heading.rect = {r.x + 24.0f, r.y + 12.0f, std::max(0.0f, r.width - 48.0f), kModalHeaderHeight - 12.0f};
    heading.text = title;
    heading.font_size = 18.0f;
    heading.font_weight = FontWeight::SemiBold;
    heading.fill = pal.text_primary;
    heading.direction = direction;
    heading.direction_override = true;
    out.push_cmd(std::move(heading));

    RenderCmd body_cmd{};
    body_cmd.kind = CmdKind::Text;
    body_cmd.layer = RenderLayer::Portal;
    body_cmd.rect = {r.x + 24.0f, r.y + kModalHeaderHeight, std::max(0.0f, r.width - 48.0f),
                     std::max(0.0f, r.height - kModalHeaderHeight - kModalFooterHeight)};
    body_cmd.text = body;
    body_cmd.font_size = 13.0f;
    body_cmd.multiline = true;
    body_cmd.fill = pal.text_secondary;
    body_cmd.direction = direction;
    body_cmd.direction_override = true;
    out.push_cmd(std::move(body_cmd));

    const float btn_y = r.bottom() - kModalFooterHeight + 12.0f;
    if (!cancel_label.empty()) {
        LuxButton cbtn{cancel_btn_id, {r.right() - 212.0f, btn_y, 90.0f, tokens::metrics::kBtnMdHeight},
                       cancel_label, ButtonVariant::Secondary, ButtonSize::Md, InteractionState::Default,
                       nullptr, direction, RenderLayer::Portal};
        cbtn.emit(out, pal, dpi_scale);
    }
    if (!primary_label.empty()) {
        LuxButton obtn{primary_btn_id, {r.right() - 114.0f, btn_y, 90.0f, tokens::metrics::kBtnMdHeight},
                       primary_label, destructive_primary ? ButtonVariant::Destructive : ButtonVariant::Primary,
                       ButtonSize::Md, InteractionState::Default, nullptr, direction, RenderLayer::Portal};
        obtn.emit(out, pal, dpi_scale);
    }
}

// 12. LuxSideDrawer
Rect LuxSideDrawer::compute_rect(const Rect& viewport) const noexcept {
    const float max_vp = viewport.width * tokens::metrics::kDrawerMaxViewportRatio;
    const float w = std::clamp(preferred_width, std::min(tokens::metrics::kDrawerMinWidthStd, max_vp),
                               std::min(tokens::metrics::kDrawerMaxWidthStd, std::max(280.0f, max_vp)));
    return {(direction == Direction::Ltr) ? (viewport.right() - w) : viewport.x, viewport.y, w, viewport.height};
}

void LuxSideDrawer::emit(RenderList& out, const Palette& pal, const Rect& viewport, float dpi_scale) const {
    if (!open) return;
    const Rect r = compute_rect(viewport);
    RenderCmd panel{};
    panel.kind = CmdKind::FillRoundedRect;
    panel.layer = RenderLayer::Portal;
    panel.rect = r;
    panel.fill = pal.bg_elevated;
    panel.border = {tokens::metrics::hairline_px(dpi_scale), pal.border_strong};
    panel.backdrop_blur = false;
    panel.opacity = 1.0f;
    out.push_cmd(std::move(panel));

    if (!title.empty()) {
        RenderCmd heading{};
        heading.kind = CmdKind::Text;
        heading.layer = RenderLayer::Portal;
        heading.rect = {r.x + 20.0f, r.y + 16.0f, std::max(0.0f, r.width - 40.0f), 28.0f};
        heading.text = title;
        heading.font_size = 16.0f;
        heading.font_weight = FontWeight::SemiBold;
        heading.fill = pal.text_primary;
        heading.direction = direction;
        heading.direction_override = true;
        out.push_cmd(std::move(heading));
    }
}

// 13. LuxToastStack
void LuxToastStack::push(ToastEntry entry) {
    show_app_logo = false;
    entries.push_back(std::move(entry));
    while (entries.size() > tokens::metrics::kToastMaxVisible) entries.erase(entries.begin());
}

void LuxToastStack::tick(uint32_t dt_ms) {
    for (auto it = entries.begin(); it != entries.end();) {
        if (it->hovered || it->sticky_error) { ++it; continue; }
        if (dt_ms >= it->remaining_ms) it = entries.erase(it);
        else { it->remaining_ms -= dt_ms; ++it; }
    }
}

void LuxToastStack::emit(RenderList& out, const Palette& pal, const Rect& viewport, float dpi_scale) const {
    float cursor_y = viewport.y + kViewportEdgeMargin;
    const float bw = tokens::metrics::hairline_px(dpi_scale);
    for (const auto& entry : entries) {
        const float fit_w = std::min(tokens::metrics::kToastMaxWidth,
                                     std::max(120.0f, static_cast<float>(entry.message.size()) * kApproxCharWidth + kToastPadX * 2.0f));
        const Rect bubble{viewport.right() - kViewportEdgeMargin - fit_w, cursor_y, fit_w, kToastHeight};
        RenderCmd box{};
        box.kind = CmdKind::FillRoundedRect;
        box.layer = RenderLayer::Toast;
        box.rect = bubble;
        box.radius = tokens::clamp_corner_radius(tokens::metrics::kCardRadius, bubble.width, bubble.height);
        box.fill = pal.bg_elevated;
        box.border = {bw, pal.border_strong};
        box.shadow = {0.0f, 6.0f, 18.0f, tokens::kOverlayShadowSoft, false};
        box.backdrop_blur = false;
        box.opacity = 1.0f;
        out.push_cmd(std::move(box));

        RenderCmd txt{};
        txt.kind = CmdKind::Text;
        txt.layer = RenderLayer::Toast;
        txt.rect = {bubble.x + kToastPadX, bubble.y, std::max(0.0f, bubble.width - kToastPadX * 2.0f), bubble.height};
        txt.text = entry.message;
        txt.font_size = 12.5f;
        txt.fill = pal.text_primary;
        out.push_cmd(std::move(txt));
        cursor_y += kToastHeight + kToastGap;
    }
}

// 14. LuxTooltip
void LuxTooltip::set_hovering(bool active, const Rect& anchor_rect) noexcept {
    hovering = active;
    anchor = anchor_rect;
    if (!active) hover_elapsed_ms = 0;
}

void LuxTooltip::tick(uint32_t dt_ms) noexcept {
    if (hovering) hover_elapsed_ms += dt_ms;
}

bool LuxTooltip::is_visible() const noexcept {
    return hovering && hover_elapsed_ms >= tokens::metrics::kTooltipDelayMs && !text.empty();
}

void LuxTooltip::emit(RenderList& out, const Palette& pal, const Rect& viewport, float dpi_scale) const {
    if (!is_visible()) return;
    const float w = std::min(280.0f, static_cast<float>(text.size()) * kApproxCharWidth + kTooltipPadX * 2.0f);
    const Rect tip{std::clamp(anchor.center_x() - w * 0.5f, 8.0f, std::max(8.0f, viewport.width - w - 8.0f)),
                   std::max(8.0f, anchor.y - kTooltipHeight - 6.0f), w, kTooltipHeight};

    RenderCmd box{};
    box.kind = CmdKind::FillRoundedRect;
    box.layer = RenderLayer::Tooltip;
    box.rect = tip;
    box.radius = tokens::clamp_corner_radius(tokens::metrics::kPopMenuCompactRadius, tip.width, tip.height);
    box.fill = pal.bg_elevated;
    box.border = {tokens::metrics::hairline_px(dpi_scale), pal.border_strong};
    box.backdrop_blur = false;
    box.opacity = 1.0f;
    out.push_cmd(std::move(box));

    RenderCmd txt{};
    txt.kind = CmdKind::Text;
    txt.layer = RenderLayer::Tooltip;
    txt.rect = tip;
    txt.text = text;
    txt.font_size = 12.0f;
    txt.text_align = TextAlign::Center;
    txt.fill = pal.text_primary;
    out.push_cmd(std::move(txt));
}

} // namespace lux
