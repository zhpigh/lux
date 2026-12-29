// Clean-room MIT / Apache-2.0 — Lux UI v2.0 Windows 11 4D Showcase & Proof Capture CLI.
// Supports interactive Win11 Mica window AND deterministic `--capture-proofs <out_dir>` mode
// (offscreen WARP Direct2D + WIC PNG encoder at 2x Retina 1800x1200, zero focus theft).

#include "showcase_app.hpp"
#include "lux_single_instance.hpp"

#include <array>
#include <filesystem>
#include <iostream>
#include <string>

#ifdef _WIN32
#include "win32/win32_shell.hpp"
#include <shellapi.h>
#endif

namespace {

struct ProofSpec {
    const char* filename;
    lux::ThemeMode theme;
    const char* locale;
    bool settings_mode;
};

constexpr std::array<ProofSpec, 6> kGate6Proofs{{
    {"dark-zh.png", lux::ThemeMode::Dark, "zh-Hans", false},
    {"light-zh.png", lux::ThemeMode::Light, "zh-Hans", false},
    {"dark-en.png", lux::ThemeMode::Dark, "en", false},
    {"light-en.png", lux::ThemeMode::Light, "en", false},
    {"dark-ar-rtl.png", lux::ThemeMode::Dark, "ar", false},
    {"settings-dark.png", lux::ThemeMode::Dark, "zh-Hans", true},
}};

void build_proof_frame(const ProofSpec& spec, lux::RenderList& list, float w_dip, float h_dip, float dpi_scale) {
    lux::showcase::ShowcaseApp app{};
    app.set_theme(spec.theme, spec.theme != lux::ThemeMode::Light);
    app.set_locale(spec.locale);
    app.settings_mode = spec.settings_mode;

    const lux::Direction dir = app.locale.direction();
    const lux::ResolvedTheme resolved = lux::resolve_theme(spec.theme, spec.theme != lux::ThemeMode::Light);
    const lux::Palette& pal = lux::tokens::palette_for(resolved);

    lux::ShellLayoutState st = lux::ShellLayoutState::create(lux::AppBrand::Jvs, dir);
    st.settings_mode = spec.settings_mode;
    const lux::ShellLayout layout = lux::compute_shell_layout(st, w_dip, h_dip, dpi_scale);

    list.clear();
    list.set_locale(app.locale);
    // For offscreen proofs, paint fallback solid sidebar surface so no transparent alpha holes appear.
    lux::emit_shell_chrome(list, layout, pal, false, dpi_scale);
    lux::FloatingOrbMachine orb{};
    app.build_frame(list, layout, pal, dpi_scale, orb.snapshot(false));
    if (spec.settings_mode) {
        // Re-render settings with solid sidebar surface for clean offscreen PNG output.
        list.clear();
        list.set_locale(app.locale);
        lux::suite::sync_settings_display(app.settings, resolved == lux::ResolvedTheme::Dark, dpi_scale);
        lux::suite::build_settings_render_list(app.settings, list, w_dip, h_dip, false);
        app.emit_caption_icons(list, layout, pal);
    }
}

#ifdef _WIN32

int run_capture_proofs_win32(const std::wstring& out_dir) {
    std::error_code ec;
    std::filesystem::create_directories(std::filesystem::path(out_dir), ec);
    constexpr float kDpiScale = 2.0f;
    constexpr float kWidthDip = 1024.0f;
    constexpr float kHeightDip = 680.0f;
    constexpr uint32_t kWidthPx = 2048U;
    constexpr uint32_t kHeightPx = 1360U;

    for (const auto& spec : kGate6Proofs) {
        lux::RenderList list{};
        build_proof_frame(spec, list, kWidthDip, kHeightDip, kDpiScale);
        const std::filesystem::path full_path = std::filesystem::path(out_dir) / spec.filename;
        if (!lux::win32::render_list_to_png_file(list, kWidthPx, kHeightPx, kDpiScale, full_path.wstring())) {
            return 2;
        }
    }
    return 0;
}

#endif

} // namespace

#ifdef _WIN32

