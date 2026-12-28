/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_shell.c — Native GTK4 Split Shell, Dual-.sb-foot Invariant,
 * strict flock Single-Instance + Unix Socket Wakeup, and SNI Tray (22/44px).
 */

#if defined(__APPLE__)
#define _DARWIN_C_SOURCE
#else
#define _POSIX_C_SOURCE 200809L
#define _DEFAULT_SOURCE
#endif

#include "lux_ui_linux.h"

#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/file.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/un.h>
#include <unistd.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>
#endif

/* =========================================================================
 * Shell Paned State & Dual-.sb-foot Invariant
 * ========================================================================= */

static int32_t lux_clamp_i32(int32_t v, int32_t lo, int32_t hi) {
    return (v < lo) ? lo : ((v > hi) ? hi : v);
}

static void lux_shell_sync_foot(LuxShellState *shell) {
    const LuxMetricsTokens *m = lux_tokens_metrics();
    shell->sb_foot = (LuxSbFootState){
        .has_feedback_btn         = true,
        .has_settings_btn         = true,
        .has_expanded_theme_seg   = true, /* Always mounted in DOM/widget tree */
        .has_collapsed_theme_btn  = true, /* Always mounted in DOM/widget tree */
        .expanded_theme_visible   = !shell->main_collapsed,
        .collapsed_theme_visible  = shell->main_collapsed,
        .collapsed_theme_icon_px  = m->icon_collapsed_theme,
        .collapsed_theme_offset_x = 0,
        .active_theme             = shell->theme_pref
    };
}

void lux_linux_shell_init(LuxShellState *shell, bool rtl) {
    if (shell == NULL) return;
    const LuxMetricsTokens *m = lux_tokens_metrics();
    memset(shell, 0, sizeof(*shell));
    shell->main_sidebar_w     = m->sidebar_default_w;
    shell->main_expanded_w    = m->sidebar_default_w;
    shell->settings_sidebar_w = m->settings_sb_default_w;
    shell->rtl                = rtl;
    shell->resizer_cursor     = "ew-resize";
    shell->resizer_hit_w      = m->resizer_hit_w;
    shell->theme_pref         = LUX_THEME_SYSTEM;
    lux_shell_sync_foot(shell);
}

void lux_linux_shell_set_collapsed(LuxShellState *shell, bool collapsed) {
    if (shell == NULL) return;
    const LuxMetricsTokens *m = lux_tokens_metrics();
    shell->main_collapsed = collapsed;
    shell->main_sidebar_w = collapsed
        ? m->sidebar_collapsed_w
        : lux_clamp_i32(shell->main_expanded_w, m->sidebar_min_w, m->sidebar_max_w);
    lux_shell_sync_foot(shell);
}

void lux_linux_shell_drag_main(LuxShellState *shell, int32_t delta_x) {
    if (shell == NULL) return;
    const LuxMetricsTokens *m = lux_tokens_metrics();
    int32_t raw_w = shell->main_sidebar_w + (shell->rtl ? -delta_x : delta_x);
    shell->resizer_dragging = true;
    if (raw_w < m->sidebar_collapse_snap) {
        shell->main_collapsed = true;
        shell->main_sidebar_w = m->sidebar_collapsed_w;
    } else {
        shell->main_collapsed  = false;
        shell->main_sidebar_w  = lux_clamp_i32(raw_w, m->sidebar_min_w, m->sidebar_max_w);
        shell->main_expanded_w = shell->main_sidebar_w;
    }
    lux_shell_sync_foot(shell);
}

void lux_linux_shell_double_click_main(LuxShellState *shell) {
    if (shell == NULL) return;
    const LuxMetricsTokens *m = lux_tokens_metrics();
    shell->main_collapsed   = false;
    shell->main_sidebar_w   = m->sidebar_default_w;
    shell->main_expanded_w  = m->sidebar_default_w;
    shell->resizer_dragging = false;
    lux_shell_sync_foot(shell);
}

void lux_linux_shell_drag_settings(LuxShellState *shell, int32_t delta_x) {
    if (shell == NULL) return;
    const LuxMetricsTokens *m = lux_tokens_metrics();
    int32_t signed_delta = shell->rtl ? -delta_x : delta_x;
    shell->resizer_dragging   = true;
    shell->settings_sidebar_w = lux_clamp_i32(
        shell->settings_sidebar_w + signed_delta, m->settings_sb_min_w, m->settings_sb_max_w);
}

