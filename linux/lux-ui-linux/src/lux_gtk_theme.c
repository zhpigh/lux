/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_theme.c — 4D Environment Resolver & Dynamic GTK4 CSS Engine.
 * Consumes tokens/generated/linux/{lux_tokens.h, lux_strings.h} directly with
 * zero duplicate palettes or hardcoded magic numbers.
 */

#include "lux_ui_linux.h"

#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>
#endif

static const char *LUX_FONT_SANS =
    "\"Inter\", \"Noto Sans CJK SC\", \"Noto Sans Arabic\", \"Noto Sans Hebrew\", \"Noto Sans\", system-ui, sans-serif";
static const char *LUX_FONT_MONO =
    "\"JetBrains Mono\", \"Noto Sans Mono\", monospace";

const char *lux_linux_font_family_sans(void) { return LUX_FONT_SANS; }
const char *lux_linux_font_family_mono(void) { return LUX_FONT_MONO; }

LuxThemeEnv lux_theme_env_resolve(LuxThemeMode mode,
                                  bool system_is_dark,
                                  LuxContrastMode contrast,
                                  bool reduced_motion,
                                  LuxSurfaceProfile surface_profile,
                                  int32_t scale_factor) {
    bool dark = (mode == LUX_THEME_MODE_DARK) ||
                (mode == LUX_THEME_MODE_SYSTEM && system_is_dark);

    LuxTheme resolved = LUX_THEME_DARK;
    if (surface_profile == LUX_SURFACE_OLED_BLACK) {
        resolved = LUX_THEME_OLED_WATCH;
    } else if (contrast == LUX_CONTRAST_HIGH) {
        resolved = dark ? LUX_THEME_DARK_HIGH_CONTRAST : LUX_THEME_LIGHT_HIGH_CONTRAST;
    } else {
        resolved = dark ? LUX_THEME_DARK : LUX_THEME_LIGHT;
    }

    int32_t clamped_scale = (scale_factor >= 2) ? scale_factor : 1;
    double bw = (clamped_scale >= 2) ? (double)LUX_METRIC_HAIRLINE2X : (double)LUX_METRIC_HAIRLINE1X;
    if (contrast == LUX_CONTRAST_HIGH) {
        bw = (double)LUX_METRIC_HC_BORDER_WIDTH;
    } else if (surface_profile == LUX_SURFACE_LIVING_ROOM_DARK && bw < (double)LUX_METRIC_HAIRLINE1X) {
        bw = (double)LUX_METRIC_HAIRLINE1X;
    }

    LuxThemeEnv env;
    env.mode            = mode;
    env.resolved        = resolved;
    env.contrast        = contrast;
    env.reduced_motion  = reduced_motion;
    env.surface_profile = surface_profile;
    env.scale_factor    = clamped_scale;
    env.active_bw       = bw;
    env.palette         = lux_palette(resolved);
    return env;
}

void lux_locale_env_init(LuxLocaleEnv *env, const char *locale_code) {
    if (env == NULL) return;
    const char *raw = (locale_code != NULL && locale_code[0] != '\0') ? locale_code : "en";
    const char *norm = lux_locale_normalize(raw);
    if (strcmp(norm, "system") == 0) {
        norm = "en";
    }
    env->locale_code = norm;
    env->bcp47_tag   = norm;
    env->is_rtl      = lux_locale_is_rtl(norm);
    env->direction   = env->is_rtl ? LUX_DIR_RTL : LUX_DIR_LTR;
}

const char *lux_locale_env_t(const LuxLocaleEnv *env, const char *key) {
    const char *loc = (env != NULL && env->locale_code != NULL) ? env->locale_code : "en";
    return lux_string_get(loc, key);
}

size_t lux_locale_env_bidi_ltr(const char *text, char *out, size_t cap) {
    return lux_bidi_isolate_ltr(text, out, cap);
}

void lux_device_env_init(LuxDeviceEnv *env,
                         LuxFormFactor form_factor,
                         int32_t viewport_w,
                         int32_t viewport_h,
                         int32_t display_scale) {
    if (env == NULL) return;
    env->form_factor   = form_factor;
    env->spec          = lux_form_factor_spec(form_factor);
    env->viewport_w    = viewport_w > 0 ? viewport_w : (int32_t)LUX_METRIC_WINDOW_DEFAULT_WIDTH;
    env->viewport_h    = viewport_h > 0 ? viewport_h : (int32_t)LUX_METRIC_WINDOW_DEFAULT_HEIGHT;
    env->display_scale = display_scale >= 2 ? display_scale : 1;
}

