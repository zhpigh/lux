// SPDX-License-Identifier: MIT OR Apache-2.0
#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#if defined(_WIN32) && defined(LUX_WIN_SUITE_EXPORTS)
#define LUX_WIN_API __declspec(dllexport)
#elif defined(_WIN32) && defined(LUX_WIN_SUITE_IMPORTS)
#define LUX_WIN_API __declspec(dllimport)
#else
#define LUX_WIN_API
#endif

// --- Common POD types for Rust FFI ---
typedef struct LuxColorC {
    float r;
    float g;
    float b;
    float a;
} LuxColorC;

typedef struct LuxRectC {
    float x;
    float y;
    float w;
    float h;
} LuxRectC;

typedef struct LuxD2DCmdView {
    uint8_t kind;
    float x;
    float y;
    float w;
    float h;
    float radius;
    float stroke_width;
    float start_deg;
    float sweep_deg;
    float font_size;
    bool bold;
    bool tabular_nums;
    bool dashed;
    LuxColorC color;
    const char* text;
    const char* tag;
} LuxD2DCmdView;

typedef struct LuxCmdList LuxCmdList;

LUX_WIN_API size_t lux_cmd_list_count(const LuxCmdList* list);
LUX_WIN_API bool lux_cmd_list_get(const LuxCmdList* list, size_t index, LuxD2DCmdView* out);
LUX_WIN_API void lux_cmd_list_destroy(LuxCmdList* list);

// --- Settings Pages (7 Universal Pages + Draggable Sidebar) ---
typedef enum LuxSettingsPageId {
    LUX_PAGE_GENERAL = 0,
    LUX_PAGE_AI_MODELS = 1,
    LUX_PAGE_MCP_CLI = 2,
    LUX_PAGE_PERMISSIONS = 3,
    LUX_PAGE_OPLOG = 4,
    LUX_PAGE_ADVANCED = 5,
    LUX_PAGE_ABOUT = 6
} LuxSettingsPageId;

typedef enum LuxThemeModeC {
    LUX_THEME_SYSTEM = 0,
    LUX_THEME_LIGHT = 1,
    LUX_THEME_DARK = 2
} LuxThemeModeC;

typedef enum LuxMcpTab {
    LUX_MCP_TAB_MCP = 0,
    LUX_MCP_TAB_CLI = 1,
    LUX_MCP_TAB_PERMISSIONS = 2
} LuxMcpTab;

typedef enum LuxPermissionLevel {
    LUX_PERM_DENY_ALL = 0,
    LUX_PERM_READ_ONLY = 1,
    LUX_PERM_ASK_APPROVAL = 2,
    LUX_PERM_FULL_ACCESS = 3,
    LUX_PERM_FOLLOW_GLOBAL = 4
} LuxPermissionLevel;

typedef enum LuxThinkingEffort {
    LUX_EFFORT_LOW = 0,
    LUX_EFFORT_MEDIUM = 1,
    LUX_EFFORT_HIGH = 2,
    LUX_EFFORT_MAX = 3
} LuxThinkingEffort;

typedef enum LuxOpActorFilter {
    LUX_ACTOR_ALL = 0,
    LUX_ACTOR_HUMAN = 1,
    LUX_ACTOR_AI = 2,
    LUX_ACTOR_SYSTEM = 3,
    LUX_ACTOR_ERROR = 4
} LuxOpActorFilter;

typedef enum LuxCursorKind {
    LUX_CURSOR_ARROW = 0,
    LUX_CURSOR_SIZEWE = 1, // IDC_SIZEWE
    LUX_CURSOR_HAND = 2,
    LUX_CURSOR_IBEAM = 3
} LuxCursorKind;

typedef struct LuxSettingsSuite LuxSettingsSuite;

LUX_WIN_API LuxSettingsSuite* lux_settings_create(const char* app_id, bool is_dark, float dpi_scale);
LUX_WIN_API void lux_settings_destroy(LuxSettingsSuite* suite);
LUX_WIN_API void lux_settings_set_page(LuxSettingsSuite* suite, LuxSettingsPageId page);
LUX_WIN_API LuxSettingsPageId lux_settings_get_page(const LuxSettingsSuite* suite);
LUX_WIN_API void lux_settings_set_theme(LuxSettingsSuite* suite, LuxThemeModeC mode, bool system_dark);
LUX_WIN_API bool lux_settings_set_language(LuxSettingsSuite* suite, const char* lang_code);
LUX_WIN_API size_t lux_settings_language_count(void);
LUX_WIN_API const char* lux_settings_language_code(size_t index);
LUX_WIN_API bool lux_settings_is_rtl(const LuxSettingsSuite* suite);
LUX_WIN_API void lux_settings_set_general_flags(LuxSettingsSuite* suite, bool launch_at_login, bool silent_tray);