void lux_linux_shell_double_click_settings(LuxShellState *shell) {
    if (shell == NULL) return;
    shell->settings_sidebar_w = lux_tokens_metrics()->settings_sb_default_w;
    shell->resizer_dragging   = false;
}

void lux_linux_shell_cycle_theme(LuxShellState *shell) {
    if (shell == NULL) return;
    shell->theme_pref = (LuxThemePreference)(((int)shell->theme_pref + 1) % 3);
    lux_shell_sync_foot(shell);
}

LuxSbFootState lux_linux_shell_get_sb_foot(const LuxShellState *shell) {
    LuxSbFootState empty;
    memset(&empty, 0, sizeof(empty));
    return (shell != NULL) ? shell->sb_foot : empty;
}

/* =========================================================================
 * Strict flock Single-Instance Lock + Unix Domain Socket Wakeup
 * ========================================================================= */

static LuxStatus lux_build_ipc_paths(const char *app_id, const char *runtime_dir,
                                     char *lock_path, size_t lock_cap,
                                     char *sock_path, size_t sock_cap) {
    if (app_id == NULL || app_id[0] == '\0') return LUX_ERR_INVALID_ARG;
    const char *dir = (runtime_dir != NULL && runtime_dir[0] != '\0')
                          ? runtime_dir : getenv("XDG_RUNTIME_DIR");
    if (dir == NULL || dir[0] == '\0') dir = "/tmp";
    int n1 = snprintf(lock_path, lock_cap, "%s/lux-%s.lock", dir, app_id);
    int n2 = snprintf(sock_path, sock_cap, "%s/lux-%s.sock", dir, app_id);
    if (n1 < 0 || (size_t)n1 >= lock_cap || n2 < 0 || (size_t)n2 >= sock_cap) {
        return LUX_ERR_BUFFER_TOO_SM;
    }
    return LUX_OK;
}

LuxStatus lux_linux_single_instance_acquire(LuxSingleInstance *inst,
                                            const char *app_id,
                                            const char *runtime_dir) {
    if (inst == NULL) return LUX_ERR_INVALID_ARG;
    memset(inst, 0, sizeof(*inst));
    inst->lock_fd = -1;
    inst->sock_fd = -1;

    LuxStatus st = lux_build_ipc_paths(app_id, runtime_dir,
                                       inst->lock_path, sizeof(inst->lock_path),
                                       inst->sock_path, sizeof(inst->sock_path));
    if (st != LUX_OK) return st;

    int lfd = open(inst->lock_path, O_CREAT | O_RDWR, 0600);
    if (lfd < 0) return LUX_ERR_IO;
    if (flock(lfd, LOCK_EX | LOCK_NB) != 0) {
        int err = errno;
        close(lfd);
        return (err == EWOULDBLOCK || err == EAGAIN) ? LUX_ERR_ALREADY_RUNNING : LUX_ERR_IO;
    }

    int sfd = socket(AF_UNIX, SOCK_STREAM, 0);
    struct sockaddr_un addr;
    memset(&addr, 0, sizeof(addr));
    addr.sun_family = AF_UNIX;
    if (sfd < 0 || strlen(inst->sock_path) >= sizeof(addr.sun_path)) {
        if (sfd >= 0) close(sfd);
        flock(lfd, LOCK_UN);
        close(lfd);
        return (sfd < 0) ? LUX_ERR_IO : LUX_ERR_BUFFER_TOO_SM;
    }

    strncpy(addr.sun_path, inst->sock_path, sizeof(addr.sun_path) - 1);
    unlink(inst->sock_path);
    if (bind(sfd, (struct sockaddr *)&addr, sizeof(addr)) != 0 || listen(sfd, 4) != 0) {
        close(sfd);
        unlink(inst->sock_path);
        flock(lfd, LOCK_UN);
        close(lfd);
        return LUX_ERR_IO;
    }
    chmod(inst->sock_path, 0600);
    int flags = fcntl(sfd, F_GETFL, 0);
    if (flags >= 0) (void)fcntl(sfd, F_SETFL, flags | O_NONBLOCK);

    inst->lock_fd    = lfd;
    inst->sock_fd    = sfd;
    inst->is_primary = true;
    return LUX_OK;
}

