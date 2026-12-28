#include "lux_ui_win.h"

#include "lux_layout.hpp"
#include "lux_motion.hpp"
#include "lux_single_instance.hpp"
#include "lux_tokens.hpp"

#ifdef _WIN32
#include "win32/win32_shell.hpp"
#endif

#include <algorithm>
#include <cstring>

namespace {

lux::AppBrand from_c_brand(LuxBrand b) noexcept {
    return static_cast<lux::AppBrand>(static_cast<uint8_t>(b));
}

lux::ThemeMode from_c_theme_mode(LuxThemeMode m) noexcept {
    return static_cast<lux::ThemeMode>(static_cast<uint8_t>(m));
}

lux::ResolvedTheme from_c_resolved(LuxResolvedTheme r) noexcept {
    return static_cast<lux::ResolvedTheme>(static_cast<uint8_t>(r));
}

lux::Direction from_c_dir(LuxDirection d) noexcept {
    return static_cast<lux::Direction>(static_cast<uint8_t>(d));
}

LuxColorRgba to_c_color(lux::ColorRgba c) noexcept {
    return {c.r, c.g, c.b, c.a};
}

LuxRect to_c_rect(const lux::Rect& r) noexcept {
    return {r.x, r.y, r.width, r.height};
}

} // namespace

struct LuxLayoutHandle {
    lux::ShellLayoutState state;
};

struct LuxSpringHandle {
    lux::SpringState spring;
};

struct LuxOrbHandle {
    lux::FloatingOrbMachine orb;
};

struct LuxSingleInstanceHandle {
#ifdef _WIN32
    lux::win32::SingleInstanceGuard guard;
#else
    lux::SingleInstanceSpec spec;
#endif
};

struct LuxWindowHandle {
#ifdef _WIN32
    lux::win32::NativeWindow window;
    explicit LuxWindowHandle(lux::win32::WindowConfig cfg) : window(std::move(cfg)) {}
#else
    lux::AppBrand brand = lux::AppBrand::Jvs;
    lux::ThemeMode theme_mode = lux::ThemeMode::System;
#endif
};