int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR, int) {
    lux::win32::enable_per_monitor_v2_dpi();

    // Deterministic offscreen proof capture CLI: `lux_showcase_win.exe --capture-proofs <dir>`
    int argc = 0;
    LPWSTR* argv = CommandLineToArgvW(GetCommandLineW(), &argc);
    if (argv != nullptr) {
        std::wstring capture_dir;
        for (int i = 1; i + 1 < argc; ++i) {
            if (std::wstring_view(argv[i]) == L"--capture-proofs") {
                capture_dir = argv[i + 1];
                break;
            }
        }
        LocalFree(argv);
        if (!capture_dir.empty()) {
            return run_capture_proofs_win32(capture_dir);
        }
    }

    lux::win32::SingleInstanceGuard single_instance;
    const auto status = single_instance.acquire(lux::AppBrand::Jvs);
    if (status == lux::SingleInstanceStatus::SecondaryWokePrimary ||
        status == lux::SingleInstanceStatus::SecondaryPrimaryNotFound) {
        return 0;
    }

    lux::showcase::ShowcaseApp app{};
    lux::win32::WindowConfig cfg{};
    cfg.brand = lux::AppBrand::Jvs;
    cfg.theme_mode = app.theme_mode;
    cfg.direction = app.locale.direction();
    cfg.title = "Lux UI v2.0";
    cfg.width = 1040;
    cfg.height = 680;
    cfg.enable_mica = true;
    cfg.enable_tray = true;

    lux::win32::NativeWindow window(cfg);
    window.set_frame_builder([&](lux::RenderList& out, const lux::ShellLayout& layout,
                                 const lux::Palette& pal, float dpi, const lux::FloatingOrbSnapshot& snap) {
        app.build_frame(out, layout, pal, dpi, snap);
    });

    lux::win32::WindowCallbacks cbs{};
    cbs.on_click = [&](const lux::HitRegion& hit, float x_dip, float) {
        if (app.modal.open) {
            if (hit.kind == lux::HitTargetKind::ModalScrim) {
                app.modal.handle_scrim_click();
            } else if (hit.kind == lux::HitTargetKind::Button &&
                       (hit.id == app.modal.cancel_btn_id || hit.id == app.modal.primary_btn_id)) {
                app.modal.open = false;
            }
            return;
        }
        if (app.settings_mode) {
            bool back = false;
            lux::suite::handle_settings_hit(app.settings, hit, x_dip, &back);
            if (back) {
                app.settings_mode = false;
                window.set_settings_mode(false);
            } else {
                app.locale.locale_code = std::string(lux::suite::get_settings_language(app.settings));
                window.set_direction(app.locale.direction());
                window.set_theme_mode(lux::suite::get_settings_theme_mode(app.settings));
            }
            return;
        }

        app.search_focused = (hit.kind == lux::HitTargetKind::TextInput && hit.id == lux::showcase::kHitSearchInput);
        if (hit.kind == lux::HitTargetKind::NavItem) {
            if (hit.id == lux::showcase::kHitSettings) {
                app.settings_mode = true;
                window.set_settings_mode(true);
            } else if (hit.id == lux::showcase::kHitFeedback) {
                app.modal.open = true;
                app.modal.title = app.tr("feedback");
                app.modal.body = app.tr("aboutPrivacy");
                app.modal.cancel_label = app.tr("cancel");
                app.modal.primary_label = app.tr("confirm");
            } else if (hit.id >= lux::showcase::kHitNavBase && hit.id < lux::showcase::kHitNavBase + 4U) {
                app.active_nav = hit.id - lux::showcase::kHitNavBase;
                app.scroll.set_route(app.active_nav);
            }
        } else if (hit.kind == lux::HitTargetKind::CollapsedThemeBtn) {
            app.set_theme(lux::cycle_theme_mode(app.theme_mode), lux::win32::query_system_dark_mode());
            window.set_theme_mode(app.theme_mode);
        } else if (hit.kind == lux::HitTargetKind::SegmentedItem) {
            if (hit.id >= lux::showcase::kHitThemeSegBase && hit.id < lux::showcase::kHitThemeSegBase + 3U) {
                app.set_theme(static_cast<lux::ThemeMode>(hit.id - lux::showcase::kHitThemeSegBase),
                              lux::win32::query_system_dark_mode());
                window.set_theme_mode(app.theme_mode);
            } else if (hit.id >= lux::showcase::kHitLocaleSegBase && hit.id < lux::showcase::kHitLocaleSegBase + 3U) {
                constexpr std::array<const char*, 3> kCodes{"zh-Hans", "en", "ar"};
                app.set_locale(kCodes[hit.id - lux::showcase::kHitLocaleSegBase]);
                window.set_direction(app.locale.direction());
            }
        } else if (hit.kind == lux::HitTargetKind::Switch) {
            if (hit.id == lux::showcase::kHitMonoSwitch) app.mono_switch_on = !app.mono_switch_on;
            if (hit.id == lux::showcase::kHitGreenSwitch) app.green_switch_on = !app.green_switch_on;
        } else if (hit.kind == lux::HitTargetKind::Slider && hit.id == lux::showcase::kHitEffortSlider) {
            lux::LuxSlider sl{};
            sl.bounds = hit.rect;
            sl.stop_labels = {"0", "1", "2", "3"};
            sl.direction = app.locale.direction();
            sl.selected_index = app.effort_level;
            if (sl.select_by_x(x_dip)) app.effort_level = sl.selected_index;
        } else if (hit.kind == lux::HitTargetKind::FilterChip &&
                   hit.id >= lux::showcase::kHitFilterBase && hit.id < lux::showcase::kHitFilterBase + 4U) {
            app.active_filter = hit.id - lux::showcase::kHitFilterBase;
        } else if (hit.kind == lux::HitTargetKind::Button) {
            if (hit.id == lux::showcase::kHitOpenModalBtn) {
                app.modal.open = true;
                app.modal.title = app.tr("search");
                app.modal.body = app.tr("languageDesc");
                app.modal.cancel_label = app.tr("cancel");
                app.modal.primary_label = app.tr("confirm");
            } else if (hit.id == lux::showcase::kHitToastBtn) {
                app.toasts.push({1U, app.tr("done"), lux::StatusTone::Success, 3500U, false, false});
            }
        }
    };
    cbs.on_wheel = [&](float dy, float, float) {
        if (app.settings_mode) {
            lux::suite::handle_settings_wheel(app.settings, dy);
        } else {
            app.scroll.scroll_by(dy);
        }
    };
    cbs.on_text_input = [&](std::string_view utf8) {
        if (!app.search_focused) return;
        if (utf8 == "\b") {
            if (!app.search_text.empty()) app.search_text.pop_back();
        } else {
            app.search_text.append(utf8);
        }
    };
    cbs.on_ime_composition = [&](std::string_view comp, bool committed) {
        if (!app.search_focused) return;
        if (committed) {
            app.search_text.append(comp);
            app.ime_comp.clear();
        } else {
            app.ime_comp = std::string(comp);
        }
    };
    cbs.on_escape = [&]() {
        if (app.modal.open) { app.modal.handle_escape(); return; }
        if (app.settings_mode && lux::suite::handle_settings_escape(app.settings)) return;
        app.search_focused = false;
    };
    cbs.on_open_settings = [&]() {
        app.settings_mode = true;
        window.set_settings_mode(true);
    };
    cbs.on_open_cmdk = [&]() {
        app.modal.open = true;
        app.modal.title = app.tr("search");
        app.modal.body = app.tr("settingsGeneralSubtitle");
        app.modal.cancel_label = app.tr("cancel");
        app.modal.primary_label = app.tr("confirm");
    };
    window.set_callbacks(std::move(cbs));

    if (!window.create()) return 1;
    return window.run_loop();
}

