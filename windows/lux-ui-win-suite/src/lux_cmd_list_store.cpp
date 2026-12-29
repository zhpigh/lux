// SPDX-License-Identifier: MIT OR Apache-2.0
#include "lux_d2d_commands.hpp"
#include "lux_win_suite.h"

#include <cstring>

using namespace lux::d2d;

extern "C" {

size_t lux_cmd_list_count(const LuxCmdList* list) {
    return list ? list->commands.size() : 0;
}

bool lux_cmd_list_get(const LuxCmdList* list, size_t index, LuxD2DCmdView* out) {
    if (!list || !out || index >= list->commands.size()) return false;
    const Command& c = list->commands[index];
    out->kind = static_cast<uint8_t>(c.kind);
    out->x = c.x; out->y = c.y; out->w = c.w; out->h = c.h;
    out->radius = c.radius;
    out->stroke_width = c.stroke_width;
    out->start_deg = c.start_deg;
    out->sweep_deg = c.sweep_deg;
    out->font_size = c.font_size;
    out->bold = c.bold;
    out->tabular_nums = c.tabular_nums;
    out->dashed = c.dashed;
    out->color = LuxColorC{c.color.r, c.color.g, c.color.b, c.color.a};
    out->text = c.text.c_str();
    out->tag = c.tag.c_str();
    return true;
}

void lux_cmd_list_destroy(LuxCmdList* list) { delete list; }

} // extern "C"

namespace lux::suite::detail {

LuxCmdList* create_empty_cmd_list() {
    return new LuxCmdList{};
}

void append_cmd_view(LuxCmdList* list, const LuxD2DCmdView& v) {
    if (!list) return;
    Command c{};
    c.kind = static_cast<CmdKind>(v.kind);
    c.x = v.x; c.y = v.y; c.w = v.w; c.h = v.h;
    c.radius = clamp_corner_radius(v.radius, v.w, v.h);
    c.stroke_width = v.stroke_width;
    c.start_deg = v.start_deg;
    c.sweep_deg = v.sweep_deg;
    c.font_size = v.font_size;
    c.bold = v.bold;
    c.tabular_nums = v.tabular_nums;
    c.dashed = v.dashed;
    c.color = lux::suite_tokens::ColorRgba{v.color.r, v.color.g, v.color.b, v.color.a};
    if (v.text) c.text = v.text;
    if (v.tag) c.tag = v.tag;
    list->commands.push_back(std::move(c));
}

} // namespace lux::suite::detail