extern "C" {

LuxResolvedTheme lux_resolve_theme(LuxThemeMode mode, bool system_is_dark) {
    return static_cast<LuxResolvedTheme>(
        static_cast<uint8_t>(lux::resolve_theme(from_c_theme_mode(mode), system_is_dark)));
}

LuxThemeMode lux_cycle_theme_mode(LuxThemeMode mode) {
    return static_cast<LuxThemeMode>(
        static_cast<uint8_t>(lux::cycle_theme_mode(from_c_theme_mode(mode))));
}

LuxPaletteC lux_palette_for_theme(LuxResolvedTheme theme) {
    const lux::Palette& p = lux::tokens::palette_for(from_c_resolved(theme));
    LuxPaletteC out{};
    out.theme = theme;
    out.bg_canvas = to_c_color(p.bg_canvas);
    out.bg_sidebar_fallback = to_c_color(p.bg_sidebar_fallback);
    out.bg_card = to_c_color(p.bg_card);
    out.bg_card_2 = to_c_color(p.bg_card_2);
    out.bg_track = to_c_color(p.bg_track);
    out.bg_elevated = to_c_color(p.bg_elevated);
    out.seg_thumb = to_c_color(p.seg_thumb);
    out.seg_outer_border = to_c_color(p.seg_outer_border);
    out.text_primary = to_c_color(p.text_primary);
    out.text_secondary = to_c_color(p.text_secondary);
    out.text_muted = to_c_color(p.text_muted);
    out.border = to_c_color(p.border);
    out.border_strong = to_c_color(p.border_strong);
    out.switch_off = to_c_color(p.switch_off);
    out.switch_knob_off = to_c_color(p.switch_knob_off);
    out.pill_active = to_c_color(p.pill_active);
    out.pill_active_text = to_c_color(p.pill_active_text);
    out.status_green = to_c_color(p.status_green);
    out.status_blue = to_c_color(p.status_blue);
    out.status_yellow = to_c_color(p.status_yellow);
    out.status_red = to_c_color(p.status_red);
    return out;
}

float lux_hairline_px(float dpi_scale) {
    return lux::tokens::metrics::hairline_px(dpi_scale);
}

LuxLayoutHandle* lux_layout_create(LuxBrand brand, LuxDirection direction) {
    return new LuxLayoutHandle{lux::ShellLayoutState::create(from_c_brand(brand), from_c_dir(direction))};
}

void lux_layout_destroy(LuxLayoutHandle* handle) {
    delete handle;
}

void lux_layout_set_settings_mode(LuxLayoutHandle* handle, bool settings_mode) {
    if (handle != nullptr) {
        handle->state.settings_mode = settings_mode;
    }
}

void lux_layout_set_direction(LuxLayoutHandle* handle, LuxDirection direction) {
    if (handle != nullptr) {
        handle->state.direction = from_c_dir(direction);
    }
}

void lux_layout_toggle_collapse(LuxLayoutHandle* handle) {
    if (handle != nullptr) {
        handle->state.toggle_collapse();
    }
}

void lux_layout_begin_drag(LuxLayoutHandle* handle, float pointer_x) {
    if (handle != nullptr) {
        handle->state.begin_drag(pointer_x);
    }
}

void lux_layout_update_drag(LuxLayoutHandle* handle, float pointer_x, float viewport_width) {
    if (handle != nullptr) {
        handle->state.update_drag(pointer_x, viewport_width);
    }
}

void lux_layout_end_drag(LuxLayoutHandle* handle) {
    if (handle != nullptr) {
        handle->state.end_drag();
    }
}

void lux_layout_double_click_resizer(LuxLayoutHandle* handle) {
    if (handle != nullptr) {
        handle->state.double_click_resizer();
    }
}

LuxShellMetricsC lux_layout_compute(
    const LuxLayoutHandle* handle,
    float viewport_width,
    float viewport_height,
    float dpi_scale) {
    LuxShellMetricsC out{};
    if (handle == nullptr) {
        return out;
    }
    const lux::ShellLayout l = lux::compute_shell_layout(
        handle->state, viewport_width, viewport_height, dpi_scale);
    out.sidebar_rect = to_c_rect(l.sidebar_rect);
    out.resizer_rect = to_c_rect(l.resizer_hit_rect);
    out.separator_line_rect = to_c_rect(l.separator_hairline_rect);
    out.canvas_rect = to_c_rect(l.canvas_rect);
    out.caption_minimize_rect = to_c_rect(l.caption.minimize);
    out.caption_maximize_rect = to_c_rect(l.caption.maximize);
    out.caption_close_rect = to_c_rect(l.caption.close);
    out.collapsed_theme_btn_rect = to_c_rect(l.footer.collapsed_theme_btn_rect);
    out.collapsed_theme_offset_x = l.footer.collapsed_theme_offset_x;
    out.sidebar_collapsed = l.sidebar_collapsed;
    out.settings_mode = l.settings_mode;
    out.has_footer_controls = l.footer.visible;
    out.resizer_cursor = static_cast<LuxCursorKind>(static_cast<uint8_t>(l.resizer_cursor));
    return out;
}

LuxSpringHandle* lux_spring_create(float initial_value) {
    return new LuxSpringHandle{lux::SpringState(initial_value)};
}

void lux_spring_destroy(LuxSpringHandle* handle) {
    delete handle;
}

void lux_spring_set_target(LuxSpringHandle* handle, float target) {
    if (handle != nullptr) {
        handle->spring.set_target(target);
    }
}

float lux_spring_step(LuxSpringHandle* handle, float dt_sec, bool reduced_motion) {
    return handle != nullptr ? handle->spring.step(dt_sec, reduced_motion) : 0.0f;
}

bool lux_spring_is_settled(const LuxSpringHandle* handle) {
    return handle == nullptr || handle->spring.is_settled();
}

LuxSpiritPoseC lux_spirit_eval_at_ms(LuxBrand brand, uint32_t elapsed_ms, bool reduced_motion) {
    const lux::SpiritClickPose p = lux::evaluate_spirit_click(
        from_c_brand(brand), elapsed_ms, reduced_motion);
    return {
        p.primary.rotate_deg,
        p.primary.translate_x,
        p.primary.translate_y,
        p.primary.scale_x,
        p.secondary.rotate_deg,
        p.secondary.translate_x,
        p.secondary.translate_y,
        p.secondary.scale_x,
        p.is_static_rest,
    };
}

uint32_t lux_spirit_duration_ms(LuxBrand brand) {
    return lux::spirit_click_duration_ms(from_c_brand(brand));
}

LuxOrbHandle* lux_orb_create(void) {
    return new LuxOrbHandle{};
}

void lux_orb_destroy(LuxOrbHandle* handle) {
    delete handle;
}

void lux_orb_transition(LuxOrbHandle* handle, LuxOrbState next_state) {
    if (handle != nullptr) {
        handle->orb.transition(static_cast<lux::FloatingOrbState>(static_cast<uint8_t>(next_state)));
    }
}

void lux_orb_step(LuxOrbHandle* handle, uint32_t dt_ms, bool reduced_motion) {
    if (handle != nullptr) {
        handle->orb.step(dt_ms, reduced_motion);
    }
}

LuxOrbState lux_orb_current_state(const LuxOrbHandle* handle) {
    if (handle == nullptr) {
        return LUX_ORB_IDLE;
    }
    return static_cast<LuxOrbState>(static_cast<uint8_t>(handle->orb.state()));
}

bool lux_orb_needs_frame(const LuxOrbHandle* handle) {
    return handle != nullptr && handle->orb.needs_frame();
}

size_t lux_single_instance_mutex_name(LuxBrand brand, char* out_buf, size_t out_cap) {
    const lux::SingleInstanceSpec spec = lux::SingleInstanceSpec::for_brand(from_c_brand(brand));
    if (out_buf != nullptr && out_cap > 0U) {
        const size_t n = std::min(spec.mutex_name.size(), out_cap - 1U);
        std::memcpy(out_buf, spec.mutex_name.data(), n);
        out_buf[n] = '\0';
    }
    return spec.mutex_name.size();
}

LuxSingleInstanceHandle* lux_single_instance_acquire(LuxBrand brand, bool* out_already_running) {
    auto* handle = new LuxSingleInstanceHandle{};
#ifdef _WIN32
    const lux::SingleInstanceStatus st = handle->guard.acquire(from_c_brand(brand));
    const bool already = (st == lux::SingleInstanceStatus::SecondaryWokePrimary ||
                          st == lux::SingleInstanceStatus::SecondaryPrimaryNotFound);
    if (out_already_running != nullptr) {
        *out_already_running = already;
    }
    if (st != lux::SingleInstanceStatus::AcquiredPrimary) {
        delete handle;
        return nullptr;
    }
    return handle;
#else
    handle->spec = lux::SingleInstanceSpec::for_brand(from_c_brand(brand));
    if (out_already_running != nullptr) {
        *out_already_running = false;
    }
    return handle;
#endif
}

void lux_single_instance_release(LuxSingleInstanceHandle* handle) {
    delete handle;
}

LuxWindowHandle* lux_window_create(const LuxWindowConfigC* config) {
    if (config == nullptr) {
        return nullptr;
    }
#ifdef _WIN32
    lux::win32::WindowConfig cfg{};
    cfg.brand = from_c_brand(config->brand);
    cfg.theme_mode = from_c_theme_mode(config->theme_mode);
    cfg.direction = from_c_dir(config->direction);
    cfg.title = config->title_utf8 != nullptr ? config->title_utf8 : "Lux UI Windows 11";
    cfg.width = config->width > 0 ? config->width : 1040;
    cfg.height = config->height > 0 ? config->height : 680;
    cfg.enable_mica = config->enable_mica;
    cfg.enable_tray = config->enable_tray;
    auto* handle = new LuxWindowHandle(std::move(cfg));
    if (!handle->window.create()) {
        delete handle;
        return nullptr;
    }
    return handle;
#else
    auto* handle = new LuxWindowHandle{};
    handle->brand = from_c_brand(config->brand);
    handle->theme_mode = from_c_theme_mode(config->theme_mode);
    return handle;
#endif
}

void lux_window_set_theme(LuxWindowHandle* handle, LuxThemeMode mode) {
    if (handle == nullptr) {
        return;
    }
#ifdef _WIN32
    handle->window.set_theme_mode(from_c_theme_mode(mode));
#else
    handle->theme_mode = from_c_theme_mode(mode);
#endif
}

void lux_window_trigger_spirit_click(LuxWindowHandle* handle) {
    if (handle == nullptr) {
        return;
    }
#ifdef _WIN32
    handle->window.trigger_spirit_click();
#endif
}

int32_t lux_window_run_loop(LuxWindowHandle* handle) {
    if (handle == nullptr) {
        return -1;
    }
#ifdef _WIN32
    return handle->window.run_loop();
#else
    return 0;
#endif
}

void lux_window_destroy(LuxWindowHandle* handle) {
    delete handle;
}

} // extern "C"
