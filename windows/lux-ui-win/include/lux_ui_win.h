#ifndef LUX_UI_WIN_H
#define LUX_UI_WIN_H

/* Clean-room MIT / Apache-2.0 — C ABI for Lux UI Windows 11 Native C++20 Core.
 * Designed for direct FFI consumption by all 7 pure-Rust sovereign engines:
 * ori, emo, flx, mgo, sen, jvs, neo.
 */

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef enum LuxBrand {
    LUX_BRAND_ORI = 0,
    LUX_BRAND_EMO = 1,
    LUX_BRAND_FLX = 2,
    LUX_BRAND_MGO = 3,
    LUX_BRAND_MGO_MIRROR = 4,
    LUX_BRAND_SEN = 5,
    LUX_BRAND_JVS = 6,
    LUX_BRAND_NEO = 7
} LuxBrand;

typedef enum LuxThemeMode {
    LUX_THEME_SYSTEM = 0,
    LUX_THEME_LIGHT = 1,
    LUX_THEME_DARK = 2
} LuxThemeMode;

typedef enum LuxResolvedTheme {
    LUX_RESOLVED_DARK = 0,
    LUX_RESOLVED_LIGHT = 1
} LuxResolvedTheme;

typedef enum LuxDirection {
    LUX_DIR_LTR = 0,
    LUX_DIR_RTL = 1
} LuxDirection;

typedef enum LuxCursorKind {
    LUX_CURSOR_ARROW = 0,
    LUX_CURSOR_POINTER = 1,
    LUX_CURSOR_IBEAM = 2,
    LUX_CURSOR_EW_RESIZE = 3,
    LUX_CURSOR_NOT_ALLOWED = 4
} LuxCursorKind;

typedef enum LuxOrbState {
    LUX_ORB_IDLE = 0,
    LUX_ORB_WAKE = 1,
    LUX_ORB_LISTENING = 2,
    LUX_ORB_WORKING = 3,
    LUX_ORB_REPLYING = 4,
    LUX_ORB_NEEDS_APPROVAL = 5
} LuxOrbState;

typedef struct LuxColorRgba {
    uint8_t r;
    uint8_t g;
    uint8_t b;
    uint8_t a;
} LuxColorRgba;

typedef struct LuxRect {
    float x;
    float y;
    float width;
    float height;
} LuxRect;

#ifdef _WIN32
struct ID2D1RenderTarget;
struct ID2D1Brush;
bool lux_win_draw_svg_icon(struct ID2D1RenderTarget* target, struct ID2D1Brush* brush, const char* path,
                           LuxRect view, LuxRect destination, float stroke_width, bool even_odd);
#endif

typedef struct LuxPaletteC {
    LuxResolvedTheme theme;
    LuxColorRgba bg_canvas;
    LuxColorRgba bg_sidebar_fallback;
    LuxColorRgba bg_card;
    LuxColorRgba bg_card_2;
    LuxColorRgba bg_track;
    LuxColorRgba bg_elevated;
    LuxColorRgba seg_thumb;
    LuxColorRgba seg_outer_border;
    LuxColorRgba text_primary;
    LuxColorRgba text_secondary;
    LuxColorRgba text_muted;
    LuxColorRgba border;
    LuxColorRgba border_strong;
    LuxColorRgba switch_off;
    LuxColorRgba switch_knob_off;
    LuxColorRgba pill_active;
    LuxColorRgba pill_active_text;
    LuxColorRgba status_green;
    LuxColorRgba status_blue;
    LuxColorRgba status_yellow;
    LuxColorRgba status_red;
} LuxPaletteC;

typedef struct LuxShellMetricsC {
    LuxRect sidebar_rect;
    LuxRect resizer_rect;
    LuxRect separator_line_rect;
    LuxRect canvas_rect;
    LuxRect caption_minimize_rect;
    LuxRect caption_maximize_rect;
    LuxRect caption_close_rect;
    LuxRect collapsed_theme_btn_rect;
    float collapsed_theme_offset_x;
    bool sidebar_collapsed;
    bool settings_mode;
    bool has_footer_controls;
    LuxCursorKind resizer_cursor;
} LuxShellMetricsC;

