/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_svg.c — Pure-C11 SVG Path Parser (M/L/H/V/C/S/Q/T/A/Z) & viewBox
 * parser consuming tokens/generated/linux/lux_icon_tokens.h (all 195 icons).
 */

#include "lux_gtk_svg.h"

#include <ctype.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>

#define LUX_SVG_PI 3.14159265358979323846

typedef struct LuxSvgScanner {
    const char *p;
    bool comma_allowed;
} LuxSvgScanner;

static bool lux_svg_push(LuxSvgPathBuf *buf, LuxSvgCmd cmd) {
    if (buf->count == buf->capacity) {
        size_t next_cap = buf->capacity ? (buf->capacity * 2u) : 32u;
        LuxSvgCmd *next = (LuxSvgCmd *)realloc(buf->cmds, next_cap * sizeof(LuxSvgCmd));
        if (next == NULL) return false;
        buf->cmds = next;
        buf->capacity = next_cap;
    }
    buf->cmds[buf->count++] = cmd;
    return true;
}

static void lux_svg_skip_ws(LuxSvgScanner *s) {
    while (*s->p == ' ' || *s->p == '\t' || *s->p == '\n' || *s->p == '\r') s->p++;
}

static void lux_svg_skip_sep(LuxSvgScanner *s) {
    lux_svg_skip_ws(s);
    if (s->comma_allowed && *s->p == ',') {
        s->p++;
        lux_svg_skip_ws(s);
    }
    s->comma_allowed = true;
}

static bool lux_svg_is_cmd(char c) {
    switch (c) {
        case 'M': case 'm': case 'L': case 'l':
        case 'H': case 'h': case 'V': case 'v':
        case 'C': case 'c': case 'S': case 's':
        case 'Q': case 'q': case 'T': case 't':
        case 'A': case 'a': case 'Z': case 'z':
            return true;
        default:
            return false;
    }
}

static bool lux_svg_read_flag(LuxSvgScanner *s, bool *out) {
    lux_svg_skip_sep(s);
    if (*s->p != '0' && *s->p != '1') return false;
    *out = (*s->p == '1');
    s->p++;
    return true;
}

static bool lux_svg_read_num(LuxSvgScanner *s, double *out) {
    lux_svg_skip_sep(s);
    const char *start = s->p;
    const char *cur = start;
    if (*cur == '+' || *cur == '-') cur++;
    bool has_digit = false;
    while (*cur >= '0' && *cur <= '9') { has_digit = true; cur++; }
    if (*cur == '.') {
        cur++;
        while (*cur >= '0' && *cur <= '9') { has_digit = true; cur++; }
    }
    if (!has_digit) return false;
    if (*cur == 'e' || *cur == 'E') {
        const char *exp_p = cur + 1;
        if (*exp_p == '+' || *exp_p == '-') exp_p++;
        if (*exp_p >= '0' && *exp_p <= '9') {
            cur = exp_p;
            while (*cur >= '0' && *cur <= '9') cur++;
        }
    }
    char tmp[64];
    size_t len = (size_t)(cur - start);
    if (len == 0u || len >= sizeof(tmp)) return false;
    memcpy(tmp, start, len);
    tmp[len] = '\0';
    char *endptr = NULL;
    double v = strtod(tmp, &endptr);
    if (endptr != tmp + len || !isfinite(v)) return false;
    s->p = cur;
    *out = v;
    return true;
}