// Draggable settings sidebar (156-260px, default 184px, IDC_SIZEWE)
LUX_WIN_API float lux_settings_sidebar_width(const LuxSettingsSuite* suite);
LUX_WIN_API LuxCursorKind lux_settings_hit_test_resizer(const LuxSettingsSuite* suite, float x, float viewport_w);
LUX_WIN_API void lux_settings_drag_sidebar(LuxSettingsSuite* suite, float delta_x);
LUX_WIN_API void lux_settings_reset_sidebar_width(LuxSettingsSuite* suite);

// AI & Models (multi-account drag + 3-tier quota + model selection)
LUX_WIN_API void lux_settings_ai_set_tab(LuxSettingsSuite* suite, bool cloud_tab);
LUX_WIN_API bool lux_settings_ai_add_account(LuxSettingsSuite* suite, const char* provider,
                                             const char* label, int quota_pct, bool rate_limited);
LUX_WIN_API bool lux_settings_ai_reorder_account(LuxSettingsSuite* suite, size_t from_idx, size_t to_idx);
LUX_WIN_API bool lux_settings_ai_set_account_enabled(LuxSettingsSuite* suite, size_t idx, bool enabled);
LUX_WIN_API size_t lux_settings_ai_active_account(const LuxSettingsSuite* suite);
LUX_WIN_API uint8_t lux_settings_ai_account_quota_tier(const LuxSettingsSuite* suite, size_t idx);
LUX_WIN_API void lux_settings_ai_select_model(LuxSettingsSuite* suite, const char* model_id,
                                              LuxThinkingEffort effort, uint8_t cap_mask);

// MCP & CLI (3-Tab + 4-level permissions + 10s rollback)
LUX_WIN_API void lux_settings_mcp_set_tab(LuxSettingsSuite* suite, LuxMcpTab tab);
LUX_WIN_API void lux_settings_mcp_set_transports(LuxSettingsSuite* suite, bool stdio_on, bool http_on);
LUX_WIN_API void lux_settings_mcp_set_global_perm(LuxSettingsSuite* suite, LuxPermissionLevel level);
LUX_WIN_API bool lux_settings_mcp_confirm_perm(LuxSettingsSuite* suite);
LUX_WIN_API void lux_settings_mcp_tick_rollback(LuxSettingsSuite* suite, uint32_t elapsed_sec);
LUX_WIN_API LuxPermissionLevel lux_settings_mcp_global_perm(const LuxSettingsSuite* suite);
LUX_WIN_API void lux_settings_mcp_set_resource_perm(LuxSettingsSuite* suite, const char* resource_id,
                                                    LuxPermissionLevel level);
LUX_WIN_API LuxPermissionLevel lux_settings_mcp_effective_perm(const LuxSettingsSuite* suite,
                                                               const char* resource_id);

// Permissions (Win11), OpLog, Advanced, About
LUX_WIN_API size_t lux_settings_win11_permission_count(const LuxSettingsSuite* suite);
LUX_WIN_API const char* lux_settings_win11_permission_uri(const LuxSettingsSuite* suite, size_t index);
LUX_WIN_API void lux_settings_win11_set_granted(LuxSettingsSuite* suite, const char* perm_id, bool granted);
LUX_WIN_API void lux_settings_oplog_push(LuxSettingsSuite* suite, LuxOpActorFilter actor,
                                         const char* summary, const char* before_val, const char* after_val,
                                         bool reversible);
LUX_WIN_API void lux_settings_oplog_set_filter(LuxSettingsSuite* suite, LuxOpActorFilter filter,
                                               const char* query);
LUX_WIN_API size_t lux_settings_oplog_visible_count(const LuxSettingsSuite* suite);
LUX_WIN_API bool lux_settings_oplog_undo(LuxSettingsSuite* suite, size_t entry_id);
LUX_WIN_API size_t lux_settings_oplog_time_machine_count(const LuxSettingsSuite* suite, size_t target_id);
LUX_WIN_API void lux_settings_advanced_reset_defaults(LuxSettingsSuite* suite);
LUX_WIN_API const char* lux_settings_about_version(const LuxSettingsSuite* suite);

