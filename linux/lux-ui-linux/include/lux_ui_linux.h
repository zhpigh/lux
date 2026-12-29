/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_ui_linux.h — Clean C11 ABI v2.0 for the Linux GTK4 UI Framework.
 * Consumes single-source generated tokens, 251 SVG icons, and 30-locale i18n.
 */

#ifndef LUX_UI_LINUX_H
#define LUX_UI_LINUX_H

#include "lux_tokens_gtk.h"
#include "lux_gtk_svg.h"

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define LUX_LINUX_ABI_VERSION 2u

typedef enum LuxStatus {
    LUX_OK                  = 0,
    LUX_ERR_INVALID_ARG     = -1,
    LUX_ERR_BUFFER_TOO_SM   = -2,
    LUX_ERR_ALREADY_RUNNING = -3,
    LUX_ERR_IO              = -4,
    LUX_ERR_NOT_FOUND       = -5,
    LUX_ERR_NO_GTK4         = -6
} LuxStatus;

/* =========================================================================
 * 1. Dynamic GTK4 Theme & CSS Provider Engine (src/lux_gtk_theme.c)
 * ========================================================================= */

size_t lux_linux_theme_generate_css(const LuxThemeEnv *theme,
                                    bool is_rtl,
                                    char *out_buf,
                                    size_t out_cap);

LuxStatus lux_linux_theme_apply_gtk(void *gdk_display,
                                    const LuxThemeEnv *theme,
                                    bool is_rtl);

/* =========================================================================
 * 2. Shell, Sidebars, .sb-foot, flock Single-Instance & SNI Tray
 * ========================================================================= */

typedef struct LuxSbFootState {
    bool has_feedback_btn;
    bool has_settings_btn;
    bool has_expanded_theme_seg;
    bool has_collapsed_theme_btn;
    bool expanded_theme_visible;
    bool collapsed_theme_visible;
    float collapsed_theme_icon_px;
    int32_t collapsed_theme_offset_x;
    LuxThemeMode active_theme;
} LuxSbFootState;

typedef struct LuxShellState {
    int32_t main_sidebar_w;
    int32_t main_expanded_w;
    bool main_collapsed;
    int32_t settings_sidebar_w;
    bool rtl;
    bool resizer_dragging;
    const char *resizer_cursor;
    int32_t resizer_hit_w;
    LuxThemeMode theme_mode;
    LuxSbFootState sb_foot;
} LuxShellState;

typedef struct LuxShellCallbacks {
    void (*on_feedback)(void *user_data);
    void (*on_settings)(void *user_data);
    void (*on_theme_change)(LuxThemeMode mode, void *user_data);
    void (*on_sidebar_resize)(int32_t width, bool collapsed, void *user_data);
    void *user_data;
} LuxShellCallbacks;

void lux_linux_shell_init(LuxShellState *shell, bool rtl);
void lux_linux_shell_set_collapsed(LuxShellState *shell, bool collapsed);
void lux_linux_shell_drag_main(LuxShellState *shell, int32_t delta_x);
void lux_linux_shell_double_click_main(LuxShellState *shell);
void lux_linux_shell_drag_settings(LuxShellState *shell, int32_t delta_x);
void lux_linux_shell_double_click_settings(LuxShellState *shell);
void lux_linux_shell_cycle_theme(LuxShellState *shell);
LuxSbFootState lux_linux_shell_get_sb_foot(const LuxShellState *shell);

typedef struct LuxSingleInstance {
    int lock_fd;
    int sock_fd;
    char lock_path[256];
    char sock_path[256];
    bool is_primary;
} LuxSingleInstance;

LuxStatus lux_linux_single_instance_acquire(LuxSingleInstance *inst,
                                            const char *app_id,
                                            const char *runtime_dir);
LuxStatus lux_linux_single_instance_notify(const char *app_id,
                                           const char *runtime_dir,
                                           const char *payload);
int32_t lux_linux_single_instance_poll_wakeup(LuxSingleInstance *inst,
                                              char *out_payload,
                                              size_t out_cap);
void lux_linux_single_instance_release(LuxSingleInstance *inst);

