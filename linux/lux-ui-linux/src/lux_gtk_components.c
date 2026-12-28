/* SPDX-License-Identifier: MIT OR Apache-2.0
 * Copyright (c) 2026 Lux UI Contributors
 *
 * lux_gtk_components.c — 14 Base Native GTK4 Components.
 * Every height, radius, and surface property comes strictly from LuxMetricsTokens.
 */

#include "lux_ui_linux.h"

#include <stddef.h>

#ifdef LUX_HAS_GTK4
#include <gtk/gtk.h>
#endif

static LuxComponentSpec g_component_specs[LUX_COMP_COUNT];
static bool g_component_specs_init = false;

static void lux_init_component_specs(const LuxMetricsTokens *m) {
    if (g_component_specs_init || m == NULL) return;

    g_component_specs[LUX_COMP_BUTTON] = (LuxComponentSpec){
        .id = LUX_COMP_BUTTON,
        .name = "Button",
        .css_class = "btn",
        .a11y_role = "button",
        .default_height_px = m->btn_height_md,
        .radius_px = m->radius_ctrl,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = false
    };
    g_component_specs[LUX_COMP_SEGMENTED_CONTROL] = (LuxComponentSpec){
        .id = LUX_COMP_SEGMENTED_CONTROL,
        .name = "SegmentedControl",
        .css_class = "seg",
        .a11y_role = "tablist",
        .default_height_px = m->seg_height,
        .radius_px = m->seg_radius,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = false
    };
    g_component_specs[LUX_COMP_SWITCH] = (LuxComponentSpec){
        .id = LUX_COMP_SWITCH,
        .name = "Switch",
        .css_class = "lux-switch",
        .a11y_role = "switch",
        .default_height_px = m->switch_h,
        .radius_px = m->radius_pill,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = false
    };
    g_component_specs[LUX_COMP_CARD] = (LuxComponentSpec){
        .id = LUX_COMP_CARD,
        .name = "Card",
        .css_class = "card",
        .a11y_role = "group",
        .default_height_px = 0,
        .radius_px = m->radius_md,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = false
    };
    g_component_specs[LUX_COMP_LIST_CARD] = (LuxComponentSpec){
        .id = LUX_COMP_LIST_CARD,
        .name = "ListCard",
        .css_class = "list-card",
        .a11y_role = "list",
        .default_height_px = 0,
        .radius_px = m->radius_md,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = false
    };
    g_component_specs[LUX_COMP_TEXT_INPUT] = (LuxComponentSpec){
        .id = LUX_COMP_TEXT_INPUT,
        .name = "TextInput",
        .css_class = "lux-input",
        .a11y_role = "textbox",
        .default_height_px = m->btn_height_md,
        .radius_px = m->radius_sm,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = false
    };
    g_component_specs[LUX_COMP_POPOVER_MENU] = (LuxComponentSpec){
        .id = LUX_COMP_POPOVER_MENU,
        .name = "PopoverMenu",
        .css_class = "pop-menu",
        .a11y_role = "menu",
        .default_height_px = 0,
        .radius_px = m->radius_md,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = true
    };
    g_component_specs[LUX_COMP_MODAL_DIALOG] = (LuxComponentSpec){
        .id = LUX_COMP_MODAL_DIALOG,
        .name = "ModalDialog",
        .css_class = "modal",
        .a11y_role = "dialog",
        .default_height_px = 0,
        .radius_px = m->radius_lg,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = true
    };
    g_component_specs[LUX_COMP_SIDE_DRAWER] = (LuxComponentSpec){
        .id = LUX_COMP_SIDE_DRAWER,
        .name = "SideDrawer",
        .css_class = "drawer",
        .a11y_role = "dialog",
        .default_height_px = 0,
        .radius_px = 0,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = true
    };
    g_component_specs[LUX_COMP_STATUS_DOT] = (LuxComponentSpec){
        .id = LUX_COMP_STATUS_DOT,
        .name = "StatusDot",
        .css_class = "sdot",
        .a11y_role = "status",
        .default_height_px = m->status_dot_px,
        .radius_px = m->radius_pill,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = false
    };
    g_component_specs[LUX_COMP_PROGRESS_BAR] = (LuxComponentSpec){
        .id = LUX_COMP_PROGRESS_BAR,
        .name = "ProgressBar",
        .css_class = "lux-progress",
        .a11y_role = "progressbar",
        .default_height_px = m->progress_bar_h,
        .radius_px = m->radius_pill,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = false
    };
    g_component_specs[LUX_COMP_TOAST] = (LuxComponentSpec){
        .id = LUX_COMP_TOAST,
        .name = "Toast",
        .css_class = "toast",
        .a11y_role = "status",
        .default_height_px = m->toast_height,
        .radius_px = m->radius_md,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = true
    };
    g_component_specs[LUX_COMP_COMMAND_PALETTE] = (LuxComponentSpec){
        .id = LUX_COMP_COMMAND_PALETTE,
        .name = "CommandPalette",
        .css_class = "modal",
        .a11y_role = "dialog",
        .default_height_px = m->btn_height_md + m->space_4,
        .radius_px = m->radius_lg,
        .opaque_surface = true,
        .requires_zero_parent_opacity_loss = true
    };
    g_component_specs[LUX_COMP_NAV_ITEM] = (LuxComponentSpec){
        .id = LUX_COMP_NAV_ITEM,
        .name = "NavItem",
        .css_class = "nav-item",
        .a11y_role = "button",
        .default_height_px = m->nav_item_height,
        .radius_px = m->radius_ctrl,
        .opaque_surface = false,
        .requires_zero_parent_opacity_loss = false
    };

    g_component_specs_init = true;
}

