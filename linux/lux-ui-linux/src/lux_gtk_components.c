/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_components.c — Widget Specs & Core Interactive GTK4 Components:
 * Button, SegmentedControl, Card, ListCard, TextInput, and NavItem.
 */

#include "lux_ui_linux.h"

#include <stdlib.h>
#include <string.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>
#endif

static const LuxWidgetSpec LUX_WIDGET_SPECS[LUX_WIDGET_COUNT] = {
    { LUX_WIDGET_BUTTON,            "Button",          "btn",             "button",      LUX_METRIC_BUTTON_MD_HEIGHT, LUX_METRIC_BUTTON_MD_RADIUS, true,  false },
    { LUX_WIDGET_SEGMENTED_CONTROL, "SegmentedControl","seg",             "tablist",     LUX_METRIC_SEGMENT_HEIGHT,   LUX_METRIC_SEGMENT_RADIUS,   true,  false },
    { LUX_WIDGET_SWITCH,            "Switch",          "lux-switch",      "switch",      LUX_METRIC_SWITCH_HEIGHT,    LUX_METRIC_RADIUS_PILL,      true,  false },
    { LUX_WIDGET_CARD,              "Card",            "card",            "group",       0.0f,                        LUX_METRIC_RADIUS_MD,        true,  false },
    { LUX_WIDGET_LIST_CARD,         "ListCard",        "list-card",       "list",        0.0f,                        LUX_METRIC_RADIUS_MD,        true,  false },
    { LUX_WIDGET_TEXT_INPUT,        "TextInput",       "lux-input-wrap",  "textbox",     LUX_METRIC_BUTTON_MD_HEIGHT, LUX_METRIC_RADIUS_SM,        true,  false },
    { LUX_WIDGET_POP_MENU,          "PopMenu",         "pop-menu",        "menu",        0.0f,                        LUX_METRIC_RADIUS_MD,        true,  true  },
    { LUX_WIDGET_MODAL,             "Modal",           "modal",           "dialog",      0.0f,                        LUX_METRIC_RADIUS_LG,        true,  true  },
    { LUX_WIDGET_SIDE_DRAWER,       "SideDrawer",      "drawer",          "dialog",      0.0f,                        0.0f,                        true,  true  },
    { LUX_WIDGET_STATUS_DOT,        "StatusDot",       "sdot",            "status",      LUX_METRIC_STATUS_DOT_SIZE,  LUX_METRIC_RADIUS_PILL,      true,  false },
    { LUX_WIDGET_PROGRESS_BAR,      "ProgressBar",     "lux-progress",    "progressbar", LUX_METRIC_PROGRESS_BAR_HEIGHT, LUX_METRIC_RADIUS_PILL,   true,  false },
    { LUX_WIDGET_TOAST,             "Toast",           "toast",           "status",      44.0f,                       LUX_METRIC_RADIUS_MD,        true,  true  },
    { LUX_WIDGET_COMMAND_PALETTE,   "CommandPalette",  "modal",           "dialog",      LUX_METRIC_BUTTON_MD_HEIGHT, LUX_METRIC_RADIUS_LG,        true,  true  },
    { LUX_WIDGET_NAV_ITEM,          "NavItem",         "nav-item",        "button",      LUX_METRIC_NAV_ITEM_HEIGHT,  LUX_METRIC_NAV_ITEM_RADIUS,  false, false },
    { LUX_WIDGET_RESIZER,           "Resizer",         "sb-resizer",      "separator",   0.0f,                        0.0f,                        false, false },
    { LUX_WIDGET_BADGE,             "Badge",           "lux-badge",       "status",      20.0f,                       LUX_METRIC_RADIUS_PILL,      true,  false },
    { LUX_WIDGET_KEYCAP,            "Keycap",          "lux-keycap",      "presentation",20.0f,                       LUX_METRIC_RADIUS_XS,        true,  false },
    { LUX_WIDGET_QUOTA_RING,        "QuotaRing",       "lux-quota-ring",  "meter",       36.0f,                       LUX_METRIC_RADIUS_PILL,      true,  false },
    { LUX_WIDGET_SLIDER,            "Slider",          "lux-slider",      "slider",      28.0f,                       LUX_METRIC_RADIUS_PILL,      true,  false },
    { LUX_WIDGET_TABLE,             "Table",           "card",            "table",       0.0f,                        LUX_METRIC_RADIUS_MD,        true,  false },
    { LUX_WIDGET_FILTER_BAR,        "FilterBar",       "lux-filter-bar",  "tablist",     LUX_METRIC_BUTTON_XS_HEIGHT, LUX_METRIC_RADIUS_PILL,      true,  false },
    { LUX_WIDGET_AVATAR,            "Avatar",          "lux-avatar",      "img",         32.0f,                       LUX_METRIC_RADIUS_PILL,      true,  false },
    { LUX_WIDGET_QR_CODE,           "QrCode",          "lux-qr-code",     "img",         120.0f,                      LUX_METRIC_RADIUS_SM,        true,  false },
    { LUX_WIDGET_MARKDOWN_VIEW,     "MarkdownView",    "card",            "document",    0.0f,                        LUX_METRIC_RADIUS_MD,        true,  false }
};

