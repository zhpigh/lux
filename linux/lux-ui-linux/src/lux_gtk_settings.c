/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_settings.c — Data-Driven Templates for the 7 Universal Settings Pages.
 * Follows sovereign-dual-iceberg-ui.md & sovereign-brain-ui.md:
 * sticky header, preserved scroll, zero duplicate .sb-foot, 4-level MCP permissions.
 */

#include "lux_ui_linux.h"

#include <stddef.h>
#include <string.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>
#endif

static const LuxSettingsField FIELDS_GENERAL[] = {
    { "launch_at_login", "Launch at Login",       "switch",   "false"  },
    { "silent_tray",     "Start Silently in Tray","switch",   "true"   },
    { "appearance",      "Appearance",            "seg",      "system" },
    { "language",        "Language",              "dropdown", "system" }
};

static const LuxSettingsField FIELDS_AI_MODELS[] = {
    { "ai_enabled",      "AI Assistant",          "switch",   "true"   },
    { "model_picker",    "Active Model & Effort", "dropdown", "auto"   },
    { "provider_tab",    "Local Tools | Cloud",   "seg",      "local"  },
    { "auto_failover",   "Auto Switch on Quota",  "switch",   "true"   }
};

static const LuxSettingsField FIELDS_MCP_CLI[] = {
    { "mcp_tab",         "MCP | CLI | Permissions","seg",     "mcp"          },
    { "mcp_stdio",       "Local stdio Transport", "switch",   "true"         },
    { "mcp_http",        "Local HTTP Server",     "switch",   "false"        },
    { "global_perm",     "Global Default Access", "radio4",   "ask_approval" }
};

static const LuxSettingsField FIELDS_PERMISSIONS[] = {
    { "portal_screen",   "Screen & Window Portal","action",   "check"  },
    { "portal_input",    "Input & Shortcut Hook", "action",   "check"  },
    { "portal_notify",   "Desktop Notifications", "action",   "check"  },
    { "refresh_status",  "Refresh Status",        "action",   "refresh"}
};

static const LuxSettingsField FIELDS_ACTION_LOG[] = {
    { "filter_actor",    "Human | AI | Error",    "seg",      "all"    },
    { "search_log",      "Search Action Log",     "input",    ""       },
    { "timeline",        "Change History & Undo", "log",      "latest" },
    { "export_log",      "Export Sanitized Log",  "action",   "export" }
};

static const LuxSettingsField FIELDS_ADVANCED[] = {
    { "hardware_accel",  "GPU Compositing",       "switch",   "true"   },
    { "diagnostics",     "Include Sanitized Info","switch",   "true"   },
    { "reset_defaults",  "Restore Default Prefs", "action",   "confirm"}
};

static const LuxSettingsField FIELDS_ABOUT[] = {
    { "brand_version",   "Version & License",     "info",     "MIT / Apache-2.0" },
    { "privacy_pledge",  "Privacy Commitment",    "info",     "Local-first; no user content stored" },
    { "github_repo",     "Project Homepage",      "action",   "open"   },
    { "check_updates",   "Check for Updates",     "action",   "check"  }
};

static const LuxSettingsPageSpec LUX_SETTINGS_CATALOG[LUX_SETTINGS_PAGE_COUNT] = {
    {
        .id = LUX_SETTINGS_GENERAL,
        .slug = "general",
        .title = "General",
        .subtitle = "Startup, appearance, and language preferences.",
        .sticky_header = true,
        .preserve_scroll = true,
        .forbid_sb_foot_duplicate = true,
        .field_count = sizeof(FIELDS_GENERAL) / sizeof(FIELDS_GENERAL[0]),
        .fields = FIELDS_GENERAL
    },
    {
        .id = LUX_SETTINGS_AI_MODELS,
        .slug = "ai_models",
        .title = "AI & Models",
        .subtitle = "Unified model selector, local tools, and cloud accounts.",
        .sticky_header = true,
        .preserve_scroll = true,
        .forbid_sb_foot_duplicate = true,
        .field_count = sizeof(FIELDS_AI_MODELS) / sizeof(FIELDS_AI_MODELS[0]),
        .fields = FIELDS_AI_MODELS
    },
    {
        .id = LUX_SETTINGS_MCP_CLI,
        .slug = "mcp_cli",
        .title = "MCP & CLI",
        .subtitle = "Connect external agents and configure 4-level access permissions.",
        .sticky_header = true,
        .preserve_scroll = true,
        .forbid_sb_foot_duplicate = true,
        .field_count = sizeof(FIELDS_MCP_CLI) / sizeof(FIELDS_MCP_CLI[0]),
        .fields = FIELDS_MCP_CLI
    },
    {
        .id = LUX_SETTINGS_SYSTEM_PERMISSIONS,
        .slug = "system_permissions",
        .title = "System Permissions",
        .subtitle = "Guided only when needed; zero prompts at startup.",
        .sticky_header = true,
        .preserve_scroll = true,
        .forbid_sb_foot_duplicate = true,
        .field_count = sizeof(FIELDS_PERMISSIONS) / sizeof(FIELDS_PERMISSIONS[0]),
        .fields = FIELDS_PERMISSIONS
    },
    {
        .id = LUX_SETTINGS_ACTION_LOG,
        .slug = "action_log",
        .title = "Action Log",
        .subtitle = "Records changes for this app only with instant undo and restore.",
        .sticky_header = true,
        .preserve_scroll = true,
        .forbid_sb_foot_duplicate = true,
        .field_count = sizeof(FIELDS_ACTION_LOG) / sizeof(FIELDS_ACTION_LOG[0]),
        .fields = FIELDS_ACTION_LOG
    },
    {
        .id = LUX_SETTINGS_ADVANCED,
        .slug = "advanced",
        .title = "Advanced",
        .subtitle = "Defaults work well for everyday use.",
        .sticky_header = true,
        .preserve_scroll = true,
        .forbid_sb_foot_duplicate = true,
        .field_count = sizeof(FIELDS_ADVANCED) / sizeof(FIELDS_ADVANCED[0]),
        .fields = FIELDS_ADVANCED
    },
    {
        .id = LUX_SETTINGS_ABOUT,
        .slug = "about",
        .title = "About",
        .subtitle = "License, privacy commitment, and updates.",
        .sticky_header = true,
        .preserve_scroll = true,
        .forbid_sb_foot_duplicate = true,
        .field_count = sizeof(FIELDS_ABOUT) / sizeof(FIELDS_ABOUT[0]),
        .fields = FIELDS_ABOUT
    }
};

