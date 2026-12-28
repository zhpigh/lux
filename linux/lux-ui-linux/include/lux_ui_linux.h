/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_ui_linux.h — Clean C11 ABI for the Linux GTK4 UI Framework.
 * Designed for direct FFI binding from pure Rust business cores
 * without exposing GTK4 headers in the public ABI surface.
 */

#ifndef LUX_UI_LINUX_H
#define LUX_UI_LINUX_H

#include "lux_tokens_gtk.h"
#include <stddef.h>
#include <stdint.h>
#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

#define LUX_LINUX_ABI_VERSION 1u

/* =========================================================================
 * Status Codes
 * ========================================================================= */

typedef enum LuxStatus {
    LUX_OK                 = 0,
    LUX_ERR_INVALID_ARG    = -1,
    LUX_ERR_BUFFER_TOO_SM  = -2,
    LUX_ERR_ALREADY_RUNNING = -3,
    LUX_ERR_IO             = -4,
    LUX_ERR_NOT_FOUND      = -5,
    LUX_ERR_NO_GTK4        = -6
} LuxStatus;

/* =========================================================================
 * 1. Dynamic GTK4 Theme & CSS Provider Engine (src/lux_gtk_theme.c)
 * ========================================================================= */

/**
 * Generates the complete GTK4 CSS stylesheet strictly from LuxTokenSet.
 * Returns required byte length (excluding NUL); writes NUL-terminated CSS
 * if out_buf != NULL and out_cap is large enough.
 */
size_t lux_linux_theme_generate_css(const LuxTokenSet *tokens,
                                    char *out_buf,
                                    size_t out_cap);

/**
 * Applies generated Lux CSS to a GTK4 GdkDisplay (opaque void* in C ABI).
 * Returns LUX_ERR_NO_GTK4 when compiled without LUX_HAS_GTK4.
 */
LuxStatus lux_linux_theme_apply_gtk(void *gdk_display,
                                    const LuxTokenSet *tokens);

/* =========================================================================
 * 2. Shell, GtkPaned Sidebars, .sb-foot, flock Single-Instance & SNI Tray
 *    (src/lux_gtk_shell.c)
 * ========================================================================= */

typedef struct LuxSbFootState {
    bool has_feedback_btn;           /* Order 1: Feedback */
    bool has_settings_btn;           /* Order 2: Settings */
    bool has_expanded_theme_seg;     /* Always mounted in DOM/widget tree */
    bool has_collapsed_theme_btn;    /* Always mounted in DOM/widget tree */
    bool expanded_theme_visible;     /* Visible iff !collapsed */
    bool collapsed_theme_visible;    /* Visible iff collapsed */
    int32_t collapsed_theme_icon_px; /* 17px (SSOT 17-18px) */
    int32_t collapsed_theme_offset_x;/* Strictly 0px centered */
    LuxThemePreference active_theme;
} LuxSbFootState;

typedef struct LuxShellState {
    int32_t main_sidebar_w;          /* 156px expanded | 72px collapsed */
    int32_t main_expanded_w;         /* Last expanded width for restore */
    bool main_collapsed;
    int32_t settings_sidebar_w;      /* 184px default, [156..260] */
    bool rtl;
    bool resizer_dragging;
    const char *resizer_cursor;      /* Always "ew-resize" */
    int32_t resizer_hit_w;           /* 6px */
    LuxThemePreference theme_pref;
    LuxSbFootState sb_foot;
} LuxShellState;

void lux_linux_shell_init(LuxShellState *shell, bool rtl);
void lux_linux_shell_set_collapsed(LuxShellState *shell, bool collapsed);
void lux_linux_shell_drag_main(LuxShellState *shell, int32_t delta_x);
void lux_linux_shell_double_click_main(LuxShellState *shell);
void lux_linux_shell_drag_settings(LuxShellState *shell, int32_t delta_x);
void lux_linux_shell_double_click_settings(LuxShellState *shell);
void lux_linux_shell_cycle_theme(LuxShellState *shell);
LuxSbFootState lux_linux_shell_get_sb_foot(const LuxShellState *shell);

/* Strict flock single-instance lock + Unix domain socket wakeup */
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

/* StatusNotifierItem (SNI) D-Bus tray + 22px/44px monochrome icon */
typedef struct LuxTraySpec {
    const char *app_id;
    const char *dbus_service;        /* org.kde.StatusNotifierItem-<pid>-1 */
    const char *dbus_object_path;    /* /StatusNotifierItem */
    const char *category;            /* ApplicationStatus */
    const char *status;              /* Active */
    const char *title;
    int32_t icon_size_1x;            /* 22px */
    int32_t icon_size_2x;            /* 44px */
    bool monochrome;                 /* Strictly true */
} LuxTraySpec;

LuxStatus lux_linux_tray_init(LuxTraySpec *spec,
                              const char *app_id,
                              const char *title);
/**
 * Rasterizes a clean monochrome ARGB32 network-byte-order SNI IconPixmap
 * at 22x22 (@1x) or 44x44 (@2x). Returns bytes written (size*size*4).
 */
size_t lux_linux_tray_render_mono_argb(int32_t scale_factor,
                                       bool dark_panel,
                                       uint8_t *out_argb,
                                       size_t out_cap);