const LuxWidgetSpec *lux_linux_widget_spec(LuxWidgetKind kind) {
    if ((int)kind < 0 || kind >= LUX_WIDGET_COUNT) return NULL;
    return &LUX_WIDGET_SPECS[kind];
}

float lux_linux_button_height(LuxControlSize size) {
    switch (size) {
        case LUX_SIZE_XS: return LUX_METRIC_BUTTON_XS_HEIGHT;
        case LUX_SIZE_SM: return LUX_METRIC_BUTTON_SM_HEIGHT;
        case LUX_SIZE_MD:
        default:          return LUX_METRIC_BUTTON_MD_HEIGHT;
    }
}

#ifdef LUX_HAS_GTK4
typedef struct LuxVoidCbBox { LuxVoidCallback cb; void *ud; } LuxVoidCbBox;
static void lux_on_btn_clicked(GtkButton *btn, gpointer data) {
    (void)btn;
    LuxVoidCbBox *b = (LuxVoidCbBox *)data;
    if (b && b->cb) b->cb(b->ud);
}

void *lux_gtk_button_new(const LuxEnv *env, const char *label, const char *icon_key,
                         LuxButtonVariant variant, LuxControlSize size,
                         LuxVoidCallback on_click, void *user_data) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    const LuxPalette *p = env->theme.palette;
    GtkWidget *btn = gtk_button_new();
    gtk_widget_add_css_class(btn, "btn");
    if (size == LUX_SIZE_XS) gtk_widget_add_css_class(btn, "xs");
    else if (size == LUX_SIZE_SM) gtk_widget_add_css_class(btn, "sm");
    if (variant == LUX_BTN_PRIMARY) gtk_widget_add_css_class(btn, "primary");
    else if (variant == LUX_BTN_GHOST) gtk_widget_add_css_class(btn, "ghost");
    else if (variant == LUX_BTN_DESTRUCTIVE) gtk_widget_add_css_class(btn, "destructive");
    gtk_widget_set_size_request(btn, -1, (int)lux_linux_button_height(size));

    GtkWidget *row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE1 + 2);
    gtk_widget_set_halign(row, GTK_ALIGN_CENTER);
    LuxRgba tint = (variant == LUX_BTN_PRIMARY) ? p->pill_active_text
                 : ((variant == LUX_BTN_DESTRUCTIVE) ? p->text_on_oled
                 : ((variant == LUX_BTN_GHOST) ? p->text_secondary : p->text_primary));
    if (icon_key != NULL && icon_key[0] != '\0') {
        float isz = (size == LUX_SIZE_XS) ? 13.0f : LUX_METRIC_TOOLBAR_ICON_SIZE;
        gtk_box_append(GTK_BOX(row), (GtkWidget *)lux_gtk_icon_new(icon_key, isz, tint, env->locale.is_rtl));
    }
    if (label != NULL && label[0] != '\0') {
        gtk_box_append(GTK_BOX(row), gtk_label_new(label));
    }
    gtk_button_set_child(GTK_BUTTON(btn), row);

    if (on_click != NULL) {
        LuxVoidCbBox *box = (LuxVoidCbBox *)calloc(1, sizeof(LuxVoidCbBox));
        box->cb = on_click;
        box->ud = user_data;
        g_signal_connect(btn, "clicked", G_CALLBACK(lux_on_btn_clicked), box);
        g_object_set_data_full(G_OBJECT(btn), "lux-cb", box, free);
    }
    return btn;
}

typedef struct LuxSegState {
    GtkWidget **buttons;
    size_t count;
    int32_t active;
    LuxIndexCallback cb;
    void *ud;
} LuxSegState;

static void lux_seg_state_free(gpointer p) {
    LuxSegState *st = (LuxSegState *)p;
    if (st) { free(st->buttons); free(st); }
}

