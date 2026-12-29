/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_host.c — Linux Host Bridge: flock Single-Instance Lock + Unix
 * Domain Socket Wakeup, SNI 22/44px Monochrome Tray Icon, and 332px Tray Popover.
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

LuxStatus lux_linux_tray_init(LuxTraySpec *spec, const char *app_id, const char *title) {
    if (spec == NULL || app_id == NULL || title == NULL) return LUX_ERR_INVALID_ARG;
    *spec = (LuxTraySpec){
        .app_id           = app_id,
        .dbus_service     = "org.kde.StatusNotifierItem",
        .dbus_object_path = "/StatusNotifierItem",
        .category         = "ApplicationStatus",
        .status           = "Active",
        .title            = title,
        .icon_size_1x     = 22,
        .icon_size_2x     = 44,
        .popover_width    = (int32_t)LUX_METRIC_TRAY_POPOVER_WIDTH,
        .monochrome       = true
    };
    return LUX_OK;
}

size_t lux_linux_tray_render_mono_argb(int32_t scale_factor, bool dark_panel,
                                       uint8_t *out_argb, size_t out_cap) {
    int32_t dim = (scale_factor >= 2) ? 44 : 22;
    size_t needed = (size_t)dim * (size_t)dim * 4u;
    if (out_argb == NULL || out_cap < needed) return needed;

    const LuxPalette *p = lux_palette(dark_panel ? LUX_THEME_DARK : LUX_THEME_LIGHT);
    LuxRgba ink = p->text_primary;
    int32_t half = dim / 2, r_outer = (dim * 7) / 18, r_inner = (dim * 4) / 18;
    memset(out_argb, 0, needed);
    for (int32_t y = 0; y < dim; ++y) {
        for (int32_t x = 0; x < dim; ++x) {
            int32_t dx = x - half, dy = y - half;
            int32_t manhattan = (dx < 0 ? -dx : dx) + (dy < 0 ? -dy : dy);
            if (manhattan <= r_outer && manhattan >= r_inner) {
                size_t idx = ((size_t)y * (size_t)dim + (size_t)x) * 4u;
                out_argb[idx + 0] = 0xFFu;
                out_argb[idx + 1] = ink.r;
                out_argb[idx + 2] = ink.g;
                out_argb[idx + 3] = ink.b;
            }
        }
    }
    return needed;
}

void *lux_linux_tray_popover_create_gtk(const LuxEnv *env, const char *brand_icon_key,
                                        const char *title, bool service_active) {
#ifdef LUX_HAS_GTK4
    if (env == NULL || env->theme.palette == NULL) return NULL;
    GtkWidget *box = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE3);
    gtk_widget_add_css_class(box, "lux-tray-pop");
    gtk_widget_set_opacity(box, (double)LUX_MIN_OPAQUE_OPACITY);
    gtk_widget_set_size_request(box, (int)LUX_METRIC_TRAY_POPOVER_WIDTH, -1);
    gtk_widget_set_margin_start(box, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_end(box, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_top(box, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_bottom(box, (int)LUX_METRIC_SPACE3);

    GtkWidget *hdr = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_box_append(GTK_BOX(hdr), (GtkWidget *)lux_gtk_icon_new(brand_icon_key ? brand_icon_key : "lux", 20.0f, env->theme.palette->text_primary, false));
    GtkWidget *lbl = gtk_label_new(title ? title : "Lux");
    gtk_widget_add_css_class(lbl, "lux-section");
    gtk_widget_set_hexpand(lbl, TRUE);
    gtk_widget_set_halign(lbl, GTK_ALIGN_START);
    gtk_box_append(GTK_BOX(hdr), lbl);
    gtk_box_append(GTK_BOX(hdr), (GtkWidget *)lux_gtk_switch_new(env, service_active, LUX_SWITCH_SEMANTIC_GREEN, false, NULL, NULL));
    gtk_box_append(GTK_BOX(box), hdr);
    return box;
#else
    (void)env; (void)brand_icon_key; (void)title; (void)service_active;
    return NULL;
#endif
}
