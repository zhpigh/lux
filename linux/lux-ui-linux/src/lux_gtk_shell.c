/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_shell.c — Native GTK4 Split Shell, Draggable 156/72px Sidebar,
 * Locked Dual-.sb-foot, and RTL Mirrored Caption Controls [x [] -].
 */

#include "lux_ui_linux.h"

#include <stdlib.h>
#include <string.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>
#endif

static int32_t lux_clamp_i32(int32_t v, int32_t lo, int32_t hi) {
    return (v < lo) ? lo : ((v > hi) ? hi : v);
}

static void lux_shell_sync_foot(LuxShellState *shell) {
    shell->sb_foot = (LuxSbFootState){
        .has_feedback_btn         = true,
        .has_settings_btn         = true,
        .has_expanded_theme_seg   = true,
        .has_collapsed_theme_btn  = true,
        .expanded_theme_visible   = !shell->main_collapsed,
        .collapsed_theme_visible  = shell->main_collapsed,
        .collapsed_theme_icon_px  = LUX_METRIC_COLLAPSED_THEME_ICON_SIZE,
        .collapsed_theme_offset_x = 0,
        .active_theme             = shell->theme_mode
    };
}

void lux_linux_shell_init(LuxShellState *shell, bool rtl) {
    if (shell == NULL) return;
    memset(shell, 0, sizeof(*shell));
    shell->main_sidebar_w     = (int32_t)LUX_METRIC_SIDEBAR_DEFAULT_WIDTH;
    shell->main_expanded_w    = (int32_t)LUX_METRIC_SIDEBAR_DEFAULT_WIDTH;
    shell->settings_sidebar_w = (int32_t)LUX_METRIC_SETTINGS_SIDEBAR_DEFAULT_WIDTH;
    shell->rtl                = rtl;
    shell->resizer_cursor     = "ew-resize";
    shell->resizer_hit_w      = (int32_t)LUX_METRIC_RESIZER_HIT_WIDTH;
    shell->theme_mode         = LUX_THEME_MODE_SYSTEM;
    lux_shell_sync_foot(shell);
}

void lux_linux_shell_set_collapsed(LuxShellState *shell, bool collapsed) {
    if (shell == NULL) return;
    shell->main_collapsed = collapsed;
    shell->main_sidebar_w = collapsed
        ? (int32_t)LUX_METRIC_SIDEBAR_COLLAPSED_WIDTH
        : lux_clamp_i32(shell->main_expanded_w,
                        (int32_t)LUX_METRIC_SIDEBAR_MIN_WIDTH,
                        (int32_t)LUX_METRIC_SIDEBAR_MAX_WIDTH);
    lux_shell_sync_foot(shell);
}

void lux_linux_shell_drag_main(LuxShellState *shell, int32_t delta_x) {
    if (shell == NULL) return;
    int32_t raw_w = shell->main_sidebar_w + (shell->rtl ? -delta_x : delta_x);
    shell->resizer_dragging = true;
    if (raw_w < (int32_t)LUX_METRIC_SIDEBAR_COLLAPSE_THRESHOLD) {
        shell->main_collapsed = true;
        shell->main_sidebar_w = (int32_t)LUX_METRIC_SIDEBAR_COLLAPSED_WIDTH;
    } else {
        shell->main_collapsed  = false;
        shell->main_sidebar_w  = lux_clamp_i32(raw_w,
                                               (int32_t)LUX_METRIC_SIDEBAR_MIN_WIDTH,
                                               (int32_t)LUX_METRIC_SIDEBAR_MAX_WIDTH);
        shell->main_expanded_w = shell->main_sidebar_w;
    }
    lux_shell_sync_foot(shell);
}

void lux_linux_shell_double_click_main(LuxShellState *shell) {
    if (shell == NULL) return;
    shell->main_collapsed   = false;
    shell->main_sidebar_w   = (int32_t)LUX_METRIC_SIDEBAR_DEFAULT_WIDTH;
    shell->main_expanded_w  = (int32_t)LUX_METRIC_SIDEBAR_DEFAULT_WIDTH;
    shell->resizer_dragging = false;
    lux_shell_sync_foot(shell);
}

void lux_linux_shell_drag_settings(LuxShellState *shell, int32_t delta_x) {
    if (shell == NULL) return;
    int32_t signed_delta = shell->rtl ? -delta_x : delta_x;
    shell->resizer_dragging   = true;
    shell->settings_sidebar_w = lux_clamp_i32(
        shell->settings_sidebar_w + signed_delta,
        (int32_t)LUX_METRIC_SETTINGS_SIDEBAR_MIN_WIDTH,
        (int32_t)LUX_METRIC_SETTINGS_SIDEBAR_MAX_WIDTH);
}

void lux_linux_shell_double_click_settings(LuxShellState *shell) {
    if (shell == NULL) return;
    shell->settings_sidebar_w = (int32_t)LUX_METRIC_SETTINGS_SIDEBAR_DEFAULT_WIDTH;
    shell->resizer_dragging   = false;
}