LuxStatus lux_linux_single_instance_notify(const char *app_id,
                                           const char *runtime_dir,
                                           const char *payload) {
    char lock_path[256], sock_path[256];
    LuxStatus st = lux_build_ipc_paths(app_id, runtime_dir,
                                       lock_path, sizeof(lock_path),
                                       sock_path, sizeof(sock_path));
    if (st != LUX_OK) return st;

    int fd = socket(AF_UNIX, SOCK_STREAM, 0);
    struct sockaddr_un addr;
    memset(&addr, 0, sizeof(addr));
    addr.sun_family = AF_UNIX;
    if (fd < 0 || strlen(sock_path) >= sizeof(addr.sun_path)) {
        if (fd >= 0) close(fd);
        return (fd < 0) ? LUX_ERR_IO : LUX_ERR_BUFFER_TOO_SM;
    }
    strncpy(addr.sun_path, sock_path, sizeof(addr.sun_path) - 1);
    if (connect(fd, (struct sockaddr *)&addr, sizeof(addr)) != 0) {
        close(fd);
        return LUX_ERR_IO;
    }

    const char *msg = (payload != NULL && payload[0] != '\0') ? payload : "WAKEUP";
    size_t len = strlen(msg);
    ssize_t wr = write(fd, msg, len);
    close(fd);
    return (wr == (ssize_t)len) ? LUX_OK : LUX_ERR_IO;
}

int32_t lux_linux_single_instance_poll_wakeup(LuxSingleInstance *inst,
                                              char *out_payload,
                                              size_t out_cap) {
    if (inst == NULL || !inst->is_primary || inst->sock_fd < 0) return 0;
    int client = accept(inst->sock_fd, NULL, NULL);
    if (client < 0) return 0;
    if (out_payload != NULL && out_cap > 1) {
        ssize_t rd = read(client, out_payload, out_cap - 1);
        out_payload[(rd > 0) ? (size_t)rd : 0] = '\0';
    }
    close(client);
    return 1;
}

void lux_linux_single_instance_release(LuxSingleInstance *inst) {
    if (inst == NULL) return;
    if (inst->sock_fd >= 0) { close(inst->sock_fd); inst->sock_fd = -1; }
    if (inst->is_primary && inst->sock_path[0] != '\0') unlink(inst->sock_path);
    if (inst->lock_fd >= 0) {
        flock(inst->lock_fd, LOCK_UN);
        close(inst->lock_fd);
        inst->lock_fd = -1;
    }
    inst->is_primary = false;
}

/* =========================================================================
 * StatusNotifierItem (SNI) Tray + 22/44px Monochrome ARGB32 Icon
 * ========================================================================= */

LuxStatus lux_linux_tray_init(LuxTraySpec *spec, const char *app_id, const char *title) {
    if (spec == NULL || app_id == NULL || title == NULL) return LUX_ERR_INVALID_ARG;
    const LuxMetricsTokens *m = lux_tokens_metrics();
    *spec = (LuxTraySpec){
        .app_id           = app_id,
        .dbus_service     = "org.kde.StatusNotifierItem",
        .dbus_object_path = "/StatusNotifierItem",
        .category         = "ApplicationStatus",
        .status           = "Active",
        .title            = title,
        .icon_size_1x     = m->tray_icon_1x_px,
        .icon_size_2x     = m->tray_icon_2x_px,
        .monochrome       = true
    };
    return LUX_OK;
}

size_t lux_linux_tray_render_mono_argb(int32_t scale_factor, bool dark_panel,
                                       uint8_t *out_argb, size_t out_cap) {
    const LuxMetricsTokens *m = lux_tokens_metrics();
    int32_t dim = (scale_factor >= 2) ? m->tray_icon_2x_px : m->tray_icon_1x_px;
    size_t needed = (size_t)dim * (size_t)dim * 4u;
    if (out_argb == NULL || out_cap < needed) return needed;

    uint8_t ink = dark_panel ? 0xF5u : 0x0Fu;
    int32_t half = dim / 2, r_outer = (dim * 7) / 18, r_inner = (dim * 4) / 18;
    memset(out_argb, 0, needed);
    for (int32_t y = 0; y < dim; ++y) {
        for (int32_t x = 0; x < dim; ++x) {
            int32_t dx = x - half, dy = y - half;
            int32_t manhattan = (dx < 0 ? -dx : dx) + (dy < 0 ? -dy : dy);
            if (manhattan <= r_outer && manhattan >= r_inner) {
                size_t idx = ((size_t)y * (size_t)dim + (size_t)x) * 4u;
                out_argb[idx + 0] = 0xFFu;
                out_argb[idx + 1] = ink;
                out_argb[idx + 2] = ink;
                out_argb[idx + 3] = ink;
            }
        }
    }
    return needed;
}

/* =========================================================================
 * Native GTK4 Split Shell Construction (#ifdef LUX_HAS_GTK4)
 * ========================================================================= */