static void lux_seg_btn_clicked(GtkButton *btn, gpointer data) {
    LuxSegState *st = (LuxSegState *)data;
    int32_t idx = (int32_t)(intptr_t)g_object_get_data(G_OBJECT(btn), "lux-seg-idx");
    if (st == NULL || idx < 0 || (size_t)idx >= st->count) return;
    st->active = idx;
    for (size_t i = 0; i < st->count; ++i) {
        if ((int32_t)i == idx) gtk_widget_add_css_class(st->buttons[i], "active");
        else gtk_widget_remove_css_class(st->buttons[i], "active");
    }
    if (st->cb) st->cb(idx, st->ud);
}

void *lux_gtk_segmented_new(const LuxEnv *env, const char *const *labels,
                            const char *const *icon_keys, size_t count,
                            int32_t active_index, LuxIndexCallback on_select, void *user_data) {
    if (env == NULL || env->theme.palette == NULL || count == 0u) return NULL;
    GtkWidget *box = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SEGMENT_GAP);
    gtk_box_set_homogeneous(GTK_BOX(box), TRUE);
    gtk_widget_add_css_class(box, "seg");
    gtk_widget_set_size_request(box, -1, (int)LUX_METRIC_SEGMENT_HEIGHT);

    LuxSegState *st = (LuxSegState *)calloc(1, sizeof(LuxSegState));
    st->buttons = (GtkWidget **)calloc(count, sizeof(GtkWidget *));
    st->count = count;
    st->active = active_index;
    st->cb = on_select;
    st->ud = user_data;

    for (size_t i = 0; i < count; ++i) {
        GtkWidget *b = gtk_button_new();
        gtk_widget_add_css_class(b, "seg-btn");
        if ((int32_t)i == active_index) gtk_widget_add_css_class(b, "active");

        GtkWidget *inner = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE1);
        gtk_widget_set_halign(inner, GTK_ALIGN_CENTER);
        LuxRgba tint = ((int32_t)i == active_index) ? env->theme.palette->text_primary : env->theme.palette->text_muted;
        if (icon_keys != NULL && icon_keys[i] != NULL) {
            gtk_box_append(GTK_BOX(inner), (GtkWidget *)lux_gtk_icon_new(icon_keys[i], 14.0f, tint, env->locale.is_rtl));
        }
        if (labels != NULL && labels[i] != NULL) {
            gtk_box_append(GTK_BOX(inner), gtk_label_new(labels[i]));
        }
        gtk_button_set_child(GTK_BUTTON(b), inner);
        g_object_set_data(G_OBJECT(b), "lux-seg-idx", (gpointer)(intptr_t)i);
        g_signal_connect(b, "clicked", G_CALLBACK(lux_seg_btn_clicked), st);
        gtk_box_append(GTK_BOX(box), b);
        st->buttons[i] = b;
    }
    g_object_set_data_full(G_OBJECT(box), "lux-seg-state", st, lux_seg_state_free);
    return box;
}

void *lux_gtk_card_new(const LuxEnv *env, bool secondary) {
    (void)env;
    GtkWidget *box = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE3);
    gtk_widget_add_css_class(box, secondary ? "card-2" : "card");
    return box;
}

void *lux_gtk_list_card_new(const LuxEnv *env) {
    (void)env;
    GtkWidget *box = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0);
    gtk_widget_add_css_class(box, "list-card");
    return box;
}

static void lux_input_clear(GtkButton *btn, gpointer data) {
    (void)btn;
    gtk_editable_set_text(GTK_EDITABLE(data), "");
}

static void lux_input_toggle_secret(GtkButton *btn, gpointer data) {
    GtkEntry *entry = GTK_ENTRY(data);
    gboolean vis = !gtk_entry_get_visibility(entry);
    gtk_entry_set_visibility(entry, vis);
    GtkWidget *ic = gtk_button_get_child(btn);
    if (ic) lux_gtk_icon_set_key(ic, vis ? "eye" : "eyeOff");
}

