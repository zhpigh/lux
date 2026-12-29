#pragma once
// Clean-room MIT / Apache-2.0 — Internal Win32 Native Shell Header.

#ifdef _WIN32

#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif

#include <windows.h>
#include <d2d1.h>
#include <dwrite.h>
#include <dwmapi.h>
#include <shellapi.h>

#include "lux_layout.hpp"
#include "lux_motion.hpp"
#include "lux_render_cmd.hpp"
#include "lux_single_instance.hpp"
#include "lux_tokens.hpp"

#include <array>
#include <cstdint>
#include <functional>
#include <string>
#include <vector>

namespace lux::win32 {

// Windows 11 DWM attribute constants (explicit for MinGW & older SDK compatibility).
inline constexpr DWORD kDwmwaUseImmersiveDarkMode = 20U;
inline constexpr DWORD kDwmwaWindowCornerPreference = 33U;
inline constexpr DWORD kDwmwaSystemBackdropType = 38U;
inline constexpr INT kDwmwcpRound = 2;
inline constexpr INT kDwmsbtNone = 1;
inline constexpr INT kDwmsbtMainWindow = 2; // Mica

inline constexpr UINT kWmTrayCallback = WM_APP + 101U;
inline constexpr UINT_PTR kTimerAnimationId = 1U;
inline constexpr UINT_PTR kTimerSpiritIconId = 2U;

std::wstring utf8_to_wide(std::string_view utf8);
std::string wide_to_utf8(std::wstring_view wide);

// --- PerMonitorV2 DPI, Theme, Mica & Win11 24H2 Capture Exclusion ---
void enable_per_monitor_v2_dpi() noexcept;
float query_window_dpi_scale(HWND hwnd) noexcept;
bool query_system_dark_mode() noexcept;
bool query_reduced_motion() noexcept;
bool apply_mica_backdrop(HWND hwnd, ResolvedTheme theme, bool enable_mica) noexcept;
bool set_capture_excluded(HWND hwnd, bool excluded) noexcept;

// --- Shared Direct2D Command List Execution & Offscreen WIC PNG Proof Capture ---
void draw_render_list(
    ID2D1RenderTarget* target,
    ID2D1SolidColorBrush* brush,
    IDWriteFactory* dwrite_factory,
    const RenderList& list,
    float dpi_scale) noexcept;

bool render_list_to_png_file(
    const RenderList& list,
    uint32_t width_px,
    uint32_t height_px,
    float dpi_scale,
    const std::wstring& output_path) noexcept;

// --- Strict Single-Instance Lock (CreateMutexW) ---
class SingleInstanceGuard {
public:
    SingleInstanceGuard() noexcept = default;
    ~SingleInstanceGuard();

    SingleInstanceGuard(const SingleInstanceGuard&) = delete;
    SingleInstanceGuard& operator=(const SingleInstanceGuard&) = delete;

    SingleInstanceStatus acquire(AppBrand brand);
    void release() noexcept;
    UINT wake_message() const noexcept { return wake_msg_; }

private:
    HANDLE mutex_ = nullptr;
    UINT wake_msg_ = 0U;
};

// --- Tray & 10-Frame Spirit Icon Animator ---
class TrayIconController {
public:
    TrayIconController() noexcept = default;
    ~TrayIconController();

    TrayIconController(const TrayIconController&) = delete;
    TrayIconController& operator=(const TrayIconController&) = delete;

    bool attach(HWND hwnd, AppBrand brand, ResolvedTheme theme, const std::wstring& tooltip);
    void detach() noexcept;
    void set_theme(ResolvedTheme theme) noexcept;
    bool trigger_click_motion(uint64_t now_ms, bool reduced_motion) noexcept;
    bool on_timer_tick(uint64_t now_ms, bool reduced_motion) noexcept;

private:
    void rebuild_icon_frames() noexcept;
    void destroy_icon_frames() noexcept;
    void apply_icon(HICON icon) noexcept;

    HWND hwnd_ = nullptr;
    AppBrand brand_ = AppBrand::Jvs;
    ResolvedTheme theme_ = ResolvedTheme::Dark;
    std::wstring tooltip_;
    bool attached_ = false;
    SpiritClickController click_ctrl_{AppBrand::Jvs};
    std::array<HICON, tokens::motion::kSpiritWinIconFrames> frames_{};
    HICON static_icon_ = nullptr;
};

// --- WARP Direct2D (d3d10warp.dll) + DirectWrite Renderer ---
class WarpD2DRenderer {
public:
    WarpD2DRenderer() noexcept = default;
    ~WarpD2DRenderer();

