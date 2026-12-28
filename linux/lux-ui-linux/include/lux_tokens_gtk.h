/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_tokens_gtk.h — Single Source of Truth design tokens for Linux GTK4.
 * 100% aligned with lux-tokens.json, jvs-global-visual-standard.md,
 * and unified-component-metrics-ssot.md.
 * ZERO hardcoded magic numbers are allowed outside this token contract.
 */

#ifndef LUX_TOKENS_GTK_H
#define LUX_TOKENS_GTK_H

#include <stdint.h>
#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

/* =========================================================================
 * Theme & Scale Enums
 * ========================================================================= */

typedef enum LuxThemePreference {
    LUX_THEME_SYSTEM = 0,
    LUX_THEME_LIGHT  = 1,
    LUX_THEME_DARK   = 2
} LuxThemePreference;

typedef enum LuxResolvedTheme {
    LUX_RESOLVED_LIGHT = 0,
    LUX_RESOLVED_DARK  = 1
} LuxResolvedTheme;

typedef enum LuxSemanticTone {
    LUX_TONE_NEUTRAL = 0,
    LUX_TONE_SUCCESS = 1,
    LUX_TONE_INFO    = 2,
    LUX_TONE_WARNING = 3,
    LUX_TONE_DANGER  = 4
} LuxSemanticTone;

/* =========================================================================
 * Palette Tokens (100% SSOT-locked CSS color strings + RGBA values)
 * ========================================================================= */

typedef struct LuxPaletteTokens {
    /* Surfaces */
    const char *bg_canvas;          /* Dark #0A0A0A | Light #FAFAFB */
    const char *bg_sidebar;         /* Dark #111111 | Light #F6F7F9 */
    const char *bg_card;            /* Dark #161616 | Light #FFFFFF */
    const char *bg_card_2;          /* Dark #1F1F1F | Light #F4F5F8 */
    const char *bg_card_2_hover;    /* Dark #2A2A2A | Light #ECEEF2 */
    const char *bg_track;           /* Dark #0E0E0E | Light #ECEEF2 */
    const char *bg_elevated;        /* Dark #222224 | Light #FFFFFF (100% opaque) */
    const char *seg_thumb;          /* Dark #2A2A2A | Light #FFFFFF */
    const char *bg_scrim;           /* Dark rgba(0,0,0,0.58) | Light rgba(15,23,42,0.28) */

    /* Typography 3-tier + disabled */
    const char *text_primary;       /* Dark #F5F5F5 | Light #0F1115 */
    const char *text_secondary;     /* Dark #B5B5B5 | Light #454B54 */
    const char *text_muted;         /* Dark #888888 | Light #68707C */
    const char *text_disabled;      /* Dark #555555 | Light #A0A8B4 */

    /* Borders & Hairlines */
    const char *border;             /* Dark rgba(255,255,255,0.11) | Light rgba(15,23,42,0.095) */
    const char *border_strong;      /* Dark rgba(255,255,255,0.17) | Light rgba(15,23,42,0.145) */
    const char *border_seg;         /* Dark rgba(255,255,255,0.08) | Light rgba(15,23,42,0.07) */
    const char *card_catchlight;    /* Dark rgba(255,255,255,0.06) | Light rgba(15,23,42,0.045) */

    /* Navigation & Interactive States */
    const char *nav_hover;          /* Dark rgba(255,255,255,0.06) | Light rgba(15,23,42,0.045) */
    const char *nav_active;         /* Dark rgba(255,255,255,0.11) | Light rgba(15,23,42,0.08) */
    const char *resizer_hover;      /* rgba(128,128,128,0.18) */
    const char *resizer_active;     /* rgba(128,128,128,0.28) */

    /* Strategy-B Monochrome Primary CTA & Switches */
    const char *pill_active;        /* Dark #F5F5F5 | Light #111318 */
    const char *pill_active_text;   /* Dark #0A0A0A | Light #FFFFFF */
    const char *accent_ring;        /* Dark rgba(245,245,245,0.24) | Light rgba(17,19,24,0.20) */
    const char *switch_off;         /* Dark rgba(255,255,255,0.22) | Light rgba(15,23,42,0.18) */
    const char *switch_knob_off;    /* Dark #9A9A9A | Light #FFFFFF */
    const char *switch_knob_on;     /* Dark #0A0A0A | Light #FFFFFF */

    /* Jewel Semantic Accents (restrained small surface only) */
    const char *status_success;     /* Dark #30D158 | Light #248A3D */
    const char *status_info;        /* Dark #64D2FF | Light #0071E3 */
    const char *status_warning;     /* Dark #FFD60A | Light #B25000 */
    const char *status_danger;      /* Dark #FF453A | Light #D70015 */
    const char *text_on_danger;     /* #FFFFFF */

    /* Shadows */
    const char *shadow_card;
    const char *shadow_seg_thumb;
    const char *shadow_elevated;
} LuxPaletteTokens;

/* =========================================================================
 * Geometry, Hairline, Typography, Spacing & Motion Tokens
 * ========================================================================= */

