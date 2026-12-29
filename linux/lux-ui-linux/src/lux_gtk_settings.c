/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_settings.c — 7 Universal Settings Pages Catalog, Draggable 184px
 * Settings Split Shell (zero duplicate .sb-foot, left-aligned vector Back),
 * and Interactive Pages 1-2 (General, AI & Models).
 */

#include "lux_ui_linux.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>
#endif

static const LuxSettingsPageSpec LUX_SETTINGS_CATALOG[LUX_SETTINGS_PAGE_COUNT] = {
    { LUX_SETTINGS_GENERAL,            "general",            "settingsGeneral",  "settingsGeneral",     "settingsGeneralSubtitle",     true, true, true },
    { LUX_SETTINGS_AI_MODELS,          "ai_models",          "settingsAi",       "settingsAiModels",    "settingsAiModelsSubtitle",    true, true, true },
    { LUX_SETTINGS_MCP_CLI,            "mcp_cli",            "settingsMcp",      "settingsMcpCli",      "settingsMcpCliSubtitle",      true, true, true },
    { LUX_SETTINGS_SYSTEM_PERMISSIONS, "system_permissions", "shield",           "settingsPermissions", "settingsPermissionsSubtitle", true, true, true },
    { LUX_SETTINGS_ACTION_LOG,         "action_log",         "settingsLogs",     "settingsOpLog",       "settingsOpLogSubtitle",       true, true, true },
    { LUX_SETTINGS_ADVANCED,           "advanced",           "settingsAdvanced", "settingsAdvanced",    "settingsAdvancedSubtitle",    true, true, true },
    { LUX_SETTINGS_ABOUT,              "about",              "settingsAbout",    "settingsAbout",       "settingsAboutSubtitle",       true, true, true }
};

size_t lux_linux_settings_page_count(void) { return (size_t)LUX_SETTINGS_PAGE_COUNT; }

