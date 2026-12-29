// SPDX-License-Identifier: MIT OR Apache-2.0
// Settings Pages 4..7: System Permissions, Operation Log, Advanced, About.

#include "lux_render_bridge.hpp"
#include "settings_internal.hpp"

#include <algorithm>
#include <string>

namespace lux::suite::detail {

namespace {

using namespace lux::settings;
namespace icons = lux::tokens::icons;

const lux::tokens::VectorIcon* permission_icon(std::string_view id) noexcept {
    if (id == "mic") return &icons::kUiMic;
    if (id == "cam") return &icons::kUiCamera;
    if (id == "notify") return &icons::kUiBell;
    return &icons::kUiKeyboard;
}

void emit_permissions_page(
    const LuxSettingsSuite* suite,
    lux::RenderList& out,
    const lux::Palette& pal,
    float cx,
    float y,
    float cw,
    float dpi,
    lux::Direction dir) {
    const float pad = 16.0f;
    for (size_t i = 0; i < suite->permissions.size(); ++i) {
        const auto& perm = suite->permissions[i];
        const float ry = y + static_cast<float>(i) * 62.0f;
        lux::LuxCard card{{cx, ry, cw, 54.0f}, lux::tokens::metrics::kCardRadius, false, false};
        card.emit(out, pal, dpi);

        const float ix = (dir == lux::Direction::Rtl) ? (cx + cw - pad - 18.0f) : (cx + pad);
        lux::RenderCmd ic{};
        ic.kind = lux::CmdKind::SvgIcon;
        ic.icon = permission_icon(perm.id);
        ic.rect = {ix, ry + 18.0f, 18.0f, 18.0f};
        ic.fill = pal.text_primary;
        out.push_cmd(std::move(ic));

        const float btn_w = 138.0f;
        const float badge_w = 82.0f;
        const float btn_x = (dir == lux::Direction::Rtl) ? (cx + pad) : (cx + cw - pad - btn_w);
        const float badge_x = (dir == lux::Direction::Rtl) ? (btn_x + btn_w + 8.0f) : (btn_x - badge_w - 10.0f);
        const float dot_x = (dir == lux::Direction::Rtl) ? (badge_x + badge_w + 10.0f) : (badge_x - 10.0f);

        const float tx = (dir == lux::Direction::Rtl) ? (dot_x + 14.0f) : (cx + pad + 28.0f);
        const float tw = std::max(0.0f, cw - pad * 2.0f - btn_w - badge_w - 64.0f);

        lux::RenderCmd t{};
        t.kind = lux::CmdKind::Text;
        t.rect = {tx, ry + 6.0f, tw, 20.0f};
        t.text = perm.title;
        t.font_size = 13.5f;
        t.font_weight = lux::FontWeight::Medium;
        t.fill = pal.text_primary;
        t.direction = dir;
        t.direction_override = true;
        out.push_cmd(std::move(t));

        lux::RenderCmd s{};
        s.kind = lux::CmdKind::Text;
        s.rect = {tx, ry + 26.0f, tw, 18.0f};
        s.text = perm.purpose;
        s.font_size = 11.5f;
        s.fill = pal.text_muted;
        s.direction = dir;
        s.direction_override = true;
        out.push_cmd(std::move(s));

        lux::LuxStatusDot dot{dot_x, ry + 27.0f,
                              perm.granted ? lux::StatusTone::Success : lux::StatusTone::Warning, false};
        dot.emit(out, pal);

        lux::LuxBadge st_badge{{badge_x, ry + 16.0f, badge_w, 22.0f},
                               tr_str(suite->lang_code, perm.granted ? "permGranted" : "permNotGranted"),
                               perm.granted ? lux::StatusTone::Success : lux::StatusTone::Warning, false};
        st_badge.emit(out, pal, dpi);

        lux::LuxButton open_btn{};
        open_btn.id = kHitPermOpenBtnBase + static_cast<uint32_t>(i);
        open_btn.bounds = {btn_x, ry + 13.0f, btn_w, lux::tokens::metrics::kBtnSmHeight};
        open_btn.label = tr_str(suite->lang_code, "permOpenSystemSettings");
        open_btn.icon = &icons::kUiExternalLink;
        open_btn.variant = lux::ButtonVariant::Secondary;
        open_btn.size = lux::ButtonSize::Sm;
        open_btn.direction = dir;
        open_btn.emit(out, pal, dpi);
    }
}

void emit_oplog_page(
    const LuxSettingsSuite* suite,
    lux::RenderList& out,
    const lux::Palette& pal,
    float cx,
    float y,
    float cw,
    float dpi,
    lux::Direction dir) {
    lux::LuxFilterBar bar{};
    bar.base_id = kHitOpLogFilterBase;
    bar.bounds = {cx, y, cw, 32.0f};
    bar.chips = {tr_str(suite->lang_code, "opLogAll"),
                 tr_str(suite->lang_code, "opLogHuman"),
                 tr_str(suite->lang_code, "opLogAi"),
                 tr_str(suite->lang_code, "opLogHighRisk"),
                 tr_str(suite->lang_code, "opLogFailed")};
    bar.active_chip = static_cast<size_t>(suite->oplog_filter);
    bar.show_search = true;
    bar.search_input_id = kHitOpLogSearch;
    bar.search_value = suite->oplog_query;
    bar.search_placeholder = tr_str(suite->lang_code, "search");
    bar.search_focused = suite->oplog_search_focused;
    bar.direction = dir;
    bar.emit(out, pal, dpi);

    // Export / Clear action toolbar
    const float act_y = y + 42.0f;
    lux::LuxButton exp_btn{};
    exp_btn.id = kHitOpLogExport;
    exp_btn.bounds = {cx, act_y, 118.0f, lux::tokens::metrics::kBtnSmHeight};
    exp_btn.label = tr_str(suite->lang_code, "opLogExport");
    exp_btn.icon = &icons::kUiExport;
    exp_btn.variant = lux::ButtonVariant::Secondary;
    exp_btn.size = lux::ButtonSize::Sm;
    exp_btn.direction = dir;
    exp_btn.emit(out, pal, dpi);

    lux::LuxButton clr_btn{};
    clr_btn.id = kHitOpLogClear;
    clr_btn.bounds = {cx + 126.0f, act_y, 112.0f, lux::tokens::metrics::kBtnSmHeight};
    clr_btn.label = tr_str(suite->lang_code, "opLogClear");
    clr_btn.icon = &icons::kUiTrash;
    clr_btn.variant = lux::ButtonVariant::Ghost;
    clr_btn.size = lux::ButtonSize::Sm;
    clr_btn.direction = dir;
    clr_btn.emit(out, pal, dpi);

    std::vector<OpLogEntry> rows = suite->oplog;
    if (rows.empty()) {
        rows = {
            {1U, LUX_ACTOR_HUMAN, "14:22:08", tr_str(suite->lang_code, "appearance"), "light", "dark", true, false},
            {2U, LUX_ACTOR_AI, "14:24:15", tr_str(suite->lang_code, "aiAutoFailover"), "off", "on", true, false},
        };
    }
    const float list_y = act_y + 40.0f;
    const float pad = 14.0f;
    size_t drawn = 0;
    for (const auto& entry : rows) {
        if (suite->oplog_filter != LUX_ACTOR_ALL && entry.actor != suite->oplog_filter) continue;
        const float ry = list_y + static_cast<float>(drawn) * 58.0f;
        lux::LuxCard rc{{cx, ry, cw, 52.0f}, lux::tokens::metrics::kCardRadius, false, false};
        rc.emit(out, pal, dpi);

        const float ts_w = 72.0f;
        const float restore_w = 128.0f;
        const float ts_x = (dir == lux::Direction::Rtl) ? (cx + cw - pad - ts_w) : (cx + pad);
        const float btn_x = (dir == lux::Direction::Rtl) ? (cx + pad) : (cx + cw - pad - restore_w);
        const float msg_x = (dir == lux::Direction::Rtl) ? (btn_x + restore_w + 10.0f) : (ts_x + ts_w + 10.0f);
        const float msg_w = std::max(0.0f, cw - pad * 2.0f - ts_w - restore_w - 20.0f);

        lux::RenderCmd ts{};
        ts.kind = lux::CmdKind::Text;
        ts.rect = {ts_x, ry, ts_w, 52.0f};
        ts.text = lux::LuxLocaleEnv::bidi_isolate_ltr(entry.timestamp);
        ts.font_size = 11.5f;
        ts.tabular_nums = true;
        ts.monospace = true;
        ts.fill = pal.text_muted;
        out.push_cmd(std::move(ts));

        lux::RenderCmd msg{};
        msg.kind = lux::CmdKind::Text;
        msg.rect = {msg_x, ry, msg_w, 52.0f};
        msg.text = entry.summary;
        msg.font_size = 13.0f;
        msg.font_weight = lux::FontWeight::Medium;
        msg.fill = entry.undone ? pal.text_muted : pal.text_primary;
        msg.direction = dir;
        msg.direction_override = true;
        out.push_cmd(std::move(msg));

        if (entry.reversible && !entry.undone) {
            lux::LuxButton rb{};
            rb.id = kHitOpLogUndoBase + static_cast<uint32_t>(entry.id);
            rb.bounds = {btn_x, ry + 12.0f, restore_w, lux::tokens::metrics::kBtnSmHeight};
            rb.label = tr_str(suite->lang_code, "opLogRestorePoint");
            rb.icon = &icons::kUiUndo;
            rb.variant = lux::ButtonVariant::Secondary;
            rb.size = lux::ButtonSize::Sm;
            rb.direction = dir;
            rb.emit(out, pal, dpi);
        }
        ++drawn;
    }
}

void emit_advanced_page(
    const LuxSettingsSuite* suite,
    lux::RenderList& out,
    const lux::Palette& pal,
    float cx,
    float y,
    float cw,
    float dpi,
    lux::Direction dir) {
    const float pad = 16.0f;
    // Card 1: Config file & Snapshots
    lux::LuxCard c1{{cx, y, cw, 114.0f}, lux::tokens::metrics::kCardRadius, false, false};
    c1.emit(out, pal, dpi);

    const float btn_w = 136.0f;
    const float btn_x = (dir == lux::Direction::Rtl) ? (cx + pad) : (cx + cw - pad - btn_w);
    const float tx = (dir == lux::Direction::Rtl) ? (cx + pad + btn_w + 12.0f) : (cx + pad);
    const float tw = std::max(0.0f, cw - pad * 2.0f - btn_w - 12.0f);

    lux::RenderCmd t1{};
    t1.kind = lux::CmdKind::Text;
    t1.rect = {tx, y + 8.0f, tw, 20.0f};
    t1.text = tr_str(suite->lang_code, "advOpenConfig");
    t1.font_size = 13.5f;
    t1.font_weight = lux::FontWeight::Medium;
    t1.fill = pal.text_primary;
    t1.direction = dir;
    t1.direction_override = true;
    out.push_cmd(std::move(t1));

    lux::RenderCmd s1{};
    s1.kind = lux::CmdKind::Text;
    s1.rect = {tx, y + 28.0f, tw, 18.0f};
    s1.text = tr_str(suite->lang_code, "advOpenConfigDesc");
    s1.font_size = 11.5f;
    s1.fill = pal.text_muted;
    s1.direction = dir;
    s1.direction_override = true;
    out.push_cmd(std::move(s1));

    lux::LuxButton cfg_btn{kHitAdvOpenConfig, {btn_x, y + 13.0f, btn_w, 28.0f},
                           tr_str(suite->lang_code, "advOpenConfig"), lux::ButtonVariant::Secondary,
                           lux::ButtonSize::Sm, lux::InteractionState::Default, &icons::kUiFile, dir};
    cfg_btn.emit(out, pal, dpi);

    lux::RenderCmd div{};
    div.kind = lux::CmdKind::Line;
    div.rect = {cx + pad, y + 56.0f, cw - pad * 2.0f, 0.0f};
    div.border = {lux::tokens::metrics::hairline_px(dpi), pal.border};
    out.push_cmd(std::move(div));

    lux::LuxButton exp_btn{kHitAdvExportSnap, {cx + pad, y + 70.0f, 148.0f, 30.0f},
                           tr_str(suite->lang_code, "advExportSnapshot"), lux::ButtonVariant::Secondary,
                           lux::ButtonSize::Sm, lux::InteractionState::Default, &icons::kUiExport, dir};
    exp_btn.emit(out, pal, dpi);

    lux::LuxButton imp_btn{kHitAdvImportSnap, {cx + pad + 158.0f, y + 70.0f, 148.0f, 30.0f},
                           tr_str(suite->lang_code, "advImportSnapshot"), lux::ButtonVariant::Secondary,
                           lux::ButtonSize::Sm, lux::InteractionState::Default, &icons::kUiImport, dir};
    imp_btn.emit(out, pal, dpi);

    // Card 2: Factory reset
    const float y2 = y + 128.0f;
    lux::LuxCard c2{{cx, y2, cw, 62.0f}, lux::tokens::metrics::kCardRadius, false, false};
    c2.emit(out, pal, dpi);

    lux::RenderCmd t2{};
    t2.kind = lux::CmdKind::Text;
    t2.rect = {tx, y2 + 10.0f, tw, 20.0f};
    t2.text = tr_str(suite->lang_code, "advResetDefaults");
    t2.font_size = 13.5f;
    t2.font_weight = lux::FontWeight::Medium;
    t2.fill = pal.text_primary;
    t2.direction = dir;
    t2.direction_override = true;
    out.push_cmd(std::move(t2));

    lux::RenderCmd s2{};
    s2.kind = lux::CmdKind::Text;
    s2.rect = {tx, y2 + 30.0f, tw, 18.0f};
    s2.text = tr_str(suite->lang_code, "advResetDefaultsDesc");
    s2.font_size = 11.5f;
    s2.fill = pal.text_muted;
    s2.direction = dir;
    s2.direction_override = true;
    out.push_cmd(std::move(s2));

    lux::LuxButton rst_btn{kHitAdvResetBtn, {btn_x, y2 + 15.0f, btn_w, 32.0f},
                           tr_str(suite->lang_code, "reset"), lux::ButtonVariant::Destructive,
                           lux::ButtonSize::Md, lux::InteractionState::Default, &icons::kUiRefresh, dir};
    rst_btn.emit(out, pal, dpi);
}

void emit_about_page(
    const LuxSettingsSuite* suite,
    lux::RenderList& out,
    const lux::Palette& pal,
    float cx,
    float y,
    float cw,
    float dpi,
    lux::Direction dir) {
    const float pad = 18.0f;
    lux::LuxCard card{{cx, y, cw, 184.0f}, lux::tokens::metrics::kCardRadius, false, false};
    card.emit(out, pal, dpi);

    const float ix = (dir == lux::Direction::Rtl) ? (cx + cw - pad - 44.0f) : (cx + pad);
    lux::RenderCmd mark{};
    mark.kind = lux::CmdKind::SvgIcon;
    mark.icon = &icons::kJvsMarkMono;
    mark.rect = {ix, y + pad, 44.0f, 44.0f};
    mark.fill = pal.text_primary;
    out.push_cmd(std::move(mark));

    const float tx = (dir == lux::Direction::Rtl) ? (cx + pad) : (cx + pad + 56.0f);
    const float tw = std::max(0.0f, cw - pad * 2.0f - 56.0f);

    lux::RenderCmd app{};
    app.kind = lux::CmdKind::Text;
    app.rect = {tx, y + pad, tw, 24.0f};
    app.text = suite->app_id.empty() ? "lux" : suite->app_id;
    app.font_size = 17.0f;
    app.font_weight = lux::FontWeight::SemiBold;
    app.fill = pal.text_primary;
    app.direction = dir;
    app.direction_override = true;
    out.push_cmd(std::move(app));

    lux::LuxBadge ver{{tx, y + pad + 26.0f, 76.0f, 22.0f},
                      lux::LuxLocaleEnv::bidi_isolate_ltr("v" + suite->app_version),
                      lux::StatusTone::Neutral, true};
    ver.emit(out, pal, dpi);

    lux::RenderCmd priv{};
    priv.kind = lux::CmdKind::Text;
    priv.rect = {cx + pad, y + 78.0f, cw - pad * 2.0f, 32.0f};
    priv.text = tr_str(suite->lang_code, "aboutPrivacy");
    priv.font_size = 12.5f;
    priv.multiline = true;
    priv.fill = pal.text_secondary;
    priv.direction = dir;
    priv.direction_override = true;
    out.push_cmd(std::move(priv));

    lux::LuxBadge lic{{cx + pad, y + 124.0f, 168.0f, 24.0f},
                      tr_str(suite->lang_code, "aboutLicense") + " · MIT / Apache-2.0",
                      lux::StatusTone::Neutral, false};
    lic.emit(out, pal, dpi);

    lux::LuxButton upd{kHitAboutCheckUpdate, {cx + pad + 180.0f, y + 122.0f, 148.0f, 28.0f},
                       tr_str(suite->lang_code, suite->update_checked ? "aboutUpToDate" : "aboutCheckUpdates"),
                       lux::ButtonVariant::Secondary, lux::ButtonSize::Sm,
                       lux::InteractionState::Default, &icons::kUiRefresh, dir};
    upd.emit(out, pal, dpi);
}

} // namespace

void emit_settings_page_extra(
    const LuxSettingsSuite* suite,
    lux::RenderList& out,
    const lux::Palette& pal,
    float cx,
    float body_y,
    float cw,
    float dpi,
    lux::Direction dir) {
    if (suite->active_page == LUX_PAGE_PERMISSIONS) {
        emit_permissions_page(suite, out, pal, cx, body_y, cw, dpi, dir);
    } else if (suite->active_page == LUX_PAGE_OPLOG) {
        emit_oplog_page(suite, out, pal, cx, body_y, cw, dpi, dir);
    } else if (suite->active_page == LUX_PAGE_ADVANCED) {
        emit_advanced_page(suite, out, pal, cx, body_y, cw, dpi, dir);
    } else {
        emit_about_page(suite, out, pal, cx, body_y, cw, dpi, dir);
    }
}

} // namespace lux::suite::detail
