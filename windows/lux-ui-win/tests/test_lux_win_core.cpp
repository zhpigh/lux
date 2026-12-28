// Clean-room MIT / Apache-2.0 — Comprehensive C++20 & C ABI Unit Tests.
// Runnable directly on macOS/Linux via clang++ -std=c++20 (0 warnings, headless).

#include "lux_components.hpp"
#include "lux_layout.hpp"
#include "lux_motion.hpp"
#include "lux_single_instance.hpp"
#include "lux_tokens.hpp"
#include "lux_ui_win.h"

#include <cmath>
#include <cstring>
#include <iostream>
#include <string>

namespace {

int g_failures = 0;

void expect_true(bool cond, const char* expr, int line) {
    if (!cond) {
        std::cerr << "[FAIL] line " << line << ": " << expr << "\n";
        ++g_failures;
    }
}

void expect_near(float a, float b, float eps, const char* expr, int line) {
    if (std::fabs(a - b) > eps) {
        std::cerr << "[FAIL] line " << line << ": " << expr << " got=" << a << " expected=" << b << "\n";
        ++g_failures;
    }
}

#define EXPECT_TRUE(x) expect_true((x), #x, __LINE__)
#define EXPECT_NEAR(a, b, eps) expect_near((a), (b), (eps), #a " ~= " #b, __LINE__)

void test_tokens_ssot() {
    using namespace lux;
    const Palette& dark = tokens::kDarkPalette;
    const Palette& light = tokens::kLightPalette;

    // Exact Dark sRGB constants.
    EXPECT_TRUE(dark.bg_canvas == ColorRgba::rgb(0x0A, 0x0A, 0x0A));
    EXPECT_TRUE(dark.bg_canvas.is_opaque());
    EXPECT_TRUE(dark.bg_sidebar_fallback == ColorRgba::rgb(0x11, 0x11, 0x11));
    EXPECT_TRUE(dark.sidebar_surface(true) == ColorRgba::transparent());
    EXPECT_TRUE(dark.sidebar_surface(false) == dark.bg_sidebar_fallback);
    EXPECT_TRUE(dark.bg_card == ColorRgba::rgb(0x16, 0x16, 0x16));
    EXPECT_TRUE(dark.bg_card_2 == ColorRgba::rgb(0x1F, 0x1F, 0x1F));
    EXPECT_TRUE(dark.bg_track == ColorRgba::rgb(0x0E, 0x0E, 0x0E));
    EXPECT_TRUE(dark.bg_elevated == ColorRgba::rgb(0x22, 0x22, 0x24));
    EXPECT_TRUE(dark.bg_elevated.is_opaque());
    EXPECT_TRUE(dark.seg_thumb == ColorRgba::rgb(0x2A, 0x2A, 0x2A));
    EXPECT_TRUE(dark.text_primary == ColorRgba::rgb(0xF5, 0xF5, 0xF5));
    EXPECT_TRUE(dark.text_secondary == ColorRgba::rgb(0xB5, 0xB5, 0xB5));
    EXPECT_TRUE(dark.text_muted == ColorRgba::rgb(0x88, 0x88, 0x88));
    EXPECT_TRUE(dark.switch_knob_off == ColorRgba::rgb(0x9A, 0x9A, 0x9A));
    EXPECT_TRUE(dark.pill_active == ColorRgba::rgb(0xF5, 0xF5, 0xF5));
    EXPECT_TRUE(dark.pill_active_text == ColorRgba::rgb(0x0A, 0x0A, 0x0A));
    EXPECT_TRUE(dark.status_green == ColorRgba::rgb(0x30, 0xD1, 0x58));
    EXPECT_TRUE(dark.status_blue == ColorRgba::rgb(0x64, 0xD2, 0xFF));
    EXPECT_TRUE(dark.status_yellow == ColorRgba::rgb(0xFF, 0xD6, 0x0A));
    EXPECT_TRUE(dark.status_red == ColorRgba::rgb(0xFF, 0x45, 0x3A));

    // Exact Light sRGB constants.
    EXPECT_TRUE(light.bg_canvas == ColorRgba::rgb(0xFA, 0xFA, 0xFB));
    EXPECT_TRUE(light.bg_canvas.is_opaque());
    EXPECT_TRUE(light.bg_sidebar_fallback == ColorRgba::rgb(0xF6, 0xF7, 0xF9));
    EXPECT_TRUE(light.bg_card == ColorRgba::rgb(0xFF, 0xFF, 0xFF));
    EXPECT_TRUE(light.bg_elevated == ColorRgba::rgb(0xFF, 0xFF, 0xFF));
    EXPECT_TRUE(light.bg_elevated.is_opaque());
    EXPECT_TRUE(light.bg_track == ColorRgba::rgb(0xEC, 0xEE, 0xF2));
    EXPECT_TRUE(light.text_primary == ColorRgba::rgb(0x0F, 0x11, 0x15));
    EXPECT_TRUE(light.text_secondary == ColorRgba::rgb(0x45, 0x4B, 0x54));
    EXPECT_TRUE(light.text_muted == ColorRgba::rgb(0x68, 0x70, 0x7C));
    EXPECT_TRUE(light.pill_active == ColorRgba::rgb(0x11, 0x13, 0x18));
    EXPECT_TRUE(light.pill_active_text == ColorRgba::rgb(0xFF, 0xFF, 0xFF));
    EXPECT_TRUE(light.status_green == ColorRgba::rgb(0x24, 0x8A, 0x3D));
    EXPECT_TRUE(light.status_blue == ColorRgba::rgb(0x00, 0x71, 0xE3));
    EXPECT_TRUE(light.status_yellow == ColorRgba::rgb(0xB2, 0x50, 0x00));
    EXPECT_TRUE(light.status_red == ColorRgba::rgb(0xD7, 0x00, 0x15));

    EXPECT_TRUE(tokens::kDestructiveFg.is_opaque());
    EXPECT_TRUE(tokens::kOverlayShadowSoft.a < tokens::kOverlayShadowMd.a);
    EXPECT_TRUE(tokens::kOverlayShadowMd.a < tokens::kOverlayShadowLg.a);

    // Hairline & zero thick border gate.
    EXPECT_NEAR(tokens::metrics::hairline_px(1.0f), 1.0f, 1e-4f);
    EXPECT_NEAR(tokens::metrics::hairline_px(1.75f), 1.0f, 1e-4f);
    EXPECT_NEAR(tokens::metrics::hairline_px(2.0f), 0.5f, 1e-4f);
    EXPECT_TRUE(tokens::metrics::is_valid_control_border(0.5f, false));
    EXPECT_TRUE(tokens::metrics::is_valid_control_border(1.0f, false));
    EXPECT_TRUE(!tokens::metrics::is_valid_control_border(1.5f, false));
    EXPECT_TRUE(tokens::metrics::is_valid_control_border(2.0f, true));
}

void test_layout_sidebar_rtl_and_hidpi() {
    using namespace lux;

    // 1. Main sidebar default 156px, drag clamp 118..240, auto-collapse < 96 -> 72px, dblclick reset.
    ShellLayoutState st = ShellLayoutState::create(AppBrand::Jvs, Direction::Ltr);
    ShellLayout lay = compute_shell_layout(st, 1000.0f, 700.0f, 2.0f);
    EXPECT_NEAR(lay.sidebar_rect.width, 156.0f, 1e-3f);
    EXPECT_NEAR(lay.canvas_rect.x, 156.0f, 1e-3f);
    EXPECT_NEAR(lay.canvas_rect.width, 844.0f, 1e-3f);
    EXPECT_NEAR(lay.canvas_margin, 0.0f, 1e-4f);
    EXPECT_NEAR(lay.canvas_radius, 0.0f, 1e-4f);
    EXPECT_NEAR(lay.resizer_hit_rect.width, 6.0f, 1e-3f);
    EXPECT_NEAR(lay.resizer_hit_rect.x, 153.0f, 1e-3f);
    EXPECT_TRUE(lay.resizer_cursor == CursorKind::EwResize);
    EXPECT_TRUE(lay.footer.visible && lay.footer.show_theme_segmented);

    // Drag to < 96px auto-collapses to 72px and keeps centered theme button (offsetX == 0).
    st.begin_drag(156.0f);
    EXPECT_TRUE(st.transitions_disabled());
    st.update_drag(80.0f, 1000.0f);
    st.end_drag();
    lay = compute_shell_layout(st, 1000.0f, 700.0f, 2.0f);
    EXPECT_TRUE(lay.sidebar_collapsed);
    EXPECT_NEAR(lay.sidebar_rect.width, 72.0f, 1e-3f);
    EXPECT_TRUE(lay.footer.visible && lay.footer.show_collapsed_theme_btn);
    EXPECT_NEAR(lay.footer.collapsed_theme_offset_x, 0.0f, 1e-4f);
    EXPECT_NEAR(lay.footer.collapsed_theme_btn_rect.width, 36.0f, 1e-3f);

    // Double click resets to 156px expanded.
    st.double_click_resizer();
    lay = compute_shell_layout(st, 1000.0f, 700.0f, 2.0f);
    EXPECT_TRUE(!lay.sidebar_collapsed);
    EXPECT_NEAR(lay.sidebar_rect.width, 156.0f, 1e-3f);

    // 2. Settings sidebar: default 184px (emo 204px), drag 156..260, NO duplicate footer controls.
    st.settings_mode = true;
    lay = compute_shell_layout(st, 1000.0f, 700.0f, 2.0f);
    EXPECT_NEAR(lay.sidebar_rect.width, 184.0f, 1e-3f);
    EXPECT_TRUE(!lay.footer.visible);
    st.begin_drag(184.0f);
    st.update_drag(340.0f, 1000.0f);
    st.end_drag();
    EXPECT_NEAR(st.active_sidebar_width(), 260.0f, 1e-3f);
    st.double_click_resizer();
    EXPECT_NEAR(st.active_sidebar_width(), 184.0f, 1e-3f);

    ShellLayoutState emo_st = ShellLayoutState::create(AppBrand::Emo, Direction::Ltr);
    emo_st.settings_mode = true;
    EXPECT_NEAR(emo_st.active_sidebar_width(), 204.0f, 1e-3f);

    // 3. RTL full mirroring: canvas on left, sidebar on right, caption [× □ —] top-left, drag inverted.
    ShellLayoutState rtl = ShellLayoutState::create(AppBrand::Jvs, Direction::Rtl);
    ShellLayout rtl_lay = compute_shell_layout(rtl, 1000.0f, 700.0f, 2.0f);
    EXPECT_NEAR(rtl_lay.canvas_rect.x, 0.0f, 1e-3f);
    EXPECT_NEAR(rtl_lay.canvas_rect.width, 844.0f, 1e-3f);
    EXPECT_NEAR(rtl_lay.sidebar_rect.x, 844.0f, 1e-3f);
    EXPECT_NEAR(rtl_lay.caption.close.x, 0.0f, 1e-3f);
    EXPECT_NEAR(rtl_lay.caption.maximize.x, 46.0f, 1e-3f);
    EXPECT_NEAR(rtl_lay.caption.minimize.x, 92.0f, 1e-3f);
    rtl.begin_drag(844.0f);
    rtl.update_drag(804.0f, 1000.0f); // Moving left widens RTL right sidebar by +40px -> 196px.
    rtl.end_drag();
    EXPECT_NEAR(rtl.active_sidebar_width(), 196.0f, 1e-3f);

    // 4. 175% HiDPI narrow viewport flex row `min-width: 0` overflow protection.
    const Rect narrow_bar{0.0f, 0.0f, 360.0f, 28.0f};
    const auto cells = compute_flex_row(
        narrow_bar,
        {{220.0f, 1.0f, 1.0f, 0.0f}, {200.0f, 0.0f, 1.0f, 0.0f}, {120.0f, 0.0f, 1.0f, 0.0f}},
        8.0f,
        Direction::Ltr);
    EXPECT_TRUE(cells.size() == 3U);
    EXPECT_TRUE(cells.back().right() <= narrow_bar.right() + 0.01f);
}

void test_components_ssot() {
    using namespace lux;
    const Palette& dark = tokens::kDarkPalette;
    const Palette& light = tokens::kLightPalette;

    // SegmentedControl: exact 28px height, 0.5px Retina outer hairline, 0px inner thumb border.
    RenderList list{};
    LuxSegmentedControl seg{};
    seg.bounds = {20.0f, 20.0f, 180.0f, 40.0f}; // Even if caller passes 40, SSOT locks 28px!
    seg.labels = {"Nodes", "Rules"};
    seg.active_index = 1U;
    seg.emit(list, dark, 2.0f);
    EXPECT_TRUE(list.commands.size() >= 4U);
    EXPECT_NEAR(list.commands[0].rect.height, 28.0f, 1e-4f);
    EXPECT_NEAR(list.commands[0].border.width, 0.5f, 1e-4f);
    EXPECT_TRUE(list.commands[2].kind == CmdKind::FillRoundedRect);
    EXPECT_NEAR(list.commands[2].border.width, 0.0f, 1e-4f);
    EXPECT_TRUE(list.commands[2].fill == dark.seg_thumb);

    // Buttons 24/28/32/36 + loading zero-CLS width lock.
    LuxButton b_xs{1, {0, 0, 80, 99}, "Run", ButtonVariant::Secondary, ButtonSize::Xs};
    LuxButton b_sm{2, {0, 0, 80, 99}, "Add", ButtonVariant::Secondary, ButtonSize::Sm};
    LuxButton b_md{3, {0, 0, 120, 99}, "Save", ButtonVariant::Primary, ButtonSize::Md, InteractionState::Loading};
    EXPECT_NEAR(b_xs.fixed_height(), 24.0f, 1e-4f);
    EXPECT_NEAR(b_sm.fixed_height(), 28.0f, 1e-4f);
    EXPECT_NEAR(b_md.fixed_height(), 32.0f, 1e-4f);
    EXPECT_TRUE(!b_md.can_activate());
    list.clear();
    b_md.emit(list, dark, 2.0f);
    EXPECT_NEAR(list.commands[0].rect.width, 120.0f, 1e-4f);

    // Switch standard 36x20, RTL mirroring.
    LuxSwitch sw_ltr{4, 10.0f, 10.0f, true, SwitchSize::Standard, InteractionState::Default, Direction::Ltr};
    LuxSwitch sw_rtl{5, 10.0f, 10.0f, true, SwitchSize::Standard, InteractionState::Default, Direction::Rtl};
    EXPECT_NEAR(sw_ltr.track_rect().width, 36.0f, 1e-4f);
    EXPECT_NEAR(sw_ltr.track_rect().height, 20.0f, 1e-4f);
    EXPECT_TRUE(sw_ltr.knob_rect().x > sw_rtl.knob_rect().x);

    // PopMenu: 100% opaque (#222224 / #FFFFFF), backdrop_blur=false, opacity=1.0, upward caret + clip.
    LuxPopMenu pop{};
    pop.viewport = {0.0f, 0.0f, 800.0f, 600.0f};
    pop.items = {{1, "Copy", "Ctrl+C", false, false}, {2, "Delete", "", true, false}};
    pop.open_for({200.0f, 100.0f, 80.0f, 28.0f});
    pop.move_selection(1);
    EXPECT_TRUE(pop.highlighted_index == 1U);
    list.clear();
    pop.emit(list, dark, 2.0f);
    EXPECT_TRUE(list.commands[0].fill == dark.bg_elevated);
    EXPECT_TRUE(list.commands[0].fill.is_opaque());
    EXPECT_NEAR(list.commands[0].opacity, 1.0f, 1e-5f);
    EXPECT_TRUE(!list.commands[0].backdrop_blur);
    EXPECT_TRUE(list.commands[1].kind == CmdKind::PopCaret);
    EXPECT_NEAR(list.commands[1].caret_tip_x, 240.0f, 1e-3f);
    EXPECT_TRUE(list.commands[2].kind == CmdKind::PushClip);

    // Modal dirty form guards scrim click while Esc still closes; 100% opaque Light #FFFFFF.
    LuxModal modal{};
    modal.open = true;
    modal.dirty_form = true;
    modal.title = "Edit Profile";
    EXPECT_TRUE(!modal.handle_scrim_click());
    list.clear();
    modal.emit(list, light, {0, 0, 1000, 700}, 2.0f);
    EXPECT_TRUE(list.commands[1].fill == light.bg_elevated && list.commands[1].fill.is_opaque());
    EXPECT_TRUE(modal.handle_escape());
    EXPECT_TRUE(!modal.open);

    // ToastStack: max 3 visible, fit-content <= 420px, zero app logo, hover pauses expiry.
    LuxToastStack toasts{};
    for (uint32_t i = 0; i < 5; ++i) {
        toasts.push({i, "Saved settings", StatusTone::Success, 1000U, i == 4, false});
    }
    EXPECT_TRUE(toasts.entries.size() == 3U);
    EXPECT_TRUE(!toasts.show_app_logo);
    toasts.tick(1200U);
    EXPECT_TRUE(toasts.entries.size() == 1U); // Hovered toast survives.

    // Tooltip 300ms delay.
    LuxTooltip tip{"Refresh nodes", {100, 100, 28, 28}, false, 0};
    tip.set_hovering(true, {100, 100, 28, 28});
    tip.tick(200U);
    EXPECT_TRUE(!tip.is_visible());
    tip.tick(100U);
    EXPECT_TRUE(tip.is_visible());
}

void test_motion_physics_and_orb() {
    using namespace lux;

    // 1. Critically damped spring (stiffness=420, damping=34, mass=0.9).
    SpringState spring(0.0f);
    spring.set_target(1.0f);
    float peak = 0.0f;
    for (int i = 0; i < 120; ++i) {
        const float v = spring.step(1.0f / 60.0f, false);
        peak = std::max(peak, v);
    }
    EXPECT_TRUE(spring.is_settled());
    EXPECT_NEAR(spring.value(), 1.0f, 1e-3f);
    EXPECT_TRUE(peak < 1.05f); // Critically damped: no bouncy overshoot.

    // Reduced motion snaps immediately.
    SpringState rm(0.0f);
    rm.set_target(10.0f);
    EXPECT_NEAR(rm.step(0.016f, true), 10.0f, 1e-4f);
    EXPECT_TRUE(rm.is_settled());

    // 2. Spirit click 380ms Baize keyframes + 10-frame sampler + 1.2s throttle.
    EXPECT_TRUE(spirit_click_duration_ms(AppBrand::Jvs) == 380U);
    EXPECT_TRUE(spirit_click_duration_ms(AppBrand::Ori) == 400U);
    EXPECT_TRUE(spirit_click_duration_ms(AppBrand::Flx) == 420U);

    const SpiritClickPose p0 = evaluate_spirit_click(AppBrand::Jvs, 0U, false);
    const SpiritClickPose p_peak = evaluate_spirit_click(AppBrand::Jvs, 129U, false); // ~34%
    const SpiritClickPose p_end = evaluate_spirit_click(AppBrand::Jvs, 380U, false);
    EXPECT_TRUE(p0.is_static_rest);
    EXPECT_TRUE(!p_peak.is_static_rest);
    EXPECT_NEAR(p_peak.primary.rotate_deg, -4.0f, 0.25f);
    EXPECT_NEAR(p_peak.primary.translate_y, -4.0f, 0.25f);
    EXPECT_TRUE(p_end.is_static_rest);

    const auto win_frames = sample_spirit_win_icon_frames(AppBrand::Jvs, false);
    EXPECT_TRUE(win_frames.front().is_static_rest);
    EXPECT_TRUE(win_frames.back().is_static_rest);
    EXPECT_TRUE(!win_frames[3].is_static_rest);

    SpiritClickController ctrl(AppBrand::Jvs);
    EXPECT_TRUE(ctrl.trigger(1000U, false));
    EXPECT_TRUE(!ctrl.trigger(1500U, false)); // Throttled within 1200ms.
    EXPECT_TRUE(ctrl.trigger(2300U, false));

    // 3. Floating Orb 6 states + 0% idle CPU.
    FloatingOrbMachine orb{};
    EXPECT_TRUE(!orb.needs_frame());
    orb.transition(FloatingOrbState::Wake);
    EXPECT_TRUE(orb.needs_frame());
    orb.step(200U, false);
    EXPECT_TRUE(orb.state() == FloatingOrbState::Wake);
    orb.step(250U, false);
    EXPECT_TRUE(orb.state() == FloatingOrbState::Idle);
    EXPECT_TRUE(!orb.needs_frame());

    orb.transition(FloatingOrbState::Listening);
    orb.set_audio_level(0.8f);
    const auto ls = orb.snapshot(false);
    EXPECT_TRUE(ls.audio_bars[0] >= 5.0f && ls.audio_bars[0] <= 14.0f);

    orb.transition(FloatingOrbState::Replying);
    orb.step(500U, false);
    EXPECT_TRUE(orb.state() == FloatingOrbState::Idle);
}

void test_single_instance_and_c_abi() {
    using namespace lux;
    const SingleInstanceSpec spec = SingleInstanceSpec::for_brand(AppBrand::Jvs);
    EXPECT_TRUE(spec.mutex_name == "Local\\LuxUI.jvs.SingleInstance");
    EXPECT_TRUE(spec.window_class_name == "LuxUI.jvs.MainWindow");
    EXPECT_TRUE(spec.wake_message_name == "LuxUI.jvs.WakeMainWindow");

    // Verify C ABI for Rust FFI consumers.
    const LuxPaletteC dark = lux_palette_for_theme(LUX_RESOLVED_DARK);
    EXPECT_TRUE(dark.bg_canvas.r == 0x0A && dark.bg_canvas.g == 0x0A && dark.bg_canvas.b == 0x0A);
    EXPECT_TRUE(dark.bg_elevated.r == 0x22 && dark.bg_elevated.a == 255);
    EXPECT_NEAR(lux_hairline_px(2.0f), 0.5f, 1e-4f);

    LuxLayoutHandle* lh = lux_layout_create(LUX_BRAND_JVS, LUX_DIR_LTR);
    const LuxShellMetricsC m = lux_layout_compute(lh, 1000.0f, 700.0f, 2.0f);
    EXPECT_NEAR(m.sidebar_rect.width, 156.0f, 1e-3f);
    EXPECT_TRUE(m.resizer_cursor == LUX_CURSOR_EW_RESIZE);
    lux_layout_toggle_collapse(lh);
    const LuxShellMetricsC mc = lux_layout_compute(lh, 1000.0f, 700.0f, 2.0f);
    EXPECT_NEAR(mc.sidebar_rect.width, 72.0f, 1e-3f);
    EXPECT_NEAR(mc.collapsed_theme_offset_x, 0.0f, 1e-4f);
    lux_layout_destroy(lh);

    LuxSpringHandle* sh = lux_spring_create(0.0f);
    lux_spring_set_target(sh, 1.0f);
    for (int i = 0; i < 120; ++i) {
        lux_spring_step(sh, 1.0f / 60.0f, false);
    }
    EXPECT_TRUE(lux_spring_is_settled(sh));
    lux_spring_destroy(sh);

    char buf[128]{};
    const size_t len = lux_single_instance_mutex_name(LUX_BRAND_EMO, buf, sizeof(buf));
    EXPECT_TRUE(len == std::strlen(buf));
    EXPECT_TRUE(std::string(buf) == "Local\\LuxUI.emo.SingleInstance");
}

} // namespace

int main() {
    test_tokens_ssot();
    test_layout_sidebar_rtl_and_hidpi();
    test_components_ssot();
    test_motion_physics_and_orb();
    test_single_instance_and_c_abi();

    if (g_failures == 0) {
        std::cout << "[PASS] All lux-ui-win C++20 core + C ABI unit tests succeeded (0 failures).\n";
        return 0;
    }
    std::cerr << "[FAIL] " << g_failures << " test assertion(s) failed.\n";
    return 1;
}
