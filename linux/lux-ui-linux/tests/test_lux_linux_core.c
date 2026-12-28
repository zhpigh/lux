/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * test_lux_linux_core.c — Pure C11 Unit Test Suite (Zero GTK4 Header Dependency).
 * Verifies SSOT tokens, dynamic GTK4 CSS, paned shell + dual-.sb-foot invariant,
 * flock + Unix socket single-instance wakeup, SNI 22/44px monochrome tray,
 * 14 base components, 7 universal settings pages, and 7 native app slots.
 */

#if defined(__APPLE__)
#define _DARWIN_C_SOURCE
#else
#define _POSIX_C_SOURCE 200809L
#endif

#include "lux_ui_linux.h"

#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static int g_checks = 0;

#define CHECK(cond) do { \
    if (!(cond)) { \
        fprintf(stderr, "FAIL %s:%d: %s\n", __FILE__, __LINE__, #cond); \
        exit(1); \
    } \
    ++g_checks; \
} while (0)

#define CHECK_STR_EQ(a, b) CHECK((a) != NULL && (b) != NULL && strcmp((a), (b)) == 0)
#define CHECK_CONTAINS(hay, needle) CHECK((hay) != NULL && strstr((hay), (needle)) != NULL)

static void test_tokens_ssot(void) {
    LuxTokenSet dark2x = lux_tokens_resolve(LUX_THEME_DARK, false, 2);
    CHECK(dark2x.theme == LUX_RESOLVED_DARK);
    CHECK(dark2x.scale_factor == 2);
    CHECK(fabs(dark2x.active_bw - 0.5) < 1e-6);

    /* Exact Dark surface & text palette */
    CHECK_STR_EQ(dark2x.palette->bg_canvas, "#0A0A0A");
    CHECK_STR_EQ(dark2x.palette->bg_sidebar, "#111111");
    CHECK_STR_EQ(dark2x.palette->bg_card, "#161616");
    CHECK_STR_EQ(dark2x.palette->bg_card_2, "#1F1F1F");
    CHECK_STR_EQ(dark2x.palette->bg_track, "#0E0E0E");
    CHECK_STR_EQ(dark2x.palette->bg_elevated, "#222224");
    CHECK_STR_EQ(dark2x.palette->seg_thumb, "#2A2A2A");
    CHECK_STR_EQ(dark2x.palette->text_primary, "#F5F5F5");
    CHECK_STR_EQ(dark2x.palette->text_secondary, "#B5B5B5");
    CHECK_STR_EQ(dark2x.palette->text_muted, "#888888");
    CHECK_STR_EQ(dark2x.palette->status_success, "#30D158");
    CHECK_STR_EQ(dark2x.palette->status_info, "#64D2FF");
    CHECK_STR_EQ(dark2x.palette->status_warning, "#FFD60A");
    CHECK_STR_EQ(dark2x.palette->status_danger, "#FF453A");

    /* Exact Light surface & text palette */
    LuxTokenSet light1x = lux_tokens_resolve(LUX_THEME_SYSTEM, false, 1);
    CHECK(light1x.theme == LUX_RESOLVED_LIGHT);
    CHECK(fabs(light1x.active_bw - 1.0) < 1e-6);
    CHECK_STR_EQ(light1x.palette->bg_canvas, "#FAFAFB");
    CHECK_STR_EQ(light1x.palette->bg_sidebar, "#F6F7F9");
    CHECK_STR_EQ(light1x.palette->bg_card, "#FFFFFF");
    CHECK_STR_EQ(light1x.palette->bg_elevated, "#FFFFFF");
    CHECK_STR_EQ(light1x.palette->text_primary, "#0F1115");
    CHECK_STR_EQ(light1x.palette->text_secondary, "#454B54");
    CHECK_STR_EQ(light1x.palette->text_muted, "#68707C");
    CHECK_STR_EQ(light1x.palette->status_success, "#248A3D");
    CHECK_STR_EQ(light1x.palette->status_danger, "#D70015");

    /* Exact geometry metrics */
    const LuxMetricsTokens *m = dark2x.metrics;
    CHECK(m->seg_height == 28);
    CHECK(m->seg_thumb_border == 0);
    CHECK(m->btn_height_xs == 24);
    CHECK(m->btn_height_sm == 28);
    CHECK(m->btn_height_md == 32);
    CHECK(m->nav_item_height == 36);
    CHECK(m->sidebar_default_w == 156);
    CHECK(m->sidebar_collapsed_w == 72);
    CHECK(m->settings_sb_default_w == 184);
    CHECK(m->settings_sb_min_w == 156);
    CHECK(m->settings_sb_max_w == 260);
    CHECK(m->resizer_hit_w == 6);
    CHECK(m->tray_icon_1x_px == 22);
    CHECK(m->tray_icon_2x_px == 44);
}