void lux_linux_shell_cycle_theme(LuxShellState *shell) {
    if (shell == NULL) return;
    shell->theme_mode = (LuxThemeMode)(((int)shell->theme_mode + 1) % 3);
    lux_shell_sync_foot(shell);
}

LuxSbFootState lux_linux_shell_get_sb_foot(const LuxShellState *shell) {
    LuxSbFootState empty;
    memset(&empty, 0, sizeof(empty));
    return (shell != NULL) ? shell->sb_foot : empty;
}

#ifdef LUX_HAS_GTK4
typedef struct LuxShellBind {
    LuxShellState *shell;
    GtkWidget *sidebar;
    GtkWidget *theme_seg;
    GtkWidget *theme_col;
    LuxShellCallbacks cbs;
} LuxShellBind;

static void lux_shell_apply_width(LuxShellBind *b) {
    gtk_widget_set_size_request(b->sidebar, b->shell->main_sidebar_w, -1);
    gtk_widget_set_visible(b->theme_seg, b->shell->sb_foot.expanded_theme_visible);
    gtk_widget_set_visible(b->theme_col, b->shell->sb_foot.collapsed_theme_visible);
    if (b->cbs.on_sidebar_resize) {
        b->cbs.on_sidebar_resize(b->shell->main_sidebar_w, b->shell->main_collapsed, b->cbs.user_data);
    }
}

static void lux_shell_on_drag(int32_t delta_x, void *data) {
    LuxShellBind *b = (LuxShellBind *)data;
    lux_linux_shell_drag_main(b->shell, delta_x);
    lux_shell_apply_width(b);
}

static void lux_shell_on_dbl(void *data) {
    LuxShellBind *b = (LuxShellBind *)data;
    lux_linux_shell_double_click_main(b->shell);
    lux_shell_apply_width(b);
}

static void lux_shell_on_theme_seg(int32_t idx, void *data) {
    LuxShellBind *b = (LuxShellBind *)data;
    b->shell->theme_mode = (LuxThemeMode)(idx % 3);
    lux_shell_sync_foot(b->shell);
    if (b->cbs.on_theme_change) b->cbs.on_theme_change(b->shell->theme_mode, b->cbs.user_data);
}

static void lux_shell_on_theme_col(GtkButton *btn, gpointer data) {
    (void)btn;
    LuxShellBind *b = (LuxShellBind *)data;
    lux_linux_shell_cycle_theme(b->shell);
    if (b->cbs.on_theme_change) b->cbs.on_theme_change(b->shell->theme_mode, b->cbs.user_data);
}
#endif

void *lux_gtk_caption_bar_new(const LuxEnv *env) {
#ifdef LUX_HAS_GTK4
    if (env == NULL || env->theme.palette == NULL) return NULL;
    GtkWidget *handle = gtk_window_handle_new();
    GtkWidget *bar = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE1);
    gtk_widget_add_css_class(bar, "lux-titlebar");
    GtkWidget *spacer = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 0);
    gtk_widget_set_hexpand(spacer, TRUE);

    const char *keys[3] = { "minus", "expand", "close" };
    GtkWidget *btns[3];
    for (int i = 0; i < 3; ++i) {
        btns[i] = gtk_button_new();
        gtk_widget_add_css_class(btns[i], "lux-caption-btn");
        GtkWidget *ic = (GtkWidget *)lux_gtk_icon_new(keys[i], 13.0f, env->theme.palette->text_secondary, env->locale.is_rtl);
        gtk_button_set_child(GTK_BUTTON(btns[i]), ic);
    }

    /* GTK4 auto-mirrors GtkBox in GTK_TEXT_DIR_RTL: top-right [- [] x] in LTR, top-left [x [] -] in RTL */
    gtk_box_append(GTK_BOX(bar), spacer);
    gtk_box_append(GTK_BOX(bar), btns[0]);
    gtk_box_append(GTK_BOX(bar), btns[1]);
    gtk_box_append(GTK_BOX(bar), btns[2]);
    gtk_window_handle_set_child(GTK_WINDOW_HANDLE(handle), bar);
    return handle;
#else
    (void)env;
    return NULL;
#endif
}

