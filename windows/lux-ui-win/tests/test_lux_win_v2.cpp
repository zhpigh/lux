// Clean-room MIT / Apache-2.0 — Lux UI v2.0 Windows 11 Overhaul Unit Tests.
// Verifies: corner radius clamping, Dual-Semantic LuxSwitch, 8 new shared widgets,
// LuxTrayPopover, LuxScrollContainer, Top-Layer Portal Z-Order, 43 multi-color flags,
// mirror_in_rtl icons, unified RenderList <-> LuxCmdList bridge, and 7 interactive Settings pages.

#include "lux_layout.hpp"
#include "lux_render_bridge.hpp"
#include "lux_widgets.hpp"
#include "../examples/showcase_app.hpp"

#include <cmath>
#include <iostream>
#include <string>

namespace {

int g_failures = 0;

void check(bool cond, const char* expr, int line) {
    if (!cond) {
        std::cerr << "[FAIL] line " << line << ": " << expr << "\n";
        ++g_failures;
    }
}

#define EXPECT_TRUE(x) check((x), #x, __LINE__)
#define EXPECT_NEAR(a, b, eps) check(std::fabs((a) - (b)) <= (eps), #a " ~= " #b, __LINE__)

void test_corner_radius_clamping_and_dual_switch() {
    using namespace lux;
    const Palette& dk = tokens::kDarkPalette;
    const Palette& lt = tokens::kLightPalette;

    // 1. Direct2D corner radius clamping (anti-oval/needle).
    EXPECT_NEAR(tokens::clamp_corner_radius(9999.0f, 36.0f, 20.0f), 10.0f, 1e-4f);
    EXPECT_NEAR(tokens::clamp_corner_radius(9999.0f, 120.0f, 2.0f), 1.0f, 1e-4f);
    EXPECT_NEAR(tokens::clamp_corner_radius(12.0f, 8.0f, 8.0f), 4.0f, 1e-4f);

    RenderList rl{};
    RenderCmd pill{};
    pill.kind = CmdKind::FillRoundedRect;
    pill.rect = {0.0f, 0.0f, 100.0f, 2.0f};
    pill.radius = tokens::metrics::kRadiusPill;
    rl.push_cmd(pill);
    EXPECT_NEAR(rl.commands.back().radius, 1.0f, 1e-4f);

    // 2. Dual-Semantic LuxSwitch: Monochrome (default) vs SemanticGreen.
    LuxSwitch mono{1U, 0.0f, 0.0f, true};
    EXPECT_TRUE(mono.tone == SwitchTone::Monochrome);
    EXPECT_TRUE(mono.track_color(dk) == ColorRgba::rgb(0xF5, 0xF5, 0xF5));
    EXPECT_TRUE(mono.knob_color(dk) == ColorRgba::rgb(0x0A, 0x0A, 0x0A));
    EXPECT_TRUE(mono.track_color(lt) == ColorRgba::rgb(0x11, 0x13, 0x18));
    EXPECT_TRUE(mono.knob_color(lt) == ColorRgba::rgb(0xFF, 0xFF, 0xFF));

    LuxSwitch green{2U, 0.0f, 0.0f, true, SwitchSize::Standard, InteractionState::Default,
                    Direction::Ltr, SwitchTone::SemanticGreen};
    EXPECT_TRUE(green.track_color(dk) == ColorRgba::rgb(0x30, 0xD1, 0x58));
    EXPECT_TRUE(green.knob_color(dk) == ColorRgba::rgb(0xFF, 0xFF, 0xFF));
    EXPECT_TRUE(green.track_color(lt) == ColorRgba::rgb(0x30, 0xD1, 0x58));
    EXPECT_TRUE(green.knob_color(lt) == ColorRgba::rgb(0xFF, 0xFF, 0xFF));
}

void test_icons_flags_and_locale_env() {
    using namespace lux;
    size_t flag_count = 0;
    size_t rtl_mirror_count = 0;
    for (const auto* ic : tokens::icons::kCatalog) {
        if (ic->mirror_in_rtl) ++rtl_mirror_count;
        bool has_explicit_color = false;
        for (size_t i = 0; i < ic->path_count; ++i) {
            if (ic->paths[i].color_argb != 0U) has_explicit_color = true;
        }
        if (has_explicit_color && ic->box[2] == 24.0f && ic->box[3] == 16.0f) {
            ++flag_count;
        }
    }
    EXPECT_TRUE(tokens::icons::kCatalog.size() == 251U);
    EXPECT_TRUE(flag_count == 43U);
    EXPECT_TRUE(rtl_mirror_count >= 10U);
    EXPECT_TRUE(tokens::icons::kUiBack.mirror_in_rtl);
    EXPECT_TRUE(!tokens::icons::kUiSettings.mirror_in_rtl);

    LuxLocaleEnv ar{"ar", "en"};
    EXPECT_TRUE(ar.direction() == Direction::Rtl);
    EXPECT_TRUE(ar.bcp47_tag() == "ar");
    EXPECT_TRUE(!ar.tr("settings").empty());
    const std::string iso = LuxLocaleEnv::bidi_isolate_ltr("14.6 MB/s");
    EXPECT_TRUE(iso.find("14.6 MB/s") != std::string::npos);
    EXPECT_TRUE(iso.size() > 9U);
}

void test_widgets_portal_and_scroll() {
    using namespace lux;
    const Palette& dk = tokens::kDarkPalette;
    RenderList rl{};

    LuxKeycap{{0, 0, 48, 20}, "Ctrl+K"}.emit(rl, dk, 2.0f);
    LuxQuotaRing{20, 20, 12, 2.0f, 22, false, true}.emit(rl, dk);
    LuxSlider sl{10U, {0, 40, 200, 32}, {"L", "M", "H", "X"}, 1U, Direction::Ltr};
    EXPECT_TRUE(sl.select_by_x(195.0f) && sl.selected_index == 3U);
    sl.emit(rl, dk, 2.0f);

    LuxTable tbl{};
    tbl.bounds = {0, 80, 300, 0};
    tbl.columns = {{"A", 1.0f}, {"B", 1.0f}};
    tbl.rows = {{1U, {"Row1", "80%"}}};
    tbl.emit(rl, dk, 2.0f);

    LuxFilterBar fb{50U, {0, 160, 300, 32}, {"All", "AI"}, 0U, true, 59U, "", "Search", false, Direction::Ltr};
    fb.emit(rl, dk, 2.0f);
    LuxAvatar{20, 220, 32, "JV", &tokens::icons::kJvsMarkMono, &tokens::icons::kThirdPartyFeishu}.emit(rl, dk, 2.0f);
    LuxQrCode qr{{60, 200, 96, 96}, "lux://pair"};
    const auto mat = qr.matrix();
    EXPECT_TRUE(mat[0][0] && mat[3][3] && mat[0][20]);
    qr.emit(rl, dk, 2.0f);
    LuxMarkdownView md{{0, 310, 300, 120}, "# H1\n- item\n---\n```c\nx\n```"};
    EXPECT_TRUE(md.block_count() == 4U);
    EXPECT_TRUE(md.emit(rl, dk, 2.0f) > 50.0f);
    LuxTrayPopover tray{};
    tray.title = "flx";
    tray.status_text = "12 ms";
    tray.open_label = "Open";
    tray.emit(rl, dk, 2.0f);

    // Top-Layer Portal Z-Order: Portal hit beats Base hit even when base hit pushed after!
    rl.clear();
    LuxPopMenu pop{};
    pop.viewport = {0, 0, 800, 600};
    pop.items = {{777U, "English", "", false, false, true, nullptr}};
    pop.open_for({100, 100, 100, 32});
    pop.emit(rl, dk, 2.0f);
    const Rect pop_outer = pop.compute_outer_rect(140.0f);
    rl.push_hit({HitTargetKind::Button, 1U, {0, 0, 800, 600}, CursorKind::Pointer, RenderLayer::Base});
    const HitRegion hit = rl.hit_test(pop_outer.center_x(), pop_outer.y + 16.0f);
    EXPECT_TRUE(hit.kind == HitTargetKind::PopMenuItem && hit.id == 777U);

    // LuxScrollContainer preserves scrollTop per route.
    LuxScrollContainer sc{};
    sc.viewport = {0, 0, 400, 200};
    sc.set_content_height(600.0f);
    sc.set_route(1U);
    EXPECT_TRUE(sc.scroll_by(120.0f));
    sc.set_route(2U);
    EXPECT_NEAR(sc.scroll_top, 0.0f, 1e-4f);
    sc.set_route(1U);
    EXPECT_NEAR(sc.scroll_top, 120.0f, 1e-4f);
}

void test_unified_settings_and_bridge() {
    using namespace lux;
    LuxSettingsSuite* suite = lux_settings_create("jvs", true, 2.0f);
    EXPECT_TRUE(suite != nullptr);
    lux_settings_set_language(suite, "zh-Hans");

    for (int pg = LUX_PAGE_GENERAL; pg <= LUX_PAGE_ABOUT; ++pg) {
        lux_settings_set_page(suite, static_cast<LuxSettingsPageId>(pg));
        RenderList rl{};
        suite::build_settings_render_list(suite, rl, 960.0f, 640.0f, true);
        EXPECT_TRUE(rl.commands.size() >= 25U);
        EXPECT_TRUE(rl.hit_regions.size() >= 10U);
        bool has_svg = false;
        bool has_back = false;
        for (const auto& c : rl.commands) {
            if (c.kind == CmdKind::SvgIcon && c.icon != nullptr) has_svg = true;
        }
        for (const auto& h : rl.hit_regions) {
            if (h.kind == HitTargetKind::Button && h.id == suite::kHitBackBtn) has_back = true;
        }
        EXPECT_TRUE(has_svg && has_back);
    }

    // Interactive click dispatch: open 30-locale PopMenu & switch to Arabic RTL!
    lux_settings_set_page(suite, LUX_PAGE_GENERAL);
    bool back_req = false;
    EXPECT_TRUE(suite::handle_settings_hit(suite, {HitTargetKind::Button, suite::kHitLangTrigger, {}, CursorKind::Pointer}, 0.0f, &back_req));
    RenderList pop_rl{};
    suite::build_settings_render_list(suite, pop_rl, 960.0f, 640.0f, true);
    bool has_portal_menu = false;
    for (const auto& h : pop_rl.hit_regions) {
        if (h.kind == HitTargetKind::PopMenuItem && h.layer == RenderLayer::Portal) has_portal_menu = true;
    }
    EXPECT_TRUE(has_portal_menu);
    EXPECT_TRUE(suite::handle_settings_hit(suite, {HitTargetKind::PopMenuItem, suite::kHitLangMenuBase + 16U, {}, CursorKind::Pointer, RenderLayer::Portal}, 0.0f, &back_req));
    EXPECT_TRUE(lux_settings_is_rtl(suite));

    // Bridge LuxCmdList -> RenderList cleanly.
    LuxCmdList* c_cmds = lux_settings_build_d2d(suite, 960.0f, 640.0f);
    RenderList bridged{};
    suite::bridge_cmd_list_to_render_list(c_cmds, bridged);
    EXPECT_TRUE(bridged.commands.size() == lux_cmd_list_count(c_cmds));
    lux_cmd_list_destroy(c_cmds);
    lux_settings_destroy(suite);
}

void test_showcase_fab_clearance_and_rtl_mirror() {
    using namespace lux;
    const auto check_mode = [](const char* loc, Direction expect_dir) {
        showcase::ShowcaseApp app{};
        app.set_theme(ThemeMode::Dark, true);
        app.set_locale(loc);
        const ShellLayoutState st = ShellLayoutState::create(AppBrand::Jvs, app.locale.direction());
        const ShellLayout layout = compute_shell_layout(st, 1024.0f, 680.0f, 2.0f);
        RenderList rl{};
        FloatingOrbMachine orb{};
        app.build_frame(rl, layout, tokens::kDarkPalette, 2.0f, orb.snapshot(false));
        EXPECT_TRUE(rl.direction == expect_dir);

        // Verify FloatingOrb has >= 16px clearance from every button, switch, and segmented item.
        Rect orb_rect{};
        for (const auto& h : rl.hit_regions) {
            if (h.kind == HitTargetKind::FloatingOrb) orb_rect = h.rect;
        }
        EXPECT_TRUE(orb_rect.width > 40.0f);
        for (const auto& h : rl.hit_regions) {
            if (h.kind == HitTargetKind::Button || h.kind == HitTargetKind::Switch ||
                h.kind == HitTargetKind::SegmentedItem) {
                if (h.rect.x >= layout.canvas_rect.x && h.rect.right() <= layout.canvas_rect.right()) {
                    EXPECT_TRUE(h.rect.bottom() + 16.0f <= orb_rect.y);
                }
            }
        }
        // Verify all technical LTR tokens in showcase are wrapped in LRI..PDI.
        bool found_keycap_iso = false;
        bool found_provider_iso = false;
        for (const auto& c : rl.commands) {
            if (c.kind == CmdKind::Text && c.text.find("Ctrl+,") != std::string::npos) {
                found_keycap_iso = c.text.starts_with("\xE2\x81\xA6") && c.text.ends_with("\xE2\x81\xA9");
            }
            if (c.kind == CmdKind::Text && c.text.find("OpenAI") != std::string::npos) {
                found_provider_iso = c.text.starts_with("\xE2\x81\xA6") && c.text.ends_with("\xE2\x81\xA9");
            }
        }
        EXPECT_TRUE(found_keycap_iso && found_provider_iso);
    };
    check_mode("zh-Hans", Direction::Ltr);
    check_mode("ar", Direction::Rtl);
}

} // namespace

int main() {
    test_corner_radius_clamping_and_dual_switch();
    test_icons_flags_and_locale_env();
    test_widgets_portal_and_scroll();
    test_unified_settings_and_bridge();
    test_showcase_fab_clearance_and_rtl_mirror();

    if (g_failures == 0) {
        std::cout << "[PASS] All lux-ui-win v2.0 overhaul tests succeeded (0 failures).\n";
        return 0;
    }
    std::cerr << "[FAIL] " << g_failures << " v2.0 test assertion(s) failed.\n";
    return 1;
}