static void test_dynamic_gtk_css(void) {
    char buf[16384];

    LuxTokenSet dark2x = lux_tokens_resolve(LUX_THEME_DARK, true, 2);
    size_t len = lux_linux_theme_generate_css(&dark2x, buf, sizeof(buf));
    CHECK(len > 200 && len < sizeof(buf));
    CHECK_CONTAINS(buf, "#0A0A0A");
    CHECK_CONTAINS(buf, "#111111");
    CHECK_CONTAINS(buf, "#161616");
    CHECK_CONTAINS(buf, "#222224");
    CHECK_CONTAINS(buf, ".seg, .sb-theme-seg { min-height: 28px;");
    CHECK_CONTAINS(buf, "border: 0.5px solid rgba(255, 255, 255, 0.08);");
    CHECK_CONTAINS(buf, "border: 0px none;");
    CHECK_CONTAINS(buf, ".btn { min-height: 32px;");
    CHECK_CONTAINS(buf, ".btn.sm, .icon-btn { min-height: 28px;");
    CHECK_CONTAINS(buf, ".btn.xs { min-height: 24px;");
    CHECK_CONTAINS(buf, ".pop-menu, .modal, .drawer { background-color: #222224;");
    CHECK_CONTAINS(buf, "opacity: 1;");
    CHECK_CONTAINS(buf, ".sb-theme-collapsed-btn");
    CHECK_CONTAINS(buf, "min-width: 6px;");

    LuxTokenSet light2x = lux_tokens_resolve(LUX_THEME_LIGHT, true, 2);
    size_t l_len = lux_linux_theme_generate_css(&light2x, buf, sizeof(buf));
    CHECK(l_len > 200 && l_len < sizeof(buf));
    CHECK_CONTAINS(buf, "#FAFAFB");
    CHECK_CONTAINS(buf, "#F6F7F9");
    CHECK_CONTAINS(buf, "#FFFFFF");
    CHECK_CONTAINS(buf, "border: 0.5px solid rgba(15, 23, 42, 0.07);");
}

static void test_shell_paned_and_sb_foot(void) {
    LuxShellState sh;
    lux_linux_shell_init(&sh, false);
    CHECK(sh.main_sidebar_w == 156);
    CHECK(!sh.main_collapsed);
    CHECK(sh.settings_sidebar_w == 184);
    CHECK_STR_EQ(sh.resizer_cursor, "ew-resize");
    CHECK(sh.resizer_hit_w == 6);

    /* Dual-.sb-foot invariant when expanded */
    LuxSbFootState f = lux_linux_shell_get_sb_foot(&sh);
    CHECK(f.has_feedback_btn && f.has_settings_btn);
    CHECK(f.has_expanded_theme_seg && f.has_collapsed_theme_btn);
    CHECK(f.expanded_theme_visible && !f.collapsed_theme_visible);
    CHECK(f.collapsed_theme_icon_px == 17);
    CHECK(f.collapsed_theme_offset_x == 0);

    /* Drag wider and clamp at 240px */
    lux_linux_shell_drag_main(&sh, 200);
    CHECK(sh.main_sidebar_w == 240);
    CHECK(!sh.main_collapsed);

    /* Drag below 96px -> snaps to 72px collapsed, theme button never disappears */
    lux_linux_shell_drag_main(&sh, -160);
    CHECK(sh.main_collapsed);
    CHECK(sh.main_sidebar_w == 72);
    f = lux_linux_shell_get_sb_foot(&sh);
    CHECK(f.has_expanded_theme_seg && f.has_collapsed_theme_btn);
    CHECK(!f.expanded_theme_visible && f.collapsed_theme_visible);
    CHECK(f.collapsed_theme_icon_px == 17);
    CHECK(f.collapsed_theme_offset_x == 0);

    /* Double-click resets main sidebar to 156px expanded */
    lux_linux_shell_double_click_main(&sh);
    CHECK(!sh.main_collapsed);
    CHECK(sh.main_sidebar_w == 156);

    /* Settings sidebar clamp [156..260] + double-click reset to 184px */
    lux_linux_shell_drag_settings(&sh, 100);
    CHECK(sh.settings_sidebar_w == 260);
    lux_linux_shell_drag_settings(&sh, -200);
    CHECK(sh.settings_sidebar_w == 156);
    lux_linux_shell_double_click_settings(&sh);
    CHECK(sh.settings_sidebar_w == 184);

    /* RTL mirrored drag */
    LuxShellState rtl_sh;
    lux_linux_shell_init(&rtl_sh, true);
    lux_linux_shell_drag_main(&rtl_sh, -20); /* In RTL, dragging left widens sidebar */
    CHECK(rtl_sh.main_sidebar_w == 176);

    /* Theme cycling */
    CHECK(sh.theme_pref == LUX_THEME_SYSTEM);
    lux_linux_shell_cycle_theme(&sh);
    CHECK(sh.theme_pref == LUX_THEME_LIGHT);
    lux_linux_shell_cycle_theme(&sh);
    CHECK(sh.theme_pref == LUX_THEME_DARK);
    lux_linux_shell_cycle_theme(&sh);
    CHECK(sh.theme_pref == LUX_THEME_SYSTEM);
}

