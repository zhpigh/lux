/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_settings_pages.c — Interactive Universal Settings Pages 3-7:
 * 3. MCP & CLI (3-tab, stdio/HTTP, multi-client connect, 4-col radio cards, 4-col table)
 * 4. System Permissions (Portal / PipeWire / Notify + Refresh)
 * 5. Action Log (Time Machine filters, search, undo, restore, export)
 * 6. Advanced (Config, Snapshot Export/Import, Reset Defaults)
 * 7. About (Spirit Brand Mark, License, Privacy, GitHub SVG, Check Updates)
 */

#include "lux_ui_linux.h"

#include <stddef.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>

static GtkWidget *lux_ext_row(const char *title, const char *desc, GtkWidget *ctrl) {
    GtkWidget *row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE3);
    gtk_widget_add_css_class(row, "lux-list-row");
    GtkWidget *txt = gtk_box_new(GTK_ORIENTATION_VERTICAL, 2);
    gtk_widget_set_hexpand(txt, TRUE);
    GtkWidget *t = gtk_label_new(title ? title : "");
    gtk_widget_add_css_class(t, "lux-body");
    gtk_widget_set_halign(t, GTK_ALIGN_START);
    gtk_box_append(GTK_BOX(txt), t);
    if (desc != NULL && desc[0] != '\0') {
        GtkWidget *d = gtk_label_new(desc);
        gtk_widget_add_css_class(d, "lux-sub");
        gtk_label_set_wrap(GTK_LABEL(d), TRUE);
        gtk_widget_set_halign(d, GTK_ALIGN_START);
        gtk_box_append(GTK_BOX(txt), d);
    }
    gtk_box_append(GTK_BOX(row), txt);
    if (ctrl != NULL) {
        gtk_widget_set_valign(ctrl, GTK_ALIGN_CENTER);
        gtk_box_append(GTK_BOX(row), ctrl);
    }
    return row;
}

static GtkWidget *lux_build_page_mcp(const LuxEnv *env) {
    const LuxLocaleEnv *l = &env->locale;
    GtkWidget *col = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE4);

    const char *tabs[3] = { lux_locale_env_t(l, "tabMcp"), lux_locale_env_t(l, "tabCli"), lux_locale_env_t(l, "tabPermissions") };
    gtk_box_append(GTK_BOX(col), (GtkWidget *)lux_gtk_segmented_new(env, tabs, NULL, 3u, 0, NULL, NULL));

    GtkWidget *tr_card = (GtkWidget *)lux_gtk_list_card_new(env);
    char http_addr[48];
    lux_locale_env_bidi_ltr("127.0.0.1:4891", http_addr, sizeof(http_addr));
    gtk_box_append(GTK_BOX(tr_card), lux_ext_row(
        "MCP stdio", lux_locale_env_t(l, "tvConnected"),
        (GtkWidget *)lux_gtk_switch_new(env, true, LUX_SWITCH_MONOCHROME, false, NULL, NULL)));
    gtk_box_append(GTK_BOX(tr_card), lux_ext_row(
        "MCP HTTP", http_addr,
        (GtkWidget *)lux_gtk_switch_new(env, false, LUX_SWITCH_MONOCHROME, false, NULL, NULL)));
    gtk_box_append(GTK_BOX(col), tr_card);

    static const char *clients[4][2] = {
        { "thirdParty.cursor", "Cursor" }, { "thirdParty.claude", "Claude" },
        { "thirdParty.vscode", "VS Code" }, { "thirdParty.orca", "Orca" }
    };
    GtkWidget *cli_row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_box_set_homogeneous(GTK_BOX(cli_row), TRUE);
    for (int i = 0; i < 4; ++i) {
        gtk_box_append(GTK_BOX(cli_row), (GtkWidget *)lux_gtk_button_new(
            env, clients[i][1], clients[i][0], LUX_BTN_SECONDARY, LUX_SIZE_SM, NULL, NULL));
    }
    gtk_box_append(GTK_BOX(col), cli_row);

    static const char *p_keys[4][2] = {
        { "permDenyAll", "permDenyAllDesc" }, { "permReadOnly", "permReadOnlyDesc" },
        { "permAskApproval", "permAskApprovalDesc" }, { "permFullAccess", "permFullAccessDesc" }
    };
    GtkWidget *radio_row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_box_set_homogeneous(GTK_BOX(radio_row), TRUE);
    for (int i = 0; i < 4; ++i) {
        GtkWidget *rc = gtk_box_new(GTK_ORIENTATION_VERTICAL, 4);
        gtk_widget_add_css_class(rc, "lux-radio-card");
        if (i == (int)LUX_PERM_ASK_APPROVAL) gtk_widget_add_css_class(rc, "active");
        GtkWidget *rt = gtk_label_new(lux_locale_env_t(l, p_keys[i][0]));
        gtk_widget_add_css_class(rt, "lux-body");
        gtk_widget_set_halign(rt, GTK_ALIGN_START);
        GtkWidget *rd = gtk_label_new(lux_locale_env_t(l, p_keys[i][1]));
        gtk_widget_add_css_class(rd, "lux-muted");
        gtk_label_set_wrap(GTK_LABEL(rd), TRUE);
        gtk_widget_set_halign(rd, GTK_ALIGN_START);
        gtk_box_append(GTK_BOX(rc), rt);
        gtk_box_append(GTK_BOX(rc), rd);
        gtk_box_append(GTK_BOX(radio_row), rc);
    }
    gtk_box_append(GTK_BOX(col), radio_row);

    const char *hdrs[4] = { "MCP", "CLI", lux_locale_env_t(l, "tabPermissions"), lux_locale_env_t(l, "more") };
    const char *cells[8] = {
        "files.read",  "lux fs",  lux_locale_env_t(l, "permReadOnly"),    lux_locale_env_t(l, "permFollowGlobal"),
        "config.edit", "lux cfg", lux_locale_env_t(l, "permAskApproval"), lux_locale_env_t(l, "permFollowGlobal")
    };
    gtk_box_append(GTK_BOX(col), (GtkWidget *)lux_gtk_table_new(env, hdrs, 4u, cells, 2u));
    return col;
}