    WarpD2DRenderer(const WarpD2DRenderer&) = delete;
    WarpD2DRenderer& operator=(const WarpD2DRenderer&) = delete;

    bool initialize(HWND hwnd);
    void resize(uint32_t width_px, uint32_t height_px, float dpi_scale);
    bool render(const RenderList& list);
    void release() noexcept;

private:
    bool ensure_target();

    HWND hwnd_ = nullptr;
    HMODULE warp_module_ = nullptr;
    ID2D1Factory* d2d_factory_ = nullptr;
    ID2D1HwndRenderTarget* target_ = nullptr;
    ID2D1SolidColorBrush* brush_ = nullptr;
    IDWriteFactory* dwrite_factory_ = nullptr;
    uint32_t width_px_ = 1U;
    uint32_t height_px_ = 1U;
    float dpi_scale_ = 1.0f;
};

// --- Interactive Win32 Event Hooks (so apps never need to rewrite WndProc) ---
struct WindowCallbacks {
    std::function<void(const HitRegion& hit, float x_dip, float y_dip)> on_click;
    std::function<void(const HitRegion& hit, float x_dip, float y_dip)> on_hover;
    std::function<void(float delta_y_dip, float x_dip, float y_dip)> on_wheel;
    std::function<void(std::string_view utf8_text)> on_text_input;
    std::function<void(std::string_view comp_utf8, bool committed)> on_ime_composition;
    std::function<void(uint32_t vk_code, bool ctrl_down, bool shift_down)> on_key_down;
    std::function<void()> on_escape;
    std::function<void()> on_open_settings;
    std::function<void()> on_open_cmdk;
};

// --- Pure Win32 Borderless Mica Window Shell ---
struct WindowConfig {
    AppBrand brand = AppBrand::Jvs;
    ThemeMode theme_mode = ThemeMode::System;
    Direction direction = Direction::Ltr;
    std::string title = "Lux UI Windows 11";
    int32_t width = 1040;
    int32_t height = 680;
    bool enable_mica = true;
    bool enable_tray = true;
    bool exclude_from_capture = false;
};

using BuildFrameFn = std::function<void(
    RenderList&,
    const ShellLayout&,
    const Palette&,
    float dpi_scale,
    const FloatingOrbSnapshot&)>;

class NativeWindow {
public:
    explicit NativeWindow(WindowConfig cfg);
    ~NativeWindow();

    NativeWindow(const NativeWindow&) = delete;
    NativeWindow& operator=(const NativeWindow&) = delete;

    bool create();
    void set_frame_builder(BuildFrameFn builder);
    void set_callbacks(WindowCallbacks callbacks);
    void set_theme_mode(ThemeMode mode);
    void set_direction(Direction dir);
    void set_settings_mode(bool settings_mode);
    void set_capture_excluded(bool excluded);
    void invalidate() noexcept;
    void trigger_spirit_click();
    int32_t run_loop();
    void destroy() noexcept;

    HWND hwnd() const noexcept { return hwnd_; }
    ResolvedTheme resolved_theme() const noexcept { return resolved_theme_; }
    ShellLayoutState& layout_state() noexcept { return layout_state_; }

private:
    static LRESULT CALLBACK wnd_proc_thunk(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp);
    LRESULT handle_message(UINT msg, WPARAM wp, LPARAM lp);
    void paint_now();
    void sync_animation_timer() noexcept;
    void refresh_theme_from_system() noexcept;

    WindowConfig cfg_;
    HWND hwnd_ = nullptr;
    UINT wake_msg_ = 0U;
    float dpi_scale_ = 1.0f;
    ResolvedTheme resolved_theme_ = ResolvedTheme::Dark;
    ShellLayoutState layout_state_;
    ShellLayout cached_layout_{};
    RenderList render_list_{};
    FloatingOrbMachine orb_{};
    WarpD2DRenderer renderer_{};
    TrayIconController tray_{};
    BuildFrameFn frame_builder_{};
    WindowCallbacks callbacks_{};
    bool anim_timer_active_ = false;
    uint64_t last_tick_ms_ = 0U;
    HCURSOR cursor_arrow_ = nullptr;
    HCURSOR cursor_sizewe_ = nullptr;
    HCURSOR cursor_hand_ = nullptr;
    HCURSOR cursor_ibeam_ = nullptr;
};

} // namespace lux::win32

#endif // _WIN32
