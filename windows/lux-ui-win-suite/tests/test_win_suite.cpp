// SPDX-License-Identifier: MIT OR Apache-2.0
#include "lux_suite_tokens.hpp"
#include "lux_win_suite.h"

#include <cmath>
#include <cstring>
#include <iostream>
#include <string>
#include <vector>

using namespace lux::suite_tokens;

namespace {

int g_failures = 0;

void check(bool cond, const char* expr, int line) {
    if (!cond) {
        std::cerr << "[FAIL] line " << line << ": " << expr << "\n";
        ++g_failures;
    }
}

#define LUX_CHECK(expr) check((expr), #expr, __LINE__)

bool near(float a, float b, float eps = 0.002f) { return std::fabs(a - b) <= eps; }

bool has_tag(const LuxCmdList* list, const char* tag) {
    const size_t n = lux_cmd_list_count(list);
    for (size_t i = 0; i < n; ++i) {
        LuxD2DCmdView v{};
        if (lux_cmd_list_get(list, i, &v) && v.tag && std::strcmp(v.tag, tag) == 0) return true;
    }
    return false;
}

bool find_cmd(const LuxCmdList* list, const char* tag, LuxD2DCmdView* out) {
    const size_t n = lux_cmd_list_count(list);
    for (size_t i = 0; i < n; ++i) {
        LuxD2DCmdView v{};
        if (lux_cmd_list_get(list, i, &v) && v.tag && std::strcmp(v.tag, tag) == 0) {
            *out = v;
            return true;
        }
    }
    return false;
}

void test_tokens_ssot() {
    const Palette dk = LuxTokens::dark();
    const Palette lt = LuxTokens::light();

    // Dark canvas #0A0A0A (R=G=B neutral, 100% opaque), card #161616, elevated #222224
    LUX_CHECK(near(dk.bg_canvas.r, 10.0f / 255.0f) && near(dk.bg_canvas.r, dk.bg_canvas.g) &&
              near(dk.bg_canvas.g, dk.bg_canvas.b) && near(dk.bg_canvas.a, 1.0f));
    LUX_CHECK(near(dk.bg_card.r, 22.0f / 255.0f) && near(dk.bg_elevated.a, 1.0f));
    LUX_CHECK(near(dk.text_primary.r, 245.0f / 255.0f) && near(dk.text_secondary.r, 181.0f / 255.0f));

    // Light canvas #FAFAFB, card #FFFFFF, text #0F1115
    LUX_CHECK(near(lt.bg_canvas.r, 250.0f / 255.0f) && near(lt.bg_card.r, 1.0f));
    LUX_CHECK(near(lt.text_primary.r, 15.0f / 255.0f));

    // Hairline, heights, sidebar & 120Hz spring SSOT
    LUX_CHECK(near(LuxTokens::hairline(2.0f), 0.5f));
    LUX_CHECK(near(LuxTokens::hairline(1.0f), 1.0f));
    LUX_CHECK(near(Metrics::kBtnXsHeight, 24.0f) && near(Metrics::kSegHeight, 28.0f) &&
              near(Metrics::kBtnMdHeight, 32.0f) && near(Metrics::kNavItemHeight, 36.0f));
    LUX_CHECK(near(Metrics::kMainSidebarDefault, 156.0f) && near(Metrics::kMainSidebarCollapsed, 72.0f));
    LUX_CHECK(near(Metrics::kSettingsSidebarDefault, 184.0f) &&
              near(Metrics::kSettingsSidebarMin, 156.0f) && near(Metrics::kSettingsSidebarMax, 260.0f));

    // 3-tier quota semantics (>30% neutral, 11-30% amber, <=10% or 429 red)
    LUX_CHECK(LuxTokens::quota_tier(85, false) == QuotaTier::Healthy);
    LUX_CHECK(LuxTokens::quota_tier(24, false) == QuotaTier::Warning);
    LUX_CHECK(LuxTokens::quota_tier(10, false) == QuotaTier::Critical);
    LUX_CHECK(LuxTokens::quota_tier(95, true) == QuotaTier::Critical);

    // 120Hz spring convergence & reduced motion instant snap
    SpringState st{0.0f, 0.0f};
    for (int i = 0; i < 120; ++i) st = LuxTokens::spring_step(st, 1.0f, SpringSpec::kFrameDt120Hz, false);
    LUX_CHECK(near(st.position, 1.0f, 0.01f));
    const SpringState instant = LuxTokens::spring_step(SpringState{0.0f, 0.0f}, 1.0f, SpringSpec::kFrameDt120Hz, true);
    LUX_CHECK(near(instant.position, 1.0f));
}

void test_settings_7_pages_and_sidebar() {
    LuxSettingsSuite* s = lux_settings_create("jvs", true, 2.0f);
    LUX_CHECK(s != nullptr);

    // General: system + 29 concrete locales = 30 entries SSOT, legacy alias normalization & RTL switch
    LUX_CHECK(lux_settings_language_count() == 30u);
    LUX_CHECK(std::strcmp(lux_settings_language_code(0), "system") == 0);
    LUX_CHECK(lux_settings_set_language(s, "ar") && lux_settings_is_rtl(s));
    LUX_CHECK(lux_settings_set_language(s, "zh-CN") && !lux_settings_is_rtl(s));
    LUX_CHECK(lux_settings_set_language(s, "zh-Hans") && !lux_settings_is_rtl(s));
    LUX_CHECK(!lux_settings_set_language(s, "xx-INVALID"));
    lux_settings_set_theme(s, LUX_THEME_LIGHT, true);
    lux_settings_set_theme(s, LUX_THEME_DARK, false);
    lux_settings_set_general_flags(s, true, true);

    // Draggable sidebar: default 184, clamp [156..260], IDC_SIZEWE hit test, double-click reset, RTL mirror
    LUX_CHECK(near(lux_settings_sidebar_width(s), 184.0f));
    LUX_CHECK(lux_settings_hit_test_resizer(s, 184.0f, 900.0f) == LUX_CURSOR_SIZEWE);
    LUX_CHECK(lux_settings_hit_test_resizer(s, 100.0f, 900.0f) == LUX_CURSOR_ARROW);
    lux_settings_drag_sidebar(s, 200.0f);
    LUX_CHECK(near(lux_settings_sidebar_width(s), 260.0f));
    lux_settings_drag_sidebar(s, -300.0f);
    LUX_CHECK(near(lux_settings_sidebar_width(s), 156.0f));
    lux_settings_reset_sidebar_width(s);
    LUX_CHECK(near(lux_settings_sidebar_width(s), 184.0f));

    // RTL reverses drag direction and mirrors resizer seam
    LUX_CHECK(lux_settings_set_language(s, "he"));
    LUX_CHECK(lux_settings_hit_test_resizer(s, 900.0f - 184.0f, 900.0f) == LUX_CURSOR_SIZEWE);
    lux_settings_drag_sidebar(s, -20.0f); // dragging left in RTL widens sidebar
    LUX_CHECK(near(lux_settings_sidebar_width(s), 204.0f));
    LUX_CHECK(lux_settings_set_language(s, "en"));
    lux_settings_reset_sidebar_width(s);

    // AI & Models: multi-account insert-top, drag reorder, disable failover, 3-tier quota
    lux_settings_set_page(s, LUX_PAGE_AI_MODELS);
    lux_settings_ai_set_tab(s, false);
    LUX_CHECK(lux_settings_ai_add_account(s, "codex", "acc-A", 80, false));
    LUX_CHECK(lux_settings_ai_add_account(s, "codex", "acc-B", 20, false));
    LUX_CHECK(lux_settings_ai_add_account(s, "codex", "acc-C", 5, true));
    // Order after insert-top: [0]=acc-C(5%,429), [1]=acc-B(20%), [2]=acc-A(80%)
    LUX_CHECK(lux_settings_ai_account_quota_tier(s, 0) == static_cast<uint8_t>(QuotaTier::Critical));
    LUX_CHECK(lux_settings_ai_account_quota_tier(s, 1) == static_cast<uint8_t>(QuotaTier::Warning));
    LUX_CHECK(lux_settings_ai_account_quota_tier(s, 2) == static_cast<uint8_t>(QuotaTier::Healthy));
    LUX_CHECK(lux_settings_ai_reorder_account(s, 2, 0)); // move acc-A to top
    LUX_CHECK(lux_settings_ai_account_quota_tier(s, 0) == static_cast<uint8_t>(QuotaTier::Healthy));
    LUX_CHECK(lux_settings_ai_set_account_enabled(s, 0, false));
    LUX_CHECK(lux_settings_ai_active_account(s) == 1u);
    lux_settings_ai_select_model(s, "gpt-5.4", LUX_EFFORT_HIGH, 0x3Fu);

    // MCP & CLI: 3-Tab + 4-level permissions + 10s rollback + resource inheritance
    lux_settings_set_page(s, LUX_PAGE_MCP_CLI);
    lux_settings_mcp_set_tab(s, LUX_MCP_TAB_PERMISSIONS);
    lux_settings_mcp_set_transports(s, true, false);
    LUX_CHECK(lux_settings_mcp_global_perm(s) == LUX_PERM_ASK_APPROVAL);
    lux_settings_mcp_set_global_perm(s, LUX_PERM_FULL_ACCESS);
    LUX_CHECK(lux_settings_mcp_global_perm(s) == LUX_PERM_FULL_ACCESS);
    lux_settings_mcp_tick_rollback(s, 10u); // unconfirmed -> rolls back after 10s
    LUX_CHECK(lux_settings_mcp_global_perm(s) == LUX_PERM_ASK_APPROVAL);
    lux_settings_mcp_set_global_perm(s, LUX_PERM_READ_ONLY);
    LUX_CHECK(lux_settings_mcp_confirm_perm(s));
    lux_settings_mcp_tick_rollback(s, 20u);
    LUX_CHECK(lux_settings_mcp_global_perm(s) == LUX_PERM_READ_ONLY);
    lux_settings_mcp_set_resource_perm(s, "clipboard", LUX_PERM_FOLLOW_GLOBAL);
    lux_settings_mcp_set_resource_perm(s, "vault", LUX_PERM_DENY_ALL);
    LUX_CHECK(lux_settings_mcp_effective_perm(s, "clipboard") == LUX_PERM_READ_ONLY);
    LUX_CHECK(lux_settings_mcp_effective_perm(s, "vault") == LUX_PERM_DENY_ALL);

    // Permissions (Win11 ms-settings URIs, ungranted sorted first)
    lux_settings_set_page(s, LUX_PAGE_PERMISSIONS);
    LUX_CHECK(lux_settings_win11_permission_count(s) >= 4u);
    LUX_CHECK(std::strncmp(lux_settings_win11_permission_uri(s, 0), "ms-settings:", 12) == 0);
    lux_settings_win11_set_granted(s, "mic", true);

    // OpLog: filter, search, undo, Time Machine count
    lux_settings_set_page(s, LUX_PAGE_OPLOG);
    lux_settings_oplog_push(s, LUX_ACTOR_HUMAN, "Enabled silent start", "off", "on", true);
    lux_settings_oplog_push(s, LUX_ACTOR_AI, "Updated routing rule", "direct", "proxy", true);
    lux_settings_oplog_push(s, LUX_ACTOR_AI, "Cleared temp cache", "12MB", "0MB", false);
    lux_settings_oplog_set_filter(s, LUX_ACTOR_AI, "routing");
    LUX_CHECK(lux_settings_oplog_visible_count(s) == 1u);
    LUX_CHECK(lux_settings_oplog_time_machine_count(s, 1u) == 1u);
    LUX_CHECK(lux_settings_oplog_undo(s, 2u));
    LUX_CHECK(!lux_settings_oplog_undo(s, 2u));

    // Advanced reset + About + D2D commands across all pages
    lux_settings_set_page(s, LUX_PAGE_ADVANCED);
    lux_settings_advanced_reset_defaults(s);
    LUX_CHECK(lux_settings_mcp_global_perm(s) == LUX_PERM_ASK_APPROVAL);
    lux_settings_set_page(s, LUX_PAGE_ABOUT);
    LUX_CHECK(std::strcmp(lux_settings_about_version(s), "2.0.0") == 0);

    for (int pg = LUX_PAGE_GENERAL; pg <= LUX_PAGE_ABOUT; ++pg) {
        lux_settings_set_page(s, static_cast<LuxSettingsPageId>(pg));
        LuxCmdList* cmds = lux_settings_build_d2d(s, 900.0f, 600.0f);
        LUX_CHECK(has_tag(cmds, "settings.sidebar.mica"));
        LUX_CHECK(has_tag(cmds, "settings.main.canvas"));
        LUX_CHECK(has_tag(cmds, "settings.sidebar.divider"));
        LuxD2DCmdView canvas{};
        LUX_CHECK(find_cmd(cmds, "settings.main.canvas", &canvas) && near(canvas.color.a, 1.0f));
        lux_cmd_list_destroy(cmds);
    }
    lux_settings_destroy(s);
}

void test_non_activating_overlays() {
    // ori 66px candidate bar + voice capsule
    LuxOverlaySlot* ori = lux_overlay_create(LUX_OVERLAY_ORI_CANDIDATE, true, 2.0f);
    LUX_CHECK((lux_overlay_win32_ex_style(ori) & 0x08000008u) == 0x08000008u); // NOACTIVATE | TOPMOST
    LUX_CHECK(lux_overlay_display_affinity(ori) == MaterialSpec::kWdaExcludeFromCapture);
    const char* cands[] = {"你好", "拟好", "泥好"};
    lux_overlay_ori_set_candidates(ori, cands, 3, 1, false);
    LuxCmdList* ori_cmds = lux_overlay_build_d2d(ori, 360.0f, 66.0f);
    LuxD2DCmdView cap{};
    LUX_CHECK(find_cmd(ori_cmds, "ori.capsule.bg", &cap) && near(cap.h, 66.0f));
    LUX_CHECK(has_tag(ori_cmds, "ori.cand.selected"));
    lux_cmd_list_destroy(ori_cmds);
    lux_overlay_destroy(ori);

    // jvs Body B 6-state floating orb (0% idle CPU + all 6 states)
    LuxOverlaySlot* jvs = lux_overlay_create(LUX_OVERLAY_JVS_ORB, true, 2.0f);
    LUX_CHECK(!lux_overlay_jvs_tick(jvs, 0.016f, false)); // Idle -> 0% CPU
    lux_overlay_jvs_set_state(jvs, LUX_ORB_WAKE, 0.0f);
    LUX_CHECK(lux_overlay_jvs_tick(jvs, 0.1f, false));
    LuxCmdList* wake_cmds = lux_overlay_build_d2d(jvs, 96.0f, 96.0f);
    LUX_CHECK(has_tag(wake_cmds, "jvs.orb.wake_ripple"));
    lux_cmd_list_destroy(wake_cmds);
    LUX_CHECK(!lux_overlay_jvs_tick(jvs, 0.4f, false)); // Completes 420ms -> returns to Idle

    lux_overlay_jvs_set_state(jvs, LUX_ORB_LISTENING, 0.7f);
    LuxCmdList* list_cmds = lux_overlay_build_d2d(jvs, 96.0f, 96.0f);
    LUX_CHECK(has_tag(list_cmds, "jvs.orb.listen_ring") && has_tag(list_cmds, "jvs.orb.audio_bar"));
    lux_cmd_list_destroy(list_cmds);

    lux_overlay_jvs_set_state(jvs, LUX_ORB_WORKING, 0.0f);
    LUX_CHECK(lux_overlay_jvs_tick(jvs, 0.2f, false));
    LuxCmdList* work_cmds = lux_overlay_build_d2d(jvs, 96.0f, 96.0f);
    LUX_CHECK(has_tag(work_cmds, "jvs.orb.working_arc"));
    lux_cmd_list_destroy(work_cmds);

    lux_overlay_jvs_set_state(jvs, LUX_ORB_REPLYING, 0.0f);
    LUX_CHECK(!lux_overlay_jvs_tick(jvs, 0.016f, true)); // reduced_motion skips immediately

    lux_overlay_jvs_set_state(jvs, LUX_ORB_NEEDS_APPROVAL, 0.0f);
    LuxCmdList* appr_cmds = lux_overlay_build_d2d(jvs, 96.0f, 96.0f);
    LUX_CHECK(has_tag(appr_cmds, "jvs.orb.approval_dot"));
    lux_cmd_list_destroy(appr_cmds);
    lux_overlay_destroy(jvs);

    // sen transparent annotation window (fill alpha <= 6%)
    LuxOverlaySlot* sen = lux_overlay_create(LUX_OVERLAY_SEN_ANNOTATION, true, 2.0f);
    lux_overlay_sen_add_annotation(sen, LuxRectC{40.0f, 60.0f, 200.0f, 80.0f}, "Target");
    LuxCmdList* sen_cmds = lux_overlay_build_d2d(sen, 800.0f, 600.0f);
    LuxD2DCmdView ann{};
    LUX_CHECK(find_cmd(sen_cmds, "sen.annotation.fill", &ann) && ann.color.a <= 0.061f);
    lux_cmd_list_destroy(sen_cmds);
    lux_overlay_destroy(sen);
}

void test_dxgi_content_tray_composer_slots() {
    // mgo DXGI zero-latency video slot
    LuxDxgiVideoSlot* mgo = lux_dxgi_video_create(1920, 1080, true);
    LUX_CHECK(lux_dxgi_video_max_frame_latency(mgo) == 1u);
    LUX_CHECK(lux_dxgi_video_submit_frame(mgo, 1920, 1080, 16666, 900));
    const LuxRectC fit = lux_dxgi_video_fit_rect(mgo, 800.0f, 600.0f);
    LUX_CHECK(near(fit.w, 800.0f) && near(fit.h, 450.0f) && near(fit.y, 75.0f));
    LuxCmdList* mgo_cmds = lux_dxgi_video_build_d2d(mgo, 800.0f, 600.0f);
    LUX_CHECK(has_tag(mgo_cmds, "mgo.dxgi.surface"));
    lux_cmd_list_destroy(mgo_cmds);
    lux_dxgi_video_destroy(mgo);

    // sen 0px full-bleed native content host + 3-layer AI halo
    LuxNativeContentHost* host = lux_content_host_create(true, 2.0f);
    lux_content_host_resize(host, 156.0f, 0.0f, 744.0f, 600.0f);
    const LuxRectC sr = lux_content_host_surface_rect(host);
    LUX_CHECK(near(sr.x, 156.0f) && near(sr.y, 0.0f) && near(sr.w, 744.0f) && near(sr.h, 600.0f));
    LuxCmdList* idle_cmds = lux_content_host_build_d2d(host);
    LUX_CHECK(!has_tag(idle_cmds, "sen.halo.layer1_crisp")); // 0 halo draw calls when idle
    lux_cmd_list_destroy(idle_cmds);

    lux_content_host_set_halo(host, LUX_HALO_ACTING);
    lux_content_host_tick(host, 0.016f, true);
    LuxCmdList* halo_cmds = lux_content_host_build_d2d(host);
    LUX_CHECK(has_tag(halo_cmds, "sen.halo.layer1_crisp") &&
              has_tag(halo_cmds, "sen.halo.layer2_bloom") &&
              has_tag(halo_cmds, "sen.halo.layer3_ambient"));
    lux_cmd_list_destroy(halo_cmds);
    lux_content_host_destroy(host);

    // flx 332px & emo tray popover + standard footer
    LuxTrayPopoverHost* flx = lux_tray_popover_create(LUX_TRAY_FLX, true, 2.0f);
    LUX_CHECK(near(lux_tray_popover_width(flx), 332.0f));
    lux_tray_popover_set_theme(flx, LUX_THEME_DARK, true);
    lux_tray_popover_set_summary(flx, "flx", "Connected · 24 ms", true);
    const LuxRectC ar = lux_tray_popover_anchor_rect(flx, 1850.0f, 1040.0f, 1920.0f, 1040.0f, 420.0f);
    LUX_CHECK(ar.x + ar.w <= 1920.0f && ar.y >= 8.0f);
    LuxCmdList* tray_cmds = lux_tray_popover_build_d2d(flx, 420.0f);
    LuxD2DCmdView surf{}, seg{};
    LUX_CHECK(find_cmd(tray_cmds, "tray.popover.surface", &surf) && near(surf.color.a, 1.0f));
    LUX_CHECK(find_cmd(tray_cmds, "tray.footer.theme_seg", &seg) && near(seg.h, 28.0f));
    LUX_CHECK(has_tag(tray_cmds, "tray.footer.open_main") && has_tag(tray_cmds, "tray.footer.feedback_btn"));
    lux_cmd_list_destroy(tray_cmds);
    lux_tray_popover_destroy(flx);

    // Unified Composer (jvs/emo) + 2D Topology (flx/mgo) + Sparkline/Leaderboard/MD (neo)
    LuxComposerCanvasSlot* cc = lux_composer_canvas_create(true, 2.0f);
    lux_composer_drop_file(cc, "shot.png", true);
    lux_composer_drop_file(cc, "report.md", false);
    LUX_CHECK(lux_composer_thumbnail_count(cc) == 1u && lux_composer_chip_count(cc) == 2u);
    std::string long_paste(450, 'x');
    LUX_CHECK(lux_composer_paste_text(cc, long_paste.c_str())); // Auto-collapsed into chip
    LUX_CHECK(lux_composer_chip_count(cc) == 3u);
    lux_composer_set_text(cc, "Summarize this");
    LUX_CHECK(!lux_composer_submit(cc, false)); // Missing model -> non-destructive floating card
    LUX_CHECK(lux_composer_missing_model_card(cc));
    LUX_CHECK(lux_composer_submit(cc, true));   // Draft was preserved and now submits cleanly
    LUX_CHECK(lux_composer_recall_previous(cc)); // Up-arrow recalls previous sent prompt
    lux_composer_set_running(cc, true);
    LUX_CHECK(lux_composer_submit(cc, true));   // Queues while AI running
    LUX_CHECK(lux_composer_queued_count(cc) == 1u);

    lux_topo_add_node(cc, 1, "Gateway", 100.0f, 100.0f, true);
    lux_topo_add_node(cc, 2, "Relay", 280.0f, 140.0f, false);
    lux_topo_add_edge(cc, 1, 2, 0);
    lux_topo_pan_zoom(cc, 12.0f, -8.0f, 5.0f); // Clamps to 3.0x
    LUX_CHECK(near(lux_topo_zoom(cc), 3.0f));
    lux_topo_reset_zoom(cc);
    LUX_CHECK(near(lux_topo_zoom(cc), 1.0f));

    const float spark[] = {12.0f, 18.0f, 15.0f, 24.0f, 22.0f};
    lux_neo_set_sparkline(cc, spark, 5);
    lux_neo_add_rank_row(cc, "Model Alpha", 94.5f);
    lux_neo_set_markdown(cc, "# Title\n\n- Item A\n---\n```\ncode()\n```\nBody text");
    LUX_CHECK(lux_neo_markdown_block_count(cc) == 5u);

    for (uint8_t mode = 0; mode < 3; ++mode) {
        LuxCmdList* c = lux_composer_canvas_build_d2d(cc, mode, 800.0f, 500.0f);
        LUX_CHECK(lux_cmd_list_count(c) >= 3u);
        lux_cmd_list_destroy(c);
    }
    lux_composer_canvas_destroy(cc);
}

} // namespace

int main() {
    test_tokens_ssot();
    test_settings_7_pages_and_sidebar();
    test_non_activating_overlays();
    test_dxgi_content_tray_composer_slots();

    if (g_failures > 0) {
        std::cerr << "lux_win_suite tests FAILED: " << g_failures << " failure(s)\n";
        return 1;
    }
    std::cout << "lux_win_suite tests PASSED (all assertions ok, 0 failures)\n";
    return 0;
}