typedef struct LuxTraySpec {
    const char *app_id;
    const char *dbus_service;
    const char *dbus_object_path;
    const char *category;
    const char *status;
    const char *title;
    int32_t icon_size_1x;
    int32_t icon_size_2x;
    int32_t popover_width;
    bool monochrome;
} LuxTraySpec;

LuxStatus lux_linux_tray_init(LuxTraySpec *spec,
                              const char *app_id,
                              const char *title);
size_t lux_linux_tray_render_mono_argb(int32_t scale_factor,
                                       bool dark_panel,
                                       uint8_t *out_argb,
                                       size_t out_cap);

void *lux_gtk_caption_bar_new(const LuxEnv *env);

void *lux_linux_shell_create_gtk(LuxShellState *shell,
                                 const LuxEnv *env,
                                 const char *brand_icon_key,
                                 const char *brand_title,
                                 void *sidebar_content,
                                 void *main_content,
                                 const LuxShellCallbacks *cbs);

void *lux_linux_tray_popover_create_gtk(const LuxEnv *env,
                                        const char *brand_icon_key,
                                        const char *title,
                                        bool service_active);

/* =========================================================================
 * 3. All 22+ Adaptive Shared Components
 *    (src/lux_gtk_components.c + src/lux_gtk_widgets_extra.c)
 * ========================================================================= */

typedef enum LuxWidgetKind {
    LUX_WIDGET_BUTTON            = 0,
    LUX_WIDGET_SEGMENTED_CONTROL = 1,
    LUX_WIDGET_SWITCH            = 2,
    LUX_WIDGET_CARD              = 3,
    LUX_WIDGET_LIST_CARD         = 4,
    LUX_WIDGET_TEXT_INPUT        = 5,
    LUX_WIDGET_POP_MENU          = 6,
    LUX_WIDGET_MODAL             = 7,
    LUX_WIDGET_SIDE_DRAWER       = 8,
    LUX_WIDGET_STATUS_DOT        = 9,
    LUX_WIDGET_PROGRESS_BAR      = 10,
    LUX_WIDGET_TOAST             = 11,
    LUX_WIDGET_COMMAND_PALETTE   = 12,
    LUX_WIDGET_NAV_ITEM          = 13,
    LUX_WIDGET_RESIZER           = 14,
    LUX_WIDGET_BADGE             = 15,
    LUX_WIDGET_KEYCAP            = 16,
    LUX_WIDGET_QUOTA_RING        = 17,
    LUX_WIDGET_SLIDER            = 18,
    LUX_WIDGET_TABLE             = 19,
    LUX_WIDGET_FILTER_BAR        = 20,
    LUX_WIDGET_AVATAR            = 21,
    LUX_WIDGET_QR_CODE           = 22,
    LUX_WIDGET_MARKDOWN_VIEW     = 23,
    LUX_WIDGET_COUNT             = 24
} LuxWidgetKind;

typedef enum LuxButtonVariant {
    LUX_BTN_PRIMARY     = 0,
    LUX_BTN_SECONDARY   = 1,
    LUX_BTN_GHOST       = 2,
    LUX_BTN_DESTRUCTIVE = 3
} LuxButtonVariant;

typedef enum LuxControlSize {
    LUX_SIZE_XS = 0,
    LUX_SIZE_SM = 1,
    LUX_SIZE_MD = 2
} LuxControlSize;

typedef struct LuxWidgetSpec {
    LuxWidgetKind id;
    const char *name;
    const char *css_class;
    const char *a11y_role;
    float default_height_px;
    float radius_px;
    bool opaque_surface;
    bool zero_parent_opacity_loss;
} LuxWidgetSpec;

typedef struct LuxMenuItem {
    const char *id;
    const char *label;
    const char *icon_key;
    bool selected;
} LuxMenuItem;

typedef void (*LuxIndexCallback)(int32_t index, void *user_data);
typedef void (*LuxBoolCallback)(bool value, void *user_data);
typedef void (*LuxVoidCallback)(void *user_data);
typedef void (*LuxDragCallback)(int32_t delta_x, void *user_data);