static void test_flock_single_instance_ipc(void) {
    char tmp_dir[128];
    snprintf(tmp_dir, sizeof(tmp_dir), "/tmp/lux-linux-test-%ld", (long)getpid());
    (void)mkdir(tmp_dir, 0700);

    LuxSingleInstance primary;
    LuxSingleInstance secondary;
    CHECK(lux_linux_single_instance_acquire(&primary, "unit-app", tmp_dir) == LUX_OK);
    CHECK(primary.is_primary);

    /* Second acquire must strictly fail with ALREADY_RUNNING */
    CHECK(lux_linux_single_instance_acquire(&secondary, "unit-app", tmp_dir)
          == LUX_ERR_ALREADY_RUNNING);

    /* Secondary notifies primary via Unix domain socket */
    CHECK(lux_linux_single_instance_notify("unit-app", tmp_dir, "SHOW_SETTINGS") == LUX_OK);

    char payload[64];
    memset(payload, 0, sizeof(payload));
    CHECK(lux_linux_single_instance_poll_wakeup(&primary, payload, sizeof(payload)) == 1);
    CHECK_STR_EQ(payload, "SHOW_SETTINGS");

    /* Release and verify clean re-acquire */
    lux_linux_single_instance_release(&primary);
    CHECK(!primary.is_primary);
    CHECK(lux_linux_single_instance_acquire(&secondary, "unit-app", tmp_dir) == LUX_OK);
    lux_linux_single_instance_release(&secondary);

    char lock_cleanup[256];
    snprintf(lock_cleanup, sizeof(lock_cleanup), "%s/lux-unit-app.lock", tmp_dir);
    (void)unlink(lock_cleanup);
    (void)rmdir(tmp_dir);
}

static void test_sni_tray_and_mono_icon(void) {
    LuxTraySpec tray;
    CHECK(lux_linux_tray_init(&tray, "flx", "flx") == LUX_OK);
    CHECK_STR_EQ(tray.dbus_service, "org.kde.StatusNotifierItem");
    CHECK_STR_EQ(tray.dbus_object_path, "/StatusNotifierItem");
    CHECK(tray.icon_size_1x == 22);
    CHECK(tray.icon_size_2x == 44);
    CHECK(tray.monochrome);

    uint8_t buf1x[22 * 22 * 4];
    size_t n1 = lux_linux_tray_render_mono_argb(1, true, buf1x, sizeof(buf1x));
    CHECK(n1 == 22 * 22 * 4);

    uint8_t buf2x[44 * 44 * 4];
    size_t n2 = lux_linux_tray_render_mono_argb(2, false, buf2x, sizeof(buf2x));
    CHECK(n2 == 44 * 44 * 4);

    size_t dark_ink = 0;
    for (size_t i = 0; i < n1; i += 4) {
        if (buf1x[i] == 0xFFu) {
            CHECK(buf1x[i + 1] == 0xF5u && buf1x[i + 2] == 0xF5u && buf1x[i + 3] == 0xF5u);
            ++dark_ink;
        }
    }
    CHECK(dark_ink > 20);

    size_t light_ink = 0;
    for (size_t i = 0; i < n2; i += 4) {
        if (buf2x[i] == 0xFFu) {
            CHECK(buf2x[i + 1] == 0x0Fu && buf2x[i + 2] == 0x0Fu && buf2x[i + 3] == 0x0Fu);
            ++light_ink;
        }
    }
    CHECK(light_ink > dark_ink);
}