size_t lux_linux_settings_page_count(void) {
    return (size_t)LUX_SETTINGS_PAGE_COUNT;
}

const LuxSettingsPageSpec *lux_linux_settings_page_get(LuxSettingsPageId id) {
    if ((int)id < 0 || id >= LUX_SETTINGS_PAGE_COUNT) {
        return NULL;
    }
    return &LUX_SETTINGS_CATALOG[id];
}

const char *lux_linux_mcp_perm_key(LuxMcpPermissionLevel level) {
    switch (level) {
        case LUX_PERM_DENY_ALL:     return "deny_all";
        case LUX_PERM_READ_ONLY:    return "read_only";
        case LUX_PERM_ASK_APPROVAL: return "ask_approval";
        case LUX_PERM_FULL_ACCESS:  return "full_access";
        default:                    return "ask_approval";
    }
}

void *lux_linux_settings_build_gtk(LuxSettingsPageId id,
                                   const LuxTokenSet *tokens) {
#ifdef LUX_HAS_GTK4
    const LuxSettingsPageSpec *page = lux_linux_settings_page_get(id);
    if (page == NULL || tokens == NULL || tokens->metrics == NULL) return NULL;
    const LuxMetricsTokens *m = tokens->metrics;

    GtkWidget *root = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0);
    gtk_widget_add_css_class(root, "settings-main");

    /* Fixed sticky top header (never scrolls away) */
    GtkWidget *header = gtk_box_new(GTK_ORIENTATION_VERTICAL, m->space_1);
    gtk_widget_set_margin_start(header, m->space_6);
    gtk_widget_set_margin_end(header, m->space_6);
    gtk_widget_set_margin_top(header, m->space_5);
    gtk_widget_set_margin_bottom(header, m->space_4);

    GtkWidget *title = gtk_label_new(page->title);
    gtk_widget_add_css_class(title, "lux-title");
    gtk_widget_set_halign(title, GTK_ALIGN_START);

    GtkWidget *sub = gtk_label_new(page->subtitle);
    gtk_widget_add_css_class(sub, "lux-sub");
    gtk_widget_set_halign(sub, GTK_ALIGN_START);

    gtk_box_append(GTK_BOX(header), title);
    gtk_box_append(GTK_BOX(header), sub);
    gtk_box_append(GTK_BOX(root), header);

    /* Independently scrollable settings body */
    GtkWidget *scroller = gtk_scrolled_window_new();
    gtk_widget_set_vexpand(scroller, TRUE);

    GtkWidget *card = (GtkWidget *)lux_linux_component_create_gtk(
        LUX_COMP_CARD, NULL, LUX_SIZE_MD, tokens);
    gtk_widget_set_margin_start(card, m->space_6);
    gtk_widget_set_margin_end(card, m->space_6);
    gtk_widget_set_margin_bottom(card, m->space_6);

    for (size_t i = 0; i < page->field_count; ++i) {
        const LuxSettingsField *f = &page->fields[i];
        GtkWidget *row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, m->space_3);
        GtkWidget *lbl = gtk_label_new(f->label);
        gtk_widget_set_halign(lbl, GTK_ALIGN_START);
        gtk_widget_set_hexpand(lbl, TRUE);
        gtk_box_append(GTK_BOX(row), lbl);

        GtkWidget *ctrl = NULL;
        if (strcmp(f->control_kind, "switch") == 0) {
            ctrl = (GtkWidget *)lux_linux_component_create_gtk(
                LUX_COMP_SWITCH, NULL, LUX_SIZE_SM, tokens);
        } else if (strcmp(f->control_kind, "seg") == 0) {
            ctrl = (GtkWidget *)lux_linux_component_create_gtk(
                LUX_COMP_SEGMENTED_CONTROL, NULL, LUX_SIZE_SM, tokens);
        } else if (strcmp(f->control_kind, "input") == 0) {
            ctrl = (GtkWidget *)lux_linux_component_create_gtk(
                LUX_COMP_TEXT_INPUT, f->label, LUX_SIZE_MD, tokens);
        } else {
            ctrl = (GtkWidget *)lux_linux_component_create_gtk(
                LUX_COMP_BUTTON, f->default_value, LUX_SIZE_SM, tokens);
        }
        if (ctrl != NULL) {
            gtk_box_append(GTK_BOX(row), ctrl);
        }
        gtk_box_append(GTK_BOX(card), row);
    }

    gtk_scrolled_window_set_child(GTK_SCROLLED_WINDOW(scroller), card);
    gtk_box_append(GTK_BOX(root), scroller);
    return root;
#else
    (void)id; (void)tokens;
    return NULL;
#endif
}
