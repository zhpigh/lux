// SPDX-License-Identifier: MIT OR Apache-2.0
#include "lux_win_suite.h"
#include "settings_internal.hpp"

#include <algorithm>
#include <cctype>
#include <cstring>
#include <string_view>

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

using namespace lux::settings;

namespace {

bool contains_icase(std::string_view hay, std::string_view needle) {
    if (needle.empty()) return true;
    auto it = std::search(hay.begin(), hay.end(), needle.begin(), needle.end(),
                          [](char a, char b) {
                              return std::tolower(static_cast<unsigned char>(a)) ==
                                     std::tolower(static_cast<unsigned char>(b));
                          });
    return it != hay.end();
}

} // namespace

// --- Lifecycle & General (30 locales SSOT, 3-state appearance, autostart) ---
LuxSettingsSuite* lux_settings_create(const char* app_id, bool is_dark, float dpi_scale) {
    auto* s = new LuxSettingsSuite{};
    s->app_id = app_id ? app_id : "lux";
    s->is_dark = is_dark;
    s->dpi_scale = (std::max)(1.0f, dpi_scale);
    s->init_defaults();
    return s;
}

void lux_settings_destroy(LuxSettingsSuite* suite) { delete suite; }

void lux_settings_set_page(LuxSettingsSuite* suite, LuxSettingsPageId page) {
    if (!suite) return;
    suite->active_page = page;
    suite->lang_menu_open = false;
    suite->page_scroll_top = 0.0f;
}

LuxSettingsPageId lux_settings_get_page(const LuxSettingsSuite* suite) {
    return suite ? suite->active_page : LUX_PAGE_GENERAL;
}

void lux_settings_set_theme(LuxSettingsSuite* suite, LuxThemeModeC mode, bool system_dark) {
    if (!suite) return;
    suite->theme_mode = mode;
    suite->is_dark = (mode == LUX_THEME_DARK) || (mode == LUX_THEME_SYSTEM && system_dark);
}

bool lux_settings_set_language(LuxSettingsSuite* suite, const char* lang_code) {
    if (!suite || !lang_code) return false;
    const std::string_view norm = lux::i18n::normalize_locale(lang_code);
    for (const auto& entry : lux::i18n::kLocales) {
        if (entry.code == norm) {
            suite->lang_code = std::string(entry.code);
            suite->is_rtl = (entry.direction == lux::i18n::Direction::Rtl);
            return true;
        }
    }
    return false;
}

size_t lux_settings_language_count(void) { return lux::i18n::kLocales.size(); }

const char* lux_settings_language_code(size_t index) {
    return index < lux::i18n::kLocales.size() ? lux::i18n::kLocales[index].code.data() : nullptr;
}

bool lux_settings_is_rtl(const LuxSettingsSuite* suite) {
    return suite ? suite->is_rtl : false;
}

void lux_settings_set_general_flags(LuxSettingsSuite* suite, bool launch_at_login, bool silent_tray) {
    if (!suite) return;
    suite->launch_at_login = launch_at_login;
    suite->silent_tray = silent_tray;
}

// --- Draggable Settings Sidebar (156-260px, default 184px, IDC_SIZEWE) ---
float lux_settings_sidebar_width(const LuxSettingsSuite* suite) {
    return suite ? suite->sidebar_width : kSettingsSidebarDefaultW;
}

LuxCursorKind lux_settings_hit_test_resizer(const LuxSettingsSuite* suite, float x, float viewport_w) {
    if (!suite) return LUX_CURSOR_ARROW;
    const float seam = suite->is_rtl ? (viewport_w - suite->sidebar_width) : suite->sidebar_width;
    if (x >= seam - kResizerHalfOverlapW && x <= seam + kResizerHalfOverlapW) {
#ifdef _WIN32
        // MAKEINTRESOURCEW(32644) == IDC_SIZEWE wide literal, safe regardless of UNICODE macro state.
        (void)LoadCursorW(nullptr, MAKEINTRESOURCEW(32644));
#endif
        return LUX_CURSOR_SIZEWE;
    }
    return LUX_CURSOR_ARROW;
}

void lux_settings_drag_sidebar(LuxSettingsSuite* suite, float delta_x) {
    if (!suite) return;
    const float signed_delta = suite->is_rtl ? -delta_x : delta_x;
    suite->sidebar_width = std::clamp(suite->sidebar_width + signed_delta,
                                      kSettingsSidebarMinW, kSettingsSidebarMaxW);
}

