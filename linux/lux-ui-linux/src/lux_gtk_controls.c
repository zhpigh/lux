/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_controls.c — Cairo Interactive Controls: Dual-Semantic LuxSwitch
 * (MONOCHROME vs SEMANTIC_GREEN #30D158 + RTL), LuxStatusDot, and LuxResizer.
 */

#include "lux_ui_linux.h"

#include <math.h>
#include <stdlib.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>

#define LUX_CTRL_PI 3.14159265358979323846

static void lux_ctrl_set_rgba(cairo_t *cr, LuxRgba c) {
    cairo_set_source_rgba(cr, (double)c.r / 255.0, (double)c.g / 255.0,
                          (double)c.b / 255.0, (double)c.a);
}

static void lux_ctrl_rounded_rect(cairo_t *cr, double x, double y, double w, double h, double r) {
    double cr_r = (double)lux_clamp_corner_radius((float)r, (float)w, (float)h);
    cairo_new_sub_path(cr);
    cairo_arc(cr, x + w - cr_r, y + cr_r, cr_r, -LUX_CTRL_PI * 0.5, 0.0);
    cairo_arc(cr, x + w - cr_r, y + h - cr_r, cr_r, 0.0, LUX_CTRL_PI * 0.5);
    cairo_arc(cr, x + cr_r, y + h - cr_r, cr_r, LUX_CTRL_PI * 0.5, LUX_CTRL_PI);
    cairo_arc(cr, x + cr_r, y + cr_r, cr_r, LUX_CTRL_PI, LUX_CTRL_PI * 1.5);
    cairo_close_path(cr);
}

typedef struct LuxSwitchState {
    const LuxPalette *palette;
    bool active;
    LuxSwitchTone tone;
    bool is_rtl;
    bool compact;
    LuxBoolCallback cb;
    void *ud;
} LuxSwitchState;

static void lux_switch_draw(GtkDrawingArea *area, cairo_t *cr, int width, int height, gpointer data) {
    (void)area;
    const LuxSwitchState *st = (const LuxSwitchState *)data;
    if (st == NULL || st->palette == NULL) return;
    const LuxPalette *p = st->palette;

    LuxRgba track = st->active
        ? (st->tone == LUX_SWITCH_SEMANTIC_GREEN ? p->switch_green_on_track : p->switch_mono_on_track)
        : (st->tone == LUX_SWITCH_SEMANTIC_GREEN ? p->switch_green_off_track : p->switch_mono_off_track);
    LuxRgba knob = st->active
        ? (st->tone == LUX_SWITCH_SEMANTIC_GREEN ? p->switch_green_on_knob : p->switch_mono_on_knob)
        : (st->tone == LUX_SWITCH_SEMANTIC_GREEN ? p->switch_green_off_knob : p->switch_mono_off_knob);

    double w = (double)width, h = (double)height;
    lux_ctrl_rounded_rect(cr, 0.0, 0.0, w, h, (double)LUX_METRIC_RADIUS_PILL);
    lux_ctrl_set_rgba(cr, track);
    cairo_fill(cr);

    double kd = st->compact ? (double)LUX_METRIC_SWITCH_COMPACT_KNOB : (double)LUX_METRIC_SWITCH_KNOB;
    double pad = (h - kd) * 0.5;
    bool knob_right = st->is_rtl ? !st->active : st->active;
    double kx = knob_right ? (w - pad - kd) : pad;
    cairo_arc(cr, kx + kd * 0.5, h * 0.5, kd * 0.5, 0.0, 2.0 * LUX_CTRL_PI);
    lux_ctrl_set_rgba(cr, knob);
    cairo_fill(cr);
}

static void lux_switch_toggle(GtkWidget *w, LuxSwitchState *st) {
    st->active = !st->active;
    gtk_accessible_update_state(GTK_ACCESSIBLE(w), GTK_ACCESSIBLE_STATE_CHECKED,
                                st->active ? GTK_ACCESSIBLE_TRISTATE_TRUE : GTK_ACCESSIBLE_TRISTATE_FALSE, -1);
    gtk_widget_queue_draw(w);
    if (st->cb) st->cb(st->active, st->ud);
}

static void lux_switch_clicked(GtkGestureClick *g, int n_press, double x, double y, gpointer data) {
    (void)n_press; (void)x; (void)y;
    lux_switch_toggle(gtk_event_controller_get_widget(GTK_EVENT_CONTROLLER(g)), (LuxSwitchState *)data);
}

static gboolean lux_switch_key(GtkEventControllerKey *k, guint keyval, guint kc, GdkModifierType mod, gpointer data) {
    (void)kc; (void)mod;
    if (keyval == GDK_KEY_space || keyval == GDK_KEY_Return || keyval == GDK_KEY_KP_Enter) {
        lux_switch_toggle(gtk_event_controller_get_widget(GTK_EVENT_CONTROLLER(k)), (LuxSwitchState *)data);
        return TRUE;
    }
    return FALSE;
}

void *lux_gtk_switch_new(const LuxEnv *env, bool active, LuxSwitchTone tone,
                         bool compact, LuxBoolCallback on_toggle, void *user_data) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    LuxSwitchState *st = (LuxSwitchState *)calloc(1, sizeof(LuxSwitchState));
    st->palette = env->theme.palette;
    st->active = active;
    st->tone = tone;
    st->is_rtl = env->locale.is_rtl;
    st->compact = compact;
    st->cb = on_toggle;
    st->ud = user_data;

    GtkWidget *da = gtk_drawing_area_new();
    int w = (int)(compact ? LUX_METRIC_SWITCH_COMPACT_WIDTH : LUX_METRIC_SWITCH_WIDTH);
    int h = (int)(compact ? LUX_METRIC_SWITCH_COMPACT_HEIGHT : LUX_METRIC_SWITCH_HEIGHT);
    gtk_drawing_area_set_content_width(GTK_DRAWING_AREA(da), w);
    gtk_drawing_area_set_content_height(GTK_DRAWING_AREA(da), h);
    gtk_widget_set_valign(da, GTK_ALIGN_CENTER);
    gtk_widget_set_focusable(da, TRUE);
    gtk_drawing_area_set_draw_func(GTK_DRAWING_AREA(da), lux_switch_draw, st, free);

    GtkGesture *click = gtk_gesture_click_new();
    g_signal_connect(click, "pressed", G_CALLBACK(lux_switch_clicked), st);
    gtk_widget_add_controller(da, GTK_EVENT_CONTROLLER(click));

    GtkEventController *key = gtk_event_controller_key_new();
    g_signal_connect(key, "key-pressed", G_CALLBACK(lux_switch_key), st);
    gtk_widget_add_controller(da, key);
    return da;
}