#ifdef LUX_HAS_GTK4
static void lux_gtk_on_paned_double_click(GtkGestureClick *gesture, int n_press,
                                          double x, double y, gpointer user_data) {
    (void)gesture; (void)x; (void)y;
    if (n_press != 2 || user_data == NULL) return;
    GtkPaned *paned = GTK_PANED(user_data);
    LuxShellState *shell = (LuxShellState *)g_object_get_data(G_OBJECT(paned), "lux-shell");
    if (shell != NULL) {
        lux_linux_shell_double_click_main(shell);
        gtk_paned_set_position(paned, shell->main_sidebar_w);
    }
}
#endif

void *lux_linux_shell_create_gtk(LuxShellState *shell, const LuxTokenSet *tokens,
                                 void *sidebar_content, void *main_content) {
#ifdef LUX_HAS_GTK4
    if (shell == NULL || tokens == NULL) return NULL;
    const LuxMetricsTokens *m = tokens->metrics;

    GtkWidget *paned = gtk_paned_new(GTK_ORIENTATION_HORIZONTAL);
    gtk_widget_add_css_class(paned, "lux-paned");
    gtk_paned_set_position(GTK_PANED(paned), shell->main_sidebar_w);
    gtk_paned_set_resize_start_child(GTK_PANED(paned), FALSE);
    gtk_paned_set_shrink_start_child(GTK_PANED(paned), TRUE);
    g_object_set_data(G_OBJECT(paned), "lux-shell", shell);

    GdkCursor *ew_cursor = gdk_cursor_new_from_name(shell->resizer_cursor, NULL);
    if (ew_cursor != NULL) { gtk_widget_set_cursor(paned, ew_cursor); g_object_unref(ew_cursor); }

    GtkGesture *dbl = gtk_gesture_click_new();
    g_signal_connect(dbl, "pressed", G_CALLBACK(lux_gtk_on_paned_double_click), paned);
    gtk_widget_add_controller(paned, GTK_EVENT_CONTROLLER(dbl));

    GtkWidget *sidebar = gtk_box_new(GTK_ORIENTATION_VERTICAL, m->space_2);
    gtk_widget_add_css_class(sidebar, "sidebar");
    if (sidebar_content != NULL) gtk_box_append(GTK_BOX(sidebar), GTK_WIDGET(sidebar_content));

    /* Dual-.sb-foot: Feedback -> Settings -> (Expanded Seg + Collapsed Btn) */
    GtkWidget *foot = gtk_box_new(GTK_ORIENTATION_VERTICAL, m->space_1);
    gtk_widget_add_css_class(foot, "sb-foot");
    gtk_widget_set_valign(foot, GTK_ALIGN_END);
    gtk_widget_set_vexpand(foot, TRUE);

    GtkWidget *fb_btn = gtk_button_new_with_label("Feedback");
    gtk_widget_add_css_class(fb_btn, "nav-item");
    GtkWidget *st_btn = gtk_button_new_with_label("Settings");
    gtk_widget_add_css_class(st_btn, "nav-item");

    GtkWidget *theme_seg = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, m->seg_gap);
    gtk_widget_add_css_class(theme_seg, "sb-theme-seg");
    gtk_widget_add_css_class(theme_seg, "sb-theme-wrap");
    gtk_widget_set_visible(theme_seg, shell->sb_foot.expanded_theme_visible);

    GtkWidget *theme_col = gtk_button_new_from_icon_name("weather-clear-night-symbolic");
    gtk_widget_add_css_class(theme_col, "sb-theme-collapsed-btn");
    gtk_widget_set_halign(theme_col, GTK_ALIGN_CENTER);
    gtk_widget_set_visible(theme_col, shell->sb_foot.collapsed_theme_visible);

    gtk_box_append(GTK_BOX(foot), fb_btn);
    gtk_box_append(GTK_BOX(foot), st_btn);
    gtk_box_append(GTK_BOX(foot), theme_seg);
    gtk_box_append(GTK_BOX(foot), theme_col);
    gtk_box_append(GTK_BOX(sidebar), foot);

    GtkWidget *main_box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0);
    gtk_widget_add_css_class(main_box, "main");
    gtk_widget_set_hexpand(main_box, TRUE);
    if (main_content != NULL) gtk_box_append(GTK_BOX(main_box), GTK_WIDGET(main_content));

    gtk_paned_set_start_child(GTK_PANED(paned), sidebar);
    gtk_paned_set_end_child(GTK_PANED(paned), main_box);
    return paned;
#else
    (void)shell; (void)tokens; (void)sidebar_content; (void)main_content;
    return NULL;
#endif
}
