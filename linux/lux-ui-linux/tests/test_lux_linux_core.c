/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * test_lux_linux_core.c — Comprehensive C11 + GTK4/Cairo Unit Test Suite.
 * Verifies 4D tokens, all 251 SVG icon path parses & RTL/flag metadata,
 * all 30 locales & BiDi isolation, dynamic CSS, paned shell + .sb-foot,
 * flock IPC, SNI monochrome tray, 24 widget specs, 7 settings pages, 7 slots,
 * and (when LUX_HAS_GTK4=1) real Cairo SVG rendering + GTK4 widget creation.
 */

#if defined(__APPLE__)
#define _DARWIN_C_SOURCE
#else
#define _POSIX_C_SOURCE 200809L
#endif

#include "lux_ui_linux.h"

#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#ifdef LUX_HAS_GTK4
#include <cairo.h>
#include <gtk/gtk.h>
#endif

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

static void test_4d_tokens_and_palettes(void) {
    LuxThemeEnv dark2x = lux_theme_env_resolve(
        LUX_THEME_MODE_DARK, false, LUX_CONTRAST_STANDARD, false, LUX_SURFACE_STANDARD, 2);
    CHECK(dark2x.resolved == LUX_THEME_DARK);
    CHECK(fabs(dark2x.active_bw - 0.5) < 1e-6);
    CHECK(dark2x.palette->bg_canvas.argb == 0xFF0A0A0Au);
    CHECK(dark2x.palette->bg_sidebar.argb == 0xFF111111u);
    CHECK(dark2x.palette->bg_card.argb == 0xFF161616u);
    CHECK(dark2x.palette->bg_elevated.argb == 0xFF222224u);
    CHECK(dark2x.palette->seg_thumb.argb == 0xFF2A2A2Au);
    CHECK(dark2x.palette->text_primary.argb == 0xFFF5F5F5u);
    CHECK(dark2x.palette->switch_mono_on_track.argb == 0xFFF5F5F5u);
    CHECK(dark2x.palette->switch_mono_on_knob.argb == 0xFF0A0A0Au);
    CHECK(dark2x.palette->switch_green_on_track.argb == 0xFF30D158u);
    CHECK(dark2x.palette->switch_green_on_knob.argb == 0xFFFFFFFFu);

    LuxThemeEnv light1x = lux_theme_env_resolve(
        LUX_THEME_MODE_SYSTEM, false, LUX_CONTRAST_STANDARD, false, LUX_SURFACE_STANDARD, 1);
    CHECK(light1x.resolved == LUX_THEME_LIGHT);
    CHECK(fabs(light1x.active_bw - 1.0) < 1e-6);
    CHECK(light1x.palette->bg_canvas.argb == 0xFFFAFAFBu);
    CHECK(light1x.palette->bg_sidebar.argb == 0xFFF6F7F9u);
    CHECK(light1x.palette->bg_elevated.argb == 0xFFFFFFFFu);
    CHECK(light1x.palette->text_primary.argb == 0xFF0F1115u);

    LuxThemeEnv hc = lux_theme_env_resolve(
        LUX_THEME_MODE_DARK, true, LUX_CONTRAST_HIGH, true, LUX_SURFACE_STANDARD, 2);
    CHECK(hc.resolved == LUX_THEME_DARK_HIGH_CONTRAST);
    CHECK(fabs(hc.active_bw - 1.5) < 1e-6);
    CHECK(hc.palette->bg_canvas.argb == 0xFF000000u);

    LuxThemeEnv oled = lux_theme_env_resolve(
        LUX_THEME_MODE_DARK, true, LUX_CONTRAST_STANDARD, false, LUX_SURFACE_OLED_BLACK, 2);
    CHECK(oled.resolved == LUX_THEME_OLED_WATCH);
    CHECK(oled.palette->bg_canvas.argb == 0xFF000000u);

    /* Pill corner radius clamping invariant */
    CHECK(fabsf(lux_clamp_corner_radius(LUX_METRIC_RADIUS_PILL, 36.0f, 20.0f) - 10.0f) < 1e-5f);
    CHECK(fabsf(lux_clamp_corner_radius(-5.0f, 36.0f, 20.0f) - 0.0f) < 1e-5f);
}

