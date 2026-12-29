/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_overlays.c — 100% Opaque GTK4 Overlays (opacity=1.0, zero blur):
 * LuxPopMenu (GtkPopover + top caret), LuxModal, LuxSideDrawer,
 * LuxToast (5s undo / 15s rollback), and LuxCommandPalette (Ctrl+K + Esc).
 */

#include "lux_ui_linux.h"

#include <ctype.h>
#include <stdlib.h>
#include <string.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>

typedef struct LuxMenuBind {
    GtkPopover *pop;
    LuxIndexCallback cb;
    void *ud;
} LuxMenuBind;

static void lux_menu_item_clicked(GtkButton *btn, gpointer data) {
    LuxMenuBind *b = (LuxMenuBind *)data;
    int32_t idx = (int32_t)(intptr_t)g_object_get_data(G_OBJECT(btn), "lux-menu-idx");
    if (b->pop) gtk_popover_popdown(b->pop);
    if (b->cb) b->cb(idx, b->ud);
}

void *lux_gtk_pop_menu_new(const LuxEnv *env, void *parent_btn,
                           const LuxMenuItem *items, size_t count,
                           LuxIndexCallback on_select, void *user_data) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    const LuxPalette *p = env->theme.palette;

    GtkWidget *pop = gtk_popover_new();
    gtk_widget_add_css_class(pop, "pop-menu");
    gtk_widget_set_opacity(pop, (double)LUX_MIN_OPAQUE_OPACITY);
    gtk_popover_set_has_arrow(GTK_POPOVER(pop), TRUE);
    gtk_popover_set_position(GTK_POPOVER(pop), GTK_POS_BOTTOM);
    if (parent_btn != NULL) {
        gtk_widget_set_parent(pop, GTK_WIDGET(parent_btn));
    }

    GtkWidget *scroll = gtk_scrolled_window_new();
    gtk_scrolled_window_set_policy(GTK_SCROLLED_WINDOW(scroll), GTK_POLICY_NEVER, GTK_POLICY_AUTOMATIC);
    gtk_scrolled_window_set_max_content_height(GTK_SCROLLED_WINDOW(scroll), 280);
    gtk_scrolled_window_set_propagate_natural_height(GTK_SCROLLED_WINDOW(scroll), TRUE);

    GtkWidget *list = gtk_box_new(GTK_ORIENTATION_VERTICAL, 2);
    gtk_widget_set_margin_top(list, (int)LUX_METRIC_SPACE1);
    gtk_widget_set_margin_bottom(list, (int)LUX_METRIC_SPACE1);
    gtk_widget_set_margin_start(list, (int)LUX_METRIC_SPACE1);
    gtk_widget_set_margin_end(list, (int)LUX_METRIC_SPACE1);

    LuxMenuBind *bind = (LuxMenuBind *)calloc(1, sizeof(LuxMenuBind));
    bind->pop = GTK_POPOVER(pop);
    bind->cb = on_select;
    bind->ud = user_data;

    for (size_t i = 0; i < count; ++i) {
        GtkWidget *btn = gtk_button_new();
        gtk_widget_add_css_class(btn, "nav-item");
        if (items[i].selected) gtk_widget_add_css_class(btn, "active");

        GtkWidget *row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
        if (items[i].icon_key != NULL) {
            gtk_box_append(GTK_BOX(row), (GtkWidget *)lux_gtk_icon_new(items[i].icon_key, 15.0f, p->text_primary, env->locale.is_rtl));
        }
        GtkWidget *lbl = gtk_label_new(items[i].label ? items[i].label : "");
        gtk_widget_set_halign(lbl, GTK_ALIGN_START);
        gtk_widget_set_hexpand(lbl, TRUE);
        gtk_box_append(GTK_BOX(row), lbl);
        if (items[i].selected) {
            gtk_box_append(GTK_BOX(row), (GtkWidget *)lux_gtk_icon_new("check", 14.0f, p->text_primary, false));
        }
        gtk_button_set_child(GTK_BUTTON(btn), row);
        g_object_set_data(G_OBJECT(btn), "lux-menu-idx", (gpointer)(intptr_t)i);
        g_signal_connect(btn, "clicked", G_CALLBACK(lux_menu_item_clicked), bind);
        gtk_box_append(GTK_BOX(list), btn);
    }

    gtk_scrolled_window_set_child(GTK_SCROLLED_WINDOW(scroll), list);
    gtk_popover_set_child(GTK_POPOVER(pop), scroll);
    g_object_set_data_full(G_OBJECT(pop), "lux-menu-bind", bind, free);
    return pop;
}

