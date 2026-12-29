#include "lux_widgets.hpp"

#include <algorithm>
#include <cmath>
#include <sstream>

namespace lux {

namespace {

enum class MdKind : uint8_t { Heading = 0, Paragraph = 1, Bullet = 2, Code = 3, Rule = 4 };
struct MdLine { MdKind kind; std::string text; };

std::vector<MdLine> parse_md(const std::string& src) {
    std::vector<MdLine> out;
    std::istringstream iss(src);
    std::string line, code;
    bool in_code = false;
    while (std::getline(iss, line)) {
        if (line.rfind("```", 0) == 0) {
            if (in_code) { out.push_back({MdKind::Code, code}); code.clear(); in_code = false; }
            else { in_code = true; }
            continue;
        }
        if (in_code) { if (!code.empty()) code.push_back('\n'); code += line; continue; }
        if (line.empty()) continue;
        if (line == "---" || line == "***") out.push_back({MdKind::Rule, {}});
        else if (line[0] == '#') {
            const size_t pos = line.find_first_not_of("# ");
            out.push_back({MdKind::Heading, pos == std::string::npos ? "" : line.substr(pos)});
        } else if (line.rfind("- ", 0) == 0 || line.rfind("* ", 0) == 0) {
            out.push_back({MdKind::Bullet, line.substr(2)});
        } else {
            out.push_back({MdKind::Paragraph, line});
        }
    }
    if (in_code && !code.empty()) out.push_back({MdKind::Code, code});
    return out;
}

uint32_t fnv1a_hash(std::string_view data) noexcept {
    uint32_t h = 2166136261U;
    for (unsigned char ch : data) { h ^= ch; h *= 16777619U; }
    return h;
}

void place_finder(std::array<std::array<bool, LuxQrCode::kGridSize>, LuxQrCode::kGridSize>& m,
                  int row0, int col0) noexcept {
    for (int r = 0; r < 7; ++r) {
        for (int c = 0; c < 7; ++c) {
            const bool outer = (r == 0 || r == 6 || c == 0 || c == 6);
            const bool core = (r >= 2 && r <= 4 && c >= 2 && c <= 4);
            m[static_cast<size_t>(row0 + r)][static_cast<size_t>(col0 + c)] = outer || core;
        }
    }
}

bool in_finder_zone(int r, int c) noexcept {
    return (r < 8 && c < 8) || (r < 8 && c >= LuxQrCode::kGridSize - 8) || (r >= LuxQrCode::kGridSize - 8 && c < 8);
}

} // namespace

// 20. LuxAvatar
void LuxAvatar::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const float r = diameter * 0.5f;
    const Rect cr{cx - r, cy - r, diameter, diameter};
    const float bw = tokens::metrics::hairline_px(dpi_scale);

    RenderCmd bg{};
    bg.kind = CmdKind::FillCircle;
    bg.rect = cr;
    bg.radius = r;
    bg.fill = pal.bg_card_2;
    bg.border = {bw, pal.border_strong};
    out.push_cmd(std::move(bg));

    if (icon != nullptr) {
        const float isz = diameter * 0.54f;
        RenderCmd ic{};
        ic.kind = CmdKind::SvgIcon;
        ic.icon = icon;
        ic.rect = {cx - isz * 0.5f, cy - isz * 0.5f, isz, isz};
        ic.fill = pal.text_primary;
        out.push_cmd(std::move(ic));
    } else if (!initials.empty()) {
        RenderCmd txt{};
        txt.kind = CmdKind::Text;
        txt.rect = cr;
        txt.text = initials;
        txt.font_size = std::max(10.0f, diameter * 0.36f);
        txt.font_weight = FontWeight::SemiBold;
        txt.text_align = TextAlign::Center;
        txt.fill = pal.text_primary;
        out.push_cmd(std::move(txt));
    }

    if (channel_badge != nullptr) {
        const float bd = std::max(12.0f, diameter * 0.42f);
        const float bx = (direction == Direction::Rtl) ? (cr.x - 1.0f) : (cr.right() - bd + 1.0f);
        const float by = cr.bottom() - bd + 1.0f;
        RenderCmd plate{};
        plate.kind = CmdKind::FillCircle;
        plate.rect = {bx, by, bd, bd};
        plate.radius = bd * 0.5f;
        plate.fill = pal.bg_card;
        plate.border = {bw, pal.border};
        out.push_cmd(std::move(plate));
        const float pad = bd * 0.2f;
        RenderCmd badge{};
        badge.kind = CmdKind::SvgIcon;
        badge.icon = channel_badge;
        badge.rect = {bx + pad, by + pad, bd - pad * 2.0f, bd - pad * 2.0f};
        badge.fill = pal.text_primary;
        out.push_cmd(std::move(badge));
    } else if (show_online_dot) {
        LuxStatusDot{(direction == Direction::Rtl) ? (cr.x + 3.0f) : (cr.right() - 3.0f),
                     cr.bottom() - 3.0f, online_tone, false}.emit(out, pal);
    }
}