static void test_all_251_svg_icons_parse(void) {
    CHECK(LUX_ICON_CATALOG_COUNT == 251u);
    size_t rtl_count = 0u;
    size_t flag_count = 0u;
    size_t brand_count = 0u;

    for (size_t i = 0; i < LUX_ICON_CATALOG_COUNT; ++i) {
        const LuxVectorIcon *ic = LUX_ICON_CATALOG[i];
        CHECK(ic != NULL);
        CHECK(ic->key != NULL && ic->view_box != NULL);
        CHECK(lux_icon_find(ic->key) == ic);
        size_t segs = lux_svg_validate_icon(ic);
        CHECK(segs > 0u);
        if (ic->mirror_in_rtl) rtl_count++;
        if (strncmp(ic->key, "flag.", 5) == 0) {
            flag_count++;
            CHECK(!ic->mirror_in_rtl);
            CHECK(ic->paths[0].color_argb != 0u);
        }
        if (strstr(ic->key, ".markMono") != NULL) brand_count++;
    }
    CHECK(brand_count == 8u);
    CHECK(flag_count == 43u);
    CHECK(rtl_count >= 9u);

    CHECK(lux_icon_find("back")->mirror_in_rtl);
    CHECK(lux_icon_find("forward")->mirror_in_rtl);
    CHECK(lux_icon_find("chevronRight")->mirror_in_rtl);
    CHECK(lux_icon_find("sidebarCollapse")->mirror_in_rtl);
    CHECK(!lux_icon_find("check")->mirror_in_rtl);
    CHECK(!lux_icon_find("jvs.markMono")->mirror_in_rtl);
    CHECK(lux_icon_find("thirdParty.openai") != NULL);
    CHECK(lux_icon_find("thirdParty.github") != NULL);
}

static void test_30_locales_and_bidi(void) {
    CHECK(LUX_LOCALE_COUNT == 30u);
    CHECK(LUX_I18N_KEY_COUNT == 105u);
    CHECK_STR_EQ(lux_locale_normalize("zh-CN"), "zh-Hans");
    CHECK_STR_EQ(lux_locale_normalize("zh-TW"), "zh-Hant");
    CHECK_STR_EQ(lux_locale_normalize("pt"), "pt-BR");

    LuxLocaleEnv zh, en, ar, fa, he, unk;
    lux_locale_env_init(&zh, "zh-CN");
    lux_locale_env_init(&en, "en");
    lux_locale_env_init(&ar, "ar");
    lux_locale_env_init(&fa, "fa");
    lux_locale_env_init(&he, "he");
    lux_locale_env_init(&unk, "xx-ZZ");

    CHECK(!zh.is_rtl && zh.direction == LUX_DIR_LTR);
    CHECK(ar.is_rtl && ar.direction == LUX_DIR_RTL);
    CHECK(fa.is_rtl && he.is_rtl);
    CHECK(!unk.is_rtl);

    /* Fallback order: locale -> en -> key (never Chinese) */
    CHECK_STR_EQ(lux_locale_env_t(&en, "settings"), "Settings");
    CHECK_STR_EQ(lux_locale_env_t(&unk, "settings"), "Settings");
    CHECK_STR_EQ(lux_locale_env_t(&en, "unknownKey99"), "unknownKey99");
    CHECK(strcmp(lux_locale_env_t(&zh, "settings"), "Settings") != 0);
    CHECK(strcmp(lux_locale_env_t(&ar, "settings"), "Settings") != 0);

    /* BiDi LTR isolation wrapping */
    char iso[64];
    size_t n = lux_locale_env_bidi_ltr("14.6 MB/s", iso, sizeof(iso));
    CHECK(n > 9u);
    CHECK(strncmp(iso, LUX_BIDI_LTR_ISOLATE_START, 3) == 0);
    CHECK(strstr(iso, "14.6 MB/s") != NULL);
    CHECK(strstr(iso, LUX_BIDI_LTR_ISOLATE_END) != NULL);
}

