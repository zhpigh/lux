/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_widgets_extra.c — High-Frequency Shared GTK4 Widgets:
 * LuxBadge, LuxKeycap, LuxProgressBar, LuxQuotaRing, LuxSlider (4-level AI
 * effort knob), and LuxFilterBar.
 */

#include "lux_ui_linux.h"

#include <math.h>
#include <stdlib.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>

#define LUX_EXTRA_PI 3.14159265358979323846

static void lux_ex_rgba(cairo_t *cr, LuxRgba c) {
    cairo_set_source_rgba(cr, (double)c.r / 255.0, (double)c.g / 255.0,
                          (double)c.b / 255.0, (double)c.a);
}

void *lux_gtk_badge_new(const LuxEnv *env, const char *text, LuxSemanticTone tone) {
    (void)env;
    GtkWidget *lbl = gtk_label_new(text ? text : "");
    gtk_widget_add_css_class(lbl, "lux-badge");
    if (tone == LUX_TONE_SUCCESS) gtk_widget_add_css_class(lbl, "success");
    else if (tone == LUX_TONE_INFO) gtk_widget_add_css_class(lbl, "info");
    else if (tone == LUX_TONE_WARNING) gtk_widget_add_css_class(lbl, "warning");
    else if (tone == LUX_TONE_DANGER) gtk_widget_add_css_class(lbl, "danger");
    gtk_widget_set_valign(lbl, GTK_ALIGN_CENTER);
    return lbl;
}

void *lux_gtk_keycap_new(const LuxEnv *env, const char *shortcut_text) {
    (void)env;
    char iso[64];
    lux_locale_env_bidi_ltr(shortcut_text ? shortcut_text : "", iso, sizeof(iso));
    GtkWidget *lbl = gtk_label_new(iso);
    gtk_widget_add_css_class(lbl, "lux-keycap");
    gtk_widget_set_valign(lbl, GTK_ALIGN_CENTER);
    return lbl;
}

typedef struct LuxProgState {
    LuxRgba track;
    LuxRgba fill;
    float frac;
    bool is_rtl;
} LuxProgState;

static void lux_prog_draw(GtkDrawingArea *a, cairo_t *cr, int w, int h, gpointer data) {
    (void)a;
    const LuxProgState *st = (const LuxProgState *)data;
    double fw = (double)w, fh = (double)h;
    double clamped = st->frac < 0.0f ? 0.0 : (st->frac > 1.0f ? 1.0 : (double)st->frac);

    lux_ex_rgba(cr, st->track);
    cairo_rectangle(cr, 0.0, 0.0, fw, fh);
    cairo_fill(cr);

    double fill_w = fw * clamped;
    double fx = st->is_rtl ? (fw - fill_w) : 0.0;
    lux_ex_rgba(cr, st->fill);
    cairo_rectangle(cr, fx, 0.0, fill_w, fh);
    cairo_fill(cr);
}

void *lux_gtk_progress_bar_new(const LuxEnv *env, float fraction, LuxSemanticTone tone) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    LuxProgState *st = (LuxProgState *)calloc(1, sizeof(LuxProgState));
    st->track = env->theme.palette->bg_track;
    st->fill = (tone == LUX_TONE_NEUTRAL)
        ? env->theme.palette->pill_active_bg
        : lux_palette_tone_color(env->theme.palette, tone);
    st->frac = fraction;
    st->is_rtl = env->locale.is_rtl;

    GtkWidget *da = gtk_drawing_area_new();
    gtk_drawing_area_set_content_height(GTK_DRAWING_AREA(da), 4);
    gtk_widget_set_hexpand(da, TRUE);
    gtk_widget_set_valign(da, GTK_ALIGN_CENTER);
    gtk_drawing_area_set_draw_func(GTK_DRAWING_AREA(da), lux_prog_draw, st, free);
    return da;
}

typedef struct LuxRingState {
    LuxRgba track;
    LuxRgba fill;
    float frac;
} LuxRingState;

static void lux_ring_draw(GtkDrawingArea *a, cairo_t *cr, int w, int h, gpointer data) {
    (void)a;
    const LuxRingState *st = (const LuxRingState *)data;
    double cx = (double)w * 0.5, cy = (double)h * 0.5;
    double r = ((w < h ? (double)w : (double)h) * 0.5) - 3.0;
    if (r < 2.0) r = 2.0;
    double clamped = st->frac < 0.0f ? 0.0 : (st->frac > 1.0f ? 1.0 : (double)st->frac);

    cairo_set_line_width(cr, 3.0);
    cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND);
    lux_ex_rgba(cr, st->track);
    cairo_arc(cr, cx, cy, r, 0.0, 2.0 * LUX_EXTRA_PI);
    cairo_stroke(cr);

    lux_ex_rgba(cr, st->fill);
    cairo_arc(cr, cx, cy, r, -LUX_EXTRA_PI * 0.5, -LUX_EXTRA_PI * 0.5 + 2.0 * LUX_EXTRA_PI * clamped);
    cairo_stroke(cr);
}

