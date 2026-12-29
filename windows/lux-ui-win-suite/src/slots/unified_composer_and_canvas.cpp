// SPDX-License-Identifier: MIT OR Apache-2.0
#include "lux_d2d_commands.hpp"
#include "lux_suite_tokens.hpp"
#include "lux_win_suite.h"

#include <algorithm>
#include <cmath>
#include <sstream>
#include <string>
#include <vector>

using namespace lux::suite_tokens;
using namespace lux::d2d;

namespace {

struct ComposerChip {
    std::string label;
    bool is_image = false;
    bool is_collapsed_paste = false;
    uint32_t badge_index = 0;
};

struct TopoNode {
    uint32_t id = 0;
    std::string label;
    float x = 0.0f;
    float y = 0.0f;
    bool active = false;
};

struct TopoEdge {
    uint32_t from_id = 0;
    uint32_t to_id = 0;
    uint8_t style_kind = 0; // 0 = solid(0.85), 1 = dashed(0.65), 2 = inactive(0.5)
};

struct RankRow {
    std::string name;
    float score_pct = 0.0f;
};

enum class MdBlockKind : uint8_t { Heading = 0, Paragraph = 1, Bullet = 2, Code = 3, Rule = 4 };

struct MdBlock {
    MdBlockKind kind = MdBlockKind::Paragraph;
    std::string text;
};

uint32_t count_lines(const std::string& s) {
    if (s.empty()) return 0;
    return static_cast<uint32_t>(std::count(s.begin(), s.end(), '\n')) + 1u;
}

std::vector<MdBlock> parse_readonly_markdown(const std::string& md) {
    std::vector<MdBlock> blocks;
    std::istringstream iss(md);
    std::string line;
    bool in_code = false;
    std::string code_buf;
    while (std::getline(iss, line)) {
        if (line.rfind("```", 0) == 0) {
            if (in_code) {
                blocks.push_back(MdBlock{MdBlockKind::Code, code_buf});
                code_buf.clear();
                in_code = false;
            } else {
                in_code = true;
            }
            continue;
        }
        if (in_code) {
            if (!code_buf.empty()) code_buf.push_back('\n');
            code_buf += line;
            continue;
        }
        if (line.empty()) continue;
        if (line == "---" || line == "***") {
            blocks.push_back(MdBlock{MdBlockKind::Rule, ""});
        } else if (line[0] == '#') {
            size_t pos = line.find_first_not_of("# ");
            blocks.push_back(MdBlock{MdBlockKind::Heading, pos == std::string::npos ? "" : line.substr(pos)});
        } else if (line.rfind("- ", 0) == 0 || line.rfind("* ", 0) == 0) {
            blocks.push_back(MdBlock{MdBlockKind::Bullet, line.substr(2)});
        } else {
            blocks.push_back(MdBlock{MdBlockKind::Paragraph, line});
        }
    }
    if (in_code && !code_buf.empty()) {
        blocks.push_back(MdBlock{MdBlockKind::Code, code_buf});
    }
    return blocks;
}

} // namespace

struct LuxComposerCanvasSlot {
    bool is_dark = true;
    float dpi_scale = 2.0f;

    // 1) jvs / emo unified composer state machine
    std::string draft;
    std::vector<ComposerChip> chips;
    uint32_t image_counter = 0;
    std::vector<std::string> sent_history;
    std::vector<std::string> queued_messages;
    bool ai_running = false;
    bool show_missing_model_card = false;

    // 2) flx / mgo 2D topology canvas (0px dead-zone pan & zoom)
    std::vector<TopoNode> nodes;
    std::vector<TopoEdge> edges;
    float pan_x = 0.0f;
    float pan_y = 0.0f;
    float zoom = Metrics::kTopoZoomDefault;

    // 3) neo Sparkline / leaderboard & read-only Markdown view
    std::vector<float> sparkline;
    std::vector<RankRow> leaderboard;
    std::vector<MdBlock> md_blocks;
};