const LuxWidgetSpec *lux_linux_widget_spec(LuxWidgetKind kind);
float lux_linux_button_height(LuxControlSize size);

/* Core Interactive GTK4 Widget Constructors */
void *lux_gtk_button_new(const LuxEnv *env, const char *label, const char *icon_key,
                         LuxButtonVariant variant, LuxControlSize size,
                         LuxVoidCallback on_click, void *user_data);
void *lux_gtk_segmented_new(const LuxEnv *env, const char *const *labels,
                            const char *const *icon_keys, size_t count,
                            int32_t active_index, LuxIndexCallback on_select, void *user_data);
void *lux_gtk_switch_new(const LuxEnv *env, bool active, LuxSwitchTone tone,
                         bool compact, LuxBoolCallback on_toggle, void *user_data);
void *lux_gtk_card_new(const LuxEnv *env, bool secondary);
void *lux_gtk_list_card_new(const LuxEnv *env);
void *lux_gtk_text_input_new(const LuxEnv *env, const char *placeholder,
                             const char *initial_text, bool clearable, bool secret);
void *lux_gtk_pop_menu_new(const LuxEnv *env, void *parent_btn,
                           const LuxMenuItem *items, size_t count,
                           LuxIndexCallback on_select, void *user_data);
void *lux_gtk_modal_new(const LuxEnv *env, const char *title, const char *body_text,
                        const char *confirm_label, const char *cancel_label,
                        LuxVoidCallback on_confirm, LuxVoidCallback on_cancel, void *user_data);
void *lux_gtk_side_drawer_new(const LuxEnv *env, const char *title, void *body_widget,
                              LuxVoidCallback on_close, void *user_data);
void *lux_gtk_status_dot_new(const LuxEnv *env, LuxSemanticTone tone, float diameter_px);
void *lux_gtk_toast_new(const LuxEnv *env, LuxSemanticTone tone, const char *message,
                        const char *action_label, int32_t timeout_ms,
                        LuxVoidCallback on_action, void *user_data);
void *lux_gtk_command_palette_new(const LuxEnv *env, const LuxMenuItem *commands,
                                  size_t count, LuxIndexCallback on_run, void *user_data);
void *lux_gtk_nav_item_new(const LuxEnv *env, const char *icon_key, const char *label,
                           bool active, bool collapsed, LuxVoidCallback on_click, void *user_data);
void *lux_gtk_resizer_new(const LuxEnv *env, LuxDragCallback on_drag,
                          LuxVoidCallback on_double_click, void *user_data);

/* 8 High-Frequency Shared Widgets (src/lux_gtk_widgets_extra.c) */
void *lux_gtk_badge_new(const LuxEnv *env, const char *text, LuxSemanticTone tone);
void *lux_gtk_keycap_new(const LuxEnv *env, const char *shortcut_text);
void *lux_gtk_progress_bar_new(const LuxEnv *env, float fraction, LuxSemanticTone tone);
void *lux_gtk_quota_ring_new(const LuxEnv *env, float fraction, float diameter_px,
                             LuxSemanticTone tone, const char *center_label);
void *lux_gtk_thinking_slider_new(const LuxEnv *env, int32_t level_0_to_3,
                                  LuxIndexCallback on_change, void *user_data);
void *lux_gtk_table_new(const LuxEnv *env, const char *const *headers, size_t cols,
                        const char *const *cells, size_t rows);
void *lux_gtk_filter_bar_new(const LuxEnv *env, const char *const *labels, size_t count,
                             int32_t active_index, LuxIndexCallback on_select, void *user_data);
void *lux_gtk_avatar_new(const LuxEnv *env, const char *initials, float diameter_px,
                         const char *channel_icon_key);
void *lux_gtk_qr_code_new(const LuxEnv *env, const char *payload, int32_t size_px);
void *lux_gtk_markdown_view_new(const LuxEnv *env, const char *markdown_text);

/* =========================================================================
 * 4. 7 Universal Settings Pages (src/lux_gtk_settings.c + _pages.c)
 * ========================================================================= */

