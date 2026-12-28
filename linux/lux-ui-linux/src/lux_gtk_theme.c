/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_theme.c — Single-source Lux Token Registry & Dynamic GTK4 CSS Engine.
 * Zero hardcoded magic numbers: every CSS rule is synthesized from LuxTokenSet.
 */

#include "lux_ui_linux.h"

#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>
#endif

/* =========================================================================
 * Single Source of Truth Token Tables (100% aligned with lux-tokens.json
 * & jvs-global-visual-standard.md + unified-component-metrics-ssot.md)
 * ========================================================================= */

static const LuxPaletteTokens LUX_PALETTE_DARK = {
    .bg_canvas        = "#0A0A0A",
    .bg_sidebar       = "#111111",
    .bg_card          = "#161616",
    .bg_card_2        = "#1F1F1F",
    .bg_card_2_hover  = "#2A2A2A",
    .bg_track         = "#0E0E0E",
    .bg_elevated      = "#222224",
    .seg_thumb        = "#2A2A2A",
    .bg_scrim         = "rgba(0, 0, 0, 0.58)",

    .text_primary     = "#F5F5F5",
    .text_secondary   = "#B5B5B5",
    .text_muted       = "#888888",
    .text_disabled    = "#555555",

    .border           = "rgba(255, 255, 255, 0.11)",
    .border_strong    = "rgba(255, 255, 255, 0.17)",
    .border_seg       = "rgba(255, 255, 255, 0.08)",
    .card_catchlight  = "rgba(255, 255, 255, 0.06)",

    .nav_hover        = "rgba(255, 255, 255, 0.06)",
    .nav_active       = "rgba(255, 255, 255, 0.11)",
    .resizer_hover    = "rgba(128, 128, 128, 0.18)",
    .resizer_active   = "rgba(128, 128, 128, 0.28)",

    .pill_active      = "#F5F5F5",
    .pill_active_text = "#0A0A0A",
    .accent_ring      = "rgba(245, 245, 245, 0.24)",
    .switch_off       = "rgba(255, 255, 255, 0.22)",
    .switch_knob_off  = "#9A9A9A",
    .switch_knob_on   = "#0A0A0A",

    .status_success   = "#30D158",
    .status_info      = "#64D2FF",
    .status_warning   = "#FFD60A",
    .status_danger    = "#FF453A",
    .text_on_danger   = "#FFFFFF",

    .shadow_card      = "inset 0 0.5px 0 rgba(255, 255, 255, 0.06)",
    .shadow_seg_thumb = "inset 0 0.5px 0 rgba(255, 255, 255, 0.10), 0 1px 2px rgba(0, 0, 0, 0.28)",
    .shadow_elevated  = "0 12px 32px rgba(0, 0, 0, 0.48), inset 0 0.5px 0 rgba(255, 255, 255, 0.08)"
};

