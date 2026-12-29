/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_tokens_gtk.h — Four-Dimensional Environment Contract (LuxThemeEnv,
 * LuxLocaleEnv, LuxDeviceEnv, LuxEnv) consuming single-source generated headers
 * from tokens/generated/linux/{lux_tokens.h, lux_icon_tokens.h, lux_strings.h}.
 */

#ifndef LUX_TOKENS_GTK_H
#define LUX_TOKENS_GTK_H

#include "lux_tokens.h"
#include "lux_strings.h"

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* =========================================================================
 * 1. Four-Dimensional Environment Axes
 * ========================================================================= */

typedef enum LuxThemeMode {
    LUX_THEME_MODE_SYSTEM = 0,
    LUX_THEME_MODE_LIGHT  = 1,
    LUX_THEME_MODE_DARK   = 2
} LuxThemeMode;

typedef enum LuxContrastMode {
    LUX_CONTRAST_STANDARD = 0,
    LUX_CONTRAST_HIGH     = 1
} LuxContrastMode;

typedef enum LuxSurfaceProfile {
    LUX_SURFACE_STANDARD         = 0,
    LUX_SURFACE_OLED_BLACK       = 1,
    LUX_SURFACE_LIVING_ROOM_DARK = 2
} LuxSurfaceProfile;

typedef enum LuxSemanticTone {
    LUX_TONE_NEUTRAL = 0,
    LUX_TONE_SUCCESS = 1,
    LUX_TONE_INFO    = 2,
    LUX_TONE_WARNING = 3,
    LUX_TONE_DANGER  = 4
} LuxSemanticTone;

typedef struct LuxThemeEnv {
    LuxThemeMode mode;
    LuxTheme resolved;
    LuxContrastMode contrast;
    bool reduced_motion;
    LuxSurfaceProfile surface_profile;
    int32_t scale_factor;
    double active_bw;
    const LuxPalette *palette;
} LuxThemeEnv;

typedef struct LuxLocaleEnv {
    const char *locale_code;
    const char *bcp47_tag;
    LuxLocaleDir direction;
    bool is_rtl;
} LuxLocaleEnv;

typedef struct LuxDeviceEnv {
    LuxFormFactor form_factor;
    const LuxFormFactorSpec *spec;
    int32_t viewport_w;
    int32_t viewport_h;
    int32_t display_scale;
} LuxDeviceEnv;

typedef struct LuxEnv {
    LuxThemeEnv theme;
    LuxLocaleEnv locale;
    LuxDeviceEnv device;
} LuxEnv;

/* =========================================================================
 * 2. Environment Resolvers & Formatting Helpers
 * ========================================================================= */

LuxThemeEnv lux_theme_env_resolve(LuxThemeMode mode,
                                  bool system_is_dark,
                                  LuxContrastMode contrast,
                                  bool reduced_motion,
                                  LuxSurfaceProfile surface_profile,
                                  int32_t scale_factor);

void lux_locale_env_init(LuxLocaleEnv *env, const char *locale_code);

const char *lux_locale_env_t(const LuxLocaleEnv *env, const char *key);

size_t lux_locale_env_bidi_ltr(const char *text, char *out, size_t cap);

void lux_device_env_init(LuxDeviceEnv *env,
                         LuxFormFactor form_factor,
                         int32_t viewport_w,
                         int32_t viewport_h,
                         int32_t display_scale);

void lux_env_init(LuxEnv *env,
                  LuxThemeMode mode,
                  bool system_is_dark,
                  const char *locale_code,
                  int32_t scale_factor);

/**
 * Formats a LuxRgba token from tokens/generated/linux/lux_tokens.h into
 * a valid GTK4 CSS color literal (#RRGGBB or rgba(r, g, b, alpha)).
 */
size_t lux_rgba_to_css(LuxRgba color, char *out_buf, size_t out_cap);

/**
 * Resolves a semantic tone to its palette foreground color.
 */
LuxRgba lux_palette_tone_color(const LuxPalette *palette, LuxSemanticTone tone);

/**
 * Resolves a semantic tone to its palette soft badge background color.
 */
LuxRgba lux_palette_tone_soft(const LuxPalette *palette, LuxSemanticTone tone);

/**
 * Returns the canonical Linux sans/mono font family stacks.
 */
const char *lux_linux_font_family_sans(void);
const char *lux_linux_font_family_mono(void);

#ifdef __cplusplus
}
#endif

#endif /* LUX_TOKENS_GTK_H */