static GtkWidget *lux_build_page_permissions(const LuxEnv *env) {
    const LuxLocaleEnv *l = &env->locale;
    GtkWidget *col = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE4);

    GtkWidget *top = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_halign(top, GTK_ALIGN_END);
    gtk_box_append(GTK_BOX(top), (GtkWidget *)lux_gtk_button_new(
        env, lux_locale_env_t(l, "refresh"), "refresh", LUX_BTN_SECONDARY, LUX_SIZE_SM, NULL, NULL));
    gtk_box_append(GTK_BOX(col), top);

    static const struct { const char *name; const char *portal; bool granted; } perms[3] = {
        { "ScreenCast Portal", "xdg-desktop-portal", true },
        { "PipeWire Audio", "pipewire-pulse", true },
        { "Desktop Notify", "org.freedesktop.Notifications", false }
    };
    GtkWidget *card = (GtkWidget *)lux_gtk_list_card_new(env);
    for (int i = 0; i < 3; ++i) {
        GtkWidget *right = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
        gtk_box_append(GTK_BOX(right), (GtkWidget *)lux_gtk_status_dot_new(
            env, perms[i].granted ? LUX_TONE_SUCCESS : LUX_TONE_WARNING, LUX_METRIC_STATUS_DOT_SIZE));
        gtk_box_append(GTK_BOX(right), (GtkWidget *)lux_gtk_badge_new(
            env, lux_locale_env_t(l, perms[i].granted ? "permGranted" : "permNotGranted"),
            perms[i].granted ? LUX_TONE_SUCCESS : LUX_TONE_WARNING));
        if (!perms[i].granted) {
            gtk_box_append(GTK_BOX(right), (GtkWidget *)lux_gtk_button_new(
                env, lux_locale_env_t(l, "permOpenSystemSettings"), "externalLink",
                LUX_BTN_SECONDARY, LUX_SIZE_XS, NULL, NULL));
        }
        gtk_box_append(GTK_BOX(card), lux_ext_row(perms[i].name, perms[i].portal, right));
    }
    gtk_box_append(GTK_BOX(col), card);
    return col;
}