#else

int main(int argc, char** argv) {
    bool capture_dry_run = false;
    for (int i = 1; i < argc; ++i) {
        if (std::string_view(argv[i]) == "--capture-proofs") {
            capture_dry_run = true;
        }
    }

    size_t total_cmds = 0;
    size_t total_hits = 0;
    for (const auto& spec : kGate6Proofs) {
        lux::RenderList list{};
        build_proof_frame(spec, list, 1024.0f, 680.0f, 2.0f);
        if (list.commands.empty() || list.hit_regions.empty()) {
            std::cerr << "[FAIL] empty proof frame for " << spec.filename << "\n";
            return 1;
        }
        total_cmds += list.commands.size();
        total_hits += list.hit_regions.size();
        if (capture_dry_run) {
            std::cout << "[proof dry-run] " << spec.filename
                      << " locale=" << list.locale_bcp47
                      << " dir=" << (list.direction == lux::Direction::Rtl ? "rtl" : "ltr")
                      << " cmds=" << list.commands.size()
                      << " hits=" << list.hit_regions.size() << "\n";
        }
    }

    std::cout << "[lux-showcase-win headless check] states=" << kGate6Proofs.size()
              << " total_commands=" << total_cmds
              << " total_hit_regions=" << total_hits << "\n";
    return 0;
}

#endif