typedef struct LuxEscBind {
    GtkWidget *target;
    LuxVoidCallback cb;
    void *ud;
} LuxEscBind;

static gboolean lux_on_esc_key(GtkEventControllerKey *k, guint keyval, guint kc, GdkModifierType mod, gpointer data) {
    (void)k; (void)kc; (void)mod;
    LuxEscBind *b = (LuxEscBind *)data;
    if (keyval == GDK_KEY_Escape && b != NULL) {
        if (b->target) gtk_widget_set_visible(b->target, FALSE);
        if (b->cb) b->cb(b->ud);
        return TRUE;
    }
    return FALSE;
}

static void lux_attach_esc(GtkWidget *w, LuxVoidCallback on_dismiss, void *ud) {
    LuxEscBind *b = (LuxEscBind *)calloc(1, sizeof(LuxEscBind));
    b->target = w;
    b->cb = on_dismiss;
    b->ud = ud;
    GtkEventController *key = gtk_event_controller_key_new();
    g_signal_connect(key, "key-pressed", G_CALLBACK(lux_on_esc_key), b);
    gtk_widget_add_controller(w, key);
    g_object_set_data_full(G_OBJECT(w), "lux-esc", b, free);
}

void *lux_gtk_modal_new(const LuxEnv *env, const char *title, const char *body_text,
                        const char *confirm_label, const char *cancel_label,
                        LuxVoidCallback on_confirm, LuxVoidCallback on_cancel, void *user_data) {
    if (env == NULL) return NULL;
    GtkWidget *box = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE4);
    gtk_widget_add_css_class(box, "modal");
    gtk_widget_set_opacity(box, (double)LUX_MIN_OPAQUE_OPACITY);
    gtk_widget_set_size_request(box, (int)LUX_METRIC_MODAL_WIDTH, -1);
    gtk_widget_set_margin_start(box, (int)LUX_METRIC_SPACE5);
    gtk_widget_set_margin_end(box, (int)LUX_METRIC_SPACE5);
    gtk_widget_set_margin_top(box, (int)LUX_METRIC_SPACE5);
    gtk_widget_set_margin_bottom(box, (int)LUX_METRIC_SPACE5);

    GtkWidget *hdr = gtk_label_new(title ? title : "");
    gtk_widget_add_css_class(hdr, "lux-section");
    gtk_widget_set_halign(hdr, GTK_ALIGN_START);
    gtk_box_append(GTK_BOX(box), hdr);

    GtkWidget *body = gtk_label_new(body_text ? body_text : "");
    gtk_widget_add_css_class(body, "lux-sub");
    gtk_label_set_wrap(GTK_LABEL(body), TRUE);
    gtk_widget_set_halign(body, GTK_ALIGN_START);
    gtk_box_append(GTK_BOX(box), body);

    GtkWidget *foot = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_halign(foot, GTK_ALIGN_END);
    const char *c_lbl = cancel_label ? cancel_label : lux_locale_env_t(&env->locale, "cancel");
    const char *ok_lbl = confirm_label ? confirm_label : lux_locale_env_t(&env->locale, "confirm");
    gtk_box_append(GTK_BOX(foot), (GtkWidget *)lux_gtk_button_new(env, c_lbl, NULL, LUX_BTN_SECONDARY, LUX_SIZE_MD, on_cancel, user_data));
    gtk_box_append(GTK_BOX(foot), (GtkWidget *)lux_gtk_button_new(env, ok_lbl, NULL, LUX_BTN_PRIMARY, LUX_SIZE_MD, on_confirm, user_data));
    gtk_box_append(GTK_BOX(box), foot);

    lux_attach_esc(box, on_cancel, user_data);
    return box;
}