typedef struct LuxDotState { LuxRgba color; } LuxDotState;
static void lux_dot_draw(GtkDrawingArea *a, cairo_t *cr, int w, int h, gpointer data) {
    (void)a;
    const LuxDotState *st = (const LuxDotState *)data;
    double d = (w < h) ? (double)w : (double)h;
    cairo_arc(cr, (double)w * 0.5, (double)h * 0.5, d * 0.5, 0.0, 2.0 * LUX_CTRL_PI);
    lux_ctrl_set_rgba(cr, st->color);
    cairo_fill(cr);
}

void *lux_gtk_status_dot_new(const LuxEnv *env, LuxSemanticTone tone, float diameter_px) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    float d = diameter_px >= LUX_METRIC_STATUS_DOT_SIZE ? diameter_px : LUX_METRIC_STATUS_DOT_SIZE;
    if (d > LUX_METRIC_STATUS_DOT_MAX_SIZE) d = LUX_METRIC_STATUS_DOT_MAX_SIZE;
    LuxDotState *st = (LuxDotState *)calloc(1, sizeof(LuxDotState));
    st->color = lux_palette_tone_color(env->theme.palette, tone);
    GtkWidget *da = gtk_drawing_area_new();
    gtk_drawing_area_set_content_width(GTK_DRAWING_AREA(da), (int)ceilf(d));
    gtk_drawing_area_set_content_height(GTK_DRAWING_AREA(da), (int)ceilf(d));
    gtk_widget_set_valign(da, GTK_ALIGN_CENTER);
    gtk_drawing_area_set_draw_func(GTK_DRAWING_AREA(da), lux_dot_draw, st, free);
    return da;
}