static const LuxPaletteTokens LUX_PALETTE_LIGHT = {
    .bg_canvas        = "#FAFAFB",
    .bg_sidebar       = "#F6F7F9",
    .bg_card          = "#FFFFFF",
    .bg_card_2        = "#F4F5F8",
    .bg_card_2_hover  = "#ECEEF2",
    .bg_track         = "#ECEEF2",
    .bg_elevated      = "#FFFFFF",
    .seg_thumb        = "#FFFFFF",
    .bg_scrim         = "rgba(15, 23, 42, 0.28)",

    .text_primary     = "#0F1115",
    .text_secondary   = "#454B54",
    .text_muted       = "#68707C",
    .text_disabled    = "#A0A8B4",

    .border           = "rgba(15, 23, 42, 0.095)",
    .border_strong    = "rgba(15, 23, 42, 0.145)",
    .border_seg       = "rgba(15, 23, 42, 0.07)",
    .card_catchlight  = "rgba(15, 23, 42, 0.045)",

    .nav_hover        = "rgba(15, 23, 42, 0.045)",
    .nav_active       = "rgba(15, 23, 42, 0.08)",
    .resizer_hover    = "rgba(128, 128, 128, 0.18)",
    .resizer_active   = "rgba(128, 128, 128, 0.28)",

    .pill_active      = "#111318",
    .pill_active_text = "#FFFFFF",
    .accent_ring      = "rgba(17, 19, 24, 0.20)",
    .switch_off       = "rgba(15, 23, 42, 0.18)",
    .switch_knob_off  = "#FFFFFF",
    .switch_knob_on   = "#FFFFFF",

    .status_success   = "#248A3D",
    .status_info      = "#0071E3",
    .status_warning   = "#B25000",
    .status_danger    = "#D70015",
    .text_on_danger   = "#FFFFFF",

    .shadow_card      = "0 1px 2px rgba(15, 23, 42, 0.045)",
    .shadow_seg_thumb = "0 1px 2px rgba(15, 23, 42, 0.07)",
    .shadow_elevated  = "0 8px 24px rgba(15, 23, 42, 0.12)"
};

static const LuxMetricsTokens LUX_METRICS = {
    .bw_1x                 = 1.0,
    .bw_2x                 = 0.5,
    .border_max_non_hc     = 1.49,

    .seg_height            = 28,
    .seg_padding           = 2,
    .seg_gap               = 2,
    .seg_radius            = 7,
    .seg_thumb_radius      = 5,
    .seg_thumb_border      = 0,
    .seg_btn_pad_x         = 10,

    .btn_height_xs         = 24,
    .btn_height_sm         = 28,
    .btn_height_md         = 32,
    .nav_item_height       = 36,
    .btn_pad_x_xs          = 8,
    .btn_pad_x_sm          = 10,
    .btn_pad_x_md          = 12,
    .nav_item_pad_x        = 10,

    .switch_w              = 36,
    .switch_h              = 20,
    .switch_knob           = 16,
    .switch_sm_w           = 28,
    .switch_sm_h           = 16,
    .switch_sm_knob        = 12,

    .radius_xs             = 6,
    .radius_ctrl           = 7,
    .radius_sm             = 8,
    .radius_list_inner     = 10,
    .radius_md             = 12,
    .radius_lg             = 16,
    .radius_pill           = 9999,

    .space_1               = 4,
    .space_2               = 8,
    .space_3               = 12,
    .space_4               = 16,
    .space_5               = 20,
    .space_6               = 24,

    .sidebar_default_w     = 156,
    .sidebar_min_w         = 118,
    .sidebar_max_w         = 240,
    .sidebar_collapse_snap = 96,
    .sidebar_collapsed_w   = 72,

    .settings_sb_default_w = 184,
    .settings_sb_min_w     = 156,
    .settings_sb_max_w     = 260,

    .resizer_hit_w         = 6,
    .window_default_w      = 900,
    .window_default_h      = 600,
    .window_min_w          = 780,
    .window_min_h          = 548,
    .content_max_w         = 820,

    .icon_nav_px           = 18,
    .icon_collapsed_theme  = 17,
    .status_dot_px         = 6,
    .progress_bar_h        = 2,
    .toast_height          = 44,
    .palette_width         = 600,
    .drawer_default_w      = 420,
    .modal_confirm_w       = 440,
    .modal_form_w          = 520,
    .perm_refresh_btn_w    = 78,
    .perm_refresh_btn_h    = 28,

    .tray_icon_1x_px       = 22,
    .tray_icon_2x_px       = 44,

    .font_micro            = 11.0,
    .font_btn_xs           = 11.5,
    .font_caption          = 12.0,
    .font_btn_md           = 12.5,
    .font_nav              = 13.0,
    .font_body             = 14.0,
    .font_section          = 16.0,
    .font_page_title       = 20.0,

    .motion_press_ms       = 80,
    .motion_hover_ms       = 150,
    .motion_overlay_in_ms  = 200,
    .motion_overlay_out_ms = 150,
    .motion_drawer_in_ms   = 240,
    .motion_ease_out       = "cubic-bezier(0.2, 0.8, 0.2, 1)",
    .motion_ease_in        = "cubic-bezier(0.4, 0, 1, 1)",
    .font_family_sans      = "\"Inter\", \"Noto Sans CJK SC\", system-ui, sans-serif",
    .font_family_mono      = "\"JetBrains Mono\", monospace"
};