void lux_settings_reset_sidebar_width(LuxSettingsSuite* suite) {
    if (suite) suite->sidebar_width = kSettingsSidebarDefaultW;
}

// --- AI & Models (multi-account drag + 3-tier quota + model selection) ---
void lux_settings_ai_set_tab(LuxSettingsSuite* suite, bool cloud_tab) {
    if (suite) suite->ai_cloud_tab = cloud_tab;
}

bool lux_settings_ai_add_account(LuxSettingsSuite* suite, const char* provider,
                                 const char* label, int quota_pct, bool rate_limited) {
    if (!suite || !provider || !label) return false;
    AiAccount acc{provider, label, std::clamp(quota_pct, 0, 100), rate_limited, true};
    suite->accounts.insert(suite->accounts.begin(), std::move(acc));
    suite->active_account_idx = 0;
    return true;
}

bool lux_settings_ai_reorder_account(LuxSettingsSuite* suite, size_t from_idx, size_t to_idx) {
    if (!suite || from_idx >= suite->accounts.size() || to_idx >= suite->accounts.size()) return false;
    if (from_idx == to_idx) return true;
    AiAccount moved = std::move(suite->accounts[from_idx]);
    suite->accounts.erase(suite->accounts.begin() + static_cast<ptrdiff_t>(from_idx));
    suite->accounts.insert(suite->accounts.begin() + static_cast<ptrdiff_t>(to_idx), std::move(moved));
    suite->resolve_active_account();
    return true;
}

bool lux_settings_ai_set_account_enabled(LuxSettingsSuite* suite, size_t idx, bool enabled) {
    if (!suite || idx >= suite->accounts.size()) return false;
    suite->accounts[idx].enabled = enabled;
    suite->resolve_active_account();
    return true;
}

size_t lux_settings_ai_active_account(const LuxSettingsSuite* suite) {
    return suite ? suite->active_account_idx : 0;
}

uint8_t lux_settings_ai_account_quota_tier(const LuxSettingsSuite* suite, size_t idx) {
    if (!suite || idx >= suite->accounts.size()) return 0;
    const auto& a = suite->accounts[idx];
    if (a.rate_limited || a.quota_pct <= 10) return 2U;
    if (a.quota_pct <= 30) return 1U;
    return 0U;
}

void lux_settings_ai_select_model(LuxSettingsSuite* suite, const char* model_id,
                                  LuxThinkingEffort effort, uint8_t cap_mask) {
    if (!suite || !model_id) return;
    suite->selected_model = model_id;
    suite->thinking_effort = effort;
    suite->model_cap_mask = cap_mask;
}

// --- MCP & CLI (3-Tab + 4-level permissions + 10s rollback) ---
void lux_settings_mcp_set_tab(LuxSettingsSuite* suite, LuxMcpTab tab) {
    if (suite) suite->mcp_tab = tab;
}

void lux_settings_mcp_set_transports(LuxSettingsSuite* suite, bool stdio_on, bool http_on) {
    if (!suite) return;
    suite->mcp_stdio_enabled = stdio_on;
    suite->mcp_http_enabled = http_on;
}

void lux_settings_mcp_set_global_perm(LuxSettingsSuite* suite, LuxPermissionLevel level) {
    if (!suite || level == LUX_PERM_FOLLOW_GLOBAL) return;
    if (level != suite->global_perm) {
        suite->prev_global_perm = suite->global_perm;
        suite->global_perm = level;
        suite->perm_rollback_pending = true;
        suite->perm_rollback_remaining = kMcpRollbackSecs;
    }
}

bool lux_settings_mcp_confirm_perm(LuxSettingsSuite* suite) {
    if (!suite || !suite->perm_rollback_pending) return false;
    suite->perm_rollback_pending = false;
    suite->perm_rollback_remaining = 0;
    suite->prev_global_perm = suite->global_perm;
    return true;
}

void lux_settings_mcp_tick_rollback(LuxSettingsSuite* suite, uint32_t elapsed_sec) {
    if (!suite || !suite->perm_rollback_pending) return;
    if (elapsed_sec >= suite->perm_rollback_remaining) {
        suite->global_perm = suite->prev_global_perm;
        suite->perm_rollback_pending = false;
        suite->perm_rollback_remaining = 0;
    } else {
        suite->perm_rollback_remaining -= elapsed_sec;
    }
}