LuxComposerCanvasSlot* lux_composer_canvas_create(bool is_dark, float dpi_scale) {
    auto* slot = new LuxComposerCanvasSlot{};
    slot->is_dark = is_dark;
    slot->dpi_scale = std::max(1.0f, dpi_scale);
    return slot;
}

void lux_composer_canvas_destroy(LuxComposerCanvasSlot* slot) { delete slot; }

// --- Unified Composer (jvs / emo) ---
void lux_composer_set_text(LuxComposerCanvasSlot* slot, const char* text) {
    if (!slot) return;
    slot->draft = text ? text : "";
}

bool lux_composer_paste_text(LuxComposerCanvasSlot* slot, const char* text) {
    if (!slot || !text) return false;
    const std::string s(text);
    const bool collapse = (s.size() > Metrics::kLongPasteCharThreshold) ||
                          (count_lines(s) > Metrics::kLongPasteLineThreshold);
    if (collapse) {
        slot->chips.push_back(ComposerChip{"Text snippet", false, true, 0});
        return true; // Collapsed into chip
    }
    slot->draft += s;
    return false;
}

void lux_composer_drop_file(LuxComposerCanvasSlot* slot, const char* name, bool is_image) {
    if (!slot || !name) return;
    ComposerChip chip{};
    chip.label = name;
    chip.is_image = is_image;
    if (is_image) {
        slot->image_counter += 1;
        chip.badge_index = slot->image_counter;
    }
    slot->chips.push_back(std::move(chip));
}

size_t lux_composer_chip_count(const LuxComposerCanvasSlot* slot) {
    return slot ? slot->chips.size() : 0;
}

size_t lux_composer_thumbnail_count(const LuxComposerCanvasSlot* slot) {
    if (!slot) return 0;
    size_t n = 0;
    for (const auto& c : slot->chips) {
        if (c.is_image) ++n;
    }
    return n;
}

bool lux_composer_submit(LuxComposerCanvasSlot* slot, bool has_model) {
    if (!slot || (slot->draft.empty() && slot->chips.empty())) return false;
    if (!has_model) {
        // Non-destructive missing-model floating card: preserve draft and attachments
        slot->show_missing_model_card = true;
        return false;
    }
    slot->show_missing_model_card = false;
    if (slot->ai_running) {
        slot->queued_messages.push_back(slot->draft);
    } else {
        slot->sent_history.push_back(slot->draft);
    }
    slot->draft.clear();
    slot->chips.clear();
    slot->image_counter = 0;
    return true;
}

bool lux_composer_missing_model_card(const LuxComposerCanvasSlot* slot) {
    return slot ? slot->show_missing_model_card : false;
}

bool lux_composer_recall_previous(LuxComposerCanvasSlot* slot) {
    if (!slot || !slot->draft.empty() || slot->sent_history.empty()) return false;
    slot->draft = slot->sent_history.back();
    return true;
}

void lux_composer_set_running(LuxComposerCanvasSlot* slot, bool running) {
    if (slot) slot->ai_running = running;
}

size_t lux_composer_queued_count(const LuxComposerCanvasSlot* slot) {
    return slot ? slot->queued_messages.size() : 0;
}

// --- 2D Topology Canvas (flx / mgo) ---
void lux_topo_add_node(LuxComposerCanvasSlot* slot, uint32_t id, const char* label,
                       float x, float y, bool active) {
    if (!slot) return;
    slot->nodes.push_back(TopoNode{id, label ? label : "", x, y, active});
}

void lux_topo_add_edge(LuxComposerCanvasSlot* slot, uint32_t from_id, uint32_t to_id, uint8_t style_kind) {
    if (!slot) return;
    slot->edges.push_back(TopoEdge{from_id, to_id, style_kind});
}

void lux_topo_pan_zoom(LuxComposerCanvasSlot* slot, float dx, float dy, float zoom) {
    if (!slot) return;
    slot->pan_x += dx;
    slot->pan_y += dy;
    slot->zoom = std::clamp(zoom, Metrics::kTopoZoomMin, Metrics::kTopoZoomMax);
}

