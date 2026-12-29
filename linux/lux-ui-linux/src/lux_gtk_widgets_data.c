/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_widgets_data.c — High-Frequency Data & Visual GTK4 Widgets:
 * LuxTable, LuxAvatar (with channel SVG badge), LuxQrCode (Cairo vector
 * matrix), and LuxMarkdownView (native GTK4 rich text renderer).
 */

#include "lux_ui_linux.h"

#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>

#define LUX_DATA_PI 3.14159265358979323846

static void lux_data_rgba(cairo_t *cr, LuxRgba c) {
    cairo_set_source_rgba(cr, (double)c.r / 255.0, (double)c.g / 255.0,
                          (double)c.b / 255.0, (double)c.a);
}

void *lux_gtk_table_new(const LuxEnv *env, const char *const *headers, size_t cols,
                        const char *const *cells, size_t rows) {
    if (env == NULL || cols == 0u) return NULL;
    GtkWidget *card = (GtkWidget *)lux_gtk_list_card_new(env);
    GtkWidget *hdr = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_box_set_homogeneous(GTK_BOX(hdr), TRUE);
    gtk_widget_add_css_class(hdr, "lux-table-hdr");
    for (size_t c = 0; c < cols; ++c) {
        GtkWidget *l = gtk_label_new(headers && headers[c] ? headers[c] : "");
        gtk_widget_add_css_class(l, "lux-muted");
        gtk_widget_set_halign(l, GTK_ALIGN_START);
        gtk_box_append(GTK_BOX(hdr), l);
    }
    gtk_box_append(GTK_BOX(card), hdr);

    for (size_t r = 0; r < rows; ++r) {
        GtkWidget *row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
        gtk_box_set_homogeneous(GTK_BOX(row), TRUE);
        gtk_widget_add_css_class(row, "lux-table-row");
        for (size_t c = 0; c < cols; ++c) {
            const char *val = (cells && cells[r * cols + c]) ? cells[r * cols + c] : "";
            GtkWidget *l = gtk_label_new(val);
            gtk_widget_add_css_class(l, c == 0u ? "lux-body" : "lux-sub");
            gtk_widget_set_halign(l, GTK_ALIGN_START);
            gtk_label_set_ellipsize(GTK_LABEL(l), PANGO_ELLIPSIZE_END);
            gtk_box_append(GTK_BOX(row), l);
        }
        gtk_box_append(GTK_BOX(card), row);
    }
    return card;
}

typedef struct LuxAvatarState {
    LuxRgba bg;
    LuxRgba border;
    LuxRgba cutout_bg;
    LuxRgba badge_bg;
    LuxRgba icon_tint;
    const LuxVectorIcon *channel_icon;
    int32_t avatar_d;
    bool is_rtl;
} LuxAvatarState;

static void lux_avatar_draw(GtkDrawingArea *a, cairo_t *cr, int w, int h, gpointer data) {
    (void)a;
    const LuxAvatarState *st = (const LuxAvatarState *)data;
    double d = (double)st->avatar_d;
    double pad_trail = st->channel_icon ? 4.0 : 0.0;
    double cx = st->is_rtl ? (pad_trail + d * 0.5) : (d * 0.5);
    double cy = d * 0.5;
    double r = d * 0.5 - 0.5;

    cairo_arc(cr, cx, cy, r, 0.0, 2.0 * LUX_DATA_PI);
    lux_data_rgba(cr, st->bg);
    cairo_fill_preserve(cr);
    cairo_set_line_width(cr, 1.0);
    lux_data_rgba(cr, st->border);
    cairo_stroke(cr);

    if (st->channel_icon != NULL) {
        double bx = st->is_rtl ? 8.0 : ((double)w - 8.0);
        double by = (double)h - 8.0;
        /* Cutout ring separating badge from avatar circle */
        cairo_arc(cr, bx, by, 8.0, 0.0, 2.0 * LUX_DATA_PI);
        lux_data_rgba(cr, st->cutout_bg);
        cairo_fill(cr);
        /* Circular badge backing + subtle rim */
        cairo_arc(cr, bx, by, 6.5, 0.0, 2.0 * LUX_DATA_PI);
        lux_data_rgba(cr, st->badge_bg);
        cairo_fill_preserve(cr);
        cairo_set_line_width(cr, 0.75);
        lux_data_rgba(cr, st->border);
        cairo_stroke(cr);
        /* Centered 9px channel SVG vector icon */
        (void)lux_svg_render_cairo(cr, st->channel_icon, bx - 4.5, by - 4.5, 9.0, 9.0, st->icon_tint, false);
    }
}