const LuxSettingsPageSpec *lux_linux_settings_page_get(LuxSettingsPageId id) {
    if ((int)id < 0 || id >= LUX_SETTINGS_PAGE_COUNT) return NULL;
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

const char *lux_linux_mcp_perm_i18n_key(LuxMcpPermissionLevel level) {
    switch (level) {
        case LUX_PERM_DENY_ALL:     return "permDenyAll";
        case LUX_PERM_READ_ONLY:    return "permReadOnly";
        case LUX_PERM_ASK_APPROVAL: return "permAskApproval";
        case LUX_PERM_FULL_ACCESS:  return "permFullAccess";
        default:                    return "permAskApproval";
    }
}

#ifdef LUX_HAS_GTK4
static GtkWidget *lux_settings_row(const char *title, const char *desc, GtkWidget *ctrl) {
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

typedef struct LuxLangBind { LuxSettingsCallbacks cbs; GtkWidget *pop; } LuxLangBind;
static void lux_on_lang_btn(GtkButton *btn, gpointer data) {
    (void)btn;
    LuxLangBind *b = (LuxLangBind *)data;
    if (b && b->pop) gtk_popover_popup(GTK_POPOVER(b->pop));
}
static void lux_on_lang_pick(int32_t idx, void *data) {
    LuxLangBind *b = (LuxLangBind *)data;
    if (b && b->cbs.on_locale_change && idx >= 0 && (size_t)idx < LUX_LOCALE_COUNT) {
        b->cbs.on_locale_change(LUX_LOCALES[idx].code, b->cbs.user_data);
    }
}
static void lux_on_theme_pick(int32_t idx, void *data) {
    LuxSettingsCallbacks *cbs = (LuxSettingsCallbacks *)data;
    if (cbs && cbs->on_theme_change) cbs->on_theme_change((LuxThemeMode)(idx % 3), cbs->user_data);
}

static GtkWidget *lux_build_page_general(const LuxEnv *env, const LuxSettingsCallbacks *cbs) {
    const LuxLocaleEnv *l = &env->locale;
    GtkWidget *col = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE4);
    GtkWidget *card = (GtkWidget *)lux_gtk_list_card_new(env);

    gtk_box_append(GTK_BOX(card), lux_settings_row(
        lux_locale_env_t(l, "launchAtLogin"), lux_locale_env_t(l, "launchAtLoginDesc"),
        (GtkWidget *)lux_gtk_switch_new(env, false, LUX_SWITCH_MONOCHROME, false, NULL, NULL)));
    gtk_box_append(GTK_BOX(card), lux_settings_row(
        lux_locale_env_t(l, "silentLaunchToTray"), lux_locale_env_t(l, "silentLaunchToTrayDesc"),
        (GtkWidget *)lux_gtk_switch_new(env, true, LUX_SWITCH_MONOCHROME, false, NULL, NULL)));

    const char *theme_labels[3] = {
        lux_locale_env_t(l, "themeSystem"), lux_locale_env_t(l, "themeLight"), lux_locale_env_t(l, "themeDark")
    };
    LuxSettingsCallbacks *cb_copy = NULL;
    if (cbs != NULL) {
        cb_copy = (LuxSettingsCallbacks *)calloc(1, sizeof(LuxSettingsCallbacks));
        *cb_copy = *cbs;
    }
    GtkWidget *seg = (GtkWidget *)lux_gtk_segmented_new(
        env, theme_labels, NULL, 3u, (int32_t)env->theme.mode,
        cb_copy ? lux_on_theme_pick : NULL, cb_copy);
    if (cb_copy) g_object_set_data_full(G_OBJECT(seg), "lux-theme-cb", cb_copy, free);
    gtk_box_append(GTK_BOX(card), lux_settings_row(
        lux_locale_env_t(l, "appearance"), lux_locale_env_t(l, "appearanceDesc"), seg));

    const char *cur_native = lux_locale_env_t(l, "languageSystem");
    LuxMenuItem items[LUX_LOCALE_COUNT];
    for (size_t i = 0; i < LUX_LOCALE_COUNT; ++i) {
        bool sel = (strcmp(LUX_LOCALES[i].code, l->locale_code) == 0);
        if (sel) cur_native = LUX_LOCALES[i].native_name;
        items[i] = (LuxMenuItem){
            .id = LUX_LOCALES[i].code,
            .label = (i == 0u) ? lux_locale_env_t(l, "languageSystem") : LUX_LOCALES[i].native_name,
            .icon_key = (i == 0u) ? "globe" : "translate",
            .selected = sel
        };
    }
    GtkWidget *lang_wrap = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 0);
    GtkWidget *lang_btn = (GtkWidget *)lux_gtk_button_new(env, cur_native, "chevronDown", LUX_BTN_SECONDARY, LUX_SIZE_SM, NULL, NULL);
    LuxLangBind *lb = (LuxLangBind *)calloc(1, sizeof(LuxLangBind));
    if (cbs != NULL) lb->cbs = *cbs;
    lb->pop = (GtkWidget *)lux_gtk_pop_menu_new(env, lang_btn, items, LUX_LOCALE_COUNT, lux_on_lang_pick, lb);
    g_signal_connect(lang_btn, "clicked", G_CALLBACK(lux_on_lang_btn), lb);
    g_object_set_data_full(G_OBJECT(lang_btn), "lux-lang-bind", lb, free);
    gtk_box_append(GTK_BOX(lang_wrap), lang_btn);

    gtk_box_append(GTK_BOX(card), lux_settings_row(
        lux_locale_env_t(l, "language"), lux_locale_env_t(l, "languageDesc"), lang_wrap));
    gtk_box_append(GTK_BOX(col), card);
    return col;
}

