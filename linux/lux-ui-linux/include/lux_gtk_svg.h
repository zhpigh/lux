/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_svg.h — Pure-C11 SVG Path Parser (M/L/H/V/C/S/Q/T/A/Z) &
 * Cairo / GTK4 Vector Renderer consuming tokens/generated/linux/lux_icon_tokens.h.
 * Supports all 195 icons, mirror_in_rtl flipping, and per-path color_argb flags.
 */

#ifndef LUX_GTK_SVG_H
#define LUX_GTK_SVG_H

#include "lux_tokens_gtk.h"

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef LUX_HAS_GTK4
#include <cairo.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

typedef enum LuxSvgOp {
    LUX_SVG_MOVE_TO  = 0,
    LUX_SVG_LINE_TO  = 1,
    LUX_SVG_CUBIC_TO = 2,
    LUX_SVG_CLOSE    = 3
} LuxSvgOp;

typedef struct LuxSvgCmd {
    LuxSvgOp op;
    double x1;
    double y1;
    double x2;
    double y2;
    double x;
    double y;
} LuxSvgCmd;

typedef struct LuxSvgViewBox {
    double x;
    double y;
    double width;
    double height;
} LuxSvgViewBox;

typedef struct LuxSvgPathBuf {
    LuxSvgCmd *cmds;
    size_t count;
    size_t capacity;
} LuxSvgPathBuf;

/**
 * Parses an SVG viewBox string ("minX minY width height").
 * Returns true on success with positive width & height.
 */
bool lux_svg_parse_viewbox(const char *view_box_str, LuxSvgViewBox *out_box);

/**
 * Parses an SVG path `d` attribute supporting M/m, L/l, H/h, V/v, C/c, S/s,
 * Q/q, T/t, A/a, and Z/z into cubic-bezier / line / move / close commands.
 * Caller must release `out_buf` with `lux_svg_path_free`.
 */
bool lux_svg_parse_path(const char *d, LuxSvgPathBuf *out_buf);

void lux_svg_path_free(LuxSvgPathBuf *buf);

/**
 * Validates that every path of a LuxVectorIcon parses cleanly.
 * Returns total parsed segment count (>0) on success, 0 on failure.
 */
size_t lux_svg_validate_icon(const LuxVectorIcon *icon);

#ifdef LUX_HAS_GTK4
/**
 * Renders a LuxVectorIcon onto a Cairo context within target rect (x, y, w, h).
 * - Applies horizontal mirror_in_rtl when is_rtl && icon->mirror_in_rtl.
 * - Uses per-path explicit color_argb when non-zero (all 43 country flags);
 *   otherwise paints with caller `tint` modulated by path->opacity.
 */
bool lux_svg_render_cairo(cairo_t *cr,
                          const LuxVectorIcon *icon,
                          double x,
                          double y,
                          double width,
                          double height,
                          LuxRgba tint,
                          bool is_rtl);

/**
 * Creates a crisp GTK4 vector icon widget backed by GtkDrawingArea + Cairo.
 * Returns an opaque GtkWidget*.
 */
void *lux_gtk_icon_new(const char *icon_key,
                       float size_px,
                       LuxRgba tint,
                       bool is_rtl);

void lux_gtk_icon_set_key(void *widget, const char *icon_key);
void lux_gtk_icon_set_tint(void *widget, LuxRgba tint);
void lux_gtk_icon_set_rtl(void *widget, bool is_rtl);
#endif

#ifdef __cplusplus
}
#endif

#endif /* LUX_GTK_SVG_H */