void *lux_gtk_quota_ring_new(const LuxEnv *env, float fraction, float diameter_px,
                             LuxSemanticTone tone, const char *center_label) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    int d = (int)ceilf(diameter_px >= 24.0f ? diameter_px : 38.0f);
    GtkWidget *ov = gtk_overlay_new();
    gtk_widget_set_size_request(ov, d, d);

    LuxRingState *st = (LuxRingState *)calloc(1, sizeof(LuxRingState));
    st->track = env->theme.palette->border_strong;
    st->fill = lux_palette_tone_color(env->theme.palette, tone);
    st->frac = fraction;

    GtkWidget *da = gtk_drawing_area_new();
    gtk_drawing_area_set_content_width(GTK_DRAWING_AREA(da), d);
    gtk_drawing_area_set_content_height(GTK_DRAWING_AREA(da), d);
    gtk_drawing_area_set_draw_func(GTK_DRAWING_AREA(da), lux_ring_draw, st, free);
    gtk_overlay_set_child(GTK_OVERLAY(ov), da);

    if (center_label != NULL) {
        char iso[32];
        lux_locale_env_bidi_ltr(center_label, iso, sizeof(iso));
        GtkWidget *lbl = gtk_label_new(iso);
        gtk_widget_add_css_class(lbl, "lux-mono");
        gtk_widget_add_css_class(lbl, "lux-muted");
        gtk_widget_set_halign(lbl, GTK_ALIGN_CENTER);
        gtk_widget_set_valign(lbl, GTK_ALIGN_CENTER);
        gtk_overlay_add_overlay(GTK_OVERLAY(ov), lbl);
    }
    return ov;
}

typedef struct LuxSliderState {
    const LuxPalette *palette;
    int32_t level;
    bool is_rtl;
    LuxIndexCallback cb;
    void *ud;
} LuxSliderState;

static void lux_slider_draw(GtkDrawingArea *a, cairo_t *cr, int w, int h, gpointer data) {
    (void)a;
    const LuxSliderState *st = (const LuxSliderState *)data;
    const LuxPalette *p = st->palette;
    double pad = 10.0, cy = (double)h * 0.5;
    double span = (double)w - 2.0 * pad;
    if (span < 12.0) span = 12.0;

    cairo_set_line_width(cr, 3.0);
    cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND);
    lux_ex_rgba(cr, p->bg_track);
    cairo_move_to(cr, pad, cy);
    cairo_line_to(cr, pad + span, cy);
    cairo_stroke(cr);

    double t = (double)st->level / 3.0;
    double kx = st->is_rtl ? (pad + span * (1.0 - t)) : (pad + span * t);

    lux_ex_rgba(cr, p->pill_active_bg);
    cairo_move_to(cr, st->is_rtl ? (pad + span) : pad, cy);
    cairo_line_to(cr, kx, cy);
    cairo_stroke(cr);

    for (int i = 0; i < 4; ++i) {
        double dt = (double)i / 3.0;
        double dx = st->is_rtl ? (pad + span * (1.0 - dt)) : (pad + span * dt);
        cairo_arc(cr, dx, cy, 3.0, 0.0, 2.0 * LUX_EXTRA_PI);
        lux_ex_rgba(cr, i <= st->level ? p->pill_active_bg : p->border_strong);
        cairo_fill(cr);
    }

    cairo_arc(cr, kx, cy, 7.0, 0.0, 2.0 * LUX_EXTRA_PI);
    lux_ex_rgba(cr, p->pill_active_bg);
    cairo_fill(cr);
    cairo_arc(cr, kx, cy, 3.0, 0.0, 2.0 * LUX_EXTRA_PI);
    lux_ex_rgba(cr, p->pill_active_text);
    cairo_fill(cr);
}

static void lux_slider_click(GtkGestureClick *g, int n, double x, double y, gpointer data) {
    (void)n; (void)y;
    LuxSliderState *st = (LuxSliderState *)data;
    GtkWidget *w = gtk_event_controller_get_widget(GTK_EVENT_CONTROLLER(g));
    double width = (double)gtk_widget_get_width(w), pad = 10.0;
    double span = (width - 2.0 * pad > 1.0) ? (width - 2.0 * pad) : 1.0;
    double norm = (x - pad) / span;
    if (st->is_rtl) norm = 1.0 - norm;
    int32_t lvl = (int32_t)llround(norm * 3.0);
    if (lvl < 0) lvl = 0;
    if (lvl > 3) lvl = 3;
    st->level = lvl;
    gtk_widget_queue_draw(w);
    if (st->cb) st->cb(lvl, st->ud);
}