LUX_WIN_API LuxCmdList* lux_settings_build_d2d(const LuxSettingsSuite* suite, float width, float height);

// --- Slot 1: Non-Activating Overlay (ori 66px / jvs Body B 6-state / sen annotation) ---
typedef enum LuxOverlayRole {
    LUX_OVERLAY_ORI_CANDIDATE = 0,
    LUX_OVERLAY_JVS_ORB = 1,
    LUX_OVERLAY_SEN_ANNOTATION = 2
} LuxOverlayRole;

typedef enum LuxOrbState {
    LUX_ORB_IDLE = 0,
    LUX_ORB_WAKE = 1,
    LUX_ORB_LISTENING = 2,
    LUX_ORB_WORKING = 3,
    LUX_ORB_REPLYING = 4,
    LUX_ORB_NEEDS_APPROVAL = 5
} LuxOrbState;

typedef struct LuxOverlaySlot LuxOverlaySlot;

LUX_WIN_API LuxOverlaySlot* lux_overlay_create(LuxOverlayRole role, bool is_dark, float dpi_scale);
LUX_WIN_API void lux_overlay_destroy(LuxOverlaySlot* slot);
LUX_WIN_API uint32_t lux_overlay_win32_ex_style(const LuxOverlaySlot* slot);
LUX_WIN_API uint32_t lux_overlay_display_affinity(const LuxOverlaySlot* slot);
LUX_WIN_API void lux_overlay_ori_set_candidates(LuxOverlaySlot* slot, const char* const* items,
                                                size_t count, size_t selected, bool voice_mode);
LUX_WIN_API void lux_overlay_jvs_set_state(LuxOverlaySlot* slot, LuxOrbState state, float audio_level);
LUX_WIN_API bool lux_overlay_jvs_tick(LuxOverlaySlot* slot, float dt_sec, bool reduced_motion);
LUX_WIN_API void lux_overlay_sen_add_annotation(LuxOverlaySlot* slot, LuxRectC rect, const char* label);
LUX_WIN_API LuxCmdList* lux_overlay_build_d2d(const LuxOverlaySlot* slot, float width, float height);

// --- Slot 2: DXGI / D3D11 Zero-Latency Video Slot (mgo) ---
typedef struct LuxDxgiVideoSlot LuxDxgiVideoSlot;

LUX_WIN_API LuxDxgiVideoSlot* lux_dxgi_video_create(uint32_t width, uint32_t height, bool is_dark);
LUX_WIN_API void lux_dxgi_video_destroy(LuxDxgiVideoSlot* slot);
LUX_WIN_API bool lux_dxgi_video_attach_hwnd(LuxDxgiVideoSlot* slot, void* hwnd);
LUX_WIN_API bool lux_dxgi_video_submit_frame(LuxDxgiVideoSlot* slot, uint32_t src_w, uint32_t src_h,
                                             uint64_t pts_us, uint64_t decode_us);
LUX_WIN_API LuxRectC lux_dxgi_video_fit_rect(const LuxDxgiVideoSlot* slot, float view_w, float view_h);
LUX_WIN_API uint32_t lux_dxgi_video_max_frame_latency(const LuxDxgiVideoSlot* slot);
LUX_WIN_API LuxCmdList* lux_dxgi_video_build_d2d(const LuxDxgiVideoSlot* slot, float view_w, float view_h);

// --- Slot 3: Native Content Host + 3-Layer AI Halo (sen) ---
typedef enum LuxHaloMode {
    LUX_HALO_OFF = 0,
    LUX_HALO_OBSERVING = 1,
    LUX_HALO_ACTING = 2,
    LUX_HALO_NEEDS_APPROVAL = 3
} LuxHaloMode;

typedef struct LuxNativeContentHost LuxNativeContentHost;

LUX_WIN_API LuxNativeContentHost* lux_content_host_create(bool is_dark, float dpi_scale);
LUX_WIN_API void lux_content_host_destroy(LuxNativeContentHost* host);
LUX_WIN_API void lux_content_host_resize(LuxNativeContentHost* host, float x, float y, float w, float h);
LUX_WIN_API LuxRectC lux_content_host_surface_rect(const LuxNativeContentHost* host);
LUX_WIN_API void lux_content_host_set_halo(LuxNativeContentHost* host, LuxHaloMode mode);
LUX_WIN_API void lux_content_host_tick(LuxNativeContentHost* host, float dt_sec, bool reduced_motion);
LUX_WIN_API LuxCmdList* lux_content_host_build_d2d(const LuxNativeContentHost* host);

