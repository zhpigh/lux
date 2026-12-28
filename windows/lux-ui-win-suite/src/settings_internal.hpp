// SPDX-License-Identifier: MIT OR Apache-2.0
#pragma once

#include "lux_tokens.hpp"
#include "lux_win_suite.h"

#include <algorithm>
#include <string>
#include <vector>

namespace lux::settings {

struct AiAccount {
    std::string provider;
    std::string label;
    int quota_pct = 100;
    bool rate_limited = false;
    bool enabled = true;
};

struct ResourcePerm {
    std::string resource_id;
    LuxPermissionLevel override_level = LUX_PERM_FOLLOW_GLOBAL;
};

struct Win11Permission {
    std::string id;
    std::string title;
    std::string purpose;
    std::string settings_uri;
    bool granted = false;
};

struct OpLogEntry {
    size_t id = 0;
    LuxOpActorFilter actor = LUX_ACTOR_HUMAN;
    std::string timestamp;
    std::string summary;
    std::string before_val;
    std::string after_val;
    bool reversible = true;
    bool undone = false;
};

inline const char* page_title(LuxSettingsPageId id) {
    switch (id) {
        case LUX_PAGE_GENERAL: return "General";
        case LUX_PAGE_AI_MODELS: return "AI & Models";
        case LUX_PAGE_MCP_CLI: return "MCP & CLI";
        case LUX_PAGE_PERMISSIONS: return "Permissions";
        case LUX_PAGE_OPLOG: return "Activity Log";
        case LUX_PAGE_ADVANCED: return "Advanced";
        case LUX_PAGE_ABOUT: return "About";
    }
    return "General";
}

} // namespace lux::settings

struct LuxSettingsSuite {
    std::string app_id;
    std::string app_version = "1.0.0";
    float dpi_scale = 2.0f;
    bool is_dark = true;
    LuxThemeModeC theme_mode = LUX_THEME_SYSTEM;
    std::string lang_code = "system";
    bool is_rtl = false;

    bool launch_at_login = false;
    bool silent_tray = true;

    float sidebar_width = lux::tokens::Metrics::kSettingsSidebarDefault;
    bool resizer_hovered = false;
    bool resizer_dragging = false;
    LuxSettingsPageId active_page = LUX_PAGE_GENERAL;

    bool ai_enabled = true;
    bool ai_cloud_tab = false;
    bool ai_auto_fallback = true;
    std::vector<lux::settings::AiAccount> accounts;
    size_t active_account_idx = 0;
    std::string selected_model = "gpt-5.4";
    LuxThinkingEffort thinking_effort = LUX_EFFORT_MEDIUM;
    uint8_t model_cap_mask = 0x07u;

    LuxMcpTab mcp_tab = LUX_MCP_TAB_MCP;
    bool mcp_stdio_enabled = true;
    bool mcp_http_enabled = false;
    LuxPermissionLevel global_perm = LUX_PERM_ASK_APPROVAL;
    LuxPermissionLevel prev_global_perm = LUX_PERM_ASK_APPROVAL;
    bool perm_rollback_pending = false;
    uint32_t perm_rollback_remaining = 0;
    std::vector<lux::settings::ResourcePerm> resource_perms;

    std::vector<lux::settings::Win11Permission> permissions;
    std::vector<lux::settings::OpLogEntry> oplog;
    LuxOpActorFilter oplog_filter = LUX_ACTOR_ALL;
    std::string oplog_query;

    bool hardware_accel = true;
    bool verbose_diag = false;

    void init_defaults() {
        permissions = {
            {"mic", "Microphone", "Voice capture and live transcription", "ms-settings:privacy-microphone", false},
            {"cam", "Camera", "Visual input and QR pairing", "ms-settings:privacy-webcam", false},
            {"notify", "Notifications", "Delivery alerts and approval banners", "ms-settings:notifications", true},
            {"input", "Keyboard & Accessibility", "Global hotkeys and focus-free overlay", "ms-settings:easeofaccess-keyboard", false},
        };
        sort_permissions_ungranted_first();
    }

    void sort_permissions_ungranted_first() {
        std::stable_sort(permissions.begin(), permissions.end(),
                         [](const auto& a, const auto& b) { return !a.granted && b.granted; });
    }

    void resolve_active_account() {
        if (accounts.empty()) {
            active_account_idx = 0;
            return;
        }
        if (active_account_idx < accounts.size() && accounts[active_account_idx].enabled) return;
        for (size_t i = 0; i < accounts.size(); ++i) {
            if (accounts[i].enabled) {
                active_account_idx = i;
                return;
            }
        }
        active_account_idx = accounts.size();
    }
};