void *lux_gtk_side_drawer_new(const LuxEnv *env, const char *title, void *body_widget,
                              LuxVoidCallback on_close, void *user_data) {
    if (env == NULL) return NULL;
    GtkWidget *box = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE3);
    gtk_widget_add_css_class(box, "drawer");
    gtk_widget_set_opacity(box, (double)LUX_MIN_OPAQUE_OPACITY);
    gtk_widget_set_size_request(box, (int)LUX_METRIC_DRAWER_MIN_WIDTH, -1);

    GtkWidget *hdr = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_start(hdr, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_end(hdr, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_top(hdr, (int)LUX_METRIC_SPACE4);
    GtkWidget *tl = gtk_label_new(title ? title : "");
    gtk_widget_add_css_class(tl, "lux-section");
    gtk_widget_set_halign(tl, GTK_ALIGN_START);
    gtk_widget_set_hexpand(tl, TRUE);
    gtk_box_append(GTK_BOX(hdr), tl);
    gtk_box_append(GTK_BOX(hdr), (GtkWidget *)lux_gtk_button_new(env, NULL, "close", LUX_BTN_GHOST, LUX_SIZE_SM, on_close, user_data));
    gtk_box_append(GTK_BOX(box), hdr);

    GtkWidget *scroll = gtk_scrolled_window_new();
    gtk_widget_set_vexpand(scroll, TRUE);
    if (body_widget != NULL) gtk_scrolled_window_set_child(GTK_SCROLLED_WINDOW(scroll), GTK_WIDGET(body_widget));
    gtk_box_append(GTK_BOX(box), scroll);
    lux_attach_esc(box, on_close, user_data);
    return box;
}

static gboolean lux_toast_hide_timeout(gpointer data) {
    GtkWidget *w = GTK_WIDGET(data);
    if (GTK_IS_WIDGET(w)) gtk_widget_set_visible(w, FALSE);
    return G_SOURCE_REMOVE;
}

void *lux_gtk_toast_new(const LuxEnv *env, LuxSemanticTone tone, const char *message,
                        const char *action_label, int32_t timeout_ms,
                        LuxVoidCallback on_action, void *user_data) {
    if (env == NULL) return NULL;
    GtkWidget *box = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_add_css_class(box, "toast");
    gtk_widget_set_opacity(box, (double)LUX_MIN_OPAQUE_OPACITY);
    gtk_widget_set_size_request(box, -1, 44);

    gtk_box_append(GTK_BOX(box), (GtkWidget *)lux_gtk_status_dot_new(env, tone, LUX_METRIC_STATUS_DOT_SIZE));
    GtkWidget *lbl = gtk_label_new(message ? message : "");
    gtk_widget_add_css_class(lbl, "lux-body");
    gtk_widget_set_halign(lbl, GTK_ALIGN_START);
    gtk_widget_set_hexpand(lbl, TRUE);
    gtk_box_append(GTK_BOX(box), lbl);

    if (action_label != NULL && action_label[0] != '\0') {
        GtkWidget *act = (GtkWidget *)lux_gtk_button_new(env, action_label, NULL, LUX_BTN_SECONDARY, LUX_SIZE_XS, on_action, user_data);
        gtk_widget_set_valign(act, GTK_ALIGN_CENTER);
        gtk_box_append(GTK_BOX(box), act);
    }
    if (timeout_ms > 0) {
        g_timeout_add((guint)timeout_ms, lux_toast_hide_timeout, box);
    }
    return box;
}

typedef struct LuxCmdkState {
    GtkWidget *list_box;
    LuxIndexCallback cb;
    void *ud;
} LuxCmdkState;

static void lux_cmdk_filter(GtkEditable *ed, gpointer data) {
    LuxCmdkState *st = (LuxCmdkState *)data;
    const char *q = gtk_editable_get_text(ed);
    for (GtkWidget *ch = gtk_widget_get_first_child(st->list_box); ch != NULL; ch = gtk_widget_get_next_sibling(ch)) {
        const char *lbl = (const char *)g_object_get_data(G_OBJECT(ch), "lux-cmd-lbl");
        bool match = (q == NULL || q[0] == '\0' || (lbl != NULL && strstr(lbl, q) != NULL));
        gtk_widget_set_visible(ch, match);
    }
}

static void lux_cmdk_run(GtkButton *btn, gpointer data) {
    LuxCmdkState *st = (LuxCmdkState *)data;
    int32_t idx = (int32_t)(intptr_t)g_object_get_data(G_OBJECT(btn), "lux-cmd-idx");
    if (st && st->cb) st->cb(idx, st->ud);
}

void *lux_gtk_command_palette_new(const LuxEnv *env, const LuxMenuItem *commands,
                                  size_t count, LuxIndexCallback on_run, void *user_data) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    GtkWidget *box = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_add_css_class(box, "modal");
    gtk_widget_set_opacity(box, (double)LUX_MIN_OPAQUE_OPACITY);
    gtk_widget_set_size_request(box, (int)LUX_METRIC_CMDK_WIDTH, -1);

    GtkWidget *search_row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_start(search_row, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_end(search_row, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_top(search_row, (int)LUX_METRIC_SPACE3);
    gtk_box_append(GTK_BOX(search_row), (GtkWidget *)lux_gtk_icon_new("search", 16.0f, env->theme.palette->text_muted, false));
    GtkWidget *input = (GtkWidget *)lux_gtk_text_input_new(env, lux_locale_env_t(&env->locale, "search"), NULL, true, false);
    gtk_widget_set_hexpand(input, TRUE);
    gtk_box_append(GTK_BOX(search_row), input);
    gtk_box_append(GTK_BOX(search_row), (GtkWidget *)lux_gtk_keycap_new(env, "Esc"));
    gtk_box_append(GTK_BOX(box), search_row);

    GtkWidget *list = gtk_box_new(GTK_ORIENTATION_VERTICAL, 2);
    gtk_widget_set_margin_start(list, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_end(list, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_bottom(list, (int)LUX_METRIC_SPACE2);

    LuxCmdkState *st = (LuxCmdkState *)calloc(1, sizeof(LuxCmdkState));
    st->list_box = list;
    st->cb = on_run;
    st->ud = user_data;

    GtkWidget *entry = (GtkWidget *)g_object_get_data(G_OBJECT(input), "lux-entry");
    if (entry) g_signal_connect(entry, "changed", G_CALLBACK(lux_cmdk_filter), st);

    for (size_t i = 0; i < count; ++i) {
        GtkWidget *row_btn = gtk_button_new();
        gtk_widget_add_css_class(row_btn, "nav-item");
        GtkWidget *r = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
        if (commands[i].icon_key) {
            gtk_box_append(GTK_BOX(r), (GtkWidget *)lux_gtk_icon_new(commands[i].icon_key, 15.0f, env->theme.palette->text_secondary, env->locale.is_rtl));
        }
        GtkWidget *l = gtk_label_new(commands[i].label ? commands[i].label : "");
        gtk_widget_set_halign(l, GTK_ALIGN_START);
        gtk_box_append(GTK_BOX(r), l);
        gtk_button_set_child(GTK_BUTTON(row_btn), r);
        g_object_set_data(G_OBJECT(row_btn), "lux-cmd-idx", (gpointer)(intptr_t)i);
        g_object_set_data(G_OBJECT(row_btn), "lux-cmd-lbl", (gpointer)(commands[i].label ? commands[i].label : ""));
        g_signal_connect(row_btn, "clicked", G_CALLBACK(lux_cmdk_run), st);
        gtk_box_append(GTK_BOX(list), row_btn);
    }

    gtk_box_append(GTK_BOX(box), list);
    g_object_set_data_full(G_OBJECT(box), "lux-cmdk", st, free);
    lux_attach_esc(box, NULL, NULL);
    return box;
}
#else
void *lux_gtk_pop_menu_new(const LuxEnv *e, void *p, const LuxMenuItem *i, size_t n, LuxIndexCallback c, void *u) { (void)e;(void)p;(void)i;(void)n;(void)c;(void)u; return NULL; }
void *lux_gtk_modal_new(const LuxEnv *e, const char *t, const char *b, const char *ok, const char *ca, LuxVoidCallback c1, LuxVoidCallback c2, void *u) { (void)e;(void)t;(void)b;(void)ok;(void)ca;(void)c1;(void)c2;(void)u; return NULL; }
void *lux_gtk_side_drawer_new(const LuxEnv *e, const char *t, void *b, LuxVoidCallback c, void *u) { (void)e;(void)t;(void)b;(void)c;(void)u; return NULL; }
void *lux_gtk_toast_new(const LuxEnv *e, LuxSemanticTone t, const char *m, const char *a, int32_t ms, LuxVoidCallback c, void *u) { (void)e;(void)t;(void)m;(void)a;(void)ms;(void)c;(void)u; return NULL; }
void *lux_gtk_command_palette_new(const LuxEnv *e, const LuxMenuItem *cm, size_t n, LuxIndexCallback c, void *u) { (void)e;(void)cm;(void)n;(void)c;(void)u; return NULL; }
#endif