void *lux_gtk_text_input_new(const LuxEnv *env, const char *placeholder,
                             const char *initial_text, bool clearable, bool secret) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    GtkWidget *wrap = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_add_css_class(wrap, "lux-input-wrap");
    gtk_widget_set_size_request(wrap, -1, (int)LUX_METRIC_BUTTON_MD_HEIGHT);

    GtkWidget *entry = gtk_entry_new();
    gtk_widget_add_css_class(entry, "lux-input");
    gtk_widget_set_hexpand(entry, TRUE);
    if (placeholder) gtk_entry_set_placeholder_text(GTK_ENTRY(entry), placeholder);
    if (initial_text) gtk_editable_set_text(GTK_EDITABLE(entry), initial_text);
    if (secret) gtk_entry_set_visibility(GTK_ENTRY(entry), FALSE);
    gtk_box_append(GTK_BOX(wrap), entry);

    if (secret) {
        GtkWidget *eye = gtk_button_new();
        gtk_widget_add_css_class(eye, "btn");
        gtk_widget_add_css_class(eye, "ghost");
        gtk_widget_add_css_class(eye, "xs");
        gtk_button_set_child(GTK_BUTTON(eye), (GtkWidget *)lux_gtk_icon_new("eyeOff", 14.0f, env->theme.palette->text_muted, false));
        g_signal_connect(eye, "clicked", G_CALLBACK(lux_input_toggle_secret), entry);
        gtk_box_append(GTK_BOX(wrap), eye);
    }
    if (clearable) {
        GtkWidget *clr = gtk_button_new();
        gtk_widget_add_css_class(clr, "btn");
        gtk_widget_add_css_class(clr, "ghost");
        gtk_widget_add_css_class(clr, "xs");
        gtk_button_set_child(GTK_BUTTON(clr), (GtkWidget *)lux_gtk_icon_new("close", 13.0f, env->theme.palette->text_muted, false));
        g_signal_connect(clr, "clicked", G_CALLBACK(lux_input_clear), entry);
        gtk_box_append(GTK_BOX(wrap), clr);
    }
    g_object_set_data(G_OBJECT(wrap), "lux-entry", entry);
    return wrap;
}

void *lux_gtk_nav_item_new(const LuxEnv *env, const char *icon_key, const char *label,
                           bool active, bool collapsed, LuxVoidCallback on_click, void *user_data) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    GtkWidget *btn = gtk_button_new();
    gtk_widget_add_css_class(btn, "nav-item");
    if (active) gtk_widget_add_css_class(btn, "active");
    gtk_widget_set_size_request(btn, -1, (int)LUX_METRIC_NAV_ITEM_HEIGHT);

    GtkWidget *row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_halign(row, collapsed ? GTK_ALIGN_CENTER : GTK_ALIGN_START);
    LuxRgba tint = active ? env->theme.palette->text_primary : env->theme.palette->text_secondary;
    if (icon_key != NULL) {
        gtk_box_append(GTK_BOX(row), (GtkWidget *)lux_gtk_icon_new(icon_key, LUX_METRIC_SIDEBAR_ICON_SIZE, tint, env->locale.is_rtl));
    }
    if (!collapsed && label != NULL) {
        GtkWidget *lbl = gtk_label_new(label);
        gtk_label_set_ellipsize(GTK_LABEL(lbl), PANGO_ELLIPSIZE_END);
        gtk_box_append(GTK_BOX(row), lbl);
    }
    gtk_button_set_child(GTK_BUTTON(btn), row);
    if (on_click != NULL) {
        LuxVoidCbBox *box = (LuxVoidCbBox *)calloc(1, sizeof(LuxVoidCbBox));
        box->cb = on_click;
        box->ud = user_data;
        g_signal_connect(btn, "clicked", G_CALLBACK(lux_on_btn_clicked), box);
        g_object_set_data_full(G_OBJECT(btn), "lux-cb", box, free);
    }
    return btn;
}
#else
void *lux_gtk_button_new(const LuxEnv *e, const char *l, const char *i, LuxButtonVariant v, LuxControlSize s, LuxVoidCallback c, void *u) { (void)e;(void)l;(void)i;(void)v;(void)s;(void)c;(void)u; return NULL; }
void *lux_gtk_segmented_new(const LuxEnv *e, const char *const *l, const char *const *i, size_t n, int32_t a, LuxIndexCallback c, void *u) { (void)e;(void)l;(void)i;(void)n;(void)a;(void)c;(void)u; return NULL; }
void *lux_gtk_card_new(const LuxEnv *e, bool s) { (void)e;(void)s; return NULL; }
void *lux_gtk_list_card_new(const LuxEnv *e) { (void)e; return NULL; }
void *lux_gtk_text_input_new(const LuxEnv *e, const char *p, const char *i, bool c, bool s) { (void)e;(void)p;(void)i;(void)c;(void)s; return NULL; }
void *lux_gtk_nav_item_new(const LuxEnv *e, const char *i, const char *l, bool a, bool c, LuxVoidCallback cb, void *u) { (void)e;(void)i;(void)l;(void)a;(void)c;(void)cb;(void)u; return NULL; }
#endif