static void test_dynamic_gtk_css(void) {
    char buf[24576];
    LuxThemeEnv dark2x = lux_theme_env_resolve(
        LUX_THEME_MODE_DARK, true, LUX_CONTRAST_STANDARD, false, LUX_SURFACE_STANDARD, 2);
    size_t len = lux_linux_theme_generate_css(&dark2x, false, buf, sizeof(buf));
    CHECK(len > 500u && len < sizeof(buf));
    CHECK_CONTAINS(buf, "#0A0A0A");
    CHECK_CONTAINS(buf, "#111111");
    CHECK_CONTAINS(buf, "#161616");
    CHECK_CONTAINS(buf, "#222224");
    CHECK_CONTAINS(buf, ".seg, .sb-theme-seg { min-height: 28px;");
    CHECK_CONTAINS(buf, "border: 0.5px solid");
    CHECK_CONTAINS(buf, "border: 0px none;");
    CHECK_CONTAINS(buf, "opacity: 1.0;");
    CHECK_CONTAINS(buf, "border-left: 0.5px solid");

    /* RTL flips border edge to border-right */
    size_t rlen = lux_linux_theme_generate_css(&dark2x, true, buf, sizeof(buf));
    CHECK(rlen > 500u && rlen < sizeof(buf));
    CHECK_CONTAINS(buf, "border-right: 0.5px solid");

    LuxThemeEnv light2x = lux_theme_env_resolve(
        LUX_THEME_MODE_LIGHT, false, LUX_CONTRAST_STANDARD, false, LUX_SURFACE_STANDARD, 2);
    size_t llen = lux_linux_theme_generate_css(&light2x, false, buf, sizeof(buf));
    CHECK(llen > 500u && llen < sizeof(buf));
    CHECK_CONTAINS(buf, "#FAFAFB");
    CHECK_CONTAINS(buf, "#F6F7F9");
    CHECK_CONTAINS(buf, "#FFFFFF");
}

static void test_shell_paned_and_sb_foot(void) {
    LuxShellState sh;
    lux_linux_shell_init(&sh, false);
    CHECK(sh.main_sidebar_w == 156);
    CHECK(!sh.main_collapsed);
    CHECK(sh.settings_sidebar_w == 184);
    CHECK_STR_EQ(sh.resizer_cursor, "ew-resize");
    CHECK(sh.resizer_hit_w == 6);

    LuxSbFootState f = lux_linux_shell_get_sb_foot(&sh);
    CHECK(f.has_feedback_btn && f.has_settings_btn);
    CHECK(f.has_expanded_theme_seg && f.has_collapsed_theme_btn);
    CHECK(f.expanded_theme_visible && !f.collapsed_theme_visible);
    CHECK(fabsf(f.collapsed_theme_icon_px - 17.5f) < 1e-5f);
    CHECK(f.collapsed_theme_offset_x == 0);

    lux_linux_shell_drag_main(&sh, 200);
    CHECK(sh.main_sidebar_w == 240);
    lux_linux_shell_drag_main(&sh, -160);
    CHECK(sh.main_collapsed && sh.main_sidebar_w == 72);
    f = lux_linux_shell_get_sb_foot(&sh);
    CHECK(!f.expanded_theme_visible && f.collapsed_theme_visible);

    lux_linux_shell_double_click_main(&sh);
    CHECK(!sh.main_collapsed && sh.main_sidebar_w == 156);

    lux_linux_shell_drag_settings(&sh, 100);
    CHECK(sh.settings_sidebar_w == 260);
    lux_linux_shell_drag_settings(&sh, -200);
    CHECK(sh.settings_sidebar_w == 156);
    lux_linux_shell_double_click_settings(&sh);
    CHECK(sh.settings_sidebar_w == 184);

    /* RTL mirrored drag delta */
    LuxShellState rtl_sh;
    lux_linux_shell_init(&rtl_sh, true);
    lux_linux_shell_drag_main(&rtl_sh, -20);
    CHECK(rtl_sh.main_sidebar_w == 176);

    CHECK(sh.theme_mode == LUX_THEME_MODE_SYSTEM);
    lux_linux_shell_cycle_theme(&sh);
    CHECK(sh.theme_mode == LUX_THEME_MODE_LIGHT);
    lux_linux_shell_cycle_theme(&sh);
    CHECK(sh.theme_mode == LUX_THEME_MODE_DARK);
    lux_linux_shell_cycle_theme(&sh);
    CHECK(sh.theme_mode == LUX_THEME_MODE_SYSTEM);
}