// 21. LuxQrCode
std::array<std::array<bool, LuxQrCode::kGridSize>, LuxQrCode::kGridSize> LuxQrCode::matrix() const noexcept {
    std::array<std::array<bool, kGridSize>, kGridSize> m{};
    place_finder(m, 0, 0);
    place_finder(m, 0, kGridSize - 7);
    place_finder(m, kGridSize - 7, 0);
    for (int i = 8; i < kGridSize - 8; ++i) {
        m[6][static_cast<size_t>(i)] = (i % 2 == 0);
        m[static_cast<size_t>(i)][6] = (i % 2 == 0);
    }
    uint32_t seed = fnv1a_hash(payload.empty() ? std::string_view("lux://pair") : std::string_view(payload));
    for (int r = 0; r < kGridSize; ++r) {
        for (int c = 0; c < kGridSize; ++c) {
            if (in_finder_zone(r, c) || r == 6 || c == 6) continue;
            seed ^= seed << 13U; seed ^= seed >> 17U; seed ^= seed << 5U;
            m[static_cast<size_t>(r)][static_cast<size_t>(c)] = ((seed & 1U) != 0U);
        }
    }
    return m;
}

void LuxQrCode::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const float side = std::min(bounds.width, bounds.height);
    if (side <= 8.0f) return;
    const Rect frame{bounds.x, bounds.y, side, side};
    const ColorRgba quiet_bg = (pal.theme == ResolvedTheme::Dark) ? pal.pill_active : pal.bg_card;
    const ColorRgba module_fg = (pal.theme == ResolvedTheme::Dark) ? pal.pill_active_text : pal.text_primary;

    RenderCmd card{};
    card.kind = CmdKind::FillRoundedRect;
    card.rect = frame;
    card.radius = tokens::clamp_corner_radius(tokens::metrics::kRadiusSm, frame.width, frame.height);
    card.fill = quiet_bg;
    card.border = {tokens::metrics::hairline_px(dpi_scale), pal.border};
    out.push_cmd(std::move(card));

    const float quiet = std::max(6.0f, side * 0.1f);
    const float cell = (side - quiet * 2.0f) / static_cast<float>(kGridSize);
    const auto grid = matrix();
    for (int r = 0; r < kGridSize; ++r) {
        for (int c = 0; c < kGridSize; ++c) {
            if (!grid[static_cast<size_t>(r)][static_cast<size_t>(c)]) continue;
            RenderCmd mod{};
            mod.kind = CmdKind::FillRoundedRect;
            mod.rect = {frame.x + quiet + static_cast<float>(c) * cell,
                        frame.y + quiet + static_cast<float>(r) * cell, cell + 0.15f, cell + 0.15f};
            mod.fill = module_fg;
            out.push_cmd(std::move(mod));
        }
    }
}

// 22. LuxMarkdownView
size_t LuxMarkdownView::block_count() const { return parse_md(markdown).size(); }