const LuxComponentSpec *lux_linux_component_spec(LuxComponentId id,
                                                 const LuxMetricsTokens *m) {
    const LuxMetricsTokens *metrics = (m != NULL) ? m : lux_tokens_metrics();
    lux_init_component_specs(metrics);
    if ((int)id < 0 || id >= LUX_COMP_COUNT) {
        return NULL;
    }
    return &g_component_specs[id];
}

int32_t lux_linux_button_height(LuxControlSize size, const LuxMetricsTokens *m) {
    const LuxMetricsTokens *metrics = (m != NULL) ? m : lux_tokens_metrics();
    switch (size) {
        case LUX_SIZE_XS: return metrics->btn_height_xs;
        case LUX_SIZE_SM: return metrics->btn_height_sm;
        case LUX_SIZE_MD:
        default:          return metrics->btn_height_md;
    }
}

void *lux_linux_component_create_gtk(LuxComponentId id,
                                     const char *label,
                                     LuxControlSize size,
                                     const LuxTokenSet *tokens) {
#ifdef LUX_HAS_GTK4
    const LuxMetricsTokens *m = (tokens && tokens->metrics)
                                    ? tokens->metrics
                                    : lux_tokens_metrics();
    const LuxComponentSpec *spec = lux_linux_component_spec(id, m);
    if (spec == NULL) return NULL;
    const char *text = (label != NULL) ? label : "";
    GtkWidget *w = NULL;

    switch (id) {
        case LUX_COMP_BUTTON: {
            w = gtk_button_new_with_label(text);
            gtk_widget_add_css_class(w, spec->css_class);
            if (size == LUX_SIZE_XS) gtk_widget_add_css_class(w, "xs");
            else if (size == LUX_SIZE_SM) gtk_widget_add_css_class(w, "sm");
            gtk_widget_set_size_request(w, -1, lux_linux_button_height(size, m));
            break;
        }
        case LUX_COMP_SEGMENTED_CONTROL: {
            w = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, m->seg_gap);
            gtk_widget_add_css_class(w, spec->css_class);
            gtk_widget_set_size_request(w, -1, m->seg_height);
            break;
        }
        case LUX_COMP_SWITCH: {
            w = gtk_switch_new();
            gtk_widget_add_css_class(w, spec->css_class);
            gtk_widget_set_size_request(w, m->switch_w, m->switch_h);
            break;
        }
        case LUX_COMP_CARD: {
            w = gtk_box_new(GTK_ORIENTATION_VERTICAL, m->space_3);
            gtk_widget_add_css_class(w, spec->css_class);
            break;
        }
        case LUX_COMP_LIST_CARD: {
            w = gtk_list_box_new();
            gtk_widget_add_css_class(w, spec->css_class);
            break;
        }
        case LUX_COMP_TEXT_INPUT: {
            w = gtk_entry_new();
            gtk_widget_add_css_class(w, spec->css_class);
            gtk_entry_set_placeholder_text(GTK_ENTRY(w), text);
            gtk_widget_set_size_request(w, -1, m->btn_height_md);
            break;
        }
        case LUX_COMP_POPOVER_MENU: {
            w = gtk_popover_new();
            gtk_widget_add_css_class(w, spec->css_class);
            gtk_widget_set_opacity(w, 1.0);
            break;
        }
        case LUX_COMP_MODAL_DIALOG:
        case LUX_COMP_COMMAND_PALETTE: {
            w = gtk_box_new(GTK_ORIENTATION_VERTICAL, m->space_3);
            gtk_widget_add_css_class(w, spec->css_class);
            gtk_widget_set_opacity(w, 1.0);
            int32_t target_w = (id == LUX_COMP_COMMAND_PALETTE)
                                   ? m->palette_width
                                   : m->modal_confirm_w;
            gtk_widget_set_size_request(w, target_w, -1);
            break;
        }
        case LUX_COMP_SIDE_DRAWER: {
            w = gtk_box_new(GTK_ORIENTATION_VERTICAL, m->space_3);
            gtk_widget_add_css_class(w, spec->css_class);
            gtk_widget_set_size_request(w, m->drawer_default_w, -1);
            break;
        }
        case LUX_COMP_STATUS_DOT: {
            w = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 0);
            gtk_widget_add_css_class(w, spec->css_class);
            gtk_widget_set_size_request(w, m->status_dot_px, m->status_dot_px);
            break;
        }
        case LUX_COMP_PROGRESS_BAR: {
            w = gtk_progress_bar_new();
            gtk_widget_add_css_class(w, spec->css_class);
            gtk_widget_set_size_request(w, -1, m->progress_bar_h);
            break;
        }
        case LUX_COMP_TOAST: {
            w = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, m->space_2);
            gtk_widget_add_css_class(w, spec->css_class);
            gtk_widget_set_size_request(w, -1, m->toast_height);
            break;
        }
        case LUX_COMP_NAV_ITEM: {
            w = gtk_button_new_with_label(text);
            gtk_widget_add_css_class(w, spec->css_class);
            gtk_widget_set_size_request(w, -1, m->nav_item_height);
            break;
        }
        default:
            break;
    }
    return w;
#else
    (void)id; (void)label; (void)size; (void)tokens;
    return NULL;
#endif
}
