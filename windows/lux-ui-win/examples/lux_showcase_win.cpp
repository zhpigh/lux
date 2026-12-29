// Clean-room MIT / Apache-2.0 — Lux UI Windows 11 Native Showcase Preview.
// Windows: PerMonitorV2 + CreateMutexW single-instance + DWM Mica + WARP Direct2D/DirectWrite.
// macOS/Linux: Headless frame verification dry-run (0 GUI popup, 0 focus theft).

#include "lux_components.hpp"
#include "lux_layout.hpp"
#include "lux_motion.hpp"
#include "lux_single_instance.hpp"
#include "lux_tokens.hpp"

#ifdef _WIN32
#include "win32/win32_shell.hpp"
#else
#include <iostream>
#endif

namespace {

void build_showcase_frame(
    lux::RenderList& out,
    const lux::ShellLayout& layout,
    const lux::Palette& pal,
    float dpi_scale,
    const lux::FloatingOrbSnapshot& orb_snap) {
    const lux::Rect& sb = layout.sidebar_rect;
    const lux::Rect& cv = layout.canvas_rect;

    // Sidebar brand header & nav items.
    namespace icons = lux::tokens::icons;
    lux::RenderCmd brand_mark{};
    brand_mark.kind = lux::CmdKind::SvgIcon;
    brand_mark.icon = &icons::kJvsMarkMono;
    brand_mark.rect = {sb.x + 10.0f, 16.0f, 28.0f, 28.0f};
    brand_mark.fill = pal.text_primary;
    out.push_cmd(brand_mark);
    lux::RenderCmd brand_txt{};
    brand_txt.kind = lux::CmdKind::Text;
    brand_txt.rect = {brand_mark.rect.right(), 16.0f, sb.width - 38.0f, 28.0f};
    brand_txt.text = "jvs · Lux Win11";
    brand_txt.font_size = 14.0f;
    brand_txt.font_weight = lux::FontWeight::SemiBold;
    brand_txt.fill = pal.text_primary;
    out.push_cmd(brand_txt);
    out.push_hit({lux::HitTargetKind::BrandLogo, 1, brand_txt.rect, lux::CursorKind::Pointer});

    const char* nav_labels[] = {"Workspace", "Sessions", "Engines", "Policies"};
    const std::array nav_icons{&icons::kUiHome, &icons::kUiGlobe, &icons::kUiMesh, &icons::kUiShield};
    for (uint32_t i = 0; i < 4; ++i) {
        lux::LuxNavItem item{};
        item.id = 10U + i;
        item.bounds = {sb.x + 10.0f, 56.0f + static_cast<float>(i) * 40.0f, sb.width - 20.0f, 36.0f};
        item.label = nav_labels[i];
        item.icon = nav_icons[i];
        item.active = (i == 0);
        item.collapsed = layout.sidebar_collapsed;
        item.emit(out, pal);
    }

    // Sidebar footer: Feedback -> Settings -> Theme segmented (or centered collapsed icon).
    if (layout.footer.visible) {
        lux::LuxNavItem fb{20U, layout.footer.feedback_rect, "Feedback", false, false, layout.sidebar_collapsed};
        fb.icon = &icons::kUiFeedback;
        fb.emit(out, pal);
        lux::LuxNavItem st{21U, layout.footer.settings_rect, "Settings", false, false, layout.sidebar_collapsed};
        st.icon = &icons::kUiSettings;
        st.emit(out, pal);
        if (layout.footer.show_theme_segmented) {
            lux::LuxSegmentedControl theme_seg{};
            theme_seg.bounds = layout.footer.theme_seg_rect;
            theme_seg.labels = {"Sys", "Sun", "Moon"};
            theme_seg.active_index = (pal.theme == lux::ResolvedTheme::Dark) ? 2U : 1U;
            theme_seg.emit(out, pal, dpi_scale);
        } else if (layout.footer.show_collapsed_theme_btn) {
            out.push_hit({
                lux::HitTargetKind::CollapsedThemeBtn,
                22U,
                layout.footer.collapsed_theme_btn_rect,
                lux::CursorKind::Pointer,
            });
        }
    }

    // Right 100% opaque canvas showcase controls (toolbar 28px strict height parity).
    const float cx = cv.x + 24.0f;
    const float cw = std::max(220.0f, cv.width - 48.0f);

    lux::LuxSegmentedControl view_seg{};
    view_seg.bounds = {cx, 48.0f, 196.0f, lux::tokens::metrics::kSegHeight};
    view_seg.labels = {"Nodes", "Rules"};
    view_seg.active_index = 0U;
    view_seg.emit(out, pal, dpi_scale);

    lux::LuxButton toolbar_add{};
    toolbar_add.id = 101U;
    toolbar_add.bounds = {cx + 206.0f, 48.0f, 84.0f, lux::tokens::metrics::kBtnSmHeight};
    toolbar_add.label = "Add";
    toolbar_add.variant = lux::ButtonVariant::Secondary;
    toolbar_add.size = lux::ButtonSize::Sm;
    toolbar_add.emit(out, pal, dpi_scale);

    lux::LuxCard card{};
    card.bounds = {cx, 92.0f, cw, 180.0f};
    card.emit(out, pal, dpi_scale);

    lux::LuxStatusDot dot{cx + 20.0f, 118.0f, lux::StatusTone::Success, true};
    dot.emit(out, pal);

    lux::LuxBadge latency{{cx + 36.0f, 107.0f, 76.0f, lux::tokens::metrics::kBadgeHeight}, "12 ms",
                          lux::StatusTone::Neutral, true};
    latency.emit(out, pal, dpi_scale);

    lux::LuxProgressBar bar{{cx + 20.0f, 144.0f, std::max(120.0f, cw - 40.0f), lux::tokens::metrics::kProgressBarHeight},
                            0.68f, lux::StatusTone::Neutral};
    bar.emit(out, pal);

    lux::LuxTextInput input{};
    input.id = 102U;
    input.bounds = {cx + 20.0f, 162.0f, 240.0f, lux::tokens::metrics::kInputHeight};
    input.placeholder = "Search workspace...";
    input.emit(out, pal, dpi_scale);

    lux::LuxSwitch sw{};
    sw.id = 103U;
    sw.x = cx + 276.0f;
    sw.y = 168.0f;
    sw.checked = true;
    sw.size = lux::SwitchSize::Standard;
    sw.emit(out, pal, dpi_scale);

    lux::LuxButton cta{};
    cta.id = 104U;
    cta.bounds = {cx + 20.0f, 214.0f, 124.0f, lux::tokens::metrics::kBtnMdHeight};
    cta.label = "Apply Changes";
    cta.variant = lux::ButtonVariant::Primary;
    cta.size = lux::ButtonSize::Md;
    cta.emit(out, pal, dpi_scale);

    // Desktop Floating Orb (bottom-right of canvas).
    const float orb_d = lux::tokens::metrics::kFloatingOrbDiameter * orb_snap.orb_scale;
    const lux::Rect orb_rect{cv.right() - orb_d - 24.0f, cv.bottom() - orb_d - 24.0f, orb_d, orb_d};
    lux::RenderCmd orb_cmd{};
    orb_cmd.kind = lux::CmdKind::FillCircle;
    orb_cmd.rect = orb_rect;
    orb_cmd.radius = orb_d * 0.5f;
    orb_cmd.fill = pal.orb_bg;
    orb_cmd.border = {lux::tokens::metrics::hairline_px(dpi_scale), pal.orb_border};
    out.push_cmd(orb_cmd);
    out.push_hit({lux::HitTargetKind::FloatingOrb, 200U, orb_rect, lux::CursorKind::Pointer});
}

} // namespace