float LuxMarkdownView::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const auto blocks = parse_md(markdown);
    const float bw = tokens::metrics::hairline_px(dpi_scale);
    float y = bounds.y;
    for (const auto& blk : blocks) {
        if (blk.kind == MdKind::Rule) {
            RenderCmd rule{};
            rule.kind = CmdKind::Line;
            rule.rect = {bounds.x, y + 6.0f, bounds.width, 0.0f};
            rule.border = {bw, pal.border};
            out.push_cmd(std::move(rule));
            y += 14.0f;
        } else if (blk.kind == MdKind::Code) {
            RenderCmd box{};
            box.kind = CmdKind::FillRoundedRect;
            box.rect = {bounds.x, y, bounds.width, 32.0f};
            box.radius = tokens::clamp_corner_radius(tokens::metrics::kBtnXsRadius, bounds.width, 32.0f);
            box.fill = pal.bg_track;
            box.border = {bw, pal.border};
            out.push_cmd(std::move(box));

            RenderCmd txt{};
            txt.kind = CmdKind::Text;
            txt.rect = {bounds.x + 10.0f, y, std::max(0.0f, bounds.width - 20.0f), 32.0f};
            txt.text = LuxLocaleEnv::bidi_isolate_ltr(blk.text);
            txt.font_size = 12.0f;
            txt.monospace = true;
            txt.fill = pal.text_primary;
            out.push_cmd(std::move(txt));
            y += 38.0f;
        } else {
            const bool is_h = (blk.kind == MdKind::Heading);
            const float rh = is_h ? 24.0f : 20.0f;
            const float indent = (blk.kind == MdKind::Bullet) ? 14.0f : 0.0f;
            if (blk.kind == MdKind::Bullet) {
                const float bx = (direction == Direction::Rtl) ? (bounds.right() - 5.0f) : (bounds.x + 5.0f);
                RenderCmd dot{};
                dot.kind = CmdKind::FillCircle;
                dot.rect = {bx - 2.0f, y + rh * 0.5f - 2.0f, 4.0f, 4.0f};
                dot.radius = 2.0f;
                dot.fill = pal.text_muted;
                out.push_cmd(std::move(dot));
            }
            RenderCmd txt{};
            txt.kind = CmdKind::Text;
            txt.rect = {(direction == Direction::Rtl) ? bounds.x : (bounds.x + indent), y, std::max(0.0f, bounds.width - indent), rh};
            txt.text = blk.text;
            txt.font_size = is_h ? 14.5f : 12.5f;
            txt.font_weight = is_h ? FontWeight::SemiBold : FontWeight::Regular;
            txt.fill = is_h ? pal.text_primary : pal.text_secondary;
            txt.direction = direction;
            txt.direction_override = true;
            out.push_cmd(std::move(txt));
            y += rh + 4.0f;
        }
    }
    return y - bounds.y;
}

// 23. LuxTrayPopover (332px solid opaque popover + standard footer)
void LuxTrayPopover::emit(RenderList& out, const Palette& pal, float dpi_scale) const {
    const float w = tokens::metrics::kTrayPopoverWidth;
    const float min_h = quick_rows.empty() ? 108.0f : 148.0f;
    const float h = (bounds.height > 0.0f) ? std::max(min_h, bounds.height) : 148.0f;
    const Rect r{bounds.x, bounds.y, w, h};
    const float bw = tokens::metrics::hairline_px(dpi_scale);

    RenderCmd surf{};
    surf.kind = CmdKind::FillRoundedRect;
    surf.rect = r;
    surf.radius = tokens::clamp_corner_radius(tokens::metrics::kRadiusMd, r.width, r.height);
    surf.fill = pal.bg_elevated;
    surf.border = {bw, pal.border_strong};
    surf.shadow = {0.0f, 10.0f, 28.0f, tokens::kOverlayShadowMd, false};
    surf.backdrop_blur = false;
    surf.opacity = 1.0f;
    out.push_cmd(std::move(surf));

    const float pad = 14.0f;
    const bool is_rtl = (direction == Direction::Rtl);
    const float icon_inset = (brand_icon != nullptr) ? 28.0f : 0.0f;
    if (brand_icon != nullptr) {
        RenderCmd mark{};
        mark.kind = CmdKind::SvgIcon;
        mark.icon = brand_icon;
        mark.rect = {is_rtl ? (r.right() - pad - 20.0f) : (r.x + pad), r.y + pad, 20.0f, 20.0f};
        mark.fill = pal.text_primary;
        out.push_cmd(std::move(mark));
    }

    const float sw_x = is_rtl ? (r.x + pad) : (r.right() - pad - tokens::metrics::kSwitchStdW);
    LuxSwitch{switch_id, sw_x, r.y + pad + 4.0f, master_enabled, SwitchSize::Standard,
              InteractionState::Default, direction, SwitchTone::SemanticGreen}.emit(out, pal, dpi_scale);

    const float tx = is_rtl ? (sw_x + tokens::metrics::kSwitchStdW + 10.0f) : (r.x + pad + icon_inset);
    const float tw = std::max(0.0f, w - pad * 2.0f - tokens::metrics::kSwitchStdW - icon_inset - 10.0f);
    RenderCmd head{};
    head.kind = CmdKind::Text;
    head.rect = {tx, r.y + pad - 2.0f, tw, 20.0f};
    head.text = title;
    head.font_size = 14.0f;
    head.font_weight = FontWeight::SemiBold;
    head.fill = pal.text_primary;
    head.direction = direction;
    head.direction_override = true;
    out.push_cmd(std::move(head));

    RenderCmd sub{};
    sub.kind = CmdKind::Text;
    sub.rect = {tx, r.y + pad + 18.0f, tw, 16.0f};
    sub.text = status_text;
    sub.font_size = 11.5f;
    sub.tabular_nums = true;
    sub.fill = pal.text_muted;
    sub.direction = direction;
    sub.direction_override = true;
    out.push_cmd(std::move(sub));

    if (!quick_rows.empty()) {
        LuxListCard{{r.x + pad, r.y + 58.0f, w - pad * 2.0f, 0.0f}, quick_rows, 40.0f, direction}.emit(out, pal, dpi_scale);
    }

    const float foot_y = r.bottom() - 44.0f;
    RenderCmd div{};
    div.kind = CmdKind::Line;
    div.rect = {r.x, foot_y, w, 0.0f};
    div.border = {bw, pal.border};
    out.push_cmd(std::move(div));

    const float item_y = foot_y + (44.0f - tokens::metrics::kSegHeight) * 0.5f;
    const float open_x = is_rtl ? (r.right() - pad - 92.0f) : (r.x + pad);
    const float fb_x = is_rtl ? (open_x - 6.0f - 28.0f) : (r.x + pad + 98.0f);
    const float seg_x = is_rtl ? (r.x + pad) : (r.right() - pad - 92.0f);
    LuxButton{open_btn_id, {open_x, item_y, 92.0f, tokens::metrics::kBtnSmHeight}, open_label,
              ButtonVariant::Ghost, ButtonSize::Sm, InteractionState::Default, nullptr, direction}.emit(out, pal, dpi_scale);
    LuxButton{feedback_btn_id, {fb_x, item_y, 28.0f, tokens::metrics::kBtnSmHeight}, "",
              ButtonVariant::Ghost, ButtonSize::Sm, InteractionState::Default, &tokens::icons::kUiFeedback, direction}.emit(out, pal, dpi_scale);

    LuxSegmentedControl tseg{};
    tseg.bounds = {seg_x, item_y, 92.0f, tokens::metrics::kSegHeight};
    tseg.icons = {&tokens::icons::kUiThemeSystem, &tokens::icons::kUiThemeLight, &tokens::icons::kUiThemeDark};
    tseg.active_index = static_cast<size_t>(theme_mode);
    tseg.direction = direction;
    tseg.base_id = theme_seg_base_id;
    tseg.emit(out, pal, dpi_scale);
}