static GtkWidget *lux_build_page_ai(const LuxEnv *env) {
    const LuxLocaleEnv *l = &env->locale;
    const LuxPalette *p = env->theme.palette;
    GtkWidget *col = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE4);

    GtkWidget *top_card = (GtkWidget *)lux_gtk_list_card_new(env);
    gtk_box_append(GTK_BOX(top_card), lux_settings_row(
        lux_locale_env_t(l, "aiAssistant"), lux_locale_env_t(l, "aiAssistantDesc"),
        (GtkWidget *)lux_gtk_switch_new(env, true, LUX_SWITCH_SEMANTIC_GREEN, false, NULL, NULL)));
    gtk_box_append(GTK_BOX(top_card), lux_settings_row(
        lux_locale_env_t(l, "aiAutoFailover"), lux_locale_env_t(l, "aiAutoFailoverDesc"),
        (GtkWidget *)lux_gtk_switch_new(env, true, LUX_SWITCH_MONOCHROME, false, NULL, NULL)));
    gtk_box_append(GTK_BOX(col), top_card);

    GtkWidget *model_card = (GtkWidget *)lux_gtk_card_new(env, false);
    GtkWidget *m_row = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_start(m_row, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_end(m_row, (int)LUX_METRIC_SPACE4);
    gtk_widget_set_margin_top(m_row, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_bottom(m_row, (int)LUX_METRIC_SPACE3);
    gtk_box_append(GTK_BOX(m_row), (GtkWidget *)lux_gtk_quota_ring_new(env, 0.82f, 42.0f, LUX_TONE_SUCCESS, "82%"));

    GtkWidget *m_info = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE1);
    gtk_widget_set_hexpand(m_info, TRUE);
    GtkWidget *m_hdr = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
    gtk_box_append(GTK_BOX(m_hdr), (GtkWidget *)lux_gtk_icon_new("thirdParty.anthropic", 16.0f, p->text_primary, false));
    GtkWidget *m_name = gtk_label_new("Claude Opus / GPT-5 / Gemini 2.5");
    gtk_widget_add_css_class(m_name, "lux-body");
    gtk_box_append(GTK_BOX(m_hdr), m_name);
    gtk_box_append(GTK_BOX(m_info), m_hdr);
    GtkWidget *eff_lbl = gtk_label_new(lux_locale_env_t(l, "aiThinkingEffort"));
    gtk_widget_add_css_class(eff_lbl, "lux-muted");
    gtk_widget_set_halign(eff_lbl, GTK_ALIGN_START);
    gtk_box_append(GTK_BOX(m_info), eff_lbl);
    gtk_box_append(GTK_BOX(m_info), (GtkWidget *)lux_gtk_thinking_slider_new(env, 2, NULL, NULL));
    gtk_box_append(GTK_BOX(m_row), m_info);
    gtk_box_append(GTK_BOX(model_card), m_row);
    gtk_box_append(GTK_BOX(col), model_card);

    const char *tabs[2] = { lux_locale_env_t(l, "aiLocalTools"), lux_locale_env_t(l, "aiCloudModels") };
    gtk_box_append(GTK_BOX(col), (GtkWidget *)lux_gtk_segmented_new(env, tabs, NULL, 2u, 1, NULL, NULL));

    static const struct { const char *icon; const char *name; const char *qkey; float frac; const char *pct; LuxSemanticTone tone; } provs[4] = {
        { "thirdParty.openai",    "OpenAI",    "quotaFiveHour", 0.78f, "78%", LUX_TONE_SUCCESS },
        { "thirdParty.anthropic", "Anthropic", "quotaWeekly",   0.64f, "64%", LUX_TONE_INFO    },
        { "thirdParty.gemini",    "Gemini",    "quotaBalance",  0.91f, "91%", LUX_TONE_SUCCESS },
        { "thirdParty.ollama",    "Ollama",    "quotaRemaining",1.00f, "100%",LUX_TONE_NEUTRAL }
    };
    GtkWidget *plist = (GtkWidget *)lux_gtk_list_card_new(env);
    for (int i = 0; i < 4; ++i) {
        GtkWidget *r = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE3);
        gtk_widget_add_css_class(r, "lux-list-row");
        gtk_box_append(GTK_BOX(r), (GtkWidget *)lux_gtk_icon_new(provs[i].icon, 18.0f, p->text_primary, false));
        GtkWidget *mid = gtk_box_new(GTK_ORIENTATION_VERTICAL, 4);
        gtk_widget_set_hexpand(mid, TRUE);
        GtkWidget *top = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
        GtkWidget *pn = gtk_label_new(provs[i].name);
        gtk_widget_add_css_class(pn, "lux-body");
        gtk_box_append(GTK_BOX(top), pn);
        GtkWidget *ql = gtk_label_new(lux_locale_env_t(l, provs[i].qkey));
        gtk_widget_add_css_class(ql, "lux-muted");
        gtk_widget_set_hexpand(ql, TRUE);
        gtk_widget_set_halign(ql, GTK_ALIGN_START);
        gtk_box_append(GTK_BOX(top), ql);
        char iso[24];
        lux_locale_env_bidi_ltr(provs[i].pct, iso, sizeof(iso));
        GtkWidget *pl = gtk_label_new(iso);
        gtk_widget_add_css_class(pl, "lux-mono");
        gtk_widget_add_css_class(pl, "lux-sub");
        gtk_box_append(GTK_BOX(top), pl);
        gtk_box_append(GTK_BOX(mid), top);
        gtk_box_append(GTK_BOX(mid), (GtkWidget *)lux_gtk_progress_bar_new(env, provs[i].frac, provs[i].tone));
        gtk_box_append(GTK_BOX(r), mid);
        gtk_box_append(GTK_BOX(plist), r);
    }
    gtk_box_append(GTK_BOX(col), plist);
    return col;
}
#endif