// --- Slot 4: Tray Popover Host (flx 332px / emo + standard footer) ---
typedef enum LuxTrayAppKind {
    LUX_TRAY_FLX = 0,
    LUX_TRAY_EMO = 1
} LuxTrayAppKind;

typedef struct LuxTrayPopoverHost LuxTrayPopoverHost;

LUX_WIN_API LuxTrayPopoverHost* lux_tray_popover_create(LuxTrayAppKind kind, bool is_dark, float dpi_scale);
LUX_WIN_API void lux_tray_popover_destroy(LuxTrayPopoverHost* host);
LUX_WIN_API float lux_tray_popover_width(const LuxTrayPopoverHost* host);
LUX_WIN_API void lux_tray_popover_set_theme(LuxTrayPopoverHost* host, LuxThemeModeC mode, bool system_dark);
LUX_WIN_API void lux_tray_popover_set_summary(LuxTrayPopoverHost* host, const char* title,
                                              const char* status_text, bool active_toggle);
LUX_WIN_API LuxRectC lux_tray_popover_anchor_rect(const LuxTrayPopoverHost* host, float anchor_x,
                                                  float anchor_y, float work_w, float work_h, float pop_h);
LUX_WIN_API LuxCmdList* lux_tray_popover_build_d2d(const LuxTrayPopoverHost* host, float height);

// --- Slot 5: Unified Composer (jvs/emo), 2D Topology (flx/mgo), Sparkline/MD (neo) ---
typedef struct LuxComposerCanvasSlot LuxComposerCanvasSlot;

LUX_WIN_API LuxComposerCanvasSlot* lux_composer_canvas_create(bool is_dark, float dpi_scale);
LUX_WIN_API void lux_composer_canvas_destroy(LuxComposerCanvasSlot* slot);
LUX_WIN_API void lux_composer_set_text(LuxComposerCanvasSlot* slot, const char* text);
LUX_WIN_API bool lux_composer_paste_text(LuxComposerCanvasSlot* slot, const char* text);
LUX_WIN_API void lux_composer_drop_file(LuxComposerCanvasSlot* slot, const char* name, bool is_image);
LUX_WIN_API size_t lux_composer_chip_count(const LuxComposerCanvasSlot* slot);
LUX_WIN_API size_t lux_composer_thumbnail_count(const LuxComposerCanvasSlot* slot);
LUX_WIN_API bool lux_composer_submit(LuxComposerCanvasSlot* slot, bool has_model);
LUX_WIN_API bool lux_composer_missing_model_card(const LuxComposerCanvasSlot* slot);
LUX_WIN_API bool lux_composer_recall_previous(LuxComposerCanvasSlot* slot);
LUX_WIN_API void lux_composer_set_running(LuxComposerCanvasSlot* slot, bool running);
LUX_WIN_API size_t lux_composer_queued_count(const LuxComposerCanvasSlot* slot);

LUX_WIN_API void lux_topo_add_node(LuxComposerCanvasSlot* slot, uint32_t id, const char* label,
                                   float x, float y, bool active);
LUX_WIN_API void lux_topo_add_edge(LuxComposerCanvasSlot* slot, uint32_t from_id, uint32_t to_id,
                                   uint8_t style_kind);
LUX_WIN_API void lux_topo_pan_zoom(LuxComposerCanvasSlot* slot, float dx, float dy, float zoom);
LUX_WIN_API void lux_topo_reset_zoom(LuxComposerCanvasSlot* slot);
LUX_WIN_API float lux_topo_zoom(const LuxComposerCanvasSlot* slot);

LUX_WIN_API void lux_neo_set_sparkline(LuxComposerCanvasSlot* slot, const float* values, size_t count);
LUX_WIN_API void lux_neo_add_rank_row(LuxComposerCanvasSlot* slot, const char* name, float score_pct);
LUX_WIN_API void lux_neo_set_markdown(LuxComposerCanvasSlot* slot, const char* markdown);
LUX_WIN_API size_t lux_neo_markdown_block_count(const LuxComposerCanvasSlot* slot);
LUX_WIN_API LuxCmdList* lux_composer_canvas_build_d2d(const LuxComposerCanvasSlot* slot,
                                                      uint8_t view_mode, float w, float h);

#ifdef __cplusplus
} // extern "C"
#endif