void *lux_linux_shell_create_gtk(LuxShellState *shell, const LuxEnv *env,
                                 const char *brand_icon_key, const char *brand_title,
                                 void *sidebar_content, void *main_content,
                                 const LuxShellCallbacks *cbs) {
#ifdef LUX_HAS_GTK4
    if (shell == NULL || env == NULL || env->theme.palette == NULL) return NULL;
    const LuxPalette *p = env->theme.palette;

    GtkWidget *root = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 0);
    gtk_widget_set_direction(root, env->locale.is_rtl ? GTK_TEXT_DIR_RTL : GTK_TEXT_DIR_LTR);

    GtkWidget *sidebar = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_add_css_class(sidebar, "sidebar");
    gtk_widget_set_size_request(sidebar, shell->main_sidebar_w, -1);

    GtkWidget *sb_handle = gtk_window_handle_new();
    GtkWidget *brand_row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_start(brand_row, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_end(brand_row, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_top(brand_row, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_bottom(brand_row, (int)LUX_METRIC_SPACE2);
    GtkWidget *mark = (GtkWidget *)lux_gtk_icon_new(brand_icon_key ? brand_icon_key : "lux", 22.0f, p->text_primary, false);
    gtk_box_append(GTK_BOX(brand_row), mark);
    if (!shell->main_collapsed && brand_title != NULL) {
        GtkWidget *bt = gtk_label_new(brand_title);
        gtk_widget_add_css_class(bt, "lux-section");
        gtk_box_append(GTK_BOX(brand_row), bt);
    }
    gtk_window_handle_set_child(GTK_WINDOW_HANDLE(sb_handle), brand_row);
    gtk_box_append(GTK_BOX(sidebar), sb_handle);

    if (sidebar_content != NULL) {
        gtk_widget_set_margin_start(GTK_WIDGET(sidebar_content), (int)LUX_METRIC_SPACE2);
        gtk_widget_set_margin_end(GTK_WIDGET(sidebar_content), (int)LUX_METRIC_SPACE2);
        gtk_box_append(GTK_BOX(sidebar), GTK_WIDGET(sidebar_content));
    }

    GtkWidget *foot = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE1);
    gtk_widget_add_css_class(foot, "sb-foot");
    gtk_widget_set_valign(foot, GTK_ALIGN_END);
    gtk_widget_set_vexpand(foot, TRUE);
    gtk_widget_set_margin_start(foot, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_end(foot, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_bottom(foot, (int)LUX_METRIC_SPACE3);

    LuxShellBind *bind = (LuxShellBind *)calloc(1, sizeof(LuxShellBind));
    bind->shell = shell;
    bind->sidebar = sidebar;
    if (cbs != NULL) bind->cbs = *cbs;

    GtkWidget *fb_btn = (GtkWidget *)lux_gtk_nav_item_new(
        env, "feedback", lux_locale_env_t(&env->locale, "feedback"),
        false, shell->main_collapsed, bind->cbs.on_feedback, bind->cbs.user_data);
    GtkWidget *st_btn = (GtkWidget *)lux_gtk_nav_item_new(
        env, "settings", lux_locale_env_t(&env->locale, "settings"),
        false, shell->main_collapsed, bind->cbs.on_settings, bind->cbs.user_data);

    const char *theme_icons[3] = { "themeSystem", "themeLight", "themeDark" };
    GtkWidget *theme_seg = (GtkWidget *)lux_gtk_segmented_new(
        env, NULL, theme_icons, 3u, (int32_t)shell->theme_mode, lux_shell_on_theme_seg, bind);
    gtk_widget_add_css_class(theme_seg, "sb-theme-seg");
    gtk_widget_set_visible(theme_seg, shell->sb_foot.expanded_theme_visible);

    const char *cur_theme_icon = (shell->theme_mode == LUX_THEME_MODE_LIGHT) ? "themeLight"
                                : ((shell->theme_mode == LUX_THEME_MODE_DARK) ? "themeDark" : "themeSystem");
    GtkWidget *theme_col = gtk_button_new();
    gtk_widget_add_css_class(theme_col, "sb-theme-collapsed-btn");
    gtk_widget_set_halign(theme_col, GTK_ALIGN_CENTER);
    gtk_button_set_child(GTK_BUTTON(theme_col),
                         (GtkWidget *)lux_gtk_icon_new(cur_theme_icon, LUX_METRIC_COLLAPSED_THEME_ICON_SIZE, p->text_secondary, false));
    g_signal_connect(theme_col, "clicked", G_CALLBACK(lux_shell_on_theme_col), bind);
    gtk_widget_set_visible(theme_col, shell->sb_foot.collapsed_theme_visible);

    bind->theme_seg = theme_seg;
    bind->theme_col = theme_col;
    g_object_set_data_full(G_OBJECT(root), "lux-shell-bind", bind, free);

    gtk_box_append(GTK_BOX(foot), fb_btn);
    gtk_box_append(GTK_BOX(foot), st_btn);
    gtk_box_append(GTK_BOX(foot), theme_seg);
    gtk_box_append(GTK_BOX(foot), theme_col);
    gtk_box_append(GTK_BOX(sidebar), foot);

    GtkWidget *resizer = (GtkWidget *)lux_gtk_resizer_new(env, lux_shell_on_drag, lux_shell_on_dbl, bind);

    GtkWidget *main_box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0);
    gtk_widget_add_css_class(main_box, "main");
    gtk_widget_set_hexpand(main_box, TRUE);
    gtk_widget_set_vexpand(main_box, TRUE);
    gtk_box_append(GTK_BOX(main_box), (GtkWidget *)lux_gtk_caption_bar_new(env));
    if (main_content != NULL) gtk_box_append(GTK_BOX(main_box), GTK_WIDGET(main_content));

    gtk_box_append(GTK_BOX(root), sidebar);
    gtk_box_append(GTK_BOX(root), resizer);
    gtk_box_append(GTK_BOX(root), main_box);
    return root;
#else
    (void)shell; (void)env; (void)brand_icon_key; (void)brand_title;
    (void)sidebar_content; (void)main_content; (void)cbs;
    return NULL;
#endif
}