void *lux_gtk_avatar_new(const LuxEnv *env, const char *initials, float diameter_px,
                         const char *channel_icon_key) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    const LuxPalette *p = env->theme.palette;
    int d = (int)ceilf(diameter_px >= 20.0f ? diameter_px : 32.0f);
    const LuxVectorIcon *ch_ic = channel_icon_key ? lux_icon_find(channel_icon_key) : NULL;
    int box_w = ch_ic ? (d + 4) : d;
    int box_h = ch_ic ? (d + 3) : d;

    GtkWidget *ov = gtk_overlay_new();
    gtk_widget_set_size_request(ov, box_w, box_h);
    gtk_widget_set_valign(ov, GTK_ALIGN_CENTER);

    LuxAvatarState *st = (LuxAvatarState *)calloc(1, sizeof(LuxAvatarState));
    st->bg = p->bg_card_secondary;
    st->border = p->border_strong;
    st->cutout_bg = p->bg_canvas;
    st->badge_bg = p->bg_elevated;
    st->icon_tint = p->text_primary;
    st->channel_icon = ch_ic;
    st->avatar_d = d;
    st->is_rtl = env->locale.is_rtl;

    GtkWidget *da = gtk_drawing_area_new();
    gtk_drawing_area_set_content_width(GTK_DRAWING_AREA(da), box_w);
    gtk_drawing_area_set_content_height(GTK_DRAWING_AREA(da), box_h);
    gtk_drawing_area_set_draw_func(GTK_DRAWING_AREA(da), lux_avatar_draw, st, free);
    gtk_overlay_set_child(GTK_OVERLAY(ov), da);

    GtkWidget *lbl = gtk_label_new(initials ? initials : "L");
    gtk_widget_add_css_class(lbl, "lux-muted");
    gtk_widget_set_halign(lbl, GTK_ALIGN_START);
    gtk_widget_set_valign(lbl, GTK_ALIGN_START);
    gtk_widget_set_size_request(lbl, d, d);
    gtk_overlay_add_overlay(GTK_OVERLAY(ov), lbl);
    return ov;
}

typedef struct LuxQrState { LuxRgba fg; LuxRgba bg; uint32_t seed; } LuxQrState;

static bool lux_qr_finder(int r, int c, int n) {
    int br[3] = { 0, 0, n - 7 }, bc[3] = { 0, n - 7, 0 };
    for (int i = 0; i < 3; ++i) {
        int dr = r - br[i], dc = c - bc[i];
        if (dr >= 0 && dr < 7 && dc >= 0 && dc < 7) {
            if (dr == 0 || dr == 6 || dc == 0 || dc == 6) return true;
            if (dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4) return true;
            return false;
        }
    }
    return false;
}

static bool lux_qr_in_finder_zone(int r, int c, int n) {
    return (r < 8 && c < 8) || (r < 8 && c >= n - 8) || (r >= n - 8 && c < 8);
}

static void lux_qr_draw(GtkDrawingArea *a, cairo_t *cr, int w, int h, gpointer data) {
    (void)a;
    const LuxQrState *st = (const LuxQrState *)data;
    int n = 21, qz = 2;
    double cell = (double)(w < h ? w : h) / (double)(n + qz * 2);
    lux_data_rgba(cr, st->bg);
    cairo_rectangle(cr, 0.0, 0.0, (double)w, (double)h);
    cairo_fill(cr);

    lux_data_rgba(cr, st->fg);
    for (int r = 0; r < n; ++r) {
        for (int c = 0; c < n; ++c) {
            bool on = false;
            if (lux_qr_in_finder_zone(r, c, n)) on = lux_qr_finder(r, c, n);
            else if (r == 6 || c == 6) on = ((r + c) % 2) == 0;
            else {
                uint32_t hval = st->seed ^ (uint32_t)(r * 73 + c * 151);
                hval ^= hval >> 13;
                hval *= 0x5BD1E995u;
                on = ((hval >> 7) & 1u) != 0u;
            }
            if (on) {
                cairo_rectangle(cr, ((double)(c + qz)) * cell, ((double)(r + qz)) * cell,
                                ceil(cell), ceil(cell));
            }
        }
    }
    cairo_fill(cr);
}

void *lux_gtk_qr_code_new(const LuxEnv *env, const char *payload, int32_t size_px) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    int sz = size_px >= 64 ? size_px : 108;
    uint32_t hash = 2166136261u;
    if (payload != NULL) {
        for (const unsigned char *s = (const unsigned char *)payload; *s; ++s) {
            hash ^= (uint32_t)(*s);
            hash *= 16777619u;
        }
    }
    LuxQrState *st = (LuxQrState *)calloc(1, sizeof(LuxQrState));
    st->fg = env->theme.palette->pill_active_bg;
    st->bg = env->theme.palette->bg_card_secondary;
    st->seed = hash;

    GtkWidget *da = gtk_drawing_area_new();
    gtk_drawing_area_set_content_width(GTK_DRAWING_AREA(da), sz);
    gtk_drawing_area_set_content_height(GTK_DRAWING_AREA(da), sz);
    gtk_drawing_area_set_draw_func(GTK_DRAWING_AREA(da), lux_qr_draw, st, free);
    return da;
}

