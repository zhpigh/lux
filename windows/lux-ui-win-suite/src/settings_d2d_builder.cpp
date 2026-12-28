// SPDX-License-Identifier: MIT OR Apache-2.0
#include "lux_d2d_commands.hpp"
#include "lux_tokens.hpp"
#include "lux_win_suite.h"
#include "settings_internal.hpp"

#include <algorithm>
#include <array>

using namespace lux::tokens;
using namespace lux::d2d;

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

LuxCmdList* lux_settings_build_d2d(const LuxSettingsSuite* suite, float width, float height) {
    CommandBuilder b;
    if (!suite || width <= 0.0f || height <= 0.0f) return wrap_commands(b);
    const Palette p = LuxTokens::palette(suite->is_dark);
    const float bw = LuxTokens::hairline(suite->dpi_scale);
    const float sb_w = suite->sidebar_width;
    const float sb_x = suite->is_rtl ? (width - sb_w) : 0.0f;
    const float main_x = suite->is_rtl ? 0.0f : sb_w;
    const float main_w = std::max(0.0f, width - sb_w);
    const float seam_x = suite->is_rtl ? (width - sb_w) : sb_w;

    // L0 Win11 Mica transparent sidebar + L1 100% opaque full-bleed right canvas
    b.fill_rect(sb_x, 0.0f, sb_w, height, p.bg_sidebar_mica_transparent, "settings.sidebar.mica");
    b.fill_rect(main_x, 0.0f, main_w, height, p.bg_canvas, "settings.main.canvas");
    b.line(seam_x, 0.0f, seam_x, height, bw, p.border, false, "settings.sidebar.divider");
    b.fill_rect(seam_x - Metrics::kResizerHalfOverlap, 0.0f, Metrics::kResizerHotzoneWidth, height,
                suite->resizer_dragging ? p.resizer_active
                                        : (suite->resizer_hovered ? p.resizer_hover : p.resizer_idle),
                "settings.sidebar.resizer");

    // 7 universal sidebar entries (36px height, zero footer duplication)
    constexpr std::array<LuxSettingsPageId, 7> kPages = {
        LUX_PAGE_GENERAL, LUX_PAGE_AI_MODELS, LUX_PAGE_MCP_CLI, LUX_PAGE_PERMISSIONS,
        LUX_PAGE_OPLOG, LUX_PAGE_ADVANCED, LUX_PAGE_ABOUT};
    for (size_t i = 0; i < kPages.size(); ++i) {
        const float ny = Metrics::kSpace6 + static_cast<float>(i) * (Metrics::kNavItemHeight + Metrics::kSpace1);
        const bool sel = (kPages[i] == suite->active_page);
        if (sel) {
            b.fill_rounded(sb_x + Metrics::kSpace2, ny, sb_w - Metrics::kSpace4, Metrics::kNavItemHeight,
                           Metrics::kRadiusSeg, p.nav_active, "settings.nav.active");
        }
        b.draw_text(sb_x + Metrics::kSpace4, ny, sb_w - Metrics::kSpace6, Metrics::kNavItemHeight,
                    lux::settings::page_title(kPages[i]), Typography::kNavLabel,
                    sel ? p.text_primary : p.text_secondary, sel, false, "settings.nav.label");
    }

    const float pad = Metrics::kSpace6;
    const float cx = main_x + pad;
    const float cw = std::max(0.0f, main_w - pad * 2.0f);
    b.draw_text(cx, pad, cw, Metrics::kBtnMdHeight, lux::settings::page_title(suite->active_page),
                Typography::kPageTitle, p.text_primary, true, false, "settings.header.title");

    const float body_y = pad + Metrics::kBtnMdHeight + Metrics::kSpace4;
    if (suite->active_page == LUX_PAGE_AI_MODELS) {
        b.draw_card(cx, body_y, cw, Metrics::kRowMinHeight * 2.0f, suite->is_dark, suite->dpi_scale, "ai.card");
        for (size_t i = 0; i < suite->accounts.size(); ++i) {
            const auto& acc = suite->accounts[i];
            const float ay = body_y + Metrics::kRowMinHeight * 2.0f + Metrics::kSpace3 +
                             static_cast<float>(i) * Metrics::kRowMinHeight;
            const ColorRgba qc = LuxTokens::quota_color(acc.quota_pct, acc.rate_limited, suite->is_dark);
            b.draw_card(cx, ay, cw, Metrics::kRowMinHeight - Metrics::kSpace1, suite->is_dark,
                        suite->dpi_scale, "ai.account");
            b.fill_rounded(cx + Metrics::kSpace4, ay + Metrics::kBtnMdHeight,
                           (cw - Metrics::kSpace6 * 2.0f) * (static_cast<float>(acc.quota_pct) / 100.0f),
                           Metrics::kProgressBarHeight, bw, qc, "ai.account.quota_bar");
        }
    } else if (suite->active_page == LUX_PAGE_MCP_CLI) {
        b.fill_rounded(cx, body_y, cw * 0.5f, Metrics::kSegHeight, Metrics::kRadiusSeg, p.bg_track, "mcp.seg");
        b.stroke_rounded(cx, body_y, cw * 0.5f, Metrics::kSegHeight, Metrics::kRadiusSeg, bw, p.seg_border, "mcp.seg.border");
        if (suite->mcp_tab == LUX_MCP_TAB_PERMISSIONS) {
            const float card_w = (cw - Metrics::kSpace2 * 3.0f) / 4.0f;
            const float gy = body_y + Metrics::kSegHeight + Metrics::kSpace4;
            for (int lv = 0; lv < 4; ++lv) {
                const float gx = cx + static_cast<float>(lv) * (card_w + Metrics::kSpace2);
                b.draw_card(gx, gy, card_w, Metrics::kRowMinHeight + Metrics::kSpace4, suite->is_dark,
                            suite->dpi_scale, "mcp.perm_card");
            }
        }
    } else if (suite->active_page == LUX_PAGE_PERMISSIONS) {
        for (size_t i = 0; i < suite->permissions.size(); ++i) {
            const float py = body_y + static_cast<float>(i) * (Metrics::kRowMinHeight + Metrics::kSpace2);
            b.draw_card(cx, py, cw, Metrics::kRowMinHeight, suite->is_dark, suite->dpi_scale, "perm.row");
            b.circle(cx + Metrics::kSpace4, py + Metrics::kRowMinHeight * 0.5f,
                     Metrics::kStatusDotSize * 0.5f, 0.0f,
                     suite->permissions[i].granted ? p.status_success : p.status_warning, "perm.row.dot");
        }
    } else if (suite->active_page == LUX_PAGE_OPLOG) {
        for (size_t i = 0; i < suite->oplog.size(); ++i) {
            const float oy = body_y + static_cast<float>(i) * (Metrics::kOpLogRowHeight + Metrics::kSpace1);
            b.draw_card(cx, oy, cw, Metrics::kOpLogRowHeight, suite->is_dark, suite->dpi_scale, "oplog.row");
            b.draw_text(cx + Metrics::kSpace4, oy + Metrics::kSpace2, cw - Metrics::kSpace6,
                        Metrics::kBtnXsHeight, suite->oplog[i].timestamp, Typography::kCaption,
                        p.text_muted, false, true, "oplog.row.ts");
        }
    } else {
        b.draw_card(cx, body_y, cw, Metrics::kRowMinHeight * 3.0f, suite->is_dark, suite->dpi_scale, "settings.page.card");
    }
    return wrap_commands(b);
}
