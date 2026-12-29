// SPDX-License-Identifier: MIT OR Apache-2.0
// Settings Pages 2 & 3: AI & Models and MCP & CLI.

#include "lux_render_bridge.hpp"
#include "settings_internal.hpp"

#include <algorithm>
#include <array>
#include <string>

namespace lux::suite::detail {

namespace {

using namespace lux::settings;
namespace icons = lux::tokens::icons;

void emit_row_text(lux::RenderList& out, const lux::Palette& pal, float x, float y, float w,
                   const std::string& title, const std::string& subtitle, lux::Direction dir) {
    lux::RenderCmd t{};
    t.kind = lux::CmdKind::Text;
    t.rect = {x, y + 6.0f, w, 20.0f};
    t.text = title;
    t.font_size = 13.5f;
    t.font_weight = lux::FontWeight::Medium;
    t.fill = pal.text_primary;
    t.direction = dir;
    t.direction_override = true;
    out.push_cmd(std::move(t));

    lux::RenderCmd s{};
    s.kind = lux::CmdKind::Text;
    s.rect = {x, y + 26.0f, w, 18.0f};
    s.text = subtitle;
    s.font_size = 11.5f;
    s.fill = pal.text_muted;
    s.direction = dir;
    s.direction_override = true;
    out.push_cmd(std::move(s));
}

void emit_line(lux::RenderList& out, const lux::Palette& pal, float x, float y, float w, float dpi) {
    lux::RenderCmd d{};
    d.kind = lux::CmdKind::Line;
    d.rect = {x, y, w, 0.0f};
    d.border = {lux::tokens::metrics::hairline_px(dpi), pal.border};
    out.push_cmd(std::move(d));
}

const lux::tokens::VectorIcon* provider_icon(std::string_view p) noexcept {
    if (p == "claude" || p == "anthropic") return &icons::kThirdPartyClaude;
    if (p == "gemini") return &icons::kThirdPartyGemini;
    if (p == "deepseek") return &icons::kThirdPartyDeepseek;
    if (p == "qwen") return &icons::kThirdPartyQwen;
    if (p == "ollama") return &icons::kThirdPartyOllama;
    return &icons::kThirdPartyOpenai;
}

} // namespace

void emit_ai_models_page(const LuxSettingsSuite* suite, lux::RenderList& out, const lux::Palette& pal,
                         float cx, float y, float cw, float dpi, lux::Direction dir) {
    const float pad = 16.0f;
    lux::LuxCard{{cx, y, cw, 56.0f}, lux::tokens::metrics::kCardRadius, false, false}.emit(out, pal, dpi);

    const float sw_w = lux::tokens::metrics::kSwitchStdW;
    const float sw_x = (dir == lux::Direction::Rtl) ? (cx + pad) : (cx + cw - pad - sw_w);
    const float tx = (dir == lux::Direction::Rtl) ? (cx + pad + sw_w + 150.0f) : (cx + pad);
    emit_row_text(out, pal, tx, y + 1.0f, std::max(0.0f, cw - 230.0f),
                  tr_str(suite->lang_code, "aiAssistant"), tr_str(suite->lang_code, "aiAssistantDesc"), dir);

    const float ring_x = (dir == lux::Direction::Rtl) ? (sw_x + sw_w + 22.0f) : (sw_x - 130.0f);
    lux::LuxQuotaRing{ring_x, y + 28.0f, 11.0f, 2.2f, 74, false, false}.emit(out, pal);
    lux::LuxBadge{{ring_x + 18.0f, y + 17.0f, 96.0f, 22.0f},
                  lux::LuxLocaleEnv::bidi_isolate_ltr(suite->selected_model), lux::StatusTone::Neutral, true}
        .emit(out, pal, dpi);
    lux::LuxSwitch{kHitAiMasterSwitch, sw_x, y + 18.0f, suite->ai_enabled, lux::SwitchSize::Standard,
                   lux::InteractionState::Default, dir, lux::SwitchTone::Monochrome}.emit(out, pal, dpi);

    float cur_y = y + 68.0f;
    lux::LuxSegmentedControl mode_seg{};
    mode_seg.bounds = {cx, cur_y, std::min(240.0f, cw * 0.45f), lux::tokens::metrics::kSegHeight};
    mode_seg.labels = {tr_str(suite->lang_code, "aiLocalTools"), tr_str(suite->lang_code, "aiCloudModels")};
    mode_seg.active_index = suite->ai_cloud_tab ? 1U : 0U;
    mode_seg.direction = dir;
    mode_seg.base_id = kHitAiTabSegBase;
    mode_seg.emit(out, pal, dpi);

    cur_y += 40.0f;
    lux::LuxCard{{cx, cur_y, cw, 118.0f}, lux::tokens::metrics::kCardRadius, false, false}.emit(out, pal, dpi);
    emit_row_text(out, pal, (dir == lux::Direction::Rtl) ? (cx + pad + sw_w + 12.0f) : (cx + pad),
                  cur_y, std::max(0.0f, cw - pad * 2.0f - sw_w - 12.0f),
                  tr_str(suite->lang_code, "aiAutoFailover"), tr_str(suite->lang_code, "aiAutoFailoverDesc"), dir);
    lux::LuxSwitch{kHitAiFailoverSwitch, sw_x, cur_y + 17.0f, suite->ai_auto_fallback, lux::SwitchSize::Standard,
                   lux::InteractionState::Default, dir, lux::SwitchTone::Monochrome}.emit(out, pal, dpi);

    emit_line(out, pal, cx + pad, cur_y + 54.0f, cw - pad * 2.0f, dpi);
    lux::RenderCmd eff_lbl{};
    eff_lbl.kind = lux::CmdKind::Text;
    eff_lbl.rect = {cx + pad, cur_y + 62.0f, 140.0f, 20.0f};
    eff_lbl.text = tr_str(suite->lang_code, "aiThinkingEffort");
    eff_lbl.font_size = 12.5f;
    eff_lbl.font_weight = lux::FontWeight::Medium;
    eff_lbl.fill = pal.text_primary;
    eff_lbl.direction = dir;
    eff_lbl.direction_override = true;
    out.push_cmd(std::move(eff_lbl));

    lux::LuxSlider{kHitAiEffortSlider, {cx + pad + 140.0f, cur_y + 66.0f, std::max(160.0f, cw - pad * 2.0f - 140.0f), 34.0f},
                   {tr_str(suite->lang_code, "aiThinkingLow"), tr_str(suite->lang_code, "aiThinkingMedium"),
                    tr_str(suite->lang_code, "aiThinkingHigh"), tr_str(suite->lang_code, "aiThinkingXhigh")},
                   static_cast<size_t>(suite->thinking_effort), dir}.emit(out, pal, dpi);

    cur_y += 130.0f;
    std::vector<AiAccount> rows = suite->accounts;
    if (rows.empty()) {
        rows = {{"openai", "OpenAI · Codex", 78, false, true},
                {"claude", "Anthropic · Claude", 24, false, true},
                {"gemini", "Google · Gemini", 8, true, true}};
    }
    for (size_t i = 0; i < rows.size(); ++i) {
        const auto& acc = rows[i];
        const float ry = cur_y + static_cast<float>(i) * 58.0f;
        lux::LuxCard{{cx, ry, cw, 50.0f}, lux::tokens::metrics::kCardRadius, false, false}.emit(out, pal, dpi);
        lux::RenderCmd logo{};
        logo.kind = lux::CmdKind::SvgIcon;
        logo.icon = provider_icon(acc.provider);
        logo.rect = {(dir == lux::Direction::Rtl) ? (cx + cw - pad - 18.0f) : (cx + pad), ry + 11.0f, 18.0f, 18.0f};
        logo.fill = pal.text_primary;
        out.push_cmd(std::move(logo));

        lux::RenderCmd name{};
        name.kind = lux::CmdKind::Text;
        name.rect = {(dir == lux::Direction::Rtl) ? (cx + pad + 60.0f) : (cx + pad + 28.0f), ry + 8.0f, std::max(0.0f, cw - 160.0f), 20.0f};
        name.text = acc.label;
        name.font_size = 13.0f;
        name.font_weight = lux::FontWeight::Medium;
        name.fill = pal.text_primary;
        name.direction = dir;
        name.direction_override = true;
        out.push_cmd(std::move(name));

        const lux::StatusTone qtone = (acc.rate_limited || acc.quota_pct <= 10)
                                          ? lux::StatusTone::Danger
                                          : (acc.quota_pct <= 30 ? lux::StatusTone::Warning : lux::StatusTone::Neutral);
        lux::LuxProgressBar{{cx + pad, ry + 36.0f, std::max(80.0f, cw - pad * 2.0f - 54.0f), lux::tokens::metrics::kProgressBarHeight},
                            static_cast<float>(acc.quota_pct) / 100.0f, qtone, dir}.emit(out, pal);
        lux::LuxSwitch{kHitAiAccountSwitchBase + static_cast<uint32_t>(i), sw_x, ry + 15.0f, acc.enabled,
                       lux::SwitchSize::Compact, lux::InteractionState::Default, dir, lux::SwitchTone::Monochrome}.emit(out, pal, dpi);
    }
}

void emit_mcp_cli_page(const LuxSettingsSuite* suite, lux::RenderList& out, const lux::Palette& pal,
                       float cx, float y, float cw, float dpi, lux::Direction dir) {
    lux::LuxSegmentedControl tabs{};
    tabs.bounds = {cx, y, std::min(300.0f, cw), lux::tokens::metrics::kSegHeight};
    tabs.labels = {tr_str(suite->lang_code, "tabMcp"), tr_str(suite->lang_code, "tabCli"), tr_str(suite->lang_code, "tabPermissions")};
    tabs.active_index = static_cast<size_t>(suite->mcp_tab);
    tabs.direction = dir;
    tabs.base_id = kHitMcpTabSegBase;
    tabs.emit(out, pal, dpi);

    const float gy = y + 42.0f;
    const float pad = 16.0f;
    if (suite->mcp_tab == LUX_MCP_TAB_MCP) {
        lux::LuxCard{{cx, gy, cw, 108.0f}, lux::tokens::metrics::kCardRadius, false, false}.emit(out, pal, dpi);
        const float sw_x = (dir == lux::Direction::Rtl) ? (cx + pad) : (cx + cw - pad - lux::tokens::metrics::kSwitchStdW);
        const float tx = (dir == lux::Direction::Rtl) ? (cx + pad + 48.0f) : (cx + pad);
        const float tw = std::max(0.0f, cw - pad * 2.0f - 48.0f);
        emit_row_text(out, pal, tx, gy, tw, "STDIO", tr_str(suite->lang_code, "tabMcp"), dir);
        lux::LuxSwitch{kHitMcpStdioSwitch, sw_x, gy + 17.0f, suite->mcp_stdio_enabled, lux::SwitchSize::Standard,
                       lux::InteractionState::Default, dir, lux::SwitchTone::Monochrome}.emit(out, pal, dpi);
        emit_line(out, pal, cx + pad, gy + 54.0f, cw - pad * 2.0f, dpi);
        emit_row_text(out, pal, tx, gy + 54.0f, tw, "HTTP · 127.0.0.1", tr_str(suite->lang_code, "tabMcp"), dir);
        lux::LuxSwitch{kHitMcpHttpSwitch, sw_x, gy + 71.0f, suite->mcp_http_enabled, lux::SwitchSize::Standard,
                       lux::InteractionState::Default, dir, lux::SwitchTone::Monochrome}.emit(out, pal, dpi);

        lux::LuxListCard{{cx, gy + 122.0f, cw, 0.0f},
                         {{8340U, "Claude", "MCP", tr_str(suite->lang_code, "tvConnected"), &icons::kThirdPartyClaude, lux::StatusTone::Success, false},
                          {8341U, "Cursor", "MCP", tr_str(suite->lang_code, "apply"), &icons::kThirdPartyCursor, lux::StatusTone::Neutral, false},
                          {8342U, "VS Code", "MCP", tr_str(suite->lang_code, "apply"), &icons::kThirdPartyVscode, lux::StatusTone::Neutral, false}},
                         46.0f, dir}.emit(out, pal, dpi);
    } else if (suite->mcp_tab == LUX_MCP_TAB_CLI) {
        lux::LuxListCard{{cx, gy, cw, 0.0f},
                         {{8350U, "lux-cli", lux::LuxLocaleEnv::bidi_isolate_ltr("v2.0.0"), tr_str(suite->lang_code, "copy"), &icons::kUiTerminal, lux::StatusTone::Success, false},
                          {8351U, "Windsurf", "CLI", tr_str(suite->lang_code, "apply"), &icons::kThirdPartyWindsurf, lux::StatusTone::Neutral, false}},
                         50.0f, dir}.emit(out, pal, dpi);
    } else {
        const std::array<std::string_view, 4> kTitles{"permDenyAll", "permReadOnly", "permAskApproval", "permFullAccess"};
        const std::array<std::string_view, 4> kDescs{"permDenyAllDesc", "permReadOnlyDesc", "permAskApprovalDesc", "permFullAccessDesc"};
        const float card_w = std::max(72.0f, (cw - 24.0f) / 4.0f);
        for (size_t i = 0; i < 4; ++i) {
            const size_t vi = (dir == lux::Direction::Rtl) ? (3 - i) : i;
            const float gx = cx + static_cast<float>(vi) * (card_w + 8.0f);
            lux::LuxCard{{gx, gy, card_w, 72.0f}, lux::tokens::metrics::kCardRadius, false, static_cast<size_t>(suite->global_perm) == i}
                .emit(out, pal, dpi);
            emit_row_text(out, pal, gx + 10.0f, gy + 6.0f, std::max(0.0f, card_w - 20.0f),
                          tr_str(suite->lang_code, kTitles[i]), tr_str(suite->lang_code, kDescs[i]), dir);
            out.push_hit({lux::HitTargetKind::Button, kHitMcpPermCardBase + static_cast<uint32_t>(i),
                          {gx, gy, card_w, 72.0f}, lux::CursorKind::Pointer});
        }

        lux::LuxTable tbl{};
        tbl.bounds = {cx, gy + 86.0f, cw, 0.0f};
        tbl.direction = dir;
        tbl.columns = {{tr_str(suite->lang_code, "tabMcp"), 1.6f, lux::TextAlign::Start, false},
                       {tr_str(suite->lang_code, "tabPermissions"), 1.2f, lux::TextAlign::Start, false},
                       {tr_str(suite->lang_code, "settingsGeneral"), 1.0f, lux::TextAlign::Start, false},
                       {tr_str(suite->lang_code, "more"), 0.8f, lux::TextAlign::End, false}};
        const std::string follow = tr_str(suite->lang_code, "permFollowGlobal");
        tbl.rows = {
            {8360U, {"workspace", follow, tr_str(suite->lang_code, "permGranted"), tr_str(suite->lang_code, "apply")}, &icons::kUiFolder, lux::StatusTone::Success, false},
            {8361U, {"clipboard", follow, tr_str(suite->lang_code, "permGranted"), tr_str(suite->lang_code, "apply")}, &icons::kUiCopy, lux::StatusTone::Info, false},
            {8362U, {"vault", tr_str(suite->lang_code, "permDenyAll"), tr_str(suite->lang_code, "permNotGranted"), tr_str(suite->lang_code, "apply")}, &icons::kUiLock, lux::StatusTone::Warning, false},
        };
        tbl.emit(out, pal, dpi);
    }
}

} // namespace lux::suite::detail