const LuxPaletteTokens *lux_tokens_palette(LuxResolvedTheme theme) {
    return (theme == LUX_RESOLVED_LIGHT) ? &LUX_PALETTE_LIGHT : &LUX_PALETTE_DARK;
}

const LuxMetricsTokens *lux_tokens_metrics(void) {
    return &LUX_METRICS;
}

LuxTokenSet lux_tokens_resolve(LuxThemePreference pref,
                               bool system_is_dark,
                               int32_t scale_factor) {
    LuxResolvedTheme resolved = LUX_RESOLVED_DARK;
    if (pref == LUX_THEME_LIGHT) {
        resolved = LUX_RESOLVED_LIGHT;
    } else if (pref == LUX_THEME_DARK) {
        resolved = LUX_RESOLVED_DARK;
    } else {
        resolved = system_is_dark ? LUX_RESOLVED_DARK : LUX_RESOLVED_LIGHT;
    }

    int32_t clamped_scale = (scale_factor >= 2) ? scale_factor : 1;
    LuxTokenSet set;
    set.theme        = resolved;
    set.scale_factor = clamped_scale;
    set.active_bw    = (clamped_scale >= 2) ? LUX_METRICS.bw_2x : LUX_METRICS.bw_1x;
    set.palette      = lux_tokens_palette(resolved);
    set.metrics      = lux_tokens_metrics();
    return set;
}

/* =========================================================================
 * Bounded String Builder for Dynamic GTK4 CSS Generation
 * ========================================================================= */

typedef struct LuxStrBuf {
    char *buf;
    size_t cap;
    size_t len;
} LuxStrBuf;

static void lux_sb_appendf(LuxStrBuf *sb, const char *fmt, ...) {
    va_list ap;
    va_start(ap, fmt);
    size_t avail = (sb->buf != NULL && sb->len < sb->cap) ? (sb->cap - sb->len) : 0;
    int written = vsnprintf(sb->buf ? (sb->buf + sb->len) : NULL, avail, fmt, ap);
    va_end(ap);
    if (written > 0) {
        sb->len += (size_t)written;
    }
}