void lux_env_init(LuxEnv *env,
                  LuxThemeMode mode,
                  bool system_is_dark,
                  const char *locale_code,
                  int32_t scale_factor) {
    if (env == NULL) return;
    env->theme = lux_theme_env_resolve(
        mode, system_is_dark, LUX_CONTRAST_STANDARD, false, LUX_SURFACE_STANDARD, scale_factor);
    lux_locale_env_init(&env->locale, locale_code);
    lux_device_env_init(&env->device, LUX_FF_DESKTOP,
                        (int32_t)LUX_METRIC_WINDOW_DEFAULT_WIDTH,
                        (int32_t)LUX_METRIC_WINDOW_DEFAULT_HEIGHT,
                        scale_factor);
}

size_t lux_rgba_to_css(LuxRgba color, char *out_buf, size_t out_cap) {
    if (out_buf == NULL || out_cap == 0u) return 0u;
    int n = 0;
    if (color.a_u8 >= 255u) {
        n = snprintf(out_buf, out_cap, "#%02X%02X%02X", color.r, color.g, color.b);
    } else {
        n = snprintf(out_buf, out_cap, "rgba(%u, %u, %u, %.3f)",
                     color.r, color.g, color.b, (double)color.a);
    }
    return n > 0 ? (size_t)n : 0u;
}

LuxRgba lux_palette_tone_color(const LuxPalette *p, LuxSemanticTone tone) {
    if (p == NULL) p = lux_palette(LUX_THEME_DARK);
    switch (tone) {
        case LUX_TONE_SUCCESS: return p->status_success;
        case LUX_TONE_INFO:    return p->status_info;
        case LUX_TONE_WARNING: return p->status_warning;
        case LUX_TONE_DANGER:  return p->status_danger;
        case LUX_TONE_NEUTRAL:
        default:               return p->text_secondary;
    }
}

LuxRgba lux_palette_tone_soft(const LuxPalette *p, LuxSemanticTone tone) {
    if (p == NULL) p = lux_palette(LUX_THEME_DARK);
    switch (tone) {
        case LUX_TONE_SUCCESS: return p->status_success_soft;
        case LUX_TONE_INFO:    return p->status_info_soft;
        case LUX_TONE_WARNING: return p->status_warning_soft;
        case LUX_TONE_DANGER:  return p->status_danger_soft;
        case LUX_TONE_NEUTRAL:
        default:               return p->bg_card_secondary;
    }
}

/* =========================================================================
 * Bounded CSS Generator Driven Strictly by tokens/generated/linux/lux_tokens.h
 * ========================================================================= */

typedef struct LuxCssBuf {
    char *buf;
    size_t cap;
    size_t len;
} LuxCssBuf;

static void lux_css_appendf(LuxCssBuf *sb, const char *fmt, ...) {
    va_list ap;
    va_start(ap, fmt);
    size_t avail = (sb->buf != NULL && sb->len < sb->cap) ? (sb->cap - sb->len) : 0u;
    int written = vsnprintf(sb->buf ? (sb->buf + sb->len) : NULL, avail, fmt, ap);
    va_end(ap);
    if (written > 0) sb->len += (size_t)written;
}

#define LUX_C(field) (lux_rgba_to_css(p->field, c_##field, sizeof(c_##field)), c_##field)