/* GTK4 Shell constructor (returns opaque GtkWidget* when LUX_HAS_GTK4) */
void *lux_linux_shell_create_gtk(LuxShellState *shell,
                                 const LuxTokenSet *tokens,
                                 void *sidebar_content,
                                 void *main_content);

/* =========================================================================
 * 3. 14 Base Components (src/lux_gtk_components.c)
 * ========================================================================= */

typedef enum LuxComponentId {
    LUX_COMP_BUTTON = 0,
    LUX_COMP_SEGMENTED_CONTROL = 1,
    LUX_COMP_SWITCH = 2,
    LUX_COMP_CARD = 3,
    LUX_COMP_LIST_CARD = 4,
    LUX_COMP_TEXT_INPUT = 5,
    LUX_COMP_POPOVER_MENU = 6,
    LUX_COMP_MODAL_DIALOG = 7,
    LUX_COMP_SIDE_DRAWER = 8,
    LUX_COMP_STATUS_DOT = 9,
    LUX_COMP_PROGRESS_BAR = 10,
    LUX_COMP_TOAST = 11,
    LUX_COMP_COMMAND_PALETTE = 12,
    LUX_COMP_NAV_ITEM = 13,
    LUX_COMP_COUNT = 14
} LuxComponentId;

typedef enum LuxButtonVariant {
    LUX_BTN_PRIMARY     = 0,
    LUX_BTN_SECONDARY   = 1,
    LUX_BTN_GHOST       = 2,
    LUX_BTN_DESTRUCTIVE = 3
} LuxButtonVariant;

typedef enum LuxControlSize {
    LUX_SIZE_XS = 0, /* 24px */
    LUX_SIZE_SM = 1, /* 28px */
    LUX_SIZE_MD = 2  /* 32px */
} LuxControlSize;

typedef struct LuxComponentSpec {
    LuxComponentId id;
    const char *name;
    const char *css_class;
    const char *a11y_role;
    int32_t default_height_px;
    int32_t radius_px;
    bool opaque_surface;
    bool requires_zero_parent_opacity_loss;
} LuxComponentSpec;

const LuxComponentSpec *lux_linux_component_spec(LuxComponentId id,
                                                 const LuxMetricsTokens *m);
int32_t lux_linux_button_height(LuxControlSize size, const LuxMetricsTokens *m);
void *lux_linux_component_create_gtk(LuxComponentId id,
                                     const char *label,
                                     LuxControlSize size,
                                     const LuxTokenSet *tokens);

/* =========================================================================
 * 4. 7 Universal Settings Pages (src/lux_gtk_settings.c)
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
    LUX_PERM_ASK_APPROVAL = 2, /* Default recommended */
    LUX_PERM_FULL_ACCESS  = 3
} LuxMcpPermissionLevel;

typedef struct LuxSettingsField {
    const char *key;
    const char *label;
    const char *control_kind; /* switch | seg | dropdown | radio4 | action | log */
    const char *default_value;
} LuxSettingsField;

typedef struct LuxSettingsPageSpec {
    LuxSettingsPageId id;
    const char *slug;
    const char *title;
    const char *subtitle;
    bool sticky_header;
    bool preserve_scroll;
    bool forbid_sb_foot_duplicate;
    size_t field_count;
    const LuxSettingsField *fields;
} LuxSettingsPageSpec;

size_t lux_linux_settings_page_count(void);
const LuxSettingsPageSpec *lux_linux_settings_page_get(LuxSettingsPageId id);
const char *lux_linux_mcp_perm_key(LuxMcpPermissionLevel level);
void *lux_linux_settings_build_gtk(LuxSettingsPageId id,
                                   const LuxTokenSet *tokens);

/* =========================================================================
 * 5. 7 App-Specific Native Slots (src/lux_gtk_slots.c)
 * ========================================================================= */

typedef enum LuxAppId {
    LUX_APP_ORI = 0,
    LUX_APP_EMO = 1,
    LUX_APP_FLX = 2,
    LUX_APP_MGO = 3,
    LUX_APP_SEN = 4,
    LUX_APP_JVS = 5,
    LUX_APP_NEO = 6,
    LUX_APP_COUNT = 7
} LuxAppId;

typedef enum LuxSlotBackend {
    LUX_SLOT_IBUS_OVERLAY = 0, /* ori: IBus IME + cursor-adjacent overlay */
    LUX_SLOT_LIST_OVERLAY = 1, /* emo: omnichannel stream + takeover overlay */
    LUX_SLOT_GLAREA       = 2, /* flx: GPU topology & throughput canvas */
    LUX_SLOT_GLAREA_HUD   = 3, /* mgo: remote screen GLArea + input overlay */
    LUX_SLOT_WEBKITGTK    = 4, /* sen: WebKitGTK 6.0 native browser slot */
    LUX_SLOT_ORB_OVERLAY  = 5, /* jvs: motion orb GLArea + drop composer */
    LUX_SLOT_GRAPH_OVERLAY = 6 /* neo: node canvas GLArea + inspector overlay */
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
void *lux_linux_slot_mount_gtk(LuxAppId app, const LuxTokenSet *tokens);

#ifdef __cplusplus
}
#endif

#endif /* LUX_UI_LINUX_H */