LuxPermissionLevel lux_settings_mcp_global_perm(const LuxSettingsSuite* suite) {
    return suite ? suite->global_perm : LUX_PERM_ASK_APPROVAL;
}

void lux_settings_mcp_set_resource_perm(LuxSettingsSuite* suite, const char* resource_id,
                                        LuxPermissionLevel level) {
    if (!suite || !resource_id) return;
    for (auto& r : suite->resource_perms) {
        if (r.resource_id == resource_id) {
            r.override_level = level;
            return;
        }
    }
    suite->resource_perms.push_back(ResourcePerm{resource_id, level});
}

LuxPermissionLevel lux_settings_mcp_effective_perm(const LuxSettingsSuite* suite, const char* resource_id) {
    if (!suite) return LUX_PERM_ASK_APPROVAL;
    if (resource_id) {
        for (const auto& r : suite->resource_perms) {
            if (r.resource_id == resource_id && r.override_level != LUX_PERM_FOLLOW_GLOBAL) {
                return r.override_level;
            }
        }
    }
    return suite->global_perm;
}

// --- Win11 Permissions, OpLog, Advanced, About ---
size_t lux_settings_win11_permission_count(const LuxSettingsSuite* suite) {
    return suite ? suite->permissions.size() : 0;
}

const char* lux_settings_win11_permission_uri(const LuxSettingsSuite* suite, size_t index) {
    if (!suite || index >= suite->permissions.size()) return nullptr;
    return suite->permissions[index].settings_uri.c_str();
}

void lux_settings_win11_set_granted(LuxSettingsSuite* suite, const char* perm_id, bool granted) {
    if (!suite || !perm_id) return;
    for (auto& p : suite->permissions) {
        if (p.id == perm_id) {
            p.granted = granted;
            suite->sort_permissions_ungranted_first();
            return;
        }
    }
}

void lux_settings_oplog_push(LuxSettingsSuite* suite, LuxOpActorFilter actor, const char* summary,
                             const char* before_val, const char* after_val, bool reversible) {
    if (!suite || !summary) return;
    OpLogEntry e{};
    e.id = suite->oplog.size() + 1;
    e.actor = actor;
    e.timestamp = "12:00:00";
    e.summary = summary;
    e.before_val = before_val ? before_val : "";
    e.after_val = after_val ? after_val : "";
    e.reversible = reversible;
    suite->oplog.push_back(std::move(e));
}

void lux_settings_oplog_set_filter(LuxSettingsSuite* suite, LuxOpActorFilter filter, const char* query) {
    if (!suite) return;
    suite->oplog_filter = filter;
    suite->oplog_query = query ? query : "";
}

size_t lux_settings_oplog_visible_count(const LuxSettingsSuite* suite) {
    if (!suite) return 0;
    size_t count = 0;
    for (const auto& e : suite->oplog) {
        if (suite->oplog_filter != LUX_ACTOR_ALL && e.actor != suite->oplog_filter) continue;
        if (!contains_icase(e.summary, suite->oplog_query)) continue;
        ++count;
    }
    return count;
}

bool lux_settings_oplog_undo(LuxSettingsSuite* suite, size_t entry_id) {
    if (!suite) return false;
    for (auto& e : suite->oplog) {
        if (e.id == entry_id && e.reversible && !e.undone) {
            e.undone = true;
            return true;
        }
    }
    return false;
}

size_t lux_settings_oplog_time_machine_count(const LuxSettingsSuite* suite, size_t target_id) {
    if (!suite) return 0;
    size_t count = 0;
    for (const auto& e : suite->oplog) {
        if (e.id > target_id && e.reversible && !e.undone) ++count;
    }
    return count;
}

void lux_settings_advanced_reset_defaults(LuxSettingsSuite* suite) {
    if (!suite) return;
    suite->theme_mode = LUX_THEME_SYSTEM;
    suite->lang_code = "system";
    suite->is_rtl = false;
    suite->launch_at_login = false;
    suite->silent_tray = true;
    suite->sidebar_width = kSettingsSidebarDefaultW;
    suite->mcp_stdio_enabled = true;
    suite->mcp_http_enabled = false;
    suite->global_perm = LUX_PERM_ASK_APPROVAL;
    suite->hardware_accel = true;
    suite->verbose_diag = false;
}

const char* lux_settings_about_version(const LuxSettingsSuite* suite) {
    return suite ? suite->app_version.c_str() : "2.0.0";
}
