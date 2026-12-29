/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_svg_cairo.c — Cairo Vector Renderer & GTK4 DrawingArea Widget
 * for all 251 icons (mirror_in_rtl + per-path explicit color_argb flags).
 */

#include "lux_gtk_svg.h"

#include <math.h>
#include <stdlib.h>
#include <string.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>

#define LUX_CAIRO_PI 3.14159265358979323846

static void lux_cairo_rrect(cairo_t *cr, double x, double y, double w, double h, double r) {
    double rr = (double)lux_clamp_corner_radius((float)r, (float)w, (float)h);
    cairo_new_sub_path(cr);
    cairo_arc(cr, x + w - rr, y + rr, rr, -LUX_CAIRO_PI * 0.5, 0.0);
    cairo_arc(cr, x + w - rr, y + h - rr, rr, 0.0, LUX_CAIRO_PI * 0.5);
    cairo_arc(cr, x + rr, y + h - rr, rr, LUX_CAIRO_PI * 0.5, LUX_CAIRO_PI);
    cairo_arc(cr, x + rr, y + rr, rr, LUX_CAIRO_PI, LUX_CAIRO_PI * 1.5);
    cairo_close_path(cr);
}

bool lux_svg_render_cairo(cairo_t *cr, const LuxVectorIcon *icon,
                          double x, double y, double width, double height,
                          LuxRgba tint, bool is_rtl) {
    if (cr == NULL || icon == NULL || width <= 0.0 || height <= 0.0) return false;
    LuxSvgViewBox vb;
    if (!lux_svg_parse_viewbox(icon->view_box, &vb)) return false;

    double sx = width / vb.width;
    double sy = height / vb.height;
    double scale = (sx < sy) ? sx : sy;
    double fw = vb.width * scale;
    double fh = vb.height * scale;
    double ox = x + (width - fw) * 0.5;
    double oy = y + (height - fh) * 0.5;
    bool is_flag = (icon->key != NULL && strncmp(icon->key, "flag.", 5) == 0);

    cairo_save(cr);
    if (is_flag) {
        lux_cairo_rrect(cr, ox, oy, fw, fh, 2.0);
        cairo_clip(cr);
    }
    if (is_rtl && icon->mirror_in_rtl) {
        cairo_translate(cr, x + width * 0.5, y + height * 0.5);
        cairo_scale(cr, -1.0, 1.0);
        cairo_translate(cr, -(x + width * 0.5), -(y + height * 0.5));
    }
    cairo_translate(cr, ox, oy);
    cairo_scale(cr, scale, scale);
    cairo_translate(cr, -vb.x, -vb.y);

    for (size_t i = 0; i < icon->path_count; ++i) {
        const LuxVectorPath *vp = &icon->paths[i];
        LuxSvgPathBuf pb;
        if (!lux_svg_parse_path(vp->d, &pb)) {
            cairo_restore(cr);
            return false;
        }
        cairo_new_path(cr);
        for (size_t j = 0; j < pb.count; ++j) {
            const LuxSvgCmd *c = &pb.cmds[j];
            if (c->op == LUX_SVG_MOVE_TO) cairo_move_to(cr, c->x, c->y);
            else if (c->op == LUX_SVG_LINE_TO) cairo_line_to(cr, c->x, c->y);
            else if (c->op == LUX_SVG_CUBIC_TO) cairo_curve_to(cr, c->x1, c->y1, c->x2, c->y2, c->x, c->y);
            else if (c->op == LUX_SVG_CLOSE) cairo_close_path(cr);
        }
        lux_svg_path_free(&pb);

        double r, g, b, a;
        if (vp->color_argb != 0u) {
            a = ((double)((vp->color_argb >> 24) & 0xFFu) / 255.0) * (double)vp->opacity;
            r = (double)((vp->color_argb >> 16) & 0xFFu) / 255.0;
            g = (double)((vp->color_argb >> 8) & 0xFFu) / 255.0;
            b = (double)(vp->color_argb & 0xFFu) / 255.0;
        } else {
            r = (double)tint.r / 255.0;
            g = (double)tint.g / 255.0;
            b = (double)tint.b / 255.0;
            a = (double)tint.a * (double)vp->opacity;
        }
        cairo_set_source_rgba(cr, r, g, b, a);
        if (vp->is_fill) {
            cairo_set_fill_rule(cr, vp->even_odd ? CAIRO_FILL_RULE_EVEN_ODD : CAIRO_FILL_RULE_WINDING);
            cairo_fill(cr);
        } else {
            cairo_set_line_width(cr, vp->stroke_width > 0.0f ? (double)vp->stroke_width : 1.5);
            cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND);
            cairo_set_line_join(cr, CAIRO_LINE_JOIN_ROUND);
            cairo_stroke(cr);
        }
    }
    cairo_restore(cr);

    if (is_flag) {
        cairo_save(cr);
        double bw = 0.75;
        lux_cairo_rrect(cr, ox + bw * 0.5, oy + bw * 0.5, fw - bw, fh - bw, 2.0);
        cairo_set_line_width(cr, bw);
        cairo_set_source_rgba(cr, (double)tint.r / 255.0, (double)tint.g / 255.0,
                              (double)tint.b / 255.0, 0.16);
        cairo_stroke(cr);
        cairo_restore(cr);
    }
    return true;
}