static bool lux_svg_emit_arc(LuxSvgPathBuf *out,
                             double x0, double y0, double x1, double y1,
                             double rx, double ry, double x_rot_deg,
                             bool large_arc, bool sweep) {
    if (fabs(x0 - x1) < 1e-9 && fabs(y0 - y1) < 1e-9) return true;
    rx = fabs(rx);
    ry = fabs(ry);
    if (rx < 1e-9 || ry < 1e-9) {
        return lux_svg_push(out, (LuxSvgCmd){ LUX_SVG_LINE_TO, 0, 0, 0, 0, x1, y1 });
    }

    double phi = fmod(x_rot_deg, 360.0) * LUX_SVG_PI / 180.0;
    double cosphi = cos(phi), sinphi = sin(phi);
    double dx2 = (x0 - x1) * 0.5, dy2 = (y0 - y1) * 0.5;
    double ux = (cosphi * dx2 + sinphi * dy2) / rx;
    double uy = (-sinphi * dx2 + cosphi * dy2) / ry;
    double chord = hypot(ux, uy);
    if (!(chord > 0.0) || !isfinite(chord)) return false;
    if (chord > 1.0) {
        rx *= chord; ry *= chord; ux /= chord; uy /= chord; chord = 1.0;
    }

    double rad_term = (1.0 - chord) * (1.0 + chord);
    if (rad_term < 0.0) rad_term = 0.0;
    double offset = ((large_arc == sweep) ? -1.0 : 1.0) * sqrt(rad_term);
    double cxu = (uy / chord) * offset, cyu = -(ux / chord) * offset;

    double theta1 = atan2(uy - cyu, ux - cxu);
    double small_ang = 2.0 * asin(chord > 1.0 ? 1.0 : chord);
    double dtheta = (sweep ? 1.0 : -1.0) * (large_arc ? (2.0 * LUX_SVG_PI - small_ang) : small_ang);

    int segs = (int)ceil(fabs(dtheta) / (LUX_SVG_PI * 0.5) - 1e-9);
    if (segs < 1) segs = 1;
    double step = dtheta / (double)segs;
    double handle = (4.0 / 3.0) * tan(step * 0.25);

    double cx = (x0 + x1) * 0.5 + (rx * cosphi * cxu - ry * sinphi * cyu);
    double cy = (y0 + y1) * 0.5 + (rx * sinphi * cxu + ry * cosphi * cyu);

    double sx = x0, sy = y0;
    for (int i = 0; i < segs; ++i) {
        double a0 = theta1 + step * (double)i, a1 = a0 + step;
        double ca0 = cos(a0), sa0 = sin(a0), ca1 = cos(a1), sa1 = sin(a1);
        double nx = (i + 1 == segs) ? x1 : (cx + rx * cosphi * ca1 - ry * sinphi * sa1);
        double ny = (i + 1 == segs) ? y1 : (cy + rx * sinphi * ca1 + ry * cosphi * sa1);
        double t0x = (rx * cosphi * (-sa0) - ry * sinphi * ca0) * handle;
        double t0y = (rx * sinphi * (-sa0) + ry * cosphi * ca0) * handle;
        double t1x = (rx * cosphi * (-sa1) - ry * sinphi * ca1) * handle;
        double t1y = (rx * sinphi * (-sa1) + ry * cosphi * ca1) * handle;
        LuxSvgCmd c = { LUX_SVG_CUBIC_TO, sx + t0x, sy + t0y, nx - t1x, ny - t1y, nx, ny };
        if (!lux_svg_push(out, c)) return false;
        sx = nx; sy = ny;
    }
    return true;
}

bool lux_svg_parse_viewbox(const char *view_box_str, LuxSvgViewBox *out_box) {
    if (view_box_str == NULL || out_box == NULL) return false;
    LuxSvgScanner s = { view_box_str, false };
    double x = 0, y = 0, w = 0, h = 0;
    if (!lux_svg_read_num(&s, &x) || !lux_svg_read_num(&s, &y) ||
        !lux_svg_read_num(&s, &w) || !lux_svg_read_num(&s, &h)) return false;
    if (!(w > 0.0) || !(h > 0.0)) return false;
    out_box->x = x; out_box->y = y; out_box->width = w; out_box->height = h;
    return true;
}