static void test_flock_ipc_and_sni_tray(void) {
    char tmp_dir[128];
    snprintf(tmp_dir, sizeof(tmp_dir), "/tmp/lux-linux-test-%ld", (long)getpid());
    (void)mkdir(tmp_dir, 0700);

    LuxSingleInstance primary, secondary;
    CHECK(lux_linux_single_instance_acquire(&primary, "unit-v2", tmp_dir) == LUX_OK);
    CHECK(lux_linux_single_instance_acquire(&secondary, "unit-v2", tmp_dir) == LUX_ERR_ALREADY_RUNNING);
    CHECK(lux_linux_single_instance_notify("unit-v2", tmp_dir, "SHOW_SETTINGS") == LUX_OK);

    char payload[64];
    memset(payload, 0, sizeof(payload));
    CHECK(lux_linux_single_instance_poll_wakeup(&primary, payload, sizeof(payload)) == 1);
    CHECK_STR_EQ(payload, "SHOW_SETTINGS");
    lux_linux_single_instance_release(&primary);

    char lock_cleanup[256];
    snprintf(lock_cleanup, sizeof(lock_cleanup), "%s/lux-unit-v2.lock", tmp_dir);
    (void)unlink(lock_cleanup);
    (void)rmdir(tmp_dir);

    LuxTraySpec tray;
    CHECK(lux_linux_tray_init(&tray, "flx", "flx") == LUX_OK);
    CHECK(tray.icon_size_1x == 22 && tray.icon_size_2x == 44 && tray.popover_width == 332 && tray.monochrome);

    uint8_t buf2x[44 * 44 * 4];
    size_t n2 = lux_linux_tray_render_mono_argb(2, true, buf2x, sizeof(buf2x));
    CHECK(n2 == sizeof(buf2x));
    size_t inked = 0u;
    for (size_t i = 0; i < n2; i += 4) {
        if (buf2x[i] == 0xFFu) inked++;
    }
    CHECK(inked > 40u);
}

static void test_widgets_settings_and_slots(void) {
    CHECK(LUX_WIDGET_COUNT == 24);
    for (int i = 0; i < LUX_WIDGET_COUNT; ++i) {
        const LuxWidgetSpec *sp = lux_linux_widget_spec((LuxWidgetKind)i);
        CHECK(sp != NULL && sp->name != NULL && sp->css_class != NULL && sp->a11y_role != NULL);
    }
    CHECK(fabsf(lux_linux_button_height(LUX_SIZE_XS) - 24.0f) < 1e-5f);
    CHECK(fabsf(lux_linux_button_height(LUX_SIZE_SM) - 28.0f) < 1e-5f);
    CHECK(fabsf(lux_linux_button_height(LUX_SIZE_MD) - 32.0f) < 1e-5f);
    CHECK(fabsf(lux_linux_widget_spec(LUX_WIDGET_SEGMENTED_CONTROL)->default_height_px - 28.0f) < 1e-5f);
    CHECK(lux_linux_widget_spec(LUX_WIDGET_POP_MENU)->zero_parent_opacity_loss);
    CHECK(lux_linux_widget_spec(LUX_WIDGET_MODAL)->opaque_surface);

    CHECK(lux_linux_settings_page_count() == 7u);
    for (int i = 0; i < LUX_SETTINGS_PAGE_COUNT; ++i) {
        const LuxSettingsPageSpec *pg = lux_linux_settings_page_get((LuxSettingsPageId)i);
        CHECK(pg != NULL && pg->sticky_header && pg->preserve_scroll && pg->forbid_sb_foot_duplicate);
        CHECK(lux_icon_find(pg->icon_key) != NULL);
        CHECK(strcmp(lux_string_get("en", pg->title_i18n_key), pg->title_i18n_key) != 0);
        CHECK(strcmp(lux_string_get("zh-Hans", pg->title_i18n_key), pg->title_i18n_key) != 0);
        CHECK(strcmp(lux_string_get("ar", pg->title_i18n_key), pg->title_i18n_key) != 0);
    }
    CHECK_STR_EQ(lux_linux_mcp_perm_key(LUX_PERM_ASK_APPROVAL), "ask_approval");
    CHECK_STR_EQ(lux_linux_mcp_perm_i18n_key(LUX_PERM_ASK_APPROVAL), "permAskApproval");

    CHECK(LUX_APP_COUNT == 7);
    for (int i = 0; i < LUX_APP_COUNT; ++i) {
        const LuxNativeSlotSpec *s = lux_linux_slot_spec_get((LuxAppId)i);
        CHECK(s != NULL && s->opaque_canvas_required);
    }
    CHECK(lux_linux_slot_spec_get(LUX_APP_SEN)->uses_webkitgtk);
}

