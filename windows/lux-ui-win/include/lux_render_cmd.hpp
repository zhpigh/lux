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

enum class RenderLayer : uint8_t {
    Base = 0,
    Sticky = 1,
    Overlay = 2,
    Portal = 3,
    Toast = 4,
    Tooltip = 5,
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
    Arc = 11,
};

struct RenderCmd {
    CmdKind kind = CmdKind::FillRoundedRect;
    RenderLayer layer = RenderLayer::Base;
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
    bool dashed = false;
    bool multiline = false;
    float opacity = 1.0f;
    float caret_tip_x = 0.0f;
    float start_deg = 0.0f;
    float sweep_deg = 0.0f;
    uint32_t semantic_id = 0;
    const tokens::VectorIcon* icon = nullptr;
    Direction direction = Direction::Ltr;
    bool direction_override = false;
    std::string locale_bcp47;
    std::string tag;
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
    ModalScrim = 15,
    SettingsResizer = 16,
    Slider = 17,
    TableRow = 18,
    FilterChip = 19,
    ScrollArea = 20,
};

struct HitRegion {
    HitTargetKind kind = HitTargetKind::None;
    uint32_t id = 0;
    Rect rect{};
    CursorKind cursor = CursorKind::Arrow;
    RenderLayer layer = RenderLayer::Base;
};

struct RenderList {
    std::vector<RenderCmd> commands;
    std::vector<HitRegion> hit_regions;
    Direction direction = Direction::Ltr;
    std::string locale_bcp47 = "en";

    void clear() {
        commands.clear();
        hit_regions.clear();
    }

    void set_locale(const LuxLocaleEnv& env) {
        direction = env.direction();
        locale_bcp47 = std::string(env.bcp47_tag());
    }

    void push_cmd(RenderCmd cmd) {
        if (cmd.kind == CmdKind::FillRoundedRect || cmd.kind == CmdKind::StrokeRoundedRect) {
            cmd.radius = tokens::clamp_corner_radius(cmd.radius, cmd.rect.width, cmd.rect.height);
        }
        if (static_cast<uint8_t>(cmd.layer) >= static_cast<uint8_t>(RenderLayer::Portal)) {
            cmd.opacity = 1.0f;
            cmd.backdrop_blur = false;
        }
        commands.push_back(std::move(cmd));
    }

    void push_hit(HitRegion hit) { hit_regions.push_back(hit); }

    HitRegion hit_test(float px, float py) const noexcept {
        for (int layer = static_cast<int>(RenderLayer::Tooltip); layer >= 0; --layer) {
            const auto target_layer = static_cast<RenderLayer>(layer);
            for (auto it = hit_regions.rbegin(); it != hit_regions.rend(); ++it) {
                if (it->layer == target_layer && it->rect.contains(px, py)) {
                    return *it;
                }
            }
        }
        return {};
    }
};

} // namespace lux