size_t lux_linux_theme_generate_css(const LuxThemeEnv *theme,
                                    bool is_rtl,
                                    char *out_buf,
                                    size_t out_cap) {
    if (theme == NULL || theme->palette == NULL) return 0u;
    const LuxPalette *p = theme->palette;
    double bw = theme->active_bw;
    const char *canvas_edge = is_rtl ? "border-right" : "border-left";
    const char *sb_edge     = is_rtl ? "border-left"  : "border-right";

    char c_bg_canvas[40], c_bg_sidebar[40], c_bg_card[40], c_bg_card_secondary[40];
    char c_bg_card_secondary_hover[40], c_bg_track[40], c_bg_elevated[40], c_bg_input[40];
    char c_seg_thumb[40], c_text_primary[40], c_text_secondary[40], c_text_muted[40];
    char c_border[40], c_border_strong[40], c_seg_border[40], c_nav_hover[40], c_nav_active[40];
    char c_pill_active_bg[40], c_pill_active_hover[40], c_pill_active_text[40];
    char c_status_success[40], c_status_info[40], c_status_warning[40], c_status_danger[40];
    char c_status_success_soft[40], c_status_info_soft[40], c_status_warning_soft[40], c_status_danger_soft[40];
    char c_resizer_hover[40], c_resizer_active[40], c_focus_ring[40], c_card_catchlight[40];
    char c_shadow_ambient[40], c_text_on_oled[40];

    LuxCssBuf sb = { .buf = out_buf, .cap = out_cap, .len = 0u };

    lux_css_appendf(&sb,
        "window.lux-window { background-color: %s; color: %s; font-family: %s; font-size: %.1fpx; }\n"
        ".lux-titlebar { background: transparent; min-height: %.0fpx; padding: 0 %.0fpx; }\n"
        "button.lux-caption-btn { background-image: none; text-shadow: none; box-shadow: none; min-width: %.0fpx; min-height: %.0fpx; padding: 0; border-radius: %.0fpx; border: 0px none; background-color: transparent; color: %s; }\n"
        "button.lux-caption-btn:hover { background-color: %s; color: %s; }\n"
        ".main, .settings-main { background-color: %s; color: %s; opacity: 1.0; %s: %.1fpx solid %s; }\n"
        ".sidebar, .settings-sb { background-color: %s; color: %s; %s: %.1fpx solid %s; }\n"
        ".card, .list-card { background-color: %s; color: %s; border: %.1fpx solid %s; border-radius: %.0fpx; box-shadow: inset 0 %.1fpx 0 %s; }\n"
        ".card-2 { background-color: %s; color: %s; border: %.1fpx solid %s; border-radius: %.0fpx; }\n"
        ".lux-list-row { padding: %.0fpx %.0fpx; border-bottom: %.1fpx solid %s; }\n"
        ".lux-divider { min-height: %.1fpx; background-color: %s; }\n",
        LUX_C(bg_canvas), LUX_C(text_primary), LUX_FONT_SANS, (double)LUX_TEXT_BODY.size,
        (double)LUX_METRIC_NAV_ITEM_HEIGHT, (double)LUX_METRIC_SPACE3,
        (double)LUX_METRIC_BUTTON_SM_HEIGHT, (double)LUX_METRIC_BUTTON_SM_HEIGHT, (double)LUX_METRIC_RADIUS_XS, LUX_C(text_secondary),
        LUX_C(nav_hover), LUX_C(text_primary),
        LUX_C(bg_canvas), LUX_C(text_primary), canvas_edge, bw, LUX_C(border),
        LUX_C(bg_sidebar), LUX_C(text_primary), sb_edge, bw, LUX_C(border),
        LUX_C(bg_card), LUX_C(text_primary), bw, LUX_C(border), (double)LUX_METRIC_RADIUS_MD, (double)LUX_METRIC_HAIRLINE2X, LUX_C(card_catchlight),
        LUX_C(bg_card_secondary), LUX_C(text_primary), bw, LUX_C(border), (double)LUX_METRIC_RADIUS_SM,
        (double)LUX_METRIC_SPACE3, (double)LUX_METRIC_SPACE4, bw, LUX_C(border),
        bw, LUX_C(border));

    lux_css_appendf(&sb,
        ".pop-menu, .pop-menu > contents, .modal, .drawer, .toast, .lux-tray-pop { background-color: %s; color: %s; opacity: 1.0; border: %.1fpx solid %s; border-radius: %.0fpx; box-shadow: 0 %.0fpx %.0fpx %s; }\n"
        ".toast { padding: 0 %.0fpx; }\n"
        ".pop-menu > arrow { background-color: %s; border: %.1fpx solid %s; }\n"
        ".lux-title { color: %s; font-size: %.1fpx; font-weight: %d; }\n"
        ".lux-section { color: %s; font-size: %.1fpx; font-weight: %d; }\n"
        ".lux-body { color: %s; font-size: %.1fpx; font-weight: %d; }\n"
        ".lux-sub { color: %s; font-size: %.1fpx; font-weight: %d; }\n"
        ".lux-muted { color: %s; font-size: %.1fpx; font-weight: %d; }\n"
        ".lux-mono { font-family: %s; font-feature-settings: \"tnum\" 1; }\n",
        LUX_C(bg_elevated), LUX_C(text_primary), bw, LUX_C(border_strong), (double)LUX_METRIC_RADIUS_MD, (double)LUX_SHADOW_MD.offset_y, (double)LUX_SHADOW_MD.blur, LUX_C(shadow_ambient),
        (double)LUX_METRIC_SPACE3,
        LUX_C(bg_elevated), bw, LUX_C(border_strong),
        LUX_C(text_primary), (double)LUX_TEXT_PAGE_TITLE.size, LUX_TEXT_PAGE_TITLE.weight,
        LUX_C(text_primary), (double)LUX_TEXT_SECTION_TITLE.size, LUX_TEXT_SECTION_TITLE.weight,
        LUX_C(text_primary), (double)LUX_TEXT_BODY.size, LUX_TEXT_BODY.weight,
        LUX_C(text_secondary), (double)LUX_TEXT_CAPTION.size, LUX_TEXT_CAPTION.weight,
        LUX_C(text_muted), (double)LUX_TEXT_MICRO.size, LUX_TEXT_MICRO.weight,
        LUX_FONT_MONO);

    lux_css_appendf(&sb,
        ".seg, .sb-theme-seg { min-height: %.0fpx; padding: %.0fpx; border-radius: %.0fpx; background-color: %s; border: %.1fpx solid %s; }\n"
        "button.seg-btn, button.sb-theme-btn { background-image: none; text-shadow: none; min-height: 0; padding: 0 %.0fpx; border-radius: %.0fpx; border: %.0fpx none; background-color: transparent; color: %s; font-size: %.1fpx; font-weight: 500; box-shadow: none; }\n"
        "button.seg-btn:hover, button.sb-theme-btn:hover { color: %s; background-color: %s; }\n"
        "button.seg-btn.active, button.sb-theme-btn.active { background-color: %s; color: %s; border: %.0fpx none; box-shadow: 0 %.0fpx %.0fpx %s; }\n"
        "button.btn { background-image: none; text-shadow: none; min-height: %.0fpx; padding: 0 %.0fpx; border-radius: %.0fpx; font-size: %.1fpx; font-weight: 500; background-color: %s; color: %s; border: %.1fpx solid %s; box-shadow: none; }\n"
        "button.btn:hover { background-color: %s; }\n"
        "button.btn.sm, button.icon-btn { min-height: %.0fpx; padding: 0 %.0fpx; border-radius: %.0fpx; font-size: %.1fpx; }\n"
        "button.btn.xs { min-height: %.0fpx; padding: 0 %.0fpx; border-radius: %.0fpx; font-size: %.1fpx; }\n"
        "button.btn.primary { background-image: none; background-color: %s; color: %s; border: 0px none; }\n"
        "button.btn.primary:hover { background-color: %s; }\n"
        "button.btn.ghost { background-image: none; background-color: transparent; color: %s; border: 0px none; }\n"
        "button.btn.ghost:hover { background-color: %s; color: %s; }\n"
        "button.btn.destructive { background-image: none; background-color: %s; color: %s; border: 0px none; }\n",
        (double)LUX_METRIC_SEGMENT_HEIGHT, (double)LUX_METRIC_SEGMENT_PADDING, (double)LUX_METRIC_SEGMENT_RADIUS, LUX_C(bg_track), (double)LUX_METRIC_SEGMENT_BORDER_WIDTH, LUX_C(seg_border),
        (double)LUX_METRIC_SEGMENT_THUMB_PADDING_X, (double)LUX_METRIC_SEGMENT_THUMB_RADIUS, (double)LUX_METRIC_SEGMENT_THUMB_BORDER_WIDTH, LUX_C(text_muted), (double)LUX_TEXT_CAPTION.size,
        LUX_C(text_primary), LUX_C(nav_hover),
        LUX_C(seg_thumb), LUX_C(text_primary), (double)LUX_METRIC_SEGMENT_THUMB_BORDER_WIDTH, (double)LUX_SHADOW_XS.offset_y, (double)LUX_SHADOW_XS.blur, LUX_C(shadow_ambient),
        (double)LUX_METRIC_BUTTON_MD_HEIGHT, (double)LUX_METRIC_BUTTON_MD_PADDING_X, (double)LUX_METRIC_BUTTON_MD_RADIUS, (double)LUX_TEXT_BUTTON_MD.size, LUX_C(bg_card_secondary), LUX_C(text_primary), bw, LUX_C(border),
        LUX_C(bg_card_secondary_hover),
        (double)LUX_METRIC_BUTTON_SM_HEIGHT, (double)LUX_METRIC_BUTTON_SM_PADDING_X, (double)LUX_METRIC_BUTTON_SM_RADIUS, (double)LUX_TEXT_CAPTION.size,
        (double)LUX_METRIC_BUTTON_XS_HEIGHT, (double)LUX_METRIC_BUTTON_XS_PADDING_X, (double)LUX_METRIC_BUTTON_XS_RADIUS, (double)LUX_TEXT_BUTTON_XS.size,
        LUX_C(pill_active_bg), LUX_C(pill_active_text),
        LUX_C(pill_active_hover),
        LUX_C(text_secondary),
        LUX_C(nav_hover), LUX_C(text_primary),
        LUX_C(status_danger), LUX_C(text_on_oled));

    lux_css_appendf(&sb,
        "button.nav-item { background-image: none; text-shadow: none; min-height: %.0fpx; padding: 0 %.0fpx; border-radius: %.0fpx; font-size: %.1fpx; font-weight: 500; background-color: transparent; color: %s; border: 0px none; box-shadow: none; }\n"
        "button.nav-item:hover { background-color: %s; color: %s; }\n"
        "button.nav-item.active { background-color: %s; color: %s; }\n"
        ".lux-input-wrap { min-height: %.0fpx; padding: 0 %.0fpx; border-radius: %.0fpx; background-color: %s; border: %.1fpx solid %s; }\n"
        ".lux-input-wrap:focus-within { border-color: %s; }\n"
        "entry.lux-input { background-image: none; background-color: transparent; color: %s; border: 0px none; box-shadow: none; min-height: 0; padding: 0; }\n"
        ".lux-badge { padding: 2px %.0fpx; border-radius: %.0fpx; font-size: %.1fpx; font-weight: 500; background-color: %s; color: %s; }\n"
        ".lux-badge.success { background-color: %s; color: %s; }\n"
        ".lux-badge.info { background-color: %s; color: %s; }\n"
        ".lux-badge.warning { background-color: %s; color: %s; }\n"
        ".lux-badge.danger { background-color: %s; color: %s; }\n"
        ".lux-keycap { padding: 2px 6px; border-radius: %.0fpx; background-color: %s; border: %.1fpx solid %s; color: %s; font-family: %s; font-size: %.1fpx; }\n"
        ".lux-radio-card { padding: %.0fpx; border-radius: %.0fpx; background-color: %s; border: %.1fpx solid %s; }\n"
        ".lux-radio-card.active { background-color: %s; border-color: %s; }\n"
        "button.lux-filter-pill { background-image: none; text-shadow: none; box-shadow: none; min-height: %.0fpx; padding: 0 %.0fpx; border-radius: %.0fpx; background-color: %s; color: %s; border: %.1fpx solid %s; font-size: %.1fpx; }\n"
        "button.lux-filter-pill.active { background-image: none; background-color: %s; color: %s; border-color: transparent; }\n"
        ".sb-resizer { min-width: %.0fpx; background-color: transparent; }\n"
        ".sb-resizer:hover { background-color: %s; }\n"
        ".sb-resizer.dragging { background-color: %s; }\n"
        "button.sb-theme-collapsed-btn { background-image: none; text-shadow: none; box-shadow: none; min-width: %.0fpx; min-height: %.0fpx; padding: 0; border-radius: %.0fpx; border: 0px none; background-color: transparent; color: %s; }\n"
        "button.sb-theme-collapsed-btn:hover { background-color: %s; color: %s; }\n"
        ".lux-table-hdr { background-color: %s; border-bottom: %.1fpx solid %s; padding: %.0fpx %.0fpx; }\n"
        ".lux-table-row { padding: %.0fpx %.0fpx; border-bottom: %.1fpx solid %s; }\n",
        (double)LUX_METRIC_NAV_ITEM_HEIGHT, (double)LUX_METRIC_NAV_ITEM_PADDING_X, (double)LUX_METRIC_NAV_ITEM_RADIUS, (double)LUX_TEXT_NAV_ITEM.size, LUX_C(text_secondary),
        LUX_C(nav_hover), LUX_C(text_primary),
        LUX_C(nav_active), LUX_C(text_primary),
        (double)LUX_METRIC_BUTTON_MD_HEIGHT, (double)LUX_METRIC_SPACE2, (double)LUX_METRIC_RADIUS_SM, LUX_C(bg_input), bw, LUX_C(border_strong),
        LUX_C(focus_ring),
        LUX_C(text_primary),
        (double)LUX_METRIC_SPACE2, (double)LUX_METRIC_RADIUS_PILL, (double)LUX_TEXT_MICRO.size, LUX_C(bg_card_secondary), LUX_C(text_secondary),
        LUX_C(status_success_soft), LUX_C(status_success),
        LUX_C(status_info_soft), LUX_C(status_info),
        LUX_C(status_warning_soft), LUX_C(status_warning),
        LUX_C(status_danger_soft), LUX_C(status_danger),
        (double)LUX_METRIC_RADIUS_XS, LUX_C(bg_track), bw, LUX_C(border_strong), LUX_C(text_secondary), LUX_FONT_MONO, (double)LUX_TEXT_MICRO.size,
        (double)LUX_METRIC_SPACE3, (double)LUX_METRIC_RADIUS_SM, LUX_C(bg_card_secondary), bw, LUX_C(border),
        LUX_C(nav_active), LUX_C(text_primary),
        (double)LUX_METRIC_BUTTON_XS_HEIGHT, (double)LUX_METRIC_SPACE3, (double)LUX_METRIC_RADIUS_PILL, LUX_C(bg_card_secondary), LUX_C(text_secondary), bw, LUX_C(border), (double)LUX_TEXT_CAPTION.size,
        LUX_C(pill_active_bg), LUX_C(pill_active_text),
        (double)LUX_METRIC_RESIZER_HIT_WIDTH,
        LUX_C(resizer_hover),
        LUX_C(resizer_active),
        (double)LUX_METRIC_NAV_ITEM_HEIGHT, (double)LUX_METRIC_NAV_ITEM_HEIGHT, (double)LUX_METRIC_NAV_ITEM_RADIUS, LUX_C(text_secondary),
        LUX_C(nav_hover), LUX_C(text_primary),
        LUX_C(bg_card_secondary), bw, LUX_C(border), (double)LUX_METRIC_SPACE2, (double)LUX_METRIC_SPACE3,
        (double)LUX_METRIC_SPACE2, (double)LUX_METRIC_SPACE3, bw, LUX_C(border));

    return sb.len;
}

