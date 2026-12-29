// SPDX-License-Identifier: MIT OR Apache-2.0
#pragma once

// Unified Direct2D Render Bridge between lux-ui-win (`lux::RenderList`) and
// lux-ui-win-suite (`LuxCmdList` + 7 interactive Universal Settings pages).

#include "lux_win_suite.h"
#include "../../lux-ui-win/include/lux_widgets.hpp"

namespace lux::suite {

// Interactive HitRegion ID ranges emitted by `build_settings_render_list`.
inline constexpr uint32_t kHitBackBtn = 8000U;
inline constexpr uint32_t kHitNavBase = 8010U;          // +0..6 (7 pages)
inline constexpr uint32_t kHitLaunchSwitch = 8100U;
inline constexpr uint32_t kHitSilentTraySwitch = 8101U;
inline constexpr uint32_t kHitThemeSegBase = 8110U;     // +0..2 (System/Light/Dark)
inline constexpr uint32_t kHitLangTrigger = 8120U;
inline constexpr uint32_t kHitLangMenuBase = 8130U;     // +0..29 (30 locales)
inline constexpr uint32_t kHitAiMasterSwitch = 8200U;
inline constexpr uint32_t kHitAiTabSegBase = 8210U;     // +0..1 (Local / Cloud)
inline constexpr uint32_t kHitAiFailoverSwitch = 8220U;
inline constexpr uint32_t kHitAiEffortSlider = 8230U;
inline constexpr uint32_t kHitAiAccountSwitchBase = 8240U;
inline constexpr uint32_t kHitMcpTabSegBase = 8300U;    // +0..2 (MCP / CLI / Permissions)
inline constexpr uint32_t kHitMcpStdioSwitch = 8310U;
inline constexpr uint32_t kHitMcpHttpSwitch = 8311U;
inline constexpr uint32_t kHitMcpPermCardBase = 8320U;  // +0..3 (4 levels)
inline constexpr uint32_t kHitPermOpenBtnBase = 8400U;
inline constexpr uint32_t kHitOpLogFilterBase = 8500U;  // +0..4
inline constexpr uint32_t kHitOpLogSearch = 8510U;
inline constexpr uint32_t kHitOpLogUndoBase = 8520U;
inline constexpr uint32_t kHitOpLogExport = 8550U;
inline constexpr uint32_t kHitOpLogClear = 8551U;
inline constexpr uint32_t kHitAdvOpenConfig = 8600U;
inline constexpr uint32_t kHitAdvExportSnap = 8601U;
inline constexpr uint32_t kHitAdvImportSnap = 8602U;
inline constexpr uint32_t kHitAdvResetBtn = 8603U;
inline constexpr uint32_t kHitAboutCheckUpdate = 8700U;

/// Bridges any `LuxCmdList` (overlay, DXGI video, content host, tray popover, composer/topology/neo)
/// directly into `lux::RenderList` for native Direct2D/DirectWrite execution.
void bridge_cmd_list_to_render_list(const LuxCmdList* src, lux::RenderList& dst);

/// Builds ALL 7 Universal Settings Pages directly into `lux::RenderList` using real interactive
/// components (`LuxCard`, `LuxSwitch(Monochrome)`, `LuxSegmentedControl`, `LuxPopMenu`, `LuxSlider`,
/// `LuxQuotaRing`, `LuxTable`, `LuxFilterBar`, SVG `VectorIcon`s, and `LuxStrings`).
void build_settings_render_list(
    const LuxSettingsSuite* suite,
    lux::RenderList& out,
    float width,
    float height,
    bool mica_enabled = true);

/// Dispatches an interactive click inside the unified Settings view.
/// Returns `true` if state changed; sets `*out_back_requested = true` when `< Back` is clicked.
bool handle_settings_hit(
    LuxSettingsSuite* suite,
    const lux::HitRegion& hit,
    float pointer_x_dip,
    bool* out_back_requested = nullptr);

/// Handles wheel scroll inside the Settings page (e.g., 30-locale PopMenu or page body).
bool handle_settings_wheel(LuxSettingsSuite* suite, float delta_y_dip);

/// Closes any open Settings PopMenu on Escape.
bool handle_settings_escape(LuxSettingsSuite* suite);

/// Safe accessors for host shells without including settings_internal.hpp.
std::string_view get_settings_language(const LuxSettingsSuite* suite) noexcept;
lux::ThemeMode get_settings_theme_mode(const LuxSettingsSuite* suite) noexcept;
void sync_settings_display(LuxSettingsSuite* suite, bool is_dark, float dpi_scale) noexcept;

} // namespace lux::suite
