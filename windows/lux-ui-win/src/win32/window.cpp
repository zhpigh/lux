#ifdef _WIN32

#include "win32_shell.hpp"

#include <algorithm>
#include <cmath>
#include <imm.h>
#include <windowsx.h>

namespace lux::win32 {

namespace {
constexpr int kSmCxPaddedBorder = 92;

bool is_resizer_hit(HitTargetKind k) noexcept {
    return k == HitTargetKind::SidebarResizer || k == HitTargetKind::SettingsResizer;
}

int query_system_metric_for_dpi(int index, UINT dpi) noexcept {
    using GetSystemMetricsForDpiFn = int(WINAPI*)(int, UINT);
    HMODULE user32 = GetModuleHandleW(L"user32.dll");
    if (user32 != nullptr) {
        void* raw = reinterpret_cast<void*>(GetProcAddress(user32, "GetSystemMetricsForDpi"));
        auto fn = reinterpret_cast<GetSystemMetricsForDpiFn>(raw);
        if (fn != nullptr) return fn(index, dpi);
    }
    return GetSystemMetrics(index);
}

std::string query_ime_string(HWND hwnd, DWORD index) {
    HIMC himc = ImmGetContext(hwnd);
    if (!himc) return {};
    const LONG bytes = ImmGetCompositionStringW(himc, index, nullptr, 0);
    std::string out;
    if (bytes > 0) {
        std::wstring buf(static_cast<size_t>(bytes) / sizeof(wchar_t), L'\0');
        ImmGetCompositionStringW(himc, index, buf.data(), static_cast<DWORD>(bytes));
        out = wide_to_utf8(buf);
    }
    ImmReleaseContext(hwnd, himc);
    return out;
}
} // namespace

NativeWindow::NativeWindow(WindowConfig cfg)
    : cfg_(std::move(cfg)), layout_state_(ShellLayoutState::create(cfg_.brand, cfg_.direction)) {}

NativeWindow::~NativeWindow() { destroy(); }

bool NativeWindow::create() {
    enable_per_monitor_v2_dpi();
    resolved_theme_ = resolve_theme(cfg_.theme_mode, query_system_dark_mode());
    cursor_arrow_ = LoadCursorW(nullptr, IDC_ARROW);
    cursor_sizewe_ = LoadCursorW(nullptr, IDC_SIZEWE);
    cursor_hand_ = LoadCursorW(nullptr, IDC_HAND);
    cursor_ibeam_ = LoadCursorW(nullptr, IDC_IBEAM);

    const SingleInstanceSpec spec = SingleInstanceSpec::for_brand(cfg_.brand);
    const std::wstring class_name = utf8_to_wide(spec.window_class_name);
    const std::wstring title_wide = utf8_to_wide(cfg_.title);
    wake_msg_ = RegisterWindowMessageW(utf8_to_wide(spec.wake_message_name).c_str());

    WNDCLASSEXW wc{};
    wc.cbSize = sizeof(WNDCLASSEXW);
    wc.style = CS_HREDRAW | CS_VREDRAW | CS_DBLCLKS;
    wc.lpfnWndProc = &NativeWindow::wnd_proc_thunk;
    wc.hInstance = GetModuleHandleW(nullptr);
    wc.hCursor = cursor_arrow_;
    wc.lpszClassName = class_name.c_str();
    RegisterClassExW(&wc);

    hwnd_ = CreateWindowExW(WS_EX_APPWINDOW, class_name.c_str(), title_wide.c_str(), WS_OVERLAPPEDWINDOW,
                            CW_USEDEFAULT, CW_USEDEFAULT, cfg_.width, cfg_.height, nullptr, nullptr, wc.hInstance, this);
    if (!hwnd_) return false;

    dpi_scale_ = query_window_dpi_scale(hwnd_);
    const UINT dpi = static_cast<UINT>(std::lround(dpi_scale_ * 96.0f));
    const int pad = query_system_metric_for_dpi(kSmCxPaddedBorder, dpi);
    const int frame_x = query_system_metric_for_dpi(SM_CXFRAME, dpi) + pad;
    const int frame_y = query_system_metric_for_dpi(SM_CYFRAME, dpi) + pad;
    int phys_w = static_cast<int>(std::lround(static_cast<float>(cfg_.width) * dpi_scale_)) + frame_x * 2;
    int phys_h = static_cast<int>(std::lround(static_cast<float>(cfg_.height) * dpi_scale_)) + frame_y;
    HMONITOR mon = MonitorFromWindow(hwnd_, MONITOR_DEFAULTTONEAREST);
    MONITORINFO mi{};
    mi.cbSize = sizeof(MONITORINFO);
    if (mon != nullptr && GetMonitorInfoW(mon, &mi)) {
        const int work_w = static_cast<int>(mi.rcWork.right - mi.rcWork.left);
        const int work_h = static_cast<int>(mi.rcWork.bottom - mi.rcWork.top);
        const int margin = static_cast<int>(std::lround(24.0f * dpi_scale_));
        if (work_w > margin) phys_w = (std::min)(phys_w, work_w - margin);
        if (work_h > margin) phys_h = (std::min)(phys_h, work_h - margin);
    }

    apply_mica_backdrop(hwnd_, resolved_theme_, cfg_.enable_mica);
    SetWindowPos(hwnd_, nullptr, 0, 0, phys_w, phys_h,
                 SWP_NOMOVE | SWP_NOZORDER | SWP_NOACTIVATE | SWP_FRAMECHANGED);
    if (cfg_.exclude_from_capture) lux::win32::set_capture_excluded(hwnd_, true);
    if (!renderer_.initialize(hwnd_)) return false;
    RECT rc{};
    GetClientRect(hwnd_, &rc);
    renderer_.resize(static_cast<uint32_t>((std::max)(1L, static_cast<long>(rc.right - rc.left))),
                     static_cast<uint32_t>((std::max)(1L, static_cast<long>(rc.bottom - rc.top))), dpi_scale_);
    if (cfg_.enable_tray) tray_.attach(hwnd_, cfg_.brand, resolved_theme_, title_wide);

    ShowWindow(hwnd_, SW_SHOW);
    UpdateWindow(hwnd_);
    return true;
}

void NativeWindow::set_frame_builder(BuildFrameFn builder) { frame_builder_ = std::move(builder); invalidate(); }
void NativeWindow::set_callbacks(WindowCallbacks callbacks) { callbacks_ = std::move(callbacks); }
void NativeWindow::set_theme_mode(ThemeMode mode) { cfg_.theme_mode = mode; refresh_theme_from_system(); }
void NativeWindow::set_direction(Direction dir) { cfg_.direction = dir; layout_state_.direction = dir; invalidate(); }
void NativeWindow::set_settings_mode(bool settings_mode) { layout_state_.settings_mode = settings_mode; invalidate(); }
void NativeWindow::set_capture_excluded(bool excluded) {
    cfg_.exclude_from_capture = excluded;
    if (hwnd_) lux::win32::set_capture_excluded(hwnd_, excluded);
}
void NativeWindow::invalidate() noexcept { if (hwnd_) InvalidateRect(hwnd_, nullptr, FALSE); }
void NativeWindow::trigger_spirit_click() { tray_.trigger_click_motion(GetTickCount64(), query_reduced_motion()); }

int32_t NativeWindow::run_loop() {
    MSG msg{};
    while (GetMessageW(&msg, nullptr, 0U, 0U) > 0) {
        TranslateMessage(&msg);
        DispatchMessageW(&msg);
    }
    return static_cast<int32_t>(msg.wParam);
}

void NativeWindow::destroy() noexcept {
    if (hwnd_) {
        KillTimer(hwnd_, kTimerAnimationId);
        tray_.detach();
        renderer_.release();
        DestroyWindow(hwnd_);
        hwnd_ = nullptr;
    }
}

void NativeWindow::refresh_theme_from_system() noexcept {
    resolved_theme_ = resolve_theme(cfg_.theme_mode, query_system_dark_mode());
    if (hwnd_) {
        apply_mica_backdrop(hwnd_, resolved_theme_, cfg_.enable_mica);
        tray_.set_theme(resolved_theme_);
        InvalidateRect(hwnd_, nullptr, FALSE);
    }
}

void NativeWindow::sync_animation_timer() noexcept {
    if (!hwnd_) return;
    const bool need = orb_.needs_frame() && !query_reduced_motion();
    if (need && !anim_timer_active_) {
        last_tick_ms_ = GetTickCount64();
        SetTimer(hwnd_, kTimerAnimationId, 16U, nullptr);
        anim_timer_active_ = true;
    } else if (!need && anim_timer_active_) {
        KillTimer(hwnd_, kTimerAnimationId);
        anim_timer_active_ = false;
    }
}

void NativeWindow::paint_now() {
    if (!hwnd_) return;
    RECT rc{};
    GetClientRect(hwnd_, &rc);
    const float w_dip = static_cast<float>(rc.right - rc.left) / dpi_scale_;
    const float h_dip = static_cast<float>(rc.bottom - rc.top) / dpi_scale_;
    cached_layout_ = compute_shell_layout(layout_state_, w_dip, h_dip, dpi_scale_);
    const Palette& pal = tokens::palette_for(resolved_theme_);
    render_list_.clear();
    render_list_.direction = layout_state_.direction;
    emit_shell_chrome(render_list_, cached_layout_, pal, cfg_.enable_mica, dpi_scale_);
    if (frame_builder_) {
        frame_builder_(render_list_, cached_layout_, pal, dpi_scale_, orb_.snapshot(query_reduced_motion()));
    }
    renderer_.render(render_list_);
}

LRESULT CALLBACK NativeWindow::wnd_proc_thunk(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) {
    NativeWindow* self = nullptr;
    if (msg == WM_NCCREATE) {
        self = static_cast<NativeWindow*>(reinterpret_cast<CREATESTRUCTW*>(lp)->lpCreateParams);
        SetWindowLongPtrW(hwnd, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(self));
        self->hwnd_ = hwnd;
    } else {
        self = reinterpret_cast<NativeWindow*>(GetWindowLongPtrW(hwnd, GWLP_USERDATA));
    }
    return self ? self->handle_message(msg, wp, lp) : DefWindowProcW(hwnd, msg, wp, lp);
}

LRESULT NativeWindow::handle_message(UINT msg, WPARAM wp, LPARAM lp) {
    if (wake_msg_ != 0U && msg == wake_msg_) {
        ShowWindow(hwnd_, IsIconic(hwnd_) ? SW_RESTORE : SW_SHOW);
        SetForegroundWindow(hwnd_);
        trigger_spirit_click();
        return 0;
    }

    switch (msg) {
        case WM_NCCALCSIZE:
            if (wp == TRUE) {
                auto* params = reinterpret_cast<NCCALCSIZE_PARAMS*>(lp);
                const UINT dpi = static_cast<UINT>(std::lround(dpi_scale_ * 96.0f));
                const int pad = query_system_metric_for_dpi(kSmCxPaddedBorder, dpi);
                const int frame_x = query_system_metric_for_dpi(SM_CXFRAME, dpi) + pad;
                const int frame_y = query_system_metric_for_dpi(SM_CYFRAME, dpi) + pad;
                params->rgrc[0].left += frame_x;
                params->rgrc[0].right -= frame_x;
                params->rgrc[0].bottom -= frame_y;
                if (IsZoomed(hwnd_)) {
                    params->rgrc[0].top += frame_y;
                }
                return 0;
            }
            break;
        case WM_ERASEBKGND: return 1;
        case WM_SIZE: renderer_.resize(LOWORD(lp), HIWORD(lp), dpi_scale_); invalidate(); return 0;
        case WM_DPICHANGED: {
            dpi_scale_ = static_cast<float>(HIWORD(wp)) / 96.0f;
            if (const auto* s = reinterpret_cast<const RECT*>(lp)) {
                SetWindowPos(hwnd_, nullptr, s->left, s->top, s->right - s->left, s->bottom - s->top, SWP_NOZORDER | SWP_NOACTIVATE);
            }
            invalidate();
            return 0;
        }
        case WM_SETTINGCHANGE: refresh_theme_from_system(); return 0;
        case WM_NCHITTEST: {
            POINT pt{GET_X_LPARAM(lp), GET_Y_LPARAM(lp)};
            ScreenToClient(hwnd_, &pt);
            RECT cr{};
            GetClientRect(hwnd_, &cr);
            if (!IsZoomed(hwnd_)) {
                const int b = (std::max)(6, static_cast<int>(std::lround(6.0f * dpi_scale_)));
                const bool left = pt.x < b;
                const bool right = pt.x >= cr.right - b;
                const bool top = pt.y < b;
                const bool bottom = pt.y >= cr.bottom - b;
                if (top && left) return HTTOPLEFT;
                if (top && right) return HTTOPRIGHT;
                if (bottom && left) return HTBOTTOMLEFT;
                if (bottom && right) return HTBOTTOMRIGHT;
                if (top) return HTTOP;
                if (left) return HTLEFT;
                if (right) return HTRIGHT;
                if (bottom) return HTBOTTOM;
            }
            const HitRegion hit = render_list_.hit_test(
                static_cast<float>(pt.x) / dpi_scale_, static_cast<float>(pt.y) / dpi_scale_);
            if (hit.kind == HitTargetKind::CaptionMinimize ||
                hit.kind == HitTargetKind::CaptionMaximize ||
                hit.kind == HitTargetKind::CaptionClose) {
                return HTCLIENT;
            }
            return (hit.kind == HitTargetKind::TitlebarDrag) ? HTCAPTION : HTCLIENT;
        }
        case WM_SETCURSOR:
            if (LOWORD(lp) == HTCLIENT) {
                POINT pt{};
                GetCursorPos(&pt);
                ScreenToClient(hwnd_, &pt);
                const HitRegion hit = render_list_.hit_test(static_cast<float>(pt.x) / dpi_scale_, static_cast<float>(pt.y) / dpi_scale_);
                HCURSOR cur = cursor_arrow_;
                if (layout_state_.dragging || hit.cursor == CursorKind::EwResize) cur = cursor_sizewe_;
                else if (hit.cursor == CursorKind::Pointer) cur = cursor_hand_;
                else if (hit.cursor == CursorKind::IBeam) cur = cursor_ibeam_;
                SetCursor(cur);
                return TRUE;
            }
            break;
        case WM_LBUTTONDOWN: {
            const float x = static_cast<float>(GET_X_LPARAM(lp)) / dpi_scale_;
            const float y = static_cast<float>(GET_Y_LPARAM(lp)) / dpi_scale_;
            const HitRegion hit = render_list_.hit_test(x, y);
            if (is_resizer_hit(hit.kind)) { SetCapture(hwnd_); layout_state_.begin_drag(x); invalidate(); }
            else if (hit.kind == HitTargetKind::CaptionClose) PostMessageW(hwnd_, WM_CLOSE, 0, 0);
            else if (hit.kind == HitTargetKind::CaptionMinimize) ShowWindow(hwnd_, SW_MINIMIZE);
            else if (hit.kind == HitTargetKind::CaptionMaximize) ShowWindow(hwnd_, IsZoomed(hwnd_) ? SW_RESTORE : SW_MAXIMIZE);
            else {
                if (hit.kind == HitTargetKind::BrandLogo) trigger_spirit_click();
                else if (hit.kind == HitTargetKind::FloatingOrb) { orb_.transition(FloatingOrbState::Wake); sync_animation_timer(); }
                if (callbacks_.on_click) callbacks_.on_click(hit, x, y);
                invalidate();
            }
            return 0;
        }
        case WM_LBUTTONDBLCLK: {
            const float x = static_cast<float>(GET_X_LPARAM(lp)) / dpi_scale_;
            const float y = static_cast<float>(GET_Y_LPARAM(lp)) / dpi_scale_;
            if (is_resizer_hit(render_list_.hit_test(x, y).kind)) { layout_state_.double_click_resizer(); invalidate(); }
            return 0;
        }
        case WM_MOUSEMOVE: {
            const float x = static_cast<float>(GET_X_LPARAM(lp)) / dpi_scale_;
            const float y = static_cast<float>(GET_Y_LPARAM(lp)) / dpi_scale_;
            if (layout_state_.dragging) { layout_state_.update_drag(x, cached_layout_.viewport.width); }
            else {
                const HitRegion hit = render_list_.hit_test(x, y);
                layout_state_.set_resizer_hover(is_resizer_hit(hit.kind));
                if (callbacks_.on_hover) callbacks_.on_hover(hit, x, y);
            }
            invalidate();
            return 0;
        }
        case WM_LBUTTONUP:
            if (layout_state_.dragging) { ReleaseCapture(); layout_state_.end_drag(); invalidate(); }
            return 0;
        case WM_MOUSEWHEEL: {
            POINT pt{GET_X_LPARAM(lp), GET_Y_LPARAM(lp)};
            ScreenToClient(hwnd_, &pt);
            const float notches = static_cast<float>(GET_WHEEL_DELTA_WPARAM(wp)) / static_cast<float>(WHEEL_DELTA);
            if (callbacks_.on_wheel) {
                callbacks_.on_wheel(-notches * 48.0f, static_cast<float>(pt.x) / dpi_scale_, static_cast<float>(pt.y) / dpi_scale_);
                invalidate();
            }
            return 0;
        }
        case WM_KEYDOWN: {
            const bool ctrl = (GetKeyState(VK_CONTROL) & 0x8000) != 0;
            const bool shift = (GetKeyState(VK_SHIFT) & 0x8000) != 0;
            if (wp == VK_ESCAPE && callbacks_.on_escape) { callbacks_.on_escape(); invalidate(); return 0; }
            if (ctrl && wp == VK_OEM_COMMA && callbacks_.on_open_settings) { callbacks_.on_open_settings(); invalidate(); return 0; }
            if (ctrl && wp == 'K' && callbacks_.on_open_cmdk) { callbacks_.on_open_cmdk(); invalidate(); return 0; }
            if (callbacks_.on_key_down) { callbacks_.on_key_down(static_cast<uint32_t>(wp), ctrl, shift); invalidate(); }
            return 0;
        }
        case WM_CHAR: {
            const wchar_t ch = static_cast<wchar_t>(wp);
            if ((ch >= 0x20 || ch == L'\b') && callbacks_.on_text_input) {
                callbacks_.on_text_input(wide_to_utf8(std::wstring(1, ch)));
                invalidate();
            }
            return 0;
        }
        case WM_IME_STARTCOMPOSITION:
            if (callbacks_.on_ime_composition) callbacks_.on_ime_composition("", false);
            return 0;
        case WM_IME_COMPOSITION:
            if (callbacks_.on_ime_composition) {
                if ((lp & GCS_RESULTSTR) != 0) { callbacks_.on_ime_composition(query_ime_string(hwnd_, GCS_RESULTSTR), true); invalidate(); }
                else if ((lp & GCS_COMPSTR) != 0) { callbacks_.on_ime_composition(query_ime_string(hwnd_, GCS_COMPSTR), false); invalidate(); }
            }
            return 0;
        case WM_IME_ENDCOMPOSITION:
            if (callbacks_.on_ime_composition) { callbacks_.on_ime_composition("", false); invalidate(); }
            return 0;
        case WM_TIMER: {
            const uint64_t now = GetTickCount64();
            if (wp == kTimerSpiritIconId) { tray_.on_timer_tick(now, query_reduced_motion()); return 0; }
            if (wp == kTimerAnimationId) {
                const uint32_t dt = static_cast<uint32_t>(now >= last_tick_ms_ ? (now - last_tick_ms_) : 16U);
                last_tick_ms_ = now;
                orb_.step(dt, query_reduced_motion());
                sync_animation_timer();
                invalidate();
                return 0;
            }
            break;
        }
        case WM_ACTIVATE: if (LOWORD(wp) != WA_INACTIVE) trigger_spirit_click(); break;
        case WM_PAINT: { PAINTSTRUCT ps{}; BeginPaint(hwnd_, &ps); paint_now(); EndPaint(hwnd_, &ps); return 0; }
        case WM_DESTROY: PostQuitMessage(0); return 0;
        default: break;
    }
    return DefWindowProcW(hwnd_, msg, wp, lp);
}

} // namespace lux::win32

#endif // _WIN32
