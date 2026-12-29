/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_slots.c — 7 App-Specific Native Linux Business Slots
 * (ori · emo · flx · mgo · sen · jvs · neo) integrating WebKitGTK,
 * GtkGLArea, IBus IME hooks, and GtkOverlay surfaces.
 */

#include "lux_ui_linux.h"

#include <stddef.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>
#ifdef LUX_HAS_WEBKITGTK
#include <webkit/webkit.h>
#endif
#endif

static const LuxNativeSlotSpec LUX_NATIVE_SLOTS[LUX_APP_COUNT] = {
    {
        .app = LUX_APP_ORI,
        .app_name = "ori",
        .slot_id = "ori.ibus_candidate_overlay",
        .gtk_widget_type = "GtkOverlay+IBus",
        .backend = LUX_SLOT_IBUS_OVERLAY,
        .uses_webkitgtk = false,
        .uses_glarea = false,
        .uses_ibus = true,
        .uses_overlay = true,
        .opaque_canvas_required = true
    },
    {
        .app = LUX_APP_EMO,
        .app_name = "emo",
        .slot_id = "emo.stream_handoff_overlay",
        .gtk_widget_type = "GtkOverlay+GtkListView",
        .backend = LUX_SLOT_LIST_OVERLAY,
        .uses_webkitgtk = false,
        .uses_glarea = false,
        .uses_ibus = false,
        .uses_overlay = true,
        .opaque_canvas_required = true
    },
    {
        .app = LUX_APP_FLX,
        .app_name = "flx",
        .slot_id = "flx.topology_glarea",
        .gtk_widget_type = "GtkGLArea",
        .backend = LUX_SLOT_GLAREA,
        .uses_webkitgtk = false,
        .uses_glarea = true,
        .uses_ibus = false,
        .uses_overlay = false,
        .opaque_canvas_required = true
    },
    {
        .app = LUX_APP_MGO,
        .app_name = "mgo",
        .slot_id = "mgo.mirror_glarea_hud",
        .gtk_widget_type = "GtkOverlay+GtkGLArea",
        .backend = LUX_SLOT_GLAREA_HUD,
        .uses_webkitgtk = false,
        .uses_glarea = true,
        .uses_ibus = false,
        .uses_overlay = true,
        .opaque_canvas_required = true
    },
    {
        .app = LUX_APP_SEN,
        .app_name = "sen",
        .slot_id = "sen.browser_webkitgtk",
        .gtk_widget_type = "WebKitWebView",
        .backend = LUX_SLOT_WEBKITGTK,
        .uses_webkitgtk = true,
        .uses_glarea = false,
        .uses_ibus = false,
        .uses_overlay = false,
        .opaque_canvas_required = true
    },
    {
        .app = LUX_APP_JVS,
        .app_name = "jvs",
        .slot_id = "jvs.orb_composer_overlay",
        .gtk_widget_type = "GtkOverlay+GtkGLArea",
        .backend = LUX_SLOT_ORB_OVERLAY,
        .uses_webkitgtk = false,
        .uses_glarea = true,
        .uses_ibus = false,
        .uses_overlay = true,
        .opaque_canvas_required = true
    },
    {
        .app = LUX_APP_NEO,
        .app_name = "neo",
        .slot_id = "neo.graph_inspector_overlay",
        .gtk_widget_type = "GtkOverlay+GtkGLArea",
        .backend = LUX_SLOT_GRAPH_OVERLAY,
        .uses_webkitgtk = false,
        .uses_glarea = true,
        .uses_ibus = false,
        .uses_overlay = true,
        .opaque_canvas_required = true
    }
};

const LuxNativeSlotSpec *lux_linux_slot_spec_get(LuxAppId app) {
    if ((int)app < 0 || app >= LUX_APP_COUNT) return NULL;
    return &LUX_NATIVE_SLOTS[app];
}

void *lux_linux_slot_mount_gtk(LuxAppId app, const LuxEnv *env) {
#ifdef LUX_HAS_GTK4
    const LuxNativeSlotSpec *spec = lux_linux_slot_spec_get(app);
    if (spec == NULL || env == NULL || env->theme.palette == NULL) return NULL;

    switch (spec->backend) {
        case LUX_SLOT_WEBKITGTK: {
#ifdef LUX_HAS_WEBKITGTK
            GtkWidget *web = webkit_web_view_new();
            char bg_css[40];
            lux_rgba_to_css(env->theme.palette->bg_canvas, bg_css, sizeof(bg_css));
            GdkRGBA bg;
            if (gdk_rgba_parse(&bg, bg_css)) {
                webkit_web_view_set_background_color(WEBKIT_WEB_VIEW(web), &bg);
            }
            gtk_widget_set_hexpand(web, TRUE);
            gtk_widget_set_vexpand(web, TRUE);
            return web;
#else
            GtkWidget *fallback = gtk_box_new(GTK_ORIENTATION_VERTICAL, (int)LUX_METRIC_SPACE2);
            gtk_widget_add_css_class(fallback, "card");
            gtk_box_append(GTK_BOX(fallback), gtk_label_new(spec->slot_id));
            return fallback;
#endif
        }
        case LUX_SLOT_GLAREA: {
            GtkWidget *gl = gtk_gl_area_new();
            gtk_widget_set_hexpand(gl, TRUE);
            gtk_widget_set_vexpand(gl, TRUE);
            return gl;
        }
        case LUX_SLOT_GLAREA_HUD:
        case LUX_SLOT_ORB_OVERLAY:
        case LUX_SLOT_GRAPH_OVERLAY: {
            GtkWidget *ov = gtk_overlay_new();
            GtkWidget *gl = gtk_gl_area_new();
            GtkWidget *hud = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
            gtk_widget_add_css_class(hud, "toast");
            gtk_widget_set_halign(hud, GTK_ALIGN_CENTER);
            gtk_widget_set_valign(hud, GTK_ALIGN_END);
            gtk_widget_set_margin_bottom(hud, (int)LUX_METRIC_SPACE4);
            gtk_overlay_set_child(GTK_OVERLAY(ov), gl);
            gtk_overlay_add_overlay(GTK_OVERLAY(ov), hud);
            return ov;
        }
        case LUX_SLOT_IBUS_OVERLAY: {
            GtkWidget *ov = gtk_overlay_new();
            GtkWidget *im_host = (GtkWidget *)lux_gtk_text_input_new(
                env, lux_locale_env_t(&env->locale, "search"), NULL, true, false);
            GtkWidget *cand = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
            gtk_widget_add_css_class(cand, "pop-menu");
            gtk_widget_set_opacity(cand, 1.0);
            gtk_overlay_set_child(GTK_OVERLAY(ov), im_host);
            gtk_overlay_add_overlay(GTK_OVERLAY(ov), cand);
            return ov;
        }
        case LUX_SLOT_LIST_OVERLAY:
        default: {
            GtkWidget *ov = gtk_overlay_new();
            GtkWidget *list = (GtkWidget *)lux_gtk_list_card_new(env);
            GtkWidget *bar = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, (int)LUX_METRIC_SPACE2);
            gtk_widget_add_css_class(bar, "toast");
            gtk_widget_set_valign(bar, GTK_ALIGN_END);
            gtk_overlay_set_child(GTK_OVERLAY(ov), list);
            gtk_overlay_add_overlay(GTK_OVERLAY(ov), bar);
            return ov;
        }
    }
#else
    (void)app;
    (void)env;
    return NULL;
#endif
}