static void lux_md_append_escaped(char *out, size_t cap, size_t *pos, const char *s, size_t len) {
    for (size_t i = 0; i < len && *pos + 8u < cap; ++i) {
        const char *rep = NULL;
        if (s[i] == '&') rep = "&amp;";
        else if (s[i] == '<') rep = "&lt;";
        else if (s[i] == '>') rep = "&gt;";
        if (rep != NULL) {
            size_t rl = strlen(rep);
            memcpy(out + *pos, rep, rl);
            *pos += rl;
        } else {
            out[(*pos)++] = s[i];
        }
    }
    out[*pos] = '\0';
}

static bool lux_md_format_pango(const char *src, const LuxPalette *p, char *out, size_t cap) {
    if (strchr(src, '`') == NULL) return false;
    char bg_hex[40], fg_hex[40];
    lux_rgba_to_css(p->bg_card_secondary, bg_hex, sizeof(bg_hex));
    lux_rgba_to_css(p->text_primary, fg_hex, sizeof(fg_hex));

    size_t pos = 0u;
    out[0] = '\0';
    const char *cur = src;
    while (*cur != '\0' && pos + 64u < cap) {
        const char *open = strchr(cur, '`');
        if (open == NULL) {
            lux_md_append_escaped(out, cap, &pos, cur, strlen(cur));
            break;
        }
        const char *close = strchr(open + 1, '`');
        if (close == NULL) {
            lux_md_append_escaped(out, cap, &pos, cur, strlen(cur));
            break;
        }
        if (open > cur) {
            lux_md_append_escaped(out, cap, &pos, cur, (size_t)(open - cur));
        }
        int n = snprintf(out + pos, cap - pos,
                         "<span font_family=\"monospace\" background=\"%s\" foreground=\"%s\">\xC2\xA0",
                         bg_hex, fg_hex);
        if (n > 0 && pos + (size_t)n < cap) pos += (size_t)n;
        lux_md_append_escaped(out, cap, &pos, open + 1, (size_t)(close - open - 1));
        n = snprintf(out + pos, cap - pos, "\xC2\xA0</span>");
        if (n > 0 && pos + (size_t)n < cap) pos += (size_t)n;
        cur = close + 1;
    }
    return true;
}

void *lux_gtk_markdown_view_new(const LuxEnv *env, const char *markdown_text) {
    if (env == NULL || env->theme.palette == NULL) return NULL;
    GtkWidget *box = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE1);
    gtk_widget_add_css_class(box, "card");
    if (markdown_text == NULL) return box;

    GtkWidget *inner = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE1);
    gtk_widget_set_margin_start(inner, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_end(inner, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_top(inner, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_bottom(inner, (int)LUX_METRIC_SPACE2);
    gtk_box_append(GTK_BOX(box), inner);

    const char *p = markdown_text;
    while (*p != '\0') {
        const char *nl = strchr(p, '\n');
        size_t len = nl ? (size_t)(nl - p) : strlen(p);
        char line[256];
        if (len >= sizeof(line)) len = sizeof(line) - 1u;
        memcpy(line, p, len);
        line[len] = '\0';

        if (len > 0u) {
            const char *txt = line;
            const char *cls = "lux-body";
            if (strncmp(line, "# ", 2) == 0) { txt = line + 2; cls = "lux-section"; }
            else if (strncmp(line, "- ", 2) == 0) { cls = "lux-sub"; }
            GtkWidget *l = gtk_label_new(NULL);
            char markup[768];
            if (lux_md_format_pango(txt, env->theme.palette, markup, sizeof(markup))) {
                gtk_label_set_markup(GTK_LABEL(l), markup);
            } else {
                gtk_label_set_text(GTK_LABEL(l), txt);
            }
            gtk_widget_add_css_class(l, cls);
            gtk_label_set_wrap(GTK_LABEL(l), TRUE);
            gtk_widget_set_halign(l, GTK_ALIGN_START);
            gtk_box_append(GTK_BOX(inner), l);
        }
        p = nl ? (nl + 1) : (p + len);
    }
    return box;
}
#else
void *lux_gtk_table_new(const LuxEnv *e, const char *const *h, size_t c, const char *const *cl, size_t r) { (void)e;(void)h;(void)c;(void)cl;(void)r; return NULL; }
void *lux_gtk_avatar_new(const LuxEnv *e, const char *i, float d, const char *k) { (void)e;(void)i;(void)d;(void)k; return NULL; }
void *lux_gtk_qr_code_new(const LuxEnv *e, const char *p, int32_t s) { (void)e;(void)p;(void)s; return NULL; }
void *lux_gtk_markdown_view_new(const LuxEnv *e, const char *m) { (void)e;(void)m; return NULL; }
#endif