void *lux_gtk_thinking_slider_new(const LuxEnv *env, int32_t level_0_to_3,
                                  LuxIndexCallback on_change, void *user_data) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    GtkWidget *col = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE1);

    LuxSliderState *st = (LuxSliderState *)calloc(1, sizeof(LuxSliderState));
    st->palette = env->theme.palette;
    st->level = (level_0_to_3 < 0) ? 0 : ((level_0_to_3 > 3) ? 3 : level_0_to_3);
    st->is_rtl = env->locale.is_rtl;
    st->cb = on_change;
    st->ud = user_data;

    GtkWidget *da = gtk_drawing_area_new();
    gtk_drawing_area_set_content_width(GTK_DRAWING_AREA(da), 180);
    gtk_drawing_area_set_content_height(GTK_DRAWING_AREA(da), 22);
    gtk_widget_set_hexpand(da, TRUE);
    gtk_drawing_area_set_draw_func(GTK_DRAWING_AREA(da), lux_slider_draw, st, free);
    GtkGesture *clk = gtk_gesture_click_new();
    g_signal_connect(clk, "pressed", G_CALLBACK(lux_slider_click), st);
    gtk_widget_add_controller(da, GTK_EVENT_CONTROLLER(clk));
    gtk_box_append(GTK_BOX(col), da);

    const char *keys[4] = { "aiThinkingLow", "aiThinkingMedium", "aiThinkingHigh", "aiThinkingXhigh" };
    GtkWidget *ticks = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 0);
    gtk_box_set_homogeneous(GTK_BOX(ticks), TRUE);
    for (int i = 0; i < 4; ++i) {
        GtkWidget *tl = gtk_label_new(lux_locale_env_t(&env->locale, keys[i]));
        gtk_widget_add_css_class(tl, "lux-muted");
        gtk_box_append(GTK_BOX(ticks), tl);
    }
    gtk_box_append(GTK_BOX(col), ticks);
    return col;
}

typedef struct LuxFilterState {
    GtkWidget **pills;
    size_t count;
    LuxIndexCallback cb;
    void *ud;
} LuxFilterState;

static void lux_filter_free(gpointer p) {
    LuxFilterState *st = (LuxFilterState *)p;
    if (st) { free(st->pills); free(st); }
}

static void lux_filter_clicked(GtkButton *btn, gpointer data) {
    LuxFilterState *st = (LuxFilterState *)data;
    int32_t idx = (int32_t)(intptr_t)g_object_get_data(G_OBJECT(btn), "lux-flt-idx");
    for (size_t i = 0; i < st->count; ++i) {
        if ((int32_t)i == idx) gtk_widget_add_css_class(st->pills[i], "active");
        else gtk_widget_remove_css_class(st->pills[i], "active");
    }
    if (st->cb) st->cb(idx, st->ud);
}

void *lux_gtk_filter_bar_new(const LuxEnv *env, const char *const *labels, size_t count,
                             int32_t active_index, LuxIndexCallback on_select, void *user_data) {
    (void)env;
    if (count == 0u) return NULL;
    GtkWidget *box = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    LuxFilterState *st = (LuxFilterState *)calloc(1, sizeof(LuxFilterState));
    st->pills = (GtkWidget **)calloc(count, sizeof(GtkWidget *));
    st->count = count;
    st->cb = on_select;
    st->ud = user_data;

    for (size_t i = 0; i < count; ++i) {
        GtkWidget *b = gtk_button_new_with_label(labels && labels[i] ? labels[i] : "");
        gtk_widget_add_css_class(b, "lux-filter-pill");
        if ((int32_t)i == active_index) gtk_widget_add_css_class(b, "active");
        g_object_set_data(G_OBJECT(b), "lux-flt-idx", (gpointer)(intptr_t)i);
        g_signal_connect(b, "clicked", G_CALLBACK(lux_filter_clicked), st);
        gtk_box_append(GTK_BOX(box), b);
        st->pills[i] = b;
    }
    g_object_set_data_full(G_OBJECT(box), "lux-flt", st, lux_filter_free);
    return box;
}
#else
void *lux_gtk_badge_new(const LuxEnv *e, const char *t, LuxSemanticTone tn) { (void)e;(void)t;(void)tn; return NULL; }
void *lux_gtk_keycap_new(const LuxEnv *e, const char *s) { (void)e;(void)s; return NULL; }
void *lux_gtk_progress_bar_new(const LuxEnv *e, float f, LuxSemanticTone t) { (void)e;(void)f;(void)t; return NULL; }
void *lux_gtk_quota_ring_new(const LuxEnv *e, float f, float d, LuxSemanticTone t, const char *l) { (void)e;(void)f;(void)d;(void)t;(void)l; return NULL; }
void *lux_gtk_thinking_slider_new(const LuxEnv *e, int32_t l, LuxIndexCallback c, void *u) { (void)e;(void)l;(void)c;(void)u; return NULL; }
void *lux_gtk_filter_bar_new(const LuxEnv *e, const char *const *l, size_t n, int32_t a, LuxIndexCallback c, void *u) { (void)e;(void)l;(void)n;(void)a;(void)c;(void)u; return NULL; }
#endif