// 24. LuxScrollContainer
void LuxScrollContainer::set_route(uint32_t route_id) {
    route_offsets[active_route] = scroll_top;
    active_route = route_id;
    auto it = route_offsets.find(route_id);
    scroll_top = (it != route_offsets.end()) ? it->second : 0.0f;
}

void LuxScrollContainer::set_content_height(float h) noexcept {
    content_height = std::max(0.0f, h);
    scroll_top = std::clamp(scroll_top, 0.0f, max_scroll());
}

float LuxScrollContainer::max_scroll() const noexcept {
    return std::max(0.0f, content_height - viewport.height);
}

bool LuxScrollContainer::scroll_by(float delta_y) noexcept {
    const float next = std::clamp(scroll_top + delta_y, 0.0f, max_scroll());
    if (std::fabs(next - scroll_top) < 0.01f) return false;
    scroll_top = next;
    route_offsets[active_route] = scroll_top;
    return true;
}

void LuxScrollContainer::begin_clip(RenderList& out) const {
    RenderCmd clip{};
    clip.kind = CmdKind::PushClip;
    clip.rect = viewport;
    out.push_cmd(std::move(clip));
    out.push_hit({HitTargetKind::ScrollArea, active_route, viewport, CursorKind::Arrow});
}

void LuxScrollContainer::end_clip_and_emit_scrollbar(RenderList& out, const Palette& pal, Direction dir) const {
    RenderCmd pop{};
    pop.kind = CmdKind::PopClip;
    out.push_cmd(std::move(pop));
    const float ms = max_scroll();
    if (ms <= 1.0f || viewport.height <= 24.0f) return;

    const float thumb_h = std::max(24.0f, (viewport.height - 12.0f) * std::clamp(viewport.height / content_height, 0.12f, 1.0f));
    const float thumb_y = viewport.y + 6.0f + (scroll_top / ms) * std::max(1.0f, viewport.height - 12.0f - thumb_h);
    RenderCmd bar{};
    bar.kind = CmdKind::FillRoundedRect;
    bar.rect = {(dir == Direction::Rtl) ? (viewport.x + 4.0f) : (viewport.right() - 8.0f), thumb_y, 4.0f, thumb_h};
    bar.radius = tokens::clamp_corner_radius(tokens::metrics::kRadiusPill, 4.0f, thumb_h);
    bar.fill = pal.border_strong;
    out.push_cmd(std::move(bar));
}

} // namespace lux