typedef struct LuxGtkIconState {
    const LuxVectorIcon *icon;
    LuxRgba tint;
    bool is_rtl;
} LuxGtkIconState;

static void lux_gtk_icon_draw(GtkDrawingArea *area, cairo_t *cr, int width, int height, gpointer data) {
    (void)area;
    const LuxGtkIconState *st = (const LuxGtkIconState *)data;
    if (st == NULL || st->icon == NULL) return;
    (void)lux_svg_render_cairo(cr, st->icon, 0.0, 0.0, (double)width, (double)height, st->tint, st->is_rtl);
}

void *lux_gtk_icon_new(const char *icon_key, float size_px, LuxRgba tint, bool is_rtl) {
    const LuxVectorIcon *ic = lux_icon_find(icon_key);
    LuxGtkIconState *st = (LuxGtkIconState *)calloc(1, sizeof(LuxGtkIconState));
    if (st == NULL) return NULL;
    st->icon = ic;
    st->tint = tint;
    st->is_rtl = is_rtl;

    int w = (int)ceilf(size_px > 0.0f ? size_px : (ic ? ic->default_size : 16.0f));
    int h = w;
    if (ic != NULL) {
        LuxSvgViewBox vb;
        if (lux_svg_parse_viewbox(ic->view_box, &vb) && vb.width > vb.height * 1.1) {
            h = (int)ceil((double)w * vb.height / vb.width);
        }
    }
    GtkWidget *da = gtk_drawing_area_new();
    gtk_drawing_area_set_content_width(GTK_DRAWING_AREA(da), w);
    gtk_drawing_area_set_content_height(GTK_DRAWING_AREA(da), h);
    gtk_drawing_area_set_draw_func(GTK_DRAWING_AREA(da), lux_gtk_icon_draw, st, free);
    g_object_set_data(G_OBJECT(da), "lux-icon-state", st);
    return da;
}

void lux_gtk_icon_set_key(void *widget, const char *icon_key) {
    if (widget == NULL) return;
    LuxGtkIconState *st = (LuxGtkIconState *)g_object_get_data(G_OBJECT(widget), "lux-icon-state");
    if (st == NULL) return;
    st->icon = lux_icon_find(icon_key);
    gtk_widget_queue_draw(GTK_WIDGET(widget));
}

void lux_gtk_icon_set_tint(void *widget, LuxRgba tint) {
    if (widget == NULL) return;
    LuxGtkIconState *st = (LuxGtkIconState *)g_object_get_data(G_OBJECT(widget), "lux-icon-state");
    if (st == NULL) return;
    st->tint = tint;
    gtk_widget_queue_draw(GTK_WIDGET(widget));
}

void lux_gtk_icon_set_rtl(void *widget, bool is_rtl) {
    if (widget == NULL) return;
    LuxGtkIconState *st = (LuxGtkIconState *)g_object_get_data(G_OBJECT(widget), "lux-icon-state");
    if (st == NULL) return;
    st->is_rtl = is_rtl;
    gtk_widget_queue_draw(GTK_WIDGET(widget));
}
#else
typedef int lux_gtk_svg_cairo_non_empty_tu;
#endif