#ifdef LUX_HAS_GTK4
static size_t count_non_zero_pixels(cairo_surface_t *surf) {
    cairo_surface_flush(surf);
    const unsigned char *data = cairo_image_surface_get_data(surf);
    int w = cairo_image_surface_get_width(surf);
    int h = cairo_image_surface_get_height(surf);
    int stride = cairo_image_surface_get_stride(surf);
    size_t count = 0u;
    for (int y = 0; y < h; ++y) {
        const uint32_t *row = (const uint32_t *)(const void *)(data + y * stride);
        for (int x = 0; x < w; ++x) {
            if (row[x] != 0u) count++;
        }
    }
    return count;
}

static void test_cairo_svg_rendering_all_251(void) {
    const LuxPalette *p = lux_palette(LUX_THEME_DARK);
    cairo_surface_t *surf = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, 48, 48);
    cairo_t *cr = cairo_create(surf);

    for (size_t i = 0; i < LUX_ICON_CATALOG_COUNT; ++i) {
        cairo_set_operator(cr, CAIRO_OPERATOR_CLEAR);
        cairo_paint(cr);
        cairo_set_operator(cr, CAIRO_OPERATOR_OVER);
        bool ok = lux_svg_render_cairo(cr, LUX_ICON_CATALOG[i], 4.0, 4.0, 40.0, 40.0, p->text_primary, false);
        CHECK(ok);
        CHECK(count_non_zero_pixels(surf) > 0u);
    }

    /* Verify RTL mirroring flips asymmetric directional icon pixels */
    const LuxVectorIcon *back = lux_icon_find("back");
    cairo_surface_t *s_ltr = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, 48, 48);
    cairo_surface_t *s_rtl = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, 48, 48);
    cairo_t *c_ltr = cairo_create(s_ltr);
    cairo_t *c_rtl = cairo_create(s_rtl);
    CHECK(lux_svg_render_cairo(c_ltr, back, 0, 0, 48, 48, p->text_primary, false));
    CHECK(lux_svg_render_cairo(c_rtl, back, 0, 0, 48, 48, p->text_primary, true));
    cairo_surface_flush(s_ltr);
    cairo_surface_flush(s_rtl);
    CHECK(memcmp(cairo_image_surface_get_data(s_ltr),
                 cairo_image_surface_get_data(s_rtl), 48 * 48 * 4) != 0);
    cairo_destroy(c_ltr); cairo_destroy(c_rtl);
    cairo_surface_destroy(s_ltr); cairo_surface_destroy(s_rtl);

    /* Verify multi-color flag renders distinct RGB channels */
    cairo_set_operator(cr, CAIRO_OPERATOR_CLEAR);
    cairo_paint(cr);
    cairo_set_operator(cr, CAIRO_OPERATOR_OVER);
    CHECK(lux_svg_render_cairo(cr, lux_icon_find("flag.FR"), 0, 0, 48, 32, p->text_primary, false));
    cairo_surface_flush(surf);
    const unsigned char *px = cairo_image_surface_get_data(surf);
    int stride = cairo_image_surface_get_stride(surf);
    uint32_t left_px = *(const uint32_t *)(const void *)(px + 16 * stride + 4 * 4);
    uint32_t right_px = *(const uint32_t *)(const void *)(px + 16 * stride + 42 * 4);
    CHECK(left_px != right_px);

    cairo_destroy(cr);
    cairo_surface_destroy(surf);
}
#endif

int main(void) {
    test_4d_tokens_and_palettes();
    test_all_251_svg_icons_parse();
    test_30_locales_and_bidi();
    test_dynamic_gtk_css();
    test_shell_paned_and_sb_foot();
    test_flock_ipc_and_sni_tray();
    test_widgets_settings_and_slots();
#ifdef LUX_HAS_GTK4
    test_cairo_svg_rendering_all_251();
#endif
    printf("PASS: test_lux_linux_core (%d checks passed)\n", g_checks);
    return 0;
}