void lux_topo_reset_zoom(LuxComposerCanvasSlot* slot) {
    if (!slot) return;
    slot->pan_x = 0.0f;
    slot->pan_y = 0.0f;
    slot->zoom = Metrics::kTopoZoomDefault;
}

float lux_topo_zoom(const LuxComposerCanvasSlot* slot) {
    return slot ? slot->zoom : Metrics::kTopoZoomDefault;
}

// --- Sparkline / Leaderboard / Read-Only Markdown (neo) ---
void lux_neo_set_sparkline(LuxComposerCanvasSlot* slot, const float* values, size_t count) {
    if (!slot) return;
    slot->sparkline.clear();
    if (values && count > 0) {
        slot->sparkline.assign(values, values + count);
    }
}

void lux_neo_add_rank_row(LuxComposerCanvasSlot* slot, const char* name, float score_pct) {
    if (!slot || !name) return;
    slot->leaderboard.push_back(RankRow{name, std::clamp(score_pct, 0.0f, 100.0f)});
}

void lux_neo_set_markdown(LuxComposerCanvasSlot* slot, const char* markdown) {
    if (!slot) return;
    slot->md_blocks = parse_readonly_markdown(markdown ? markdown : "");
}

size_t lux_neo_markdown_block_count(const LuxComposerCanvasSlot* slot) {
    return slot ? slot->md_blocks.size() : 0;
}