bool lux_svg_parse_path(const char *d, LuxSvgPathBuf *out_buf) {
    if (d == NULL || out_buf == NULL) return false;
    memset(out_buf, 0, sizeof(*out_buf));

    LuxSvgScanner s = { d, false };
    double cur_x = 0.0, cur_y = 0.0, orig_x = 0.0, orig_y = 0.0, ctrl_x = 0.0, ctrl_y = 0.0;
    char repeat = 0, prev = 0;

    while (true) {
        lux_svg_skip_ws(&s);
        if (*s.p == '\0') break;
        char cmd = repeat;
        if (lux_svg_is_cmd(*s.p)) { cmd = *s.p++; s.comma_allowed = false; }
        if (cmd == 0) goto fail;

        bool rel = (cmd >= 'a' && cmd <= 'z');
        char kind = rel ? (char)(cmd - 'a' + 'A') : cmd;
        if (out_buf->count == 0u && kind != 'M') goto fail;
        if (prev == 'Z' && kind != 'M' && kind != 'Z') {
            if (!lux_svg_push(out_buf, (LuxSvgCmd){ LUX_SVG_MOVE_TO, 0, 0, 0, 0, cur_x, cur_y })) goto fail;
        }

        double ex = cur_x, ey = cur_y;
        repeat = cmd;

        if (kind == 'M' || kind == 'L') {
            double x = 0, y = 0;
            if (!lux_svg_read_num(&s, &x) || !lux_svg_read_num(&s, &y)) goto fail;
            ex = rel ? (cur_x + x) : x;
            ey = rel ? (cur_y + y) : y;
            if (kind == 'M') {
                orig_x = ex; orig_y = ey;
                if (!lux_svg_push(out_buf, (LuxSvgCmd){ LUX_SVG_MOVE_TO, 0, 0, 0, 0, ex, ey })) goto fail;
                repeat = rel ? 'l' : 'L';
            } else {
                if (!lux_svg_push(out_buf, (LuxSvgCmd){ LUX_SVG_LINE_TO, 0, 0, 0, 0, ex, ey })) goto fail;
            }
        } else if (kind == 'H') {
            double x = 0;
            if (!lux_svg_read_num(&s, &x)) goto fail;
            ex = rel ? (cur_x + x) : x;
            if (!lux_svg_push(out_buf, (LuxSvgCmd){ LUX_SVG_LINE_TO, 0, 0, 0, 0, ex, ey })) goto fail;
        } else if (kind == 'V') {
            double y = 0;
            if (!lux_svg_read_num(&s, &y)) goto fail;
            ey = rel ? (cur_y + y) : y;
            if (!lux_svg_push(out_buf, (LuxSvgCmd){ LUX_SVG_LINE_TO, 0, 0, 0, 0, ex, ey })) goto fail;
        } else if (kind == 'C' || kind == 'S') {
            double c1x = cur_x, c1y = cur_y, c2x = 0, c2y = 0, x = 0, y = 0;
            if (kind == 'C') {
                if (!lux_svg_read_num(&s, &c1x) || !lux_svg_read_num(&s, &c1y)) goto fail;
                if (rel) { c1x += cur_x; c1y += cur_y; }
            } else if (prev == 'C' || prev == 'S') {
                c1x = 2.0 * cur_x - ctrl_x; c1y = 2.0 * cur_y - ctrl_y;
            }
            if (!lux_svg_read_num(&s, &c2x) || !lux_svg_read_num(&s, &c2y) ||
                !lux_svg_read_num(&s, &x) || !lux_svg_read_num(&s, &y)) goto fail;
            if (rel) { c2x += cur_x; c2y += cur_y; x += cur_x; y += cur_y; }
            ctrl_x = c2x; ctrl_y = c2y; ex = x; ey = y;
            if (!lux_svg_push(out_buf, (LuxSvgCmd){ LUX_SVG_CUBIC_TO, c1x, c1y, c2x, c2y, ex, ey })) goto fail;
        } else if (kind == 'Q' || kind == 'T') {
            double qx = cur_x, qy = cur_y, x = 0, y = 0;
            if (kind == 'Q') {
                if (!lux_svg_read_num(&s, &qx) || !lux_svg_read_num(&s, &qy)) goto fail;
                if (rel) { qx += cur_x; qy += cur_y; }
            } else if (prev == 'Q' || prev == 'T') {
                qx = 2.0 * cur_x - ctrl_x; qy = 2.0 * cur_y - ctrl_y;
            }
            if (!lux_svg_read_num(&s, &x) || !lux_svg_read_num(&s, &y)) goto fail;
            if (rel) { x += cur_x; y += cur_y; }
            ctrl_x = qx; ctrl_y = qy; ex = x; ey = y;
            double c1x = cur_x + (qx - cur_x) * (2.0 / 3.0), c1y = cur_y + (qy - cur_y) * (2.0 / 3.0);
            double c2x = ex + (qx - ex) * (2.0 / 3.0), c2y = ey + (qy - ey) * (2.0 / 3.0);
            if (!lux_svg_push(out_buf, (LuxSvgCmd){ LUX_SVG_CUBIC_TO, c1x, c1y, c2x, c2y, ex, ey })) goto fail;
        } else if (kind == 'A') {
            double rx = 0, ry = 0, rot = 0, x = 0, y = 0;
            bool large = false, sweep = false;
            if (!lux_svg_read_num(&s, &rx) || !lux_svg_read_num(&s, &ry) ||
                !lux_svg_read_num(&s, &rot) || !lux_svg_read_flag(&s, &large) ||
                !lux_svg_read_flag(&s, &sweep) || !lux_svg_read_num(&s, &x) ||
                !lux_svg_read_num(&s, &y)) goto fail;
            ex = rel ? (cur_x + x) : x;
            ey = rel ? (cur_y + y) : y;
            if (!lux_svg_emit_arc(out_buf, cur_x, cur_y, ex, ey, rx, ry, rot, large, sweep)) goto fail;
        } else if (kind == 'Z') {
            ex = orig_x; ey = orig_y;
            if (prev != 'Z') {
                if (!lux_svg_push(out_buf, (LuxSvgCmd){ LUX_SVG_CLOSE, 0, 0, 0, 0, ex, ey })) goto fail;
            }
            repeat = 0;
        } else {
            goto fail;
        }
        cur_x = ex; cur_y = ey; prev = kind;
    }
    return out_buf->count > 0u;

fail:
    lux_svg_path_free(out_buf);
    return false;
}

void lux_svg_path_free(LuxSvgPathBuf *buf) {
    if (buf == NULL) return;
    free(buf->cmds);
    buf->cmds = NULL;
    buf->count = 0u;
    buf->capacity = 0u;
}

size_t lux_svg_validate_icon(const LuxVectorIcon *icon) {
    if (icon == NULL || icon->paths == NULL || icon->path_count == 0u) return 0u;
    LuxSvgViewBox vb;
    if (!lux_svg_parse_viewbox(icon->view_box, &vb)) return 0u;
    size_t total = 0u;
    for (size_t i = 0; i < icon->path_count; ++i) {
        LuxSvgPathBuf pb;
        if (!lux_svg_parse_path(icon->paths[i].d, &pb)) return 0u;
        total += pb.count;
        lux_svg_path_free(&pb);
    }
    return total;
}