#ifdef LUX_HAS_GTK4
static GtkCssProvider *g_lux_active_css_provider = NULL;
#endif

LuxStatus lux_linux_theme_apply_gtk(void *gdk_display,
                                    const LuxThemeEnv *theme,
                                    bool is_rtl) {
    if (theme == NULL || theme->palette == NULL) return LUX_ERR_INVALID_ARG;
#ifdef LUX_HAS_GTK4
    GdkDisplay *display = gdk_display ? (GdkDisplay *)gdk_display : gdk_display_get_default();
    if (display == NULL) return LUX_ERR_INVALID_ARG;
    size_t needed = lux_linux_theme_generate_css(theme, is_rtl, NULL, 0u);
    if (needed == 0u) return LUX_ERR_INVALID_ARG;
    char *css = (char *)malloc(needed + 1u);
    if (css == NULL) return LUX_ERR_IO;
    lux_linux_theme_generate_css(theme, is_rtl, css, needed + 1u);

    if (g_lux_active_css_provider != NULL) {
        gtk_style_context_remove_provider_for_display(
            display, GTK_STYLE_PROVIDER(g_lux_active_css_provider));
        g_object_unref(g_lux_active_css_provider);
        g_lux_active_css_provider = NULL;
    }
    GtkCssProvider *provider = gtk_css_provider_new();
    gtk_css_provider_load_from_string(provider, css);
    gtk_style_context_add_provider_for_display(
        display, GTK_STYLE_PROVIDER(provider), GTK_STYLE_PROVIDER_PRIORITY_USER);
    g_lux_active_css_provider = provider;
    free(css);
    return LUX_OK;
#else
    (void)gdk_display;
    (void)is_rtl;
    return LUX_ERR_NO_GTK4;
#endif
}