typedef struct LuxMetricsTokens {
    /* Hairline border widths */
    double bw_1x;                   /* 1.0px */
    double bw_2x;                   /* 0.5px (2x Retina / HiDPI) */
    double border_max_non_hc;       /* < 1.5px hard gate */

    /* Segmented control (.seg & .sb-theme-seg) */
    int32_t seg_height;             /* 28px */
    int32_t seg_padding;            /* 2px */
    int32_t seg_gap;                /* 2px */
    int32_t seg_radius;             /* 7px */
    int32_t seg_thumb_radius;       /* 5px */
    int32_t seg_thumb_border;       /* 0px (strictly border: none) */
    int32_t seg_btn_pad_x;          /* 10px */

    /* Button & Navigation heights */
    int32_t btn_height_xs;          /* 24px */
    int32_t btn_height_sm;          /* 28px (toolbar parity with .seg) */
    int32_t btn_height_md;          /* 32px (standard CTA / dialog / form) */
    int32_t nav_item_height;        /* 36px */
    int32_t btn_pad_x_xs;           /* 8px */
    int32_t btn_pad_x_sm;           /* 10px */
    int32_t btn_pad_x_md;           /* 12px */
    int32_t nav_item_pad_x;         /* 10px */

    /* Switches */
    int32_t switch_w;               /* 36px */
    int32_t switch_h;               /* 20px */
    int32_t switch_knob;            /* 16px */
    int32_t switch_sm_w;            /* 28px */
    int32_t switch_sm_h;            /* 16px */
    int32_t switch_sm_knob;         /* 12px */

    /* Radii ladder (concentric) */
    int32_t radius_xs;              /* 6px */
    int32_t radius_ctrl;            /* 7px */
    int32_t radius_sm;              /* 8px */
    int32_t radius_list_inner;      /* 10px (9.5px nominal) */
    int32_t radius_md;              /* 12px */
    int32_t radius_lg;              /* 16px */
    int32_t radius_pill;            /* 9999px */

    /* Spacing (4px / 8px rhythm) */
    int32_t space_1;                /* 4px */
    int32_t space_2;                /* 8px */
    int32_t space_3;                /* 12px */
    int32_t space_4;                /* 16px */
    int32_t space_5;                /* 20px */
    int32_t space_6;                /* 24px */

    /* Sidebar & Split Paned geometry */
    int32_t sidebar_default_w;      /* 156px */
    int32_t sidebar_min_w;          /* 118px */
    int32_t sidebar_max_w;          /* 240px */
    int32_t sidebar_collapse_snap;  /* 96px (< 96px snaps to collapsed) */
    int32_t sidebar_collapsed_w;    /* 72px */

    int32_t settings_sb_default_w;  /* 184px */
    int32_t settings_sb_min_w;      /* 156px */
    int32_t settings_sb_max_w;      /* 260px */

    int32_t resizer_hit_w;          /* 6px (ew-resize) */
    int32_t window_default_w;       /* 900px */
    int32_t window_default_h;       /* 600px */
    int32_t window_min_w;           /* 780px */
    int32_t window_min_h;           /* 548px */
    int32_t content_max_w;          /* 820px */

    /* Icon & Indicator geometry */
    int32_t icon_nav_px;            /* 18px */
    int32_t icon_collapsed_theme;   /* 17px (17-18px, offsetX == 0) */
    int32_t status_dot_px;          /* 6px */
    int32_t progress_bar_h;         /* 2px */
    int32_t toast_height;           /* 44px */
    int32_t palette_width;          /* 600px */
    int32_t drawer_default_w;       /* 420px */
    int32_t modal_confirm_w;        /* 440px */
    int32_t modal_form_w;           /* 520px */
    int32_t perm_refresh_btn_w;     /* 78px */
    int32_t perm_refresh_btn_h;     /* 28px */

    /* StatusNotifierItem monochrome tray icon sizes */
    int32_t tray_icon_1x_px;        /* 22px */
    int32_t tray_icon_2x_px;        /* 44px */

    /* Typography scale (<= 6 sizes, min >= 11px) */
    double font_micro;              /* 11.0px */
    double font_btn_xs;             /* 11.5px */
    double font_caption;            /* 12.0px */
    double font_btn_md;             /* 12.5px */
    double font_nav;                /* 13.0px */
    double font_body;               /* 14.0px */
    double font_section;            /* 16.0px */
    double font_page_title;         /* 20.0px */

    /* Motion durations (ms) & CSS easing */
    int32_t motion_press_ms;        /* 80ms */
    int32_t motion_hover_ms;        /* 150ms */
    int32_t motion_overlay_in_ms;   /* 200ms */
    int32_t motion_overlay_out_ms;  /* 150ms */
    int32_t motion_drawer_in_ms;    /* 240ms */
    const char *motion_ease_out;    /* cubic-bezier(0.2, 0.8, 0.2, 1) */
    const char *motion_ease_in;     /* cubic-bezier(0.4, 0, 1, 1) */
    const char *font_family_sans;   /* Native Linux sans stack */
    const char *font_family_mono;   /* Native Linux mono stack */
} LuxMetricsTokens;

typedef struct LuxTokenSet {
    LuxResolvedTheme theme;
    int32_t scale_factor;           /* 1 or 2+ */
    double active_bw;               /* 1.0 @1x, 0.5 @2x+ */
    const LuxPaletteTokens *palette;
    const LuxMetricsTokens *metrics;
} LuxTokenSet;

/* Single-source token accessors (zero hardcoded magic numbers anywhere else) */
const LuxPaletteTokens *lux_tokens_palette(LuxResolvedTheme theme);
const LuxMetricsTokens *lux_tokens_metrics(void);
LuxTokenSet lux_tokens_resolve(LuxThemePreference pref,
                               bool system_is_dark,
                               int32_t scale_factor);

#ifdef __cplusplus
}
#endif

#endif /* LUX_TOKENS_GTK_H */
