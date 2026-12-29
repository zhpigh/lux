#pragma once
// Clean-room MIT / Apache-2.0 — Platform-Independent 2D Render Command Tree.
// Produced by pure C++20 layout/components, verified in unit tests on macOS,
// and executed directly by the WARP Direct2D + DirectWrite backend on Windows 11.

#include "lux_tokens.hpp"

#include <cstdint>
#include <string>
#include <vector>

namespace lux {

struct Rect {
    float x = 0.0f;
    float y = 0.0f;
    float width = 0.0f;
    float height = 0.0f;

    constexpr float right() const noexcept { return x + width; }
    constexpr float bottom() const noexcept { return y + height; }
    constexpr float center_x() const noexcept { return x + width * 0.5f; }
    constexpr float center_y() const noexcept { return y + height * 0.5f; }

    constexpr bool contains(float px, float py) const noexcept {
        return px >= x && px <= right() && py >= y && py <= bottom();
    }
};

struct BorderSpec {
    float width = 0.0f;
    ColorRgba color = ColorRgba::transparent();
};

struct ShadowSpec {
    float offset_x = 0.0f;
    float offset_y = 0.0f;
    float blur_radius = 0.0f;
    ColorRgba color = ColorRgba::transparent();
    bool inset = false;
};

enum class TextAlign : uint8_t {
    Start = 0,
    Center = 1,
    End = 2,
};

enum class FontWeight : uint16_t {
    Regular = 400,
    Medium = 500,
    SemiBold = 600,
    Bold = 700,
};

enum class CmdKind : uint8_t {
    Clear = 0,
    FillRoundedRect = 1,
    StrokeRoundedRect = 2,
    FillCircle = 3,
    StrokeCircle = 4,
    Line = 5,
    Text = 6,
    PopCaret = 7,
    PushClip = 8,
    PopClip = 9,
    SvgIcon = 10,
};

struct RenderCmd {
    CmdKind kind = CmdKind::FillRoundedRect;
    Rect rect{};
    float radius = 0.0f;
    ColorRgba fill = ColorRgba::transparent();
    BorderSpec border{};
    ShadowSpec shadow{};
    ShadowSpec inset_highlight{};
    std::string text;
    float font_size = 13.0f;
    FontWeight font_weight = FontWeight::Regular;
    TextAlign text_align = TextAlign::Start;
    bool tabular_nums = false;
    bool monospace = false;
    bool backdrop_blur = false;
    float opacity = 1.0f;
    float caret_tip_x = 0.0f;
    uint32_t semantic_id = 0;
    const tokens::VectorIcon* icon = nullptr;
};

enum class HitTargetKind : uint8_t {
    None = 0,
    SidebarResizer = 1,
    NavItem = 2,
    Button = 3,
    SegmentedItem = 4,
    Switch = 5,
    TextInput = 6,
    PopMenuItem = 7,
    CaptionMinimize = 8,
    CaptionMaximize = 9,
    CaptionClose = 10,
    TitlebarDrag = 11,
    CollapsedThemeBtn = 12,
    BrandLogo = 13,
    FloatingOrb = 14,
};

struct HitRegion {
    HitTargetKind kind = HitTargetKind::None;
    uint32_t id = 0;
    Rect rect{};
    CursorKind cursor = CursorKind::Arrow;
};

struct RenderList {
    std::vector<RenderCmd> commands;
    std::vector<HitRegion> hit_regions;

    void clear() {
        commands.clear();
        hit_regions.clear();
    }

    void push_cmd(RenderCmd cmd) { commands.push_back(std::move(cmd)); }
    void push_hit(HitRegion hit) { hit_regions.push_back(hit); }

    HitRegion hit_test(float px, float py) const noexcept {
        for (auto it = hit_regions.rbegin(); it != hit_regions.rend(); ++it) {
            if (it->rect.contains(px, py)) {
                return *it;
            }
        }
        return {};
    }
};

} // namespace lux