void *lux_linux_settings_build_gtk(LuxSettingsPageId id, const LuxEnv *env, const LuxSettingsCallbacks *cbs) {
#ifdef LUX_HAS_GTK4
    const LuxSettingsPageSpec *page = lux_linux_settings_page_get(id);
    if (page == NULL || env == NULL) return NULL;
    const LuxLocaleEnv *l = &env->locale;

    GtkWidget *root = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0);
    gtk_widget_add_css_class(root, "settings-main");
    gtk_widget_set_hexpand(root, TRUE);
    gtk_widget_set_vexpand(root, TRUE);

    GtkWidget *cap = (GtkWidget *)lux_gtk_caption_bar_new(env);
    if (cap != NULL) gtk_box_append(GTK_BOX(root), cap);

    GtkWidget *header = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE1);
    gtk_widget_set_margin_start(header, (int)LUX_METRIC_SPACE6);
    gtk_widget_set_margin_end(header, (int)LUX_METRIC_SPACE6);
    gtk_widget_set_margin_top(header, (int)LUX_METRIC_SPACE1);
    gtk_widget_set_margin_bottom(header, (int)LUX_METRIC_SPACE4);

    GtkWidget *title = gtk_label_new(lux_locale_env_t(l, page->title_i18n_key));
    gtk_widget_add_css_class(title, "lux-title");
    gtk_widget_set_halign(title, GTK_ALIGN_START);
    GtkWidget *sub = gtk_label_new(lux_locale_env_t(l, page->subtitle_i18n_key));
    gtk_widget_add_css_class(sub, "lux-sub");
    gtk_widget_set_halign(sub, GTK_ALIGN_START);
    gtk_box_append(GTK_BOX(header), title);
    gtk_box_append(GTK_BOX(header), sub);
    gtk_box_append(GTK_BOX(root), header);

    GtkWidget *scroll = gtk_scrolled_window_new();
    gtk_widget_set_vexpand(scroll, TRUE);
    GtkWidget *body = NULL;
    if (id == LUX_SETTINGS_GENERAL) body = lux_build_page_general(env, cbs);
    else if (id == LUX_SETTINGS_AI_MODELS) body = lux_build_page_ai(env);
    else body = (GtkWidget *)lux_settings_build_pages_ext_gtk(id, env, cbs);

    if (body != NULL) {
        gtk_widget_set_margin_start(body, (int)LUX_METRIC_SPACE6);
        gtk_widget_set_margin_end(body, (int)LUX_METRIC_SPACE6);
        gtk_widget_set_margin_bottom(body, (int)LUX_METRIC_SPACE6);
        gtk_scrolled_window_set_child(GTK_SCROLLED_WINDOW(scroll), body);
    }
    gtk_box_append(GTK_BOX(root), scroll);
    return root;
#else
    (void)id; (void)env; (void)cbs;
    return NULL;
#endif
}