typedef struct LuxSpiritPoseC {
    float primary_rot_deg;
    float primary_tx;
    float primary_ty;
    float primary_scale;
    float secondary_rot_deg;
    float secondary_tx;
    float secondary_ty;
    float secondary_scale;
    bool is_static_rest;
} LuxSpiritPoseC;

typedef struct LuxLayoutHandle LuxLayoutHandle;
typedef struct LuxSpringHandle LuxSpringHandle;
typedef struct LuxOrbHandle LuxOrbHandle;
typedef struct LuxSingleInstanceHandle LuxSingleInstanceHandle;
typedef struct LuxWindowHandle LuxWindowHandle;

/* --- Token & Theme ABI --- */
LuxResolvedTheme lux_resolve_theme(LuxThemeMode mode, bool system_is_dark);
LuxThemeMode lux_cycle_theme_mode(LuxThemeMode mode);
LuxPaletteC lux_palette_for_theme(LuxResolvedTheme theme);
float lux_hairline_px(float dpi_scale);

/* --- Layout Engine ABI --- */
LuxLayoutHandle* lux_layout_create(LuxBrand brand, LuxDirection direction);
void lux_layout_destroy(LuxLayoutHandle* handle);
void lux_layout_set_settings_mode(LuxLayoutHandle* handle, bool settings_mode);
void lux_layout_set_direction(LuxLayoutHandle* handle, LuxDirection direction);
void lux_layout_toggle_collapse(LuxLayoutHandle* handle);
void lux_layout_begin_drag(LuxLayoutHandle* handle, float pointer_x);
void lux_layout_update_drag(LuxLayoutHandle* handle, float pointer_x, float viewport_width);
void lux_layout_end_drag(LuxLayoutHandle* handle);
void lux_layout_double_click_resizer(LuxLayoutHandle* handle);
LuxShellMetricsC lux_layout_compute(
    const LuxLayoutHandle* handle,
    float viewport_width,
    float viewport_height,
    float dpi_scale);

/* --- Motion & Physics ABI --- */
LuxSpringHandle* lux_spring_create(float initial_value);
void lux_spring_destroy(LuxSpringHandle* handle);
void lux_spring_set_target(LuxSpringHandle* handle, float target);
float lux_spring_step(LuxSpringHandle* handle, float dt_sec, bool reduced_motion);
bool lux_spring_is_settled(const LuxSpringHandle* handle);

LuxSpiritPoseC lux_spirit_eval_at_ms(LuxBrand brand, uint32_t elapsed_ms, bool reduced_motion);
uint32_t lux_spirit_duration_ms(LuxBrand brand);

LuxOrbHandle* lux_orb_create(void);
void lux_orb_destroy(LuxOrbHandle* handle);
void lux_orb_transition(LuxOrbHandle* handle, LuxOrbState next_state);
void lux_orb_step(LuxOrbHandle* handle, uint32_t dt_ms, bool reduced_motion);
LuxOrbState lux_orb_current_state(const LuxOrbHandle* handle);
bool lux_orb_needs_frame(const LuxOrbHandle* handle);

/* --- Single-Instance Protocol ABI --- */
size_t lux_single_instance_mutex_name(LuxBrand brand, char* out_buf, size_t out_cap);
LuxSingleInstanceHandle* lux_single_instance_acquire(LuxBrand brand, bool* out_already_running);
void lux_single_instance_release(LuxSingleInstanceHandle* handle);

/* --- Win32 Native Window Shell ABI (no-op stub on non-Windows) --- */
typedef struct LuxWindowConfigC {
    LuxBrand brand;
    LuxThemeMode theme_mode;
    LuxDirection direction;
    const char* title_utf8;
    int32_t width;
    int32_t height;
    bool enable_mica;
    bool enable_tray;
} LuxWindowConfigC;

LuxWindowHandle* lux_window_create(const LuxWindowConfigC* config);
void lux_window_set_theme(LuxWindowHandle* handle, LuxThemeMode mode);
void lux_window_trigger_spirit_click(LuxWindowHandle* handle);
int32_t lux_window_run_loop(LuxWindowHandle* handle);
void lux_window_destroy(LuxWindowHandle* handle);

#ifdef __cplusplus
}
#endif

#endif /* LUX_UI_WIN_H */
