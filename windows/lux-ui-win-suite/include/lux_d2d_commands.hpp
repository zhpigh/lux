// SPDX-License-Identifier: MIT OR Apache-2.0
#pragma once

#include "lux_suite_tokens.hpp"

#include <algorithm>
#include <cstdint>
#include <string>
#include <vector>

namespace lux::d2d {

constexpr float clamp_corner_radius(float r, float width, float height) noexcept {
    const float max_r = (std::min)(width, height) * 0.5f;
    return (std::max)(0.0f, (std::min)(r, max_r));
}

enum class CmdKind : uint8_t {
    FillRect = 0,
    StrokeRect = 1,
    FillRoundedRect = 2,
    StrokeRoundedRect = 3,
    Line = 4,
    Circle = 5,
    Arc = 6,
    DrawText = 7,
    PushClip = 8,
    PopClip = 9,
    HaloLayer = 10,
    PresentVideo = 11,
};

struct Command {
    CmdKind kind = CmdKind::FillRect;
    float x = 0.0f;
    float y = 0.0f;
    float w = 0.0f;
    float h = 0.0f;
    float radius = 0.0f;
    float stroke_width = 0.0f;
    float start_deg = 0.0f;
    float sweep_deg = 0.0f;
    float font_size = 0.0f;
    bool bold = false;
    bool tabular_nums = false;
    bool dashed = false;
    suite_tokens::ColorRgba color{};
    std::string text;
    std::string tag;
};

class CommandBuilder {
public:
    void clear() { cmds_.clear(); }
    [[nodiscard]] const std::vector<Command>& commands() const { return cmds_; }
    [[nodiscard]] size_t size() const { return cmds_.size(); }

    void fill_rect(float x, float y, float w, float h, suite_tokens::ColorRgba color, std::string tag = {}) {
        Command c{};
        c.kind = CmdKind::FillRect;
        c.x = x; c.y = y; c.w = w; c.h = h;
        c.color = color;
        c.tag = std::move(tag);
        cmds_.push_back(std::move(c));
    }

    void fill_rounded(float x, float y, float w, float h, float r, suite_tokens::ColorRgba color, std::string tag = {}) {
        Command c{};
        c.kind = CmdKind::FillRoundedRect;
        c.x = x; c.y = y; c.w = w; c.h = h;
        c.radius = clamp_corner_radius(r, w, h);
        c.color = color;
        c.tag = std::move(tag);
        cmds_.push_back(std::move(c));
    }

    void stroke_rounded(float x, float y, float w, float h, float r, float sw, suite_tokens::ColorRgba color, std::string tag = {}) {
        Command c{};
        c.kind = CmdKind::StrokeRoundedRect;
        c.x = x; c.y = y; c.w = w; c.h = h;
        c.radius = clamp_corner_radius(r, w, h);
        c.stroke_width = sw;
        c.color = color;
        c.tag = std::move(tag);
        cmds_.push_back(std::move(c));
    }

    void line(float x1, float y1, float x2, float y2, float sw, suite_tokens::ColorRgba color, bool dashed = false, std::string tag = {}) {
        Command c{};
        c.kind = CmdKind::Line;
        c.x = x1; c.y = y1; c.w = x2; c.h = y2;
        c.stroke_width = sw;
        c.color = color;
        c.dashed = dashed;
        c.tag = std::move(tag);
        cmds_.push_back(std::move(c));
    }

    void circle(float cx, float cy, float r, float sw, suite_tokens::ColorRgba color, std::string tag = {}) {
        Command c{};
        c.kind = CmdKind::Circle;
        c.x = cx; c.y = cy; c.radius = r;
        c.stroke_width = sw;
        c.color = color;
        c.tag = std::move(tag);
        cmds_.push_back(std::move(c));
    }

    void arc(float cx, float cy, float r, float start_deg, float sweep_deg, float sw, suite_tokens::ColorRgba color, std::string tag = {}) {
        Command c{};
        c.kind = CmdKind::Arc;
        c.x = cx; c.y = cy; c.radius = r;
        c.start_deg = start_deg; c.sweep_deg = sweep_deg;
        c.stroke_width = sw;
        c.color = color;
        c.tag = std::move(tag);
        cmds_.push_back(std::move(c));
    }

    void draw_text(float x, float y, float w, float h, std::string text, float font_size,
                   suite_tokens::ColorRgba color, bool bold = false, bool tabular = false, std::string tag = {}) {
        Command c{};
        c.kind = CmdKind::DrawText;
        c.x = x; c.y = y; c.w = w; c.h = h;
        c.font_size = font_size;
        c.bold = bold;
        c.tabular_nums = tabular;
        c.color = color;
        c.text = std::move(text);
        c.tag = std::move(tag);
        cmds_.push_back(std::move(c));
    }

    void halo_layer(float x, float y, float w, float h, float spread, float stroke_w, suite_tokens::ColorRgba color, std::string tag = {}) {
        Command c{};
        c.kind = CmdKind::HaloLayer;
        c.x = x; c.y = y; c.w = w; c.h = h;
        c.radius = spread;
        c.stroke_width = stroke_w;
        c.color = color;
        c.tag = std::move(tag);
        cmds_.push_back(std::move(c));
    }

    void present_video(float x, float y, float w, float h, std::string tag = {}) {
        Command c{};
        c.kind = CmdKind::PresentVideo;
        c.x = x; c.y = y; c.w = w; c.h = h;
        c.tag = std::move(tag);
        cmds_.push_back(std::move(c));
    }

    void draw_card(float x, float y, float w, float h, bool is_dark, float dpi_scale, std::string tag = {}) {
        const auto p = suite_tokens::LuxTokens::palette(is_dark);
        const float bw = suite_tokens::LuxTokens::hairline(dpi_scale);
        const float r = clamp_corner_radius(suite_tokens::Metrics::kRadiusCard, w, h);
        fill_rounded(x, y, w, h, r, p.bg_card, tag);
        stroke_rounded(x, y, w, h, r, bw, p.border, tag + ".border");
        if (is_dark && w > r * 2.0f) {
            line(x + r, y + bw, x + w - r, y + bw,
                 bw, p.card_top_catchlight, false, tag + ".catchlight");
        }
    }

private:
    std::vector<Command> cmds_;
};

} // namespace lux::d2d

struct LuxCmdList {
    std::vector<lux::d2d::Command> commands;
};

namespace lux::d2d {
inline LuxCmdList* wrap_commands(const CommandBuilder& builder) {
    auto* list = new LuxCmdList{};
    list->commands = builder.commands();
    return list;
}
} // namespace lux::d2d