size_t lux_linux_theme_generate_css(const LuxTokenSet *tokens,
                                    char *out_buf,
                                    size_t out_cap) {
    if (tokens == NULL || tokens->palette == NULL || tokens->metrics == NULL) {
        return 0;
    }

    const LuxPaletteTokens *p = tokens->palette;
    const LuxMetricsTokens *m = tokens->metrics;
    double bw = tokens->active_bw;

    LuxStrBuf sb = { .buf = out_buf, .cap = out_cap, .len = 0 };

    /* Base window, main canvas & sidebar surfaces */
    lux_sb_appendf(&sb,
        "window.lux-window { background-color: %s; color: %s; font-family: %s; font-size: %.1fpx; }\n"
        ".main, .settings-main { background-color: %s; color: %s; border-left: %.1fpx solid %s; }\n"
        ".sidebar, .settings-sb { background-color: %s; color: %s; }\n"
        ".card, .list-card { background-color: %s; border: %.1fpx solid %s; border-radius: %dpx; box-shadow: %s; }\n"
        ".card-2 { background-color: %s; border-radius: %dpx; }\n"
        ".pop-menu, .modal, .drawer { background-color: %s; color: %s; opacity: 1; border: %.1fpx solid %s; border-radius: %dpx; box-shadow: %s; }\n",
        p->bg_canvas, p->text_primary, m->font_family_sans, m->font_body,
        p->bg_canvas, p->text_primary, bw, p->border,
        p->bg_sidebar, p->text_primary,
        p->bg_card, bw, p->border, m->radius_md, p->shadow_card,
        p->bg_card_2, m->radius_sm,
        p->bg_elevated, p->text_primary, bw, p->border_strong, m->radius_md, p->shadow_elevated);

    /* Typography tiers & tabular numbers */
    lux_sb_appendf(&sb,
        ".lux-title { color: %s; font-size: %.1fpx; font-weight: 600; }\n"
        ".lux-section { color: %s; font-size: %.1fpx; font-weight: 600; }\n"
        ".lux-sub { color: %s; font-size: %.1fpx; }\n"
        ".lux-muted { color: %s; font-size: %.1fpx; }\n"
        ".lux-mono { font-family: %s; font-feature-settings: \"tnum\" 1; }\n",
        p->text_primary, m->font_page_title,
        p->text_primary, m->font_section,
        p->text_secondary, m->font_caption,
        p->text_muted, m->font_micro,
        m->font_family_mono);

    /* Segmented controls (.seg & .sb-theme-seg): 28px + 0.5px outer + 0px thumb */
    lux_sb_appendf(&sb,
        ".seg, .sb-theme-seg { min-height: %dpx; padding: %dpx; border-radius: %dpx; background-color: %s; border: %.1fpx solid %s; }\n"
        ".seg-btn, .sb-theme-btn { min-height: 0; padding: 0 %dpx; border-radius: %dpx; border: %dpx none; background: transparent; color: %s; font-size: %.1fpx; font-weight: 500; }\n"
        ".seg-btn.active, .sb-theme-btn.active { background-color: %s; color: %s; border: %dpx none; box-shadow: %s; }\n",
        m->seg_height, m->seg_padding, m->seg_radius, p->bg_track, bw, p->border_seg,
        m->seg_btn_pad_x, m->seg_thumb_radius, m->seg_thumb_border, p->text_muted, m->font_caption,
        p->seg_thumb, p->text_primary, m->seg_thumb_border, p->shadow_seg_thumb);

    /* Buttons (24px / 28px / 32px) & Nav Items (36px) */
    lux_sb_appendf(&sb,
        ".btn { min-height: %dpx; padding: 0 %dpx; border-radius: %dpx; font-size: %.1fpx; background-color: %s; color: %s; border: %.1fpx solid %s; }\n"
        ".btn:hover { background-color: %s; }\n"
        ".btn.sm, .icon-btn { min-height: %dpx; padding: 0 %dpx; border-radius: %dpx; font-size: %.1fpx; }\n"
        ".btn.xs { min-height: %dpx; padding: 0 %dpx; border-radius: %dpx; font-size: %.1fpx; }\n"
        ".btn.primary { background-color: %s; color: %s; border: %dpx none; }\n"
        ".btn.destructive { background-color: %s; color: %s; border: %dpx none; }\n"
        ".nav-item { min-height: %dpx; padding: 0 %dpx; border-radius: %dpx; font-size: %.1fpx; background: transparent; color: %s; border: %dpx none; }\n"
        ".nav-item:hover { background-color: %s; color: %s; }\n"
        ".nav-item.active { background-color: %s; color: %s; }\n",
        m->btn_height_md, m->btn_pad_x_md, m->radius_ctrl, m->font_btn_md, p->bg_card_2, p->text_primary, bw, p->border,
        p->bg_card_2_hover,
        m->btn_height_sm, m->btn_pad_x_sm, m->radius_ctrl, m->font_caption,
        m->btn_height_xs, m->btn_pad_x_xs, m->radius_xs, m->font_btn_xs,
        p->pill_active, p->pill_active_text, m->seg_thumb_border,
        p->status_danger, p->text_on_danger, m->seg_thumb_border,
        m->nav_item_height, m->nav_item_pad_x, m->radius_ctrl, m->font_nav, p->text_secondary, m->seg_thumb_border,
        p->nav_hover, p->text_primary,
        p->nav_active, p->text_primary);

    /* Switches, Status Dots, Progress, Resizer & Dual .sb-foot rules */
    lux_sb_appendf(&sb,
        "switch.lux-switch { min-width: %dpx; min-height: %dpx; border-radius: %dpx; background-color: %s; }\n"
        "switch.lux-switch:checked { background-color: %s; }\n"
        "switch.lux-switch slider { min-width: %dpx; min-height: %dpx; border-radius: %dpx; background-color: %s; }\n"
        "switch.lux-switch:checked slider { background-color: %s; }\n"
        ".sdot { min-width: %dpx; min-height: %dpx; border-radius: %dpx; }\n"
        ".sdot.success { background-color: %s; } .sdot.info { background-color: %s; }\n"
        ".sdot.warning { background-color: %s; } .sdot.danger { background-color: %s; }\n"
        "progressbar.lux-progress trough { min-height: %dpx; background-color: %s; }\n"
        "progressbar.lux-progress progress { min-height: %dpx; background-color: %s; }\n"
        "paned.lux-paned > separator, .sb-resizer { min-width: %dpx; background-color: transparent; }\n"
        "paned.lux-paned > separator:hover, .sb-resizer:hover { background-color: %s; }\n"
        "paned.lux-paned > separator:active, .sb-resizer.dragging { background-color: %s; }\n"
        ".sb-theme-collapsed-btn { min-width: %dpx; min-height: %dpx; border-radius: %dpx; border: %dpx none; background: transparent; color: %s; }\n"
        ".toast { min-height: %dpx; border-radius: %dpx; background-color: %s; border: %.1fpx solid %s; }\n",
        m->switch_w, m->switch_h, m->radius_pill, p->switch_off,
        p->pill_active,
        m->switch_knob, m->switch_knob, m->radius_pill, p->switch_knob_off,
        p->switch_knob_on,
        m->status_dot_px, m->status_dot_px, m->radius_pill,
        p->status_success, p->status_info,
        p->status_warning, p->status_danger,
        m->progress_bar_h, p->bg_track,
        m->progress_bar_h, p->pill_active,
        m->resizer_hit_w,
        p->resizer_hover,
        p->resizer_active,
        m->nav_item_height, m->nav_item_height, m->radius_ctrl, m->seg_thumb_border, p->text_secondary,
        m->toast_height, m->radius_md, p->bg_elevated, bw, p->border_strong);

    return sb.len;
}

LuxStatus lux_linux_theme_apply_gtk(void *gdk_display,
                                    const LuxTokenSet *tokens) {
    if (tokens == NULL) {
        return LUX_ERR_INVALID_ARG;
    }
#ifdef LUX_HAS_GTK4
    GdkDisplay *display = gdk_display ? (GdkDisplay *)gdk_display : gdk_display_get_default();
    if (display == NULL) {
        return LUX_ERR_INVALID_ARG;
    }
    size_t needed = lux_linux_theme_generate_css(tokens, NULL, 0);
    if (needed == 0) {
        return LUX_ERR_INVALID_ARG;
    }
    char *css = (char *)malloc(needed + 1);
    if (css == NULL) {
        return LUX_ERR_IO;
    }
    lux_linux_theme_generate_css(tokens, css, needed + 1);
    GtkCssProvider *provider = gtk_css_provider_new();
    gtk_css_provider_load_from_string(provider, css);
    gtk_style_context_add_provider_for_display(
        display, GTK_STYLE_PROVIDER(provider), GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
    g_object_unref(provider);
    free(css);
    return LUX_OK;
#else
    (void)gdk_display;
    return LUX_ERR_NO_GTK4;
#endif
}