static void test_components_14(void) {
    const LuxMetricsTokens *m = lux_tokens_metrics();
    CHECK(LUX_COMP_COUNT == 14);
    for (int i = 0; i < LUX_COMP_COUNT; ++i) {
        const LuxComponentSpec *sp = lux_linux_component_spec((LuxComponentId)i, m);
        CHECK(sp != NULL);
        CHECK(sp->name != NULL && sp->css_class != NULL && sp->a11y_role != NULL);
    }
    CHECK(lux_linux_button_height(LUX_SIZE_XS, m) == 24);
    CHECK(lux_linux_button_height(LUX_SIZE_SM, m) == 28);
    CHECK(lux_linux_button_height(LUX_SIZE_MD, m) == 32);

    /* Toolbar parity: .seg == .btn.sm == 28px (0px delta) */
    const LuxComponentSpec *seg = lux_linux_component_spec(LUX_COMP_SEGMENTED_CONTROL, m);
    CHECK(seg->default_height_px == lux_linux_button_height(LUX_SIZE_SM, m));

    /* All overlays enforce 100% opaque surface & zero parent opacity poisoning */
    CHECK(lux_linux_component_spec(LUX_COMP_POPOVER_MENU, m)->requires_zero_parent_opacity_loss);
    CHECK(lux_linux_component_spec(LUX_COMP_MODAL_DIALOG, m)->opaque_surface);
    CHECK(lux_linux_component_spec(LUX_COMP_TOAST, m)->default_height_px == 44);
    CHECK(lux_linux_component_spec(LUX_COMP_NAV_ITEM, m)->default_height_px == 36);
}

static void test_settings_7_and_slots_7(void) {
    CHECK(lux_linux_settings_page_count() == 7);
    for (int i = 0; i < LUX_SETTINGS_PAGE_COUNT; ++i) {
        const LuxSettingsPageSpec *pg = lux_linux_settings_page_get((LuxSettingsPageId)i);
        CHECK(pg != NULL);
        CHECK(pg->sticky_header);
        CHECK(pg->preserve_scroll);
        CHECK(pg->forbid_sb_foot_duplicate);
        CHECK(pg->field_count >= 3 && pg->fields != NULL);
    }
    CHECK_STR_EQ(lux_linux_mcp_perm_key(LUX_PERM_DENY_ALL), "deny_all");
    CHECK_STR_EQ(lux_linux_mcp_perm_key(LUX_PERM_READ_ONLY), "read_only");
    CHECK_STR_EQ(lux_linux_mcp_perm_key(LUX_PERM_ASK_APPROVAL), "ask_approval");
    CHECK_STR_EQ(lux_linux_mcp_perm_key(LUX_PERM_FULL_ACCESS), "full_access");

    /* 7 app-specific native slots */
    CHECK(LUX_APP_COUNT == 7);
    const LuxNativeSlotSpec *ori = lux_linux_slot_spec_get(LUX_APP_ORI);
    const LuxNativeSlotSpec *emo = lux_linux_slot_spec_get(LUX_APP_EMO);
    const LuxNativeSlotSpec *flx = lux_linux_slot_spec_get(LUX_APP_FLX);
    const LuxNativeSlotSpec *mgo = lux_linux_slot_spec_get(LUX_APP_MGO);
    const LuxNativeSlotSpec *sen = lux_linux_slot_spec_get(LUX_APP_SEN);
    const LuxNativeSlotSpec *jvs = lux_linux_slot_spec_get(LUX_APP_JVS);
    const LuxNativeSlotSpec *neo = lux_linux_slot_spec_get(LUX_APP_NEO);

    CHECK(ori->uses_ibus && ori->uses_overlay);
    CHECK(emo->uses_overlay && !emo->uses_webkitgtk);
    CHECK(flx->uses_glarea);
    CHECK(mgo->uses_glarea && mgo->uses_overlay);
    CHECK(sen->uses_webkitgtk);
    CHECK(jvs->uses_glarea && jvs->uses_overlay);
    CHECK(neo->uses_glarea && neo->uses_overlay);
    for (int i = 0; i < LUX_APP_COUNT; ++i) {
        CHECK(lux_linux_slot_spec_get((LuxAppId)i)->opaque_canvas_required);
    }
}

int main(void) {
    test_tokens_ssot();
    test_dynamic_gtk_css();
    test_shell_paned_and_sb_foot();
    test_flock_single_instance_ipc();
    test_sni_tray_and_mono_icon();
    test_components_14();
    test_settings_7_and_slots_7();
    printf("PASS: test_lux_linux_core (%d checks passed)\n", g_checks);
    return 0;
}