static GtkWidget *lux_build_page_oplog(const LuxEnv *env) {
    const LuxLocaleEnv *l = &env->locale;
    GtkWidget *col = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE3);

    const char *filters[5] = {
        lux_locale_env_t(l, "opLogAll"), lux_locale_env_t(l, "opLogHuman"),
        lux_locale_env_t(l, "opLogAi"), lux_locale_env_t(l, "opLogHighRisk"), lux_locale_env_t(l, "opLogFailed")
    };
    gtk_box_append(GTK_BOX(col), (GtkWidget *)lux_gtk_filter_bar_new(env, filters, 5u, 0, NULL, NULL));
    gtk_box_append(GTK_BOX(col), (GtkWidget *)lux_gtk_text_input_new(env, lux_locale_env_t(l, "search"), NULL, true, false));

    GtkWidget *list = (GtkWidget *)lux_gtk_list_card_new(env);
    static const struct { const char *time; const char *actor_key; const char *action; LuxSemanticTone tone; } entries[3] = {
        { "14:32:10", "opLogAi", "config.appearance -> dark", LUX_TONE_INFO },
        { "14:28:04", "opLogHuman", "mcp.global -> askApproval", LUX_TONE_SUCCESS },
        { "14:15:52", "opLogAi", "snapshot.create #42", LUX_TONE_WARNING }
    };
    for (int i = 0; i < 3; ++i) {
        char t_iso[32];
        lux_locale_env_bidi_ltr(entries[i].time, t_iso, sizeof(t_iso));
        GtkWidget *ctrl = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
        gtk_box_append(GTK_BOX(ctrl), (GtkWidget *)lux_gtk_badge_new(env, lux_locale_env_t(l, entries[i].actor_key), entries[i].tone));
        gtk_box_append(GTK_BOX(ctrl), (GtkWidget *)lux_gtk_button_new(env, lux_locale_env_t(l, "undo"), "undo", LUX_BTN_SECONDARY, LUX_SIZE_XS, NULL, NULL));
        gtk_box_append(GTK_BOX(ctrl), (GtkWidget *)lux_gtk_button_new(env, lux_locale_env_t(l, "opLogRestorePoint"), "history", LUX_BTN_GHOST, LUX_SIZE_XS, NULL, NULL));
        gtk_box_append(GTK_BOX(list), lux_ext_row(entries[i].action, t_iso, ctrl));
    }
    gtk_box_append(GTK_BOX(col), list);

    GtkWidget *foot = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_halign(foot, GTK_ALIGN_END);
    gtk_box_append(GTK_BOX(foot), (GtkWidget *)lux_gtk_button_new(env, lux_locale_env_t(l, "opLogExport"), "export", LUX_BTN_SECONDARY, LUX_SIZE_SM, NULL, NULL));
    gtk_box_append(GTK_BOX(foot), (GtkWidget *)lux_gtk_button_new(env, lux_locale_env_t(l, "opLogClear"), "trash", LUX_BTN_GHOST, LUX_SIZE_SM, NULL, NULL));
    gtk_box_append(GTK_BOX(col), foot);
    return col;
}

static GtkWidget *lux_build_page_advanced(const LuxEnv *env) {
    const LuxLocaleEnv *l = &env->locale;
    GtkWidget *col = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE4);
    GtkWidget *card = (GtkWidget *)lux_gtk_list_card_new(env);

    gtk_box_append(GTK_BOX(card), lux_ext_row(
        lux_locale_env_t(l, "advOpenConfig"), lux_locale_env_t(l, "advOpenConfigDesc"),
        (GtkWidget *)lux_gtk_button_new(env, lux_locale_env_t(l, "advOpenConfig"), "folder", LUX_BTN_SECONDARY, LUX_SIZE_SM, NULL, NULL)));

    GtkWidget *snap_btns = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_box_append(GTK_BOX(snap_btns), (GtkWidget *)lux_gtk_button_new(env, lux_locale_env_t(l, "advExportSnapshot"), "export", LUX_BTN_SECONDARY, LUX_SIZE_SM, NULL, NULL));
    gtk_box_append(GTK_BOX(snap_btns), (GtkWidget *)lux_gtk_button_new(env, lux_locale_env_t(l, "advImportSnapshot"), "import", LUX_BTN_SECONDARY, LUX_SIZE_SM, NULL, NULL));
    gtk_box_append(GTK_BOX(card), lux_ext_row(lux_locale_env_t(l, "advExportSnapshot"), NULL, snap_btns));

    gtk_box_append(GTK_BOX(card), lux_ext_row(
        lux_locale_env_t(l, "advResetDefaults"), lux_locale_env_t(l, "advResetDefaultsDesc"),
        (GtkWidget *)lux_gtk_button_new(env, lux_locale_env_t(l, "reset"), "refresh", LUX_BTN_DESTRUCTIVE, LUX_SIZE_SM, NULL, NULL)));
    gtk_box_append(GTK_BOX(col), card);
    return col;
}

