/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_showcase_linux.c — Native GTK4 Showcase & Headless Verification Binary.
 * Compiles with or without LUX_HAS_GTK4. Never steals user focus in headless mode.
 */

#include "lux_ui_linux.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>

typedef struct LuxShowcaseCtx {
    LuxShellState shell;
    LuxTokenSet tokens;
    LuxAppId app;
} LuxShowcaseCtx;

static void on_activate(GtkApplication *gtk_app, gpointer user_data) {
    LuxShowcaseCtx *ctx = (LuxShowcaseCtx *)user_data;
    const LuxMetricsTokens *m = ctx->tokens.metrics;

    GtkWidget *win = gtk_application_window_new(gtk_app);
    gtk_window_set_title(GTK_WINDOW(win), "Lux UI Linux GTK4 Showcase");
    gtk_window_set_default_size(GTK_WINDOW(win), m->window_default_w, m->window_default_h);
    gtk_widget_set_size_request(win, m->window_min_w, m->window_min_h);
    gtk_widget_add_css_class(win, "lux-window");

    (void)lux_linux_theme_apply_gtk(gdk_display_get_default(), &ctx->tokens);

    GtkWidget *nav_box = gtk_box_new(GTK_ORIENTATION_VERTICAL, m->space_1);
    for (size_t i = 0; i < lux_linux_settings_page_count(); ++i) {
        const LuxSettingsPageSpec *pg = lux_linux_settings_page_get((LuxSettingsPageId)i);
        GtkWidget *item = (GtkWidget *)lux_linux_component_create_gtk(
            LUX_COMP_NAV_ITEM, pg->title, LUX_SIZE_MD, &ctx->tokens);
        if (item != NULL) {
            gtk_box_append(GTK_BOX(nav_box), item);
        }
    }

    GtkWidget *main_stack = gtk_box_new(GTK_ORIENTATION_VERTICAL, m->space_4);
    GtkWidget *settings_view = (GtkWidget *)lux_linux_settings_build_gtk(
        LUX_SETTINGS_GENERAL, &ctx->tokens);
    GtkWidget *slot_view = (GtkWidget *)lux_linux_slot_mount_gtk(ctx->app, &ctx->tokens);
    if (settings_view != NULL) gtk_box_append(GTK_BOX(main_stack), settings_view);
    if (slot_view != NULL) gtk_box_append(GTK_BOX(main_stack), slot_view);

    GtkWidget *shell_w = (GtkWidget *)lux_linux_shell_create_gtk(
        &ctx->shell, &ctx->tokens, nav_box, main_stack);
    gtk_window_set_child(GTK_WINDOW(win), shell_w);
    gtk_window_present(GTK_WINDOW(win));
}
#endif

static void print_headless_summary(const LuxTokenSet *tokens,
                                   const LuxShellState *shell,
                                   const LuxTraySpec *tray) {
    size_t css_len = lux_linux_theme_generate_css(tokens, NULL, 0);
    uint8_t icon_2x[44 * 44 * 4];
    size_t icon_bytes = lux_linux_tray_render_mono_argb(2, true, icon_2x, sizeof(icon_2x));

    printf("[lux-ui-linux] ABI v%u | theme=%s | scale=%dx | bw=%.1fpx | css=%zu bytes\n",
           LUX_LINUX_ABI_VERSION,
           tokens->theme == LUX_RESOLVED_DARK ? "dark" : "light",
           tokens->scale_factor,
           tokens->active_bw,
           css_len);
    printf("[lux-ui-linux] shell main=%dpx (collapsed=%d) settings=%dpx cursor=%s hit=%dpx\n",
           shell->main_sidebar_w,
           shell->main_collapsed ? 1 : 0,
           shell->settings_sidebar_w,
           shell->resizer_cursor,
           shell->resizer_hit_w);
    printf("[lux-ui-linux] tray=%s path=%s icon1x=%dpx icon2x=%dpx mono=%d bytes=%zu\n",
           tray->dbus_service,
           tray->dbus_object_path,
           tray->icon_size_1x,
           tray->icon_size_2x,
           tray->monochrome ? 1 : 0,
           icon_bytes);
    printf("[lux-ui-linux] components=%d | settings_pages=%zu | native_slots=%d\n",
           LUX_COMP_COUNT,
           lux_linux_settings_page_count(),
           LUX_APP_COUNT);
}

int main(int argc, char **argv) {
    const char *runtime_dir = getenv("XDG_RUNTIME_DIR");
    LuxSingleInstance inst;
    LuxStatus lock_st = lux_linux_single_instance_acquire(&inst, "lux-showcase", runtime_dir);
    if (lock_st == LUX_ERR_ALREADY_RUNNING) {
        (void)lux_linux_single_instance_notify("lux-showcase", runtime_dir, "WAKEUP");
        printf("[lux-ui-linux] Existing instance signaled via Unix socket; exiting.\n");
        return 0;
    }

    LuxTokenSet tokens = lux_tokens_resolve(LUX_THEME_DARK, true, 2);
    LuxShellState shell;
    lux_linux_shell_init(&shell, false);

    LuxTraySpec tray;
    (void)lux_linux_tray_init(&tray, "lux-showcase", "Lux UI Showcase");

    int exit_code = 0;
#ifdef LUX_HAS_GTK4
    LuxShowcaseCtx ctx = { .shell = shell, .tokens = tokens, .app = LUX_APP_JVS };
    GtkApplication *app = gtk_application_new("io.luxui.Showcase", G_APPLICATION_DEFAULT_FLAGS);
    g_signal_connect(app, "activate", G_CALLBACK(on_activate), &ctx);
    exit_code = g_application_run(G_APPLICATION(app), argc, argv);
    g_object_unref(app);
#else
    (void)argc;
    (void)argv;
    print_headless_summary(&tokens, &shell, &tray);
#endif

    lux_linux_single_instance_release(&inst);
    return exit_code;
}