#ifdef LUX_HAS_GTK4
typedef struct LuxSettingsSplitBind { LuxShellState *shell; GtkWidget *sidebar; LuxSettingsCallbacks cbs; } LuxSettingsSplitBind;
static void lux_ssb_drag(int32_t dx, void *data) {
    LuxSettingsSplitBind *b = (LuxSettingsSplitBind *)data;
    lux_linux_shell_drag_settings(b->shell, dx);
    gtk_widget_set_size_request(b->sidebar, b->shell->settings_sidebar_w, -1);
}
static void lux_ssb_dbl(void *data) {
    LuxSettingsSplitBind *b = (LuxSettingsSplitBind *)data;
    lux_linux_shell_double_click_settings(b->shell);
    gtk_widget_set_size_request(b->sidebar, b->shell->settings_sidebar_w, -1);
}
typedef struct LuxPageBtnBind { LuxSettingsCallbacks cbs; LuxSettingsPageId id; } LuxPageBtnBind;
static void lux_on_page_btn(void *data) {
    LuxPageBtnBind *b = (LuxPageBtnBind *)data;
    if (b && b->cbs.on_page_select) b->cbs.on_page_select(b->id, b->cbs.user_data);
}
#endif

void *lux_linux_settings_split_create_gtk(LuxShellState *shell, const LuxEnv *env,
                                          LuxSettingsPageId active_page,
                                          const LuxSettingsCallbacks *cbs) {
#ifdef LUX_HAS_GTK4
    if (shell == NULL || env == NULL) return NULL;
    GtkWidget *root = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 0);
    gtk_widget_set_direction(root, env->locale.is_rtl ? GTK_TEXT_DIR_RTL : GTK_TEXT_DIR_LTR);

    GtkWidget *sb = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE1);
    gtk_widget_add_css_class(sb, "settings-sb");
    gtk_widget_set_size_request(sb, shell->settings_sidebar_w, -1);

    GtkWidget *inner = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE1);
    gtk_widget_set_margin_start(inner, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_end(inner, (int)LUX_METRIC_SPACE2);
    gtk_widget_set_margin_top(inner, (int)LUX_METRIC_SPACE3);
    gtk_widget_set_margin_bottom(inner, (int)LUX_METRIC_SPACE3);

    GtkWidget *back_btn = (GtkWidget *)lux_gtk_nav_item_new(
        env, "back", lux_locale_env_t(&env->locale, "back"), false, false,
        cbs ? cbs->on_back : NULL, cbs ? cbs->user_data : NULL);
    gtk_widget_set_margin_bottom(back_btn, (int)LUX_METRIC_SPACE2);
    gtk_box_append(GTK_BOX(inner), back_btn);

    for (size_t i = 0; i < LUX_SETTINGS_PAGE_COUNT; ++i) {
        const LuxSettingsPageSpec *pg = &LUX_SETTINGS_CATALOG[i];
        LuxPageBtnBind *pb = (LuxPageBtnBind *)calloc(1, sizeof(LuxPageBtnBind));
        if (cbs != NULL) pb->cbs = *cbs;
        pb->id = pg->id;
        GtkWidget *nav = (GtkWidget *)lux_gtk_nav_item_new(
            env, pg->icon_key, lux_locale_env_t(&env->locale, pg->title_i18n_key),
            pg->id == active_page, false, lux_on_page_btn, pb);
        g_object_set_data_full(G_OBJECT(nav), "lux-pg-bind", pb, free);
        gtk_box_append(GTK_BOX(inner), nav);
    }
    gtk_box_append(GTK_BOX(sb), inner);

    LuxSettingsSplitBind *sbind = (LuxSettingsSplitBind *)calloc(1, sizeof(LuxSettingsSplitBind));
    sbind->shell = shell; sbind->sidebar = sb;
    if (cbs != NULL) sbind->cbs = *cbs;
    GtkWidget *resizer = (GtkWidget *)lux_gtk_resizer_new(env, lux_ssb_drag, lux_ssb_dbl, sbind);
    g_object_set_data_full(G_OBJECT(root), "lux-ssb", sbind, free);

    GtkWidget *page_view = (GtkWidget *)lux_linux_settings_build_gtk(active_page, env, cbs);
    gtk_box_append(GTK_BOX(root), sb);
    gtk_box_append(GTK_BOX(root), resizer);
    if (page_view != NULL) gtk_box_append(GTK_BOX(root), page_view);
    return root;
#else
    (void)shell; (void)env; (void)active_page; (void)cbs;
    return NULL;
#endif
}