#ifdef _WIN32

int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR, int) {
    lux::win32::enable_per_monitor_v2_dpi();

    lux::win32::SingleInstanceGuard single_instance;
    const auto status = single_instance.acquire(lux::AppBrand::Jvs);
    if (status == lux::SingleInstanceStatus::SecondaryWokePrimary ||
        status == lux::SingleInstanceStatus::SecondaryPrimaryNotFound) {
        return 0;
    }

    lux::win32::WindowConfig cfg{};
    cfg.brand = lux::AppBrand::Jvs;
    cfg.theme_mode = lux::ThemeMode::System;
    cfg.direction = lux::Direction::Ltr;
    cfg.title = "Lux UI Windows 11 Showcase";
    cfg.width = 1040;
    cfg.height = 680;
    cfg.enable_mica = true;
    cfg.enable_tray = true;

    lux::win32::NativeWindow window(cfg);
    window.set_frame_builder(&build_showcase_frame);
    if (!window.create()) {
        return 1;
    }
    return window.run_loop();
}

#else

int main() {
    lux::ShellLayoutState state = lux::ShellLayoutState::create(lux::AppBrand::Jvs, lux::Direction::Ltr);
    const lux::ShellLayout layout = lux::compute_shell_layout(state, 1040.0f, 680.0f, 2.0f);
    lux::RenderList list{};
    lux::FloatingOrbMachine orb{};

    lux::emit_shell_chrome(list, layout, lux::tokens::kDarkPalette, true, 2.0f);
    build_showcase_frame(list, layout, lux::tokens::kDarkPalette, 2.0f, orb.snapshot(false));

    std::cout << "[lux-showcase-win headless check] commands=" << list.commands.size()
              << " hit_regions=" << list.hit_regions.size()
              << " sidebar_w=" << layout.sidebar_rect.width
              << " canvas_w=" << layout.canvas_rect.width
              << " idle_needs_frame=" << (orb.needs_frame() ? "true" : "false") << "\n";
    return list.commands.empty() ? 1 : 0;
}

#endif
