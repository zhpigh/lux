/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_showcase_linux.c — Native GTK4 Showcase & 2x Visual Proof Capturer.
 * Supports `--capture-proofs <out_dir>` to render all 6 Gate-6 Retina PNGs
 * (1920x1200 @ 2x) directly from real GTK4 + Cairo render nodes.
 */

#include "lux_ui_linux.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>

static GtkWidget *lux_showcase_build_canvas(const LuxEnv *env) {
    const LuxLocaleEnv *l = &env->locale;
    const LuxPalette *p = env->theme.palette;

    GtkWidget *body = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_start(body, (int)LUX_METRIC_SPACE5);
    gtk_widget_set_margin_end(body, (int)LUX_METRIC_SPACE5);
    gtk_widget_set_margin_bottom(body, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_hexpand(body, TRUE);
    gtk_widget_set_vexpand(body, TRUE);

    /* Top Header Toolbar */
    GtkWidget *hdr = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    GtkWidget *title = gtk_label_new("Lux UI v2.0 Linux GTK4");
    gtk_widget_add_css_class(title, "lux-title");
    gtk_widget_set_halign(title, GTK_ALIGN_START);
    gtk_widget_set_hexpand(title, TRUE);
    gtk_box_append(GTK_BOX(hdr), title);

    GtkWidget *search = (GtkWidget *)lux_gtk_text_input_new(env, lux_locale_env_t(l, "search"), NULL, true, false);
    gtk_widget_set_size_request(search, 180, -1);
    gtk_box_append(GTK_BOX(hdr), search);
    gtk_box_append(GTK_BOX(hdr), (GtkWidget *)lux_gtk_keycap_new(env, "Ctrl+K"));
    gtk_box_append(GTK_BOX(hdr), (GtkWidget *)lux_gtk_button_new(env, lux_locale_env_t(l, "apply"), "check", LUX_BTN_PRIMARY, LUX_SIZE_SM, NULL, NULL));
    gtk_box_append(GTK_BOX(hdr), (GtkWidget *)lux_gtk_avatar_new(env, "LX", 30.0f, "thirdParty.feishu"));
    gtk_box_append(GTK_BOX(body), hdr);

    /* Row 1: 2 equal-width cards (Switches & Controls | AI Quota & Effort) */
    GtkWidget *row1 = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE3);
    gtk_box_set_homogeneous(GTK_BOX(row1), TRUE);

    /* Card 1A: Controls, Dual-Semantic Switches, Segmented, FilterBar, StatusDots */
    GtkWidget *c1 = (GtkWidget *)lux_gtk_card_new(env, false);
    GtkWidget *c1_in = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_start(c1_in, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_end(c1_in, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_top(c1_in, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_bottom(c1_in, (int)LUX_METRIC_SPACE3);

    GtkWidget *c1_t = gtk_label_new(lux_locale_env_t(l, "settingsGeneral"));
    gtk_widget_add_css_class(c1_t, "lux-section");
    gtk_widget_set_halign(c1_t, GTK_ALIGN_START);
    gtk_box_append(GTK_BOX(c1_in), c1_t);

    GtkWidget *sw_row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE3);
    gtk_box_append(GTK_BOX(sw_row), (GtkWidget *)lux_gtk_switch_new(env, true, LUX_SWITCH_SEMANTIC_GREEN, false, NULL, NULL));
    GtkWidget *sw_lbl1 = gtk_label_new(lux_locale_env_t(l, "aiAssistant"));
    gtk_widget_add_css_class(sw_lbl1, "lux-sub");
    gtk_box_append(GTK_BOX(sw_row), sw_lbl1);
    gtk_box_append(GTK_BOX(sw_row), (GtkWidget *)lux_gtk_switch_new(env, true, LUX_SWITCH_MONOCHROME, false, NULL, NULL));
    GtkWidget *sw_lbl2 = gtk_label_new(lux_locale_env_t(l, "launchAtLogin"));
    gtk_widget_add_css_class(sw_lbl2, "lux-sub");
    gtk_box_append(GTK_BOX(sw_row), sw_lbl2);
    gtk_box_append(GTK_BOX(sw_row), (GtkWidget *)lux_gtk_switch_new(env, false, LUX_SWITCH_MONOCHROME, true, NULL, NULL));
    gtk_box_append(GTK_BOX(c1_in), sw_row);

    const char *mcp_tabs[3] = { lux_locale_env_t(l, "tabMcp"), lux_locale_env_t(l, "tabCli"), lux_locale_env_t(l, "tabPermissions") };
    gtk_box_append(GTK_BOX(c1_in), (GtkWidget *)lux_gtk_segmented_new(env, mcp_tabs, NULL, 3u, 0, NULL, NULL));

    const char *flts[4] = { lux_locale_env_t(l, "opLogAll"), lux_locale_env_t(l, "opLogHuman"), lux_locale_env_t(l, "opLogAi"), lux_locale_env_t(l, "opLogHighRisk") };
    gtk_box_append(GTK_BOX(c1_in), (GtkWidget *)lux_gtk_filter_bar_new(env, flts, 4u, 0, NULL, NULL));

    GtkWidget *dots = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_box_append(GTK_BOX(dots), (GtkWidget *)lux_gtk_status_dot_new(env, LUX_TONE_SUCCESS, 6.0f));
    gtk_box_append(GTK_BOX(dots), (GtkWidget *)lux_gtk_badge_new(env, lux_locale_env_t(l, "tvConnected"), LUX_TONE_SUCCESS));
    gtk_box_append(GTK_BOX(dots), (GtkWidget *)lux_gtk_status_dot_new(env, LUX_TONE_INFO, 6.0f));
    gtk_box_append(GTK_BOX(dots), (GtkWidget *)lux_gtk_badge_new(env, lux_locale_env_t(l, "permAskApproval"), LUX_TONE_INFO));
    gtk_box_append(GTK_BOX(dots), (GtkWidget *)lux_gtk_status_dot_new(env, LUX_TONE_WARNING, 6.0f));
    gtk_box_append(GTK_BOX(dots), (GtkWidget *)lux_gtk_badge_new(env, lux_locale_env_t(l, "quotaCooldown"), LUX_TONE_WARNING));
    gtk_box_append(GTK_BOX(c1_in), dots);

    gtk_box_append(GTK_BOX(c1), c1_in);
    gtk_box_append(GTK_BOX(row1), c1);

    /* Card 1B: AI Quota Ring, 4-Level Thinking Slider, Provider Logos & BiDi Metrics */
    GtkWidget *c2 = (GtkWidget *)lux_gtk_card_new(env, false);
    GtkWidget *c2_in = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_start(c2_in, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_end(c2_in, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_top(c2_in, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_bottom(c2_in, (int)LUX_METRIC_SPACE3);

    GtkWidget *c2_top = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE3);
    gtk_box_append(GTK_BOX(c2_top), (GtkWidget *)lux_gtk_quota_ring_new(env, 0.84f, 44.0f, LUX_TONE_SUCCESS, "84%"));
    GtkWidget *c2_meta = gtk_box_new(GTK_ORIENTATION_VERTICAL, 2);
    gtk_widget_set_hexpand(c2_meta, TRUE);
    GtkWidget *c2_t = gtk_label_new(lux_locale_env_t(l, "settingsAiModels"));
    gtk_widget_add_css_class(c2_t, "lux-section");
    gtk_widget_set_halign(c2_t, GTK_ALIGN_START);
    char rate_iso[48];
    lux_locale_env_bidi_ltr("14.6 MB/s  |  50K  |  v2.0.0", rate_iso, sizeof(rate_iso));
    GtkWidget *c2_r = gtk_label_new(rate_iso);
    gtk_widget_add_css_class(c2_r, "lux-mono");
    gtk_widget_add_css_class(c2_r, "lux-muted");
    gtk_widget_set_halign(c2_r, GTK_ALIGN_START);
    gtk_box_append(GTK_BOX(c2_meta), c2_t);
    gtk_box_append(GTK_BOX(c2_meta), c2_r);
    gtk_box_append(GTK_BOX(c2_top), c2_meta);
    gtk_box_append(GTK_BOX(c2_in), c2_top);

    gtk_box_append(GTK_BOX(c2_in), (GtkWidget *)lux_gtk_thinking_slider_new(env, 2, NULL, NULL));
    GtkWidget *prog = (GtkWidget *)lux_gtk_progress_bar_new(env, 0.72f, LUX_TONE_INFO);
    gtk_widget_set_margin_top(prog, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_bottom(prog, (int)LUX_METRIC_SPACE1);
    gtk_box_append(GTK_BOX(c2_in), prog);

    static const char *tp_icons[7] = {
        "thirdParty.openai", "thirdParty.anthropic", "thirdParty.gemini",
        "thirdParty.deepseek", "thirdParty.ollama", "thirdParty.github", "thirdParty.cursor"
    };
    GtkWidget *tp_row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE3);
    for (int i = 0; i < 7; ++i) {
        gtk_box_append(GTK_BOX(tp_row), (GtkWidget *)lux_gtk_icon_new(tp_icons[i], 18.0f, p->text_secondary, false));
    }
    gtk_box_append(GTK_BOX(c2_in), tp_row);

    gtk_box_append(GTK_BOX(c2), c2_in);
    gtk_box_append(GTK_BOX(row1), c2);
    gtk_box_append(GTK_BOX(body), row1);

    /* Row 2: 251-SVG Vector Showcase (Spirits + RTL Icons + Country Flags) & QR/Toast */
    GtkWidget *row2 = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE3);
    gtk_box_set_homogeneous(GTK_BOX(row2), TRUE);

    GtkWidget *c3 = (GtkWidget *)lux_gtk_card_new(env, false);
    GtkWidget *c3_in = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_start(c3_in, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_end(c3_in, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_top(c3_in, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_bottom(c3_in, (int)LUX_METRIC_SPACE3);

    static const char *spirits[8] = {
        "ori.markMono", "emo.markMono", "flx.markMono", "mgo.markMono",
        "mgo-mirror.markMono", "sen.markMono", "jvs.markMono", "neo.markMono"
    };
    GtkWidget *sp_row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE3);
    for (int i = 0; i < 8; ++i) {
        gtk_box_append(GTK_BOX(sp_row), (GtkWidget *)lux_gtk_icon_new(spirits[i], 24.0f, p->text_primary, false));
    }
    gtk_box_append(GTK_BOX(c3_in), sp_row);

    static const char *rtl_icons[8] = {
        "back", "forward", "chevronRight", "sidebarCollapse",
        "send", "reply", "undo", "externalLink"
    };
    GtkWidget *dir_row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE3);
    for (int i = 0; i < 8; ++i) {
        gtk_box_append(GTK_BOX(dir_row), (GtkWidget *)lux_gtk_icon_new(rtl_icons[i], 18.0f, p->text_secondary, l->is_rtl));
    }
    gtk_box_append(GTK_BOX(c3_in), dir_row);

    static const char *flags[10] = {
        "flag.CN", "flag.US", "flag.JP", "flag.GB", "flag.DE",
        "flag.FR", "flag.KR", "flag.AE", "flag.IL", "flag.SG"
    };
    GtkWidget *fl_row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    for (int i = 0; i < 10; ++i) {
        gtk_box_append(GTK_BOX(fl_row), (GtkWidget *)lux_gtk_icon_new(flags[i], 24.0f, p->text_primary, false));
    }
    gtk_box_append(GTK_BOX(c3_in), fl_row);

    const char *thdrs[3] = { "MCP", lux_locale_env_t(l, "tabPermissions"), lux_locale_env_t(l, "quotaRemaining") };
    const char *tcells[6] = {
        "lux.core", lux_locale_env_t(l, "permReadOnly"), "99.8%",
        "lux.sync", lux_locale_env_t(l, "permAskApproval"), "84.0%"
    };
    gtk_box_append(GTK_BOX(c3_in), (GtkWidget *)lux_gtk_table_new(env, thdrs, 3u, tcells, 2u));
    gtk_box_append(GTK_BOX(c3), c3_in);
    gtk_box_append(GTK_BOX(row2), c3);

    /* Card 2B: QR Pairing + MarkdownView + Opaque Toast */
    GtkWidget *c4 = (GtkWidget *)lux_gtk_card_new(env, false);
    GtkWidget *c4_in = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_start(c4_in, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_end(c4_in, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_top(c4_in, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_bottom(c4_in, (int)LUX_METRIC_SPACE3);

    GtkWidget *qr_row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE3);
    gtk_box_append(GTK_BOX(qr_row), (GtkWidget *)lux_gtk_qr_code_new(env, "lux://pair/linux-v2.0", 96));
    GtkWidget *md = (GtkWidget *)lux_gtk_markdown_view_new(
        env, "# Lux GTK4 Native\n- 251 Cairo SVG Paths\n- 30 Locales & Full RTL\n`opacity: 1.0`");
    gtk_widget_set_hexpand(md, TRUE);
    gtk_box_append(GTK_BOX(qr_row), md);
    gtk_box_append(GTK_BOX(c4_in), qr_row);

    gtk_box_append(GTK_BOX(c4_in), (GtkWidget *)lux_gtk_toast_new(
        env, LUX_TONE_SUCCESS, lux_locale_env_t(l, "aboutUpToDate"),
        lux_locale_env_t(l, "undo"), 0, NULL, NULL));

    gtk_box_append(GTK_BOX(c4), c4_in);
    gtk_box_append(GTK_BOX(row2), c4);
    gtk_box_append(GTK_BOX(body), row2);
    return body;
}

static GtkWidget *lux_showcase_build_root(LuxShellState *shell, const LuxEnv *env, bool settings_mode) {
    if (settings_mode) {
        return (GtkWidget *)lux_linux_settings_split_create_gtk(
            shell, env, LUX_SETTINGS_AI_MODELS, NULL);
    }
    const LuxLocaleEnv *l = &env->locale;
    GtkWidget *nav = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE1);
    gtk_box_append(GTK_BOX(nav), (GtkWidget *)lux_gtk_nav_item_new(env, "home", lux_locale_env_t(l, "settingsGeneral"), true, false, NULL, NULL));
    gtk_box_append(GTK_BOX(nav), (GtkWidget *)lux_gtk_nav_item_new(env, "aiSpark", lux_locale_env_t(l, "settingsAiModels"), false, false, NULL, NULL));
    gtk_box_append(GTK_BOX(nav), (GtkWidget *)lux_gtk_nav_item_new(env, "settingsMcp", lux_locale_env_t(l, "settingsMcpCli"), false, false, NULL, NULL));
    gtk_box_append(GTK_BOX(nav), (GtkWidget *)lux_gtk_nav_item_new(env, "shield", lux_locale_env_t(l, "settingsPermissions"), false, false, NULL, NULL));
    gtk_box_append(GTK_BOX(nav), (GtkWidget *)lux_gtk_nav_item_new(env, "history", lux_locale_env_t(l, "settingsOpLog"), false, false, NULL, NULL));

    GtkWidget *canvas = lux_showcase_build_canvas(env);
    return (GtkWidget *)lux_linux_shell_create_gtk(shell, env, "jvs.markMono", "Lux", nav, canvas, NULL);
}

static void lux_pump_events(int iterations) {
    for (int i = 0; i < iterations; ++i) {
        while (g_main_context_iteration(NULL, FALSE)) {}
        g_usleep(4000);
    }
}

static bool lux_capture_one_proof(const char *out_path, LuxThemeMode theme_mode,
                                  const char *locale_code, bool settings_mode) {
    LuxEnv env;
    lux_env_init(&env, theme_mode, theme_mode != LUX_THEME_MODE_LIGHT, locale_code, 2);
    LuxShellState shell;
    lux_linux_shell_init(&shell, env.locale.is_rtl);
    shell.theme_mode = theme_mode;

    gtk_widget_set_default_direction(env.locale.is_rtl ? GTK_TEXT_DIR_RTL : GTK_TEXT_DIR_LTR);
    (void)lux_linux_theme_apply_gtk(gdk_display_get_default(), &env.theme, env.locale.is_rtl);

    GtkWidget *win = gtk_window_new();
    gtk_window_set_decorated(GTK_WINDOW(win), FALSE);
    gtk_widget_add_css_class(win, "lux-window");
    const int log_w = 960;
    const int log_h = 600;
    gtk_window_set_default_size(GTK_WINDOW(win), log_w, log_h);
    gtk_widget_set_size_request(win, log_w, log_h);

    GtkWidget *root = lux_showcase_build_root(&shell, &env, settings_mode);
    gtk_window_set_child(GTK_WINDOW(win), root);
    gtk_window_present(GTK_WINDOW(win));
    lux_pump_events(25);

    GdkPaintable *paintable = gtk_widget_paintable_new(win);
    GtkSnapshot *snap = gtk_snapshot_new();
    gdk_paintable_snapshot(paintable, snap, (double)log_w, (double)log_h);
    GskRenderNode *node = gtk_snapshot_free_to_node(snap);

    bool ok = false;
    if (node != NULL) {
        cairo_surface_t *surf = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, log_w * 2, log_h * 2);
        cairo_t *cr = cairo_create(surf);
        const LuxPalette *p = env.theme.palette;
        cairo_set_source_rgb(cr, (double)p->bg_canvas.r / 255.0,
                             (double)p->bg_canvas.g / 255.0,
                             (double)p->bg_canvas.b / 255.0);
        cairo_paint(cr);
        cairo_scale(cr, 2.0, 2.0);
        gsk_render_node_draw(node, cr);
        cairo_destroy(cr);
        cairo_surface_flush(surf);
        ok = (cairo_surface_write_to_png(surf, out_path) == CAIRO_STATUS_SUCCESS);
        cairo_surface_destroy(surf);
        gsk_render_node_unref(node);
    }

    g_object_unref(paintable);
    gtk_window_destroy(GTK_WINDOW(win));
    lux_pump_events(5);
    return ok;
}

static int run_capture_proofs(const char *out_dir) {
    if (!gtk_init_check()) {
        fprintf(stderr, "[lux-ui-linux] gtk_init_check failed (check DISPLAY/Xvfb)\n");
        return 1;
    }
    static const struct { const char *file; LuxThemeMode theme; const char *locale; bool settings; } specs[6] = {
        { "dark-zh.png",       LUX_THEME_MODE_DARK,  "zh-Hans", false },
        { "light-zh.png",      LUX_THEME_MODE_LIGHT, "zh-Hans", false },
        { "dark-en.png",       LUX_THEME_MODE_DARK,  "en",      false },
        { "light-en.png",      LUX_THEME_MODE_LIGHT, "en",      false },
        { "dark-ar-rtl.png",   LUX_THEME_MODE_DARK,  "ar",      false },
        { "settings-dark.png", LUX_THEME_MODE_DARK,  "zh-Hans", true  }
    };
    for (int i = 0; i < 6; ++i) {
        char path[512];
        snprintf(path, sizeof(path), "%s/%s", out_dir, specs[i].file);
        if (!lux_capture_one_proof(path, specs[i].theme, specs[i].locale, specs[i].settings)) {
            fprintf(stderr, "[lux-ui-linux] FAILED capturing %s\n", path);
            return 1;
        }
        printf("[lux-ui-linux] Captured 2x proof: %s (1920x1200)\n", path);
    }
    return 0;
}

static void on_activate(GtkApplication *gtk_app, gpointer user_data) {
    (void)user_data;
    LuxEnv env;
    lux_env_init(&env, LUX_THEME_MODE_DARK, true, "zh-Hans", 2);
    LuxShellState shell;
    lux_linux_shell_init(&shell, env.locale.is_rtl);

    GtkWidget *win = gtk_application_window_new(gtk_app);
    gtk_window_set_title(GTK_WINDOW(win), "Lux UI Linux GTK4 Showcase");
    gtk_window_set_default_size(GTK_WINDOW(win), (int)LUX_METRIC_WINDOW_DEFAULT_WIDTH, (int)LUX_METRIC_WINDOW_DEFAULT_HEIGHT);
    gtk_widget_set_size_request(win, (int)LUX_METRIC_WINDOW_MIN_WIDTH, (int)LUX_METRIC_WINDOW_MIN_HEIGHT);
    gtk_widget_add_css_class(win, "lux-window");
    (void)lux_linux_theme_apply_gtk(gdk_display_get_default(), &env.theme, env.locale.is_rtl);
    gtk_window_set_child(GTK_WINDOW(win), lux_showcase_build_root(&shell, &env, false));
    gtk_window_present(GTK_WINDOW(win));
}
#endif

#ifndef LUX_HAS_GTK4
static void print_headless_summary(void) {
    LuxEnv env;
    lux_env_init(&env, LUX_THEME_MODE_DARK, true, "zh-Hans", 2);
    LuxShellState shell;
    lux_linux_shell_init(&shell, false);
    LuxTraySpec tray;
    (void)lux_linux_tray_init(&tray, "lux-showcase", "Lux UI Showcase");
    size_t css_len = lux_linux_theme_generate_css(&env.theme, false, NULL, 0u);
    printf("[lux-ui-linux] ABI v%u | icons=%u | locales=%u | widgets=%d | settings=%zu | css=%zuB\n",
           LUX_LINUX_ABI_VERSION, LUX_ICON_CATALOG_COUNT, LUX_LOCALE_COUNT,
           LUX_WIDGET_COUNT, lux_linux_settings_page_count(), css_len);
}
#endif

int main(int argc, char **argv) {
    for (int i = 1; i + 1 < argc; ++i) {
        if (strcmp(argv[i], "--capture-proofs") == 0) {
#ifdef LUX_HAS_GTK4
            return run_capture_proofs(argv[i + 1]);
#else
            fprintf(stderr, "[lux-ui-linux] --capture-proofs requires LUX_HAS_GTK4=1\n");
            return 1;
#endif
        }
    }

    const char *runtime_dir = getenv("XDG_RUNTIME_DIR");
    LuxSingleInstance inst;
    LuxStatus lock_st = lux_linux_single_instance_acquire(&inst, "lux-showcase", runtime_dir);
    if (lock_st == LUX_ERR_ALREADY_RUNNING) {
        (void)lux_linux_single_instance_notify("lux-showcase", runtime_dir, "WAKEUP");
        return 0;
    }

    int exit_code = 0;
#ifdef LUX_HAS_GTK4
    GtkApplication *app = gtk_application_new("io.luxui.Showcase", G_APPLICATION_DEFAULT_FLAGS);
    g_signal_connect(app, "activate", G_CALLBACK(on_activate), NULL);
    exit_code = g_application_run(G_APPLICATION(app), argc, argv);
    g_object_unref(app);
#else
    (void)argc; (void)argv;
    print_headless_summary();
#endif

    lux_linux_single_instance_release(&inst);
    return exit_code;
}