// --- Direct2D Builder (view_mode: 0 = Composer, 1 = Topology, 2 = Neo Analytics/MD) ---
LuxCmdList* lux_composer_canvas_build_d2d(const LuxComposerCanvasSlot* slot,
                                          uint8_t view_mode, float w, float h) {
    CommandBuilder b;
    if (!slot || w <= 0.0f || h <= 0.0f) return wrap_commands(b);
    const Palette p = LuxTokens::palette(slot->is_dark);
    const float bw = LuxTokens::hairline(slot->dpi_scale);

    b.fill_rect(0.0f, 0.0f, w, h, p.bg_canvas, "slot.canvas.bg");

    if (view_mode == 0) {
        const float pad = Metrics::kSpace4;
        const float box_w = std::max(0.0f, w - pad * 2.0f);
        const float box_h = std::min(Metrics::kComposerMaxHeight,
                                     std::max(Metrics::kRowMinHeight * 2.0f, h - pad * 2.0f));
        const float box_y = std::max(pad, h - box_h - pad);

        if (slot->show_missing_model_card) {
            b.draw_card(pad, std::max(pad, box_y - Metrics::kOpLogRowHeight - Metrics::kSpace2),
                        box_w, Metrics::kOpLogRowHeight, slot->is_dark, slot->dpi_scale,
                        "composer.missing_model_card");
        }
        b.draw_card(pad, box_y, box_w, box_h, slot->is_dark, slot->dpi_scale, "composer.box");

        // Top thumbnails for dropped images
        float tx = pad + Metrics::kSpace3;
        for (const auto& c : slot->chips) {
            if (!c.is_image) continue;
            b.fill_rounded(tx, box_y + Metrics::kSpace2, Metrics::kThumbSize, Metrics::kThumbSize,
                           Metrics::kRadiusSm, p.bg_card_2, "composer.image_thumb");
            tx += Metrics::kThumbSize + Metrics::kSpace2;
        }
        // Bottom action button: Send (monochrome) or Stop (when ai_running)
        const float btn_d = Metrics::kToolbarControlHeight;
        b.circle(pad + box_w - Metrics::kSpace4 - btn_d * 0.5f, box_y + box_h - Metrics::kSpace4 - btn_d * 0.5f,
                 btn_d * 0.5f, 0.0f, p.pill_active,
                 slot->ai_running ? "composer.stop_btn" : "composer.send_btn");
    } else if (view_mode == 1) {
        auto find_node = [&](uint32_t id) -> const TopoNode* {
            for (const auto& n : slot->nodes) {
                if (n.id == id) return &n;
            }
            return nullptr;
        };
        for (const auto& e : slot->edges) {
            const TopoNode* a = find_node(e.from_id);
            const TopoNode* c = find_node(e.to_id);
            if (!a || !c) continue;
            const float sw = (e.style_kind == 0)
                                 ? Metrics::kTopoEdgeSolid
                                 : (e.style_kind == 1 ? Metrics::kTopoEdgeDashed : Metrics::kTopoEdgeInactive);
            const bool dashed = (e.style_kind == 1);
            b.line(a->x * slot->zoom + slot->pan_x, a->y * slot->zoom + slot->pan_y,
                   c->x * slot->zoom + slot->pan_x, c->y * slot->zoom + slot->pan_y,
                   sw, e.style_kind == 2 ? p.border : p.text_secondary, dashed, "topo.edge");
        }
        for (const auto& n : slot->nodes) {
            const float nx = n.x * slot->zoom + slot->pan_x;
            const float ny = n.y * slot->zoom + slot->pan_y;
            b.draw_card(nx, ny, Metrics::kTopoNodeWidth * slot->zoom, Metrics::kNavItemHeight * slot->zoom,
                        slot->is_dark, slot->dpi_scale, "topo.node");
            if (n.active) {
                b.circle(nx + Metrics::kSpace3, ny + Metrics::kSpace3,
                         Metrics::kStatusDotSize * 0.5f, 0.0f, p.status_success, "topo.node.dot");
            }
        }
    } else {
        const float pad = Metrics::kSpace4;
        const float cw = std::max(0.0f, w - pad * 2.0f);
        float y = pad;

        if (slot->sparkline.size() >= 2) {
            const auto [mn_it, mx_it] = std::minmax_element(slot->sparkline.begin(), slot->sparkline.end());
            const float span = std::max(0.001f, *mx_it - *mn_it);
            const float step_x = cw / static_cast<float>(slot->sparkline.size() - 1);
            const float chart_h = Metrics::kNeoSparklineHeight;
            for (size_t i = 1; i < slot->sparkline.size(); ++i) {
                const float y0 = y + chart_h - ((slot->sparkline[i - 1] - *mn_it) / span) * chart_h;
                const float y1 = y + chart_h - ((slot->sparkline[i] - *mn_it) / span) * chart_h;
                b.line(pad + static_cast<float>(i - 1) * step_x, y0,
                       pad + static_cast<float>(i) * step_x, y1,
                       Metrics::kIconStrokeWidth, p.text_secondary, false, "neo.sparkline.seg");
            }
            y += chart_h + Metrics::kSpace4;
        }
        for (const auto& row : slot->leaderboard) {
            b.draw_text(pad, y, cw * 0.6f, Metrics::kBtnXsHeight, row.name,
                        Typography::kBody, p.text_primary, false, false, "neo.rank.name");
            b.fill_rounded(pad, y + Metrics::kBtnXsHeight, cw * (row.score_pct / 100.0f),
                           Metrics::kProgressBarHeight, bw, p.text_secondary, "neo.rank.bar");
            y += Metrics::kBtnMdHeight;
        }
        for (const auto& blk : slot->md_blocks) {
            if (blk.kind == MdBlockKind::Rule) {
                b.line(pad, y + Metrics::kSpace2, pad + cw, y + Metrics::kSpace2, bw, p.border, false, "neo.md.rule");
                y += Metrics::kSpace4;
            } else {
                const float fs = (blk.kind == MdBlockKind::Heading) ? Typography::kSectionTitle : Typography::kBody;
                b.draw_text(pad, y, cw, Metrics::kBtnXsHeight, blk.text, fs,
                            blk.kind == MdBlockKind::Code ? p.text_secondary : p.text_primary,
                            blk.kind == MdBlockKind::Heading, false, "neo.md.block");
                y += Metrics::kBtnMdHeight;
            }
        }
    }
    return wrap_commands(b);
}
