#ifdef _WIN32

#include "win32_shell.hpp"

#include <windowsx.h>

namespace lux::win32 {

NativeWindow::NativeWindow(WindowConfig cfg)
    : cfg_(std::move(cfg)),
      layout_state_(ShellLayoutState::create(cfg_.brand, cfg_.direction)) {}

NativeWindow::~NativeWindow() {
    destroy();
}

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
    wc.hbrBackground = nullptr; // Zero white flash: WARP D2D paints first frame immediately.
    wc.lpszClassName = class_name.c_str();
    RegisterClassExW(&wc);

    DWORD ex_style = WS_EX_APPWINDOW;
    if (cfg_.direction == Direction::Rtl) {
        ex_style |= WS_EX_LAYOUTRTL;
    }

    hwnd_ = CreateWindowExW(
        ex_style,
        class_name.c_str(),
        title_wide.c_str(),
        WS_OVERLAPPEDWINDOW,
        CW_USEDEFAULT,
        CW_USEDEFAULT,
        cfg_.width,
        cfg_.height,
        nullptr,
        nullptr,
        wc.hInstance,
        this);

    if (hwnd_ == nullptr) {
        return false;
    }

    dpi_scale_ = query_window_dpi_scale(hwnd_);
    apply_mica_backdrop(hwnd_, resolved_theme_, cfg_.enable_mica);
    if (!renderer_.initialize(hwnd_)) {
        return false;
    }

    if (cfg_.enable_tray) {
        tray_.attach(hwnd_, cfg_.brand, resolved_theme_, title_wide);
    }

    ShowWindow(hwnd_, SW_SHOW);
    UpdateWindow(hwnd_);
    return true;
}

void NativeWindow::set_frame_builder(BuildFrameFn builder) {
    frame_builder_ = std::move(builder);
    if (hwnd_ != nullptr) {
        InvalidateRect(hwnd_, nullptr, FALSE);
    }
}

void NativeWindow::set_theme_mode(ThemeMode mode) {
    cfg_.theme_mode = mode;
    refresh_theme_from_system();
}

void NativeWindow::trigger_spirit_click() {
    tray_.trigger_click_motion(GetTickCount64(), query_reduced_motion());
}

int32_t NativeWindow::run_loop() {
    MSG msg{};
    // Pure event-driven GetMessageW loop -> 0% idle CPU/GPU.
    while (GetMessageW(&msg, nullptr, 0U, 0U) > 0) {
        TranslateMessage(&msg);
        DispatchMessageW(&msg);
    }
    return static_cast<int32_t>(msg.wParam);
}

void NativeWindow::destroy() noexcept {
    if (hwnd_ != nullptr) {
        KillTimer(hwnd_, kTimerAnimationId);
        tray_.detach();
        renderer_.release();
        DestroyWindow(hwnd_);
        hwnd_ = nullptr;
    }
}

void NativeWindow::refresh_theme_from_system() noexcept {
    const ResolvedTheme next = resolve_theme(cfg_.theme_mode, query_system_dark_mode());
    resolved_theme_ = next;
    if (hwnd_ != nullptr) {
        apply_mica_backdrop(hwnd_, resolved_theme_, cfg_.enable_mica);
        tray_.set_theme(resolved_theme_);
        InvalidateRect(hwnd_, nullptr, FALSE);
    }
}

void NativeWindow::sync_animation_timer() noexcept {
    if (hwnd_ == nullptr) {
        return;
    }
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
    if (hwnd_ == nullptr) {
        return;
    }
    RECT rc{};
    GetClientRect(hwnd_, &rc);
    const float w_dip = static_cast<float>(rc.right - rc.left) / dpi_scale_;
    const float h_dip = static_cast<float>(rc.bottom - rc.top) / dpi_scale_;

    cached_layout_ = compute_shell_layout(layout_state_, w_dip, h_dip, dpi_scale_);
    const Palette& pal = tokens::palette_for(resolved_theme_);
    render_list_.clear();
    emit_shell_chrome(render_list_, cached_layout_, pal, cfg_.enable_mica, dpi_scale_);

    if (frame_builder_) {
        frame_builder_(
            render_list_,
            cached_layout_,
            pal,
            dpi_scale_,
            orb_.snapshot(query_reduced_motion()));
    }
    renderer_.render(render_list_);
}