typedef struct LuxResizerState {
    LuxDragCallback on_drag;
    LuxVoidCallback on_dbl;
    void *ud;
    double last_x;
} LuxResizerState;

static void lux_resizer_drag_begin(GtkGestureDrag *g, double sx, double sy, gpointer data) {
    (void)sx; (void)sy;
    ((LuxResizerState *)data)->last_x = 0.0;
    gtk_widget_add_css_class(gtk_event_controller_get_widget(GTK_EVENT_CONTROLLER(g)), "dragging");
}

static void lux_resizer_drag_update(GtkGestureDrag *g, double ox, double oy, gpointer data) {
    (void)g; (void)oy;
    LuxResizerState *st = (LuxResizerState *)data;
    int32_t delta = (int32_t)(ox - st->last_x);
    if (delta != 0) {
        st->last_x = ox;
        if (st->on_drag) st->on_drag(delta, st->ud);
    }
}

static void lux_resizer_drag_end(GtkGestureDrag *g, double ox, double oy, gpointer data) {
    (void)ox; (void)oy; (void)data;
    gtk_widget_remove_css_class(gtk_event_controller_get_widget(GTK_EVENT_CONTROLLER(g)), "dragging");
}

static void lux_resizer_dbl(GtkGestureClick *g, int n_press, double x, double y, gpointer data) {
    (void)g; (void)x; (void)y;
    LuxResizerState *st = (LuxResizerState *)data;
    if (n_press == 2 && st->on_dbl) st->on_dbl(st->ud);
}

void *lux_gtk_resizer_new(const LuxEnv *env, LuxDragCallback on_drag,
                          LuxVoidCallback on_double_click, void *user_data) {
    (void)env;
    GtkWidget *bar = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0);
    gtk_widget_add_css_class(bar, "sb-resizer");
    gtk_widget_set_size_request(bar, (int)LUX_METRIC_RESIZER_HIT_WIDTH, -1);

    GdkCursor *cur = gdk_cursor_new_from_name("ew-resize", NULL);
    if (cur != NULL) { gtk_widget_set_cursor(bar, cur); g_object_unref(cur); }

    LuxResizerState *st = (LuxResizerState *)calloc(1, sizeof(LuxResizerState));
    st->on_drag = on_drag;
    st->on_dbl = on_double_click;
    st->ud = user_data;

    GtkGesture *drag = gtk_gesture_drag_new();
    g_signal_connect(drag, "drag-begin", G_CALLBACK(lux_resizer_drag_begin), st);
    g_signal_connect(drag, "drag-update", G_CALLBACK(lux_resizer_drag_update), st);
    g_signal_connect(drag, "drag-end", G_CALLBACK(lux_resizer_drag_end), st);
    gtk_widget_add_controller(bar, GTK_EVENT_CONTROLLER(drag));

    GtkGesture *dbl = gtk_gesture_click_new();
    g_signal_connect(dbl, "pressed", G_CALLBACK(lux_resizer_dbl), st);
    gtk_widget_add_controller(bar, GTK_EVENT_CONTROLLER(dbl));
    g_object_set_data_full(G_OBJECT(bar), "lux-resizer", st, free);
    return bar;
}
#else
void *lux_gtk_switch_new(const LuxEnv *e, bool a, LuxSwitchTone t, bool k, LuxBoolCallback c, void *u) { (void)e;(void)a;(void)t;(void)k;(void)c;(void)u; return NULL; }
void *lux_gtk_status_dot_new(const LuxEnv *e, LuxSemanticTone t, float d) { (void)e;(void)t;(void)d; return NULL; }
void *lux_gtk_resizer_new(const LuxEnv *e, LuxDragCallback d, LuxVoidCallback b, void *u) { (void)e;(void)d;(void)b;(void)u; return NULL; }
#endif