typedef enum LuxSettingsPageId {
    LUX_SETTINGS_GENERAL            = 0,
    LUX_SETTINGS_AI_MODELS          = 1,
    LUX_SETTINGS_MCP_CLI            = 2,
    LUX_SETTINGS_SYSTEM_PERMISSIONS = 3,
    LUX_SETTINGS_ACTION_LOG         = 4,
    LUX_SETTINGS_ADVANCED           = 5,
    LUX_SETTINGS_ABOUT              = 6,
    LUX_SETTINGS_PAGE_COUNT         = 7
} LuxSettingsPageId;

typedef enum LuxMcpPermissionLevel {
    LUX_PERM_DENY_ALL     = 0,
    LUX_PERM_READ_ONLY    = 1,
    LUX_PERM_ASK_APPROVAL = 2,
    LUX_PERM_FULL_ACCESS  = 3
} LuxMcpPermissionLevel;

typedef struct LuxSettingsPageSpec {
    LuxSettingsPageId id;
    const char *slug;
    const char *icon_key;
    const char *title_i18n_key;
    const char *subtitle_i18n_key;
    bool sticky_header;
    bool preserve_scroll;
    bool forbid_sb_foot_duplicate;
} LuxSettingsPageSpec;

typedef struct LuxSettingsCallbacks {
    void (*on_back)(void *user_data);
    void (*on_page_select)(LuxSettingsPageId page, void *user_data);
    void (*on_theme_change)(LuxThemeMode mode, void *user_data);
    void (*on_locale_change)(const char *locale_code, void *user_data);
    void *user_data;
} LuxSettingsCallbacks;

size_t lux_linux_settings_page_count(void);
const LuxSettingsPageSpec *lux_linux_settings_page_get(LuxSettingsPageId id);
const char *lux_linux_mcp_perm_key(LuxMcpPermissionLevel level);
const char *lux_linux_mcp_perm_i18n_key(LuxMcpPermissionLevel level);

void *lux_linux_settings_build_gtk(LuxSettingsPageId id,
                                   const LuxEnv *env,
                                   const LuxSettingsCallbacks *cbs);
void *lux_linux_settings_split_create_gtk(LuxShellState *shell,
                                          const LuxEnv *env,
                                          LuxSettingsPageId active_page,
                                          const LuxSettingsCallbacks *cbs);

/* Internal helper shared between settings split & pages 4..7 */
void *lux_settings_build_pages_ext_gtk(LuxSettingsPageId id,
                                       const LuxEnv *env,
                                       const LuxSettingsCallbacks *cbs);

/* =========================================================================
 * 5. 7 App-Specific Native Slots (src/lux_gtk_slots.c)
 * ========================================================================= */

typedef enum LuxAppId {
    LUX_APP_ORI   = 0,
    LUX_APP_EMO   = 1,
    LUX_APP_FLX   = 2,
    LUX_APP_MGO   = 3,
    LUX_APP_SEN   = 4,
    LUX_APP_JVS   = 5,
    LUX_APP_NEO   = 6,
    LUX_APP_COUNT = 7
} LuxAppId;

typedef enum LuxSlotBackend {
    LUX_SLOT_IBUS_OVERLAY  = 0,
    LUX_SLOT_LIST_OVERLAY  = 1,
    LUX_SLOT_GLAREA        = 2,
    LUX_SLOT_GLAREA_HUD    = 3,
    LUX_SLOT_WEBKITGTK     = 4,
    LUX_SLOT_ORB_OVERLAY   = 5,
    LUX_SLOT_GRAPH_OVERLAY = 6
} LuxSlotBackend;

typedef struct LuxNativeSlotSpec {
    LuxAppId app;
    const char *app_name;
    const char *slot_id;
    const char *gtk_widget_type;
    LuxSlotBackend backend;
    bool uses_webkitgtk;
    bool uses_glarea;
    bool uses_ibus;
    bool uses_overlay;
    bool opaque_canvas_required;
} LuxNativeSlotSpec;

const LuxNativeSlotSpec *lux_linux_slot_spec_get(LuxAppId app);
void *lux_linux_slot_mount_gtk(LuxAppId app, const LuxEnv *env);

#ifdef __cplusplus
}
#endif

#endif /* LUX_UI_LINUX_H */