LRESULT CALLBACK NativeWindow::wnd_proc_thunk(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) {
    NativeWindow* self = nullptr;
    if (msg == WM_NCCREATE) {
        auto* cs = reinterpret_cast<CREATESTRUCTW*>(lp);
        self = static_cast<NativeWindow*>(cs->lpCreateParams);
        SetWindowLongPtrW(hwnd, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(self));
        self->hwnd_ = hwnd;
    } else {
        self = reinterpret_cast<NativeWindow*>(GetWindowLongPtrW(hwnd, GWLP_USERDATA));
    }
    if (self != nullptr) {
        return self->handle_message(msg, wp, lp);
    }
    return DefWindowProcW(hwnd, msg, wp, lp);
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
                return 0; // Borderless full-bleed client area.
            }
            break;

        case WM_ERASEBKGND:
            return 1; // Prevent GDI white flash.

        case WM_SIZE: {
            const uint32_t w = LOWORD(lp);
            const uint32_t h = HIWORD(lp);
            renderer_.resize(w, h, dpi_scale_);
            InvalidateRect(hwnd_, nullptr, FALSE);
            return 0;
        }

        case WM_DPICHANGED: {
            dpi_scale_ = static_cast<float>(HIWORD(wp)) / 96.0f;
            const auto* suggested = reinterpret_cast<const RECT*>(lp);
            if (suggested != nullptr) {
                SetWindowPos(
                    hwnd_, nullptr,
                    suggested->left, suggested->top,
                    suggested->right - suggested->left,
                    suggested->bottom - suggested->top,
                    SWP_NOZORDER | SWP_NOACTIVATE);
            }
            InvalidateRect(hwnd_, nullptr, FALSE);
            return 0;
        }

        case WM_SETTINGCHANGE:
            refresh_theme_from_system();
            return 0;

        case WM_NCHITTEST: {
            POINT pt{GET_X_LPARAM(lp), GET_Y_LPARAM(lp)};
            ScreenToClient(hwnd_, &pt);
            const float x_dip = static_cast<float>(pt.x) / dpi_scale_;
            const float y_dip = static_cast<float>(pt.y) / dpi_scale_;
            const HitRegion hit = render_list_.hit_test(x_dip, y_dip);
            if (hit.kind == HitTargetKind::TitlebarDrag) {
                return HTCAPTION;
            }
            return HTCLIENT;
        }

        case WM_SETCURSOR: {
            if (LOWORD(lp) == HTCLIENT) {
                POINT pt{};
                GetCursorPos(&pt);
                ScreenToClient(hwnd_, &pt);
                const HitRegion hit = render_list_.hit_test(
                    static_cast<float>(pt.x) / dpi_scale_,
                    static_cast<float>(pt.y) / dpi_scale_);
                HCURSOR cur = cursor_arrow_;
                if (layout_state_.dragging || hit.cursor == CursorKind::EwResize) {
                    cur = cursor_sizewe_;
                } else if (hit.cursor == CursorKind::Pointer) {
                    cur = cursor_hand_;
                } else if (hit.cursor == CursorKind::IBeam) {
                    cur = cursor_ibeam_;
                }
                SetCursor(cur);
                return TRUE;
            }
            break;
        }

        case WM_LBUTTONDOWN: {
            const float x = static_cast<float>(GET_X_LPARAM(lp)) / dpi_scale_;
            const float y = static_cast<float>(GET_Y_LPARAM(lp)) / dpi_scale_;
            const HitRegion hit = render_list_.hit_test(x, y);
            if (hit.kind == HitTargetKind::SidebarResizer) {
                SetCapture(hwnd_);
                layout_state_.begin_drag(x);
                InvalidateRect(hwnd_, nullptr, FALSE);
            } else if (hit.kind == HitTargetKind::CaptionClose) {
                PostMessageW(hwnd_, WM_CLOSE, 0, 0);
            } else if (hit.kind == HitTargetKind::CaptionMinimize) {
                ShowWindow(hwnd_, SW_MINIMIZE);
            } else if (hit.kind == HitTargetKind::CaptionMaximize) {
                ShowWindow(hwnd_, IsZoomed(hwnd_) ? SW_RESTORE : SW_MAXIMIZE);
            } else if (hit.kind == HitTargetKind::BrandLogo) {
                trigger_spirit_click();
            } else if (hit.kind == HitTargetKind::FloatingOrb) {
                orb_.transition(FloatingOrbState::Wake);
                sync_animation_timer();
                InvalidateRect(hwnd_, nullptr, FALSE);
            }
            return 0;
        }

        case WM_LBUTTONDBLCLK: {
            const float x = static_cast<float>(GET_X_LPARAM(lp)) / dpi_scale_;
            const float y = static_cast<float>(GET_Y_LPARAM(lp)) / dpi_scale_;
            if (render_list_.hit_test(x, y).kind == HitTargetKind::SidebarResizer) {
                layout_state_.double_click_resizer();
                InvalidateRect(hwnd_, nullptr, FALSE);
            }
            return 0;
        }

        case WM_MOUSEMOVE: {
            const float x = static_cast<float>(GET_X_LPARAM(lp)) / dpi_scale_;
            const float y = static_cast<float>(GET_Y_LPARAM(lp)) / dpi_scale_;
            if (layout_state_.dragging) {
                layout_state_.update_drag(x, cached_layout_.viewport.width);
                InvalidateRect(hwnd_, nullptr, FALSE);
            } else {
                const bool hover_resizer =
                    render_list_.hit_test(x, y).kind == HitTargetKind::SidebarResizer;
                layout_state_.set_resizer_hover(hover_resizer);
                InvalidateRect(hwnd_, nullptr, FALSE);
            }
            return 0;
        }

        case WM_LBUTTONUP:
            if (layout_state_.dragging) {
                ReleaseCapture();
                layout_state_.end_drag();
                InvalidateRect(hwnd_, nullptr, FALSE);
            }
            return 0;

        case WM_TIMER: {
            const uint64_t now = GetTickCount64();
            if (wp == kTimerSpiritIconId) {
                tray_.on_timer_tick(now, query_reduced_motion());
                return 0;
            }
            if (wp == kTimerAnimationId) {
                const uint32_t dt = static_cast<uint32_t>(now >= last_tick_ms_ ? (now - last_tick_ms_) : 16U);
                last_tick_ms_ = now;
                orb_.step(dt, query_reduced_motion());
                sync_animation_timer();
                InvalidateRect(hwnd_, nullptr, FALSE);
                return 0;
            }
            break;
        }

        case WM_ACTIVATE:
            if (LOWORD(wp) != WA_INACTIVE) {
                trigger_spirit_click();
            }
            break;

        case WM_PAINT: {
            PAINTSTRUCT ps{};
            BeginPaint(hwnd_, &ps);
            paint_now();
            EndPaint(hwnd_, &ps);
            return 0;
        }

        case WM_DESTROY:
            PostQuitMessage(0);
            return 0;

        default:
            break;
    }
    return DefWindowProcW(hwnd_, msg, wp, lp);
}

} // namespace lux::win32

#endif // _WIN32