static GtkWidget *lux_build_page_about(const LuxEnv *env) {
    const LuxLocaleEnv *l = &env->locale;
    const LuxPalette *p = env->theme.palette;
    GtkWidget *col = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE4);

    GtkWidget *hero = (GtkWidget *)lux_gtk_card_new(env, false);
    GtkWidget *hrow = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_start(hrow, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_end(hrow, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_top(hrow, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_bottom(hrow, (int)LUX_METRIC_SPACE4);
    gtk_box_append(GTK_BOX(hrow), (GtkWidget *)lux_gtk_icon_new("jvs.markMono", 36.0f, p->text_primary, false));

    GtkWidget *meta = gtk_box_new(GTK_ORIENTATION_VERTICAL, 4);
    gtk_widget_set_hexpand(meta, TRUE);
    GtkWidget *name = gtk_label_new("Lux UI Linux");
    gtk_widget_add_css_class(name, "lux-section");
    gtk_widget_set_halign(name, GTK_ALIGN_START);
    char ver[32];
    lux_locale_env_bidi_ltr("v" LUX_TOKENS_VERSION, ver, sizeof(ver));
    GtkWidget *v_lbl = gtk_label_new(ver);
    gtk_widget_add_css_class(v_lbl, "lux-mono");
    gtk_widget_add_css_class(v_lbl, "lux-sub");
    gtk_widget_set_halign(v_lbl, GTK_ALIGN_START);
    gtk_box_append(GTK_BOX(meta), name);
    gtk_box_append(GTK_BOX(meta), v_lbl);
    gtk_box_append(GTK_BOX(hrow), meta);
    gtk_box_append(GTK_BOX(hrow), (GtkWidget *)lux_gtk_badge_new(env, lux_locale_env_t(l, "aboutUpToDate"), LUX_TONE_SUCCESS));
    gtk_box_append(GTK_BOX(hero), hrow);
    gtk_box_append(GTK_BOX(col), hero);

    GtkWidget *list = (GtkWidget *)lux_gtk_list_card_new(env);
    gtk_box_append(GTK_BOX(list), lux_ext_row(
        lux_locale_env_t(l, "aboutLicense"), "MIT OR Apache-2.0",
        (GtkWidget *)lux_gtk_badge_new(env, "MIT / Apache-2.0", LUX_TONE_NEUTRAL)));
    gtk_box_append(GTK_BOX(list), lux_ext_row(
        lux_locale_env_t(l, "aboutPrivacy"), NULL,
        (GtkWidget *)lux_gtk_icon_new("shieldCheck", 18.0f, p->status_success, false)));
    gtk_box_append(GTK_BOX(list), lux_ext_row(
        lux_locale_env_t(l, "aboutSourceCode"), "GitHub",
        (GtkWidget *)lux_gtk_button_new(env, "GitHub", "thirdParty.github", LUX_BTN_SECONDARY, LUX_SIZE_SM, NULL, NULL)));
    gtk_box_append(GTK_BOX(list), lux_ext_row(
        lux_locale_env_t(l, "aboutCheckUpdates"), lux_locale_env_t(l, "aboutUpToDate"),
        (GtkWidget *)lux_gtk_button_new(env, lux_locale_env_t(l, "aboutCheckUpdates"), "refresh", LUX_BTN_PRIMARY, LUX_SIZE_SM, NULL, NULL)));
    gtk_box_append(GTK_BOX(col), list);
    return col;
}
#endif

void *lux_settings_build_pages_ext_gtk(LuxSettingsPageId id, const LuxEnv *env, const LuxSettingsCallbacks *cbs) {
#ifdef LUX_HAS_GTK4
    (void)cbs;
    if (env == NULL) return NULL;
    switch (id) {
        case LUX_SETTINGS_MCP_CLI:            return lux_build_page_mcp(env);
        case LUX_SETTINGS_SYSTEM_PERMISSIONS: return lux_build_page_permissions(env);
        case LUX_SETTINGS_ACTION_LOG:         return lux_build_page_oplog(env);
        case LUX_SETTINGS_ADVANCED:           return lux_build_page_advanced(env);
        case LUX_SETTINGS_ABOUT:              return lux_build_page_about(env);
        default:                              return NULL;
    }
#else
    (void)id; (void)env; (void)cbs;
    return NULL;
#endif
}
