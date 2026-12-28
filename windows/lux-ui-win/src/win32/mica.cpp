#ifdef _WIN32

#include "win32_shell.hpp"

#include <cwchar>

namespace lux::win32 {

std::wstring utf8_to_wide(std::string_view utf8) {
    if (utf8.empty()) {
        return {};
    }
    const int needed = MultiByteToWideChar(
        CP_UTF8, 0, utf8.data(), static_cast<int>(utf8.size()), nullptr, 0);
    if (needed <= 0) {
        return {};
    }
    std::wstring out(static_cast<size_t>(needed), L'\0');
    MultiByteToWideChar(
        CP_UTF8, 0, utf8.data(), static_cast<int>(utf8.size()), out.data(), needed);
    return out;
}

void enable_per_monitor_v2_dpi() noexcept {
    using SetDpiCtxFn = BOOL(WINAPI*)(DPI_AWARENESS_CONTEXT);
    HMODULE user32 = GetModuleHandleW(L"user32.dll");
    if (user32 != nullptr) {
        void* raw = reinterpret_cast<void*>(
            GetProcAddress(user32, "SetProcessDpiAwarenessContext"));
        auto fn = reinterpret_cast<SetDpiCtxFn>(raw);
        if (fn != nullptr) {
            // DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2 == (DPI_AWARENESS_CONTEXT)-4
            if (fn(reinterpret_cast<DPI_AWARENESS_CONTEXT>(-4))) {
                return;
            }
        }
    }
    SetProcessDPIAware();
}

float query_window_dpi_scale(HWND hwnd) noexcept {
    using GetDpiForWindowFn = UINT(WINAPI*)(HWND);
    HMODULE user32 = GetModuleHandleW(L"user32.dll");
    if (user32 != nullptr && hwnd != nullptr) {
        void* raw = reinterpret_cast<void*>(GetProcAddress(user32, "GetDpiForWindow"));
        auto fn = reinterpret_cast<GetDpiForWindowFn>(raw);
        if (fn != nullptr) {
            const UINT dpi = fn(hwnd);
            if (dpi >= 96U) {
                return static_cast<float>(dpi) / 96.0f;
            }
        }
    }
    HDC hdc = GetDC(hwnd);
    if (hdc != nullptr) {
        const int dpi = GetDeviceCaps(hdc, LOGPIXELSX);
        ReleaseDC(hwnd, hdc);
        if (dpi >= 96) {
            return static_cast<float>(dpi) / 96.0f;
        }
    }
    return 1.0f;
}

bool query_system_dark_mode() noexcept {
    HKEY key = nullptr;
    constexpr wchar_t kSubKey[] =
        L"Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize";
    if (RegOpenKeyExW(HKEY_CURRENT_USER, kSubKey, 0, KEY_READ, &key) != ERROR_SUCCESS) {
        return true; // Default Dark per SSOT.
    }
    DWORD value = 0U;
    DWORD size = sizeof(value);
    const LSTATUS status = RegQueryValueExW(
        key, L"AppsUseLightTheme", nullptr, nullptr, reinterpret_cast<LPBYTE>(&value), &size);
    RegCloseKey(key);
    if (status != ERROR_SUCCESS) {
        return true;
    }
    return value == 0U;
}

bool query_reduced_motion() noexcept {
    BOOL client_anim = TRUE;
    if (SystemParametersInfoW(SPI_GETCLIENTAREAANIMATION, 0U, &client_anim, 0U)) {
        return client_anim == FALSE;
    }
    return false;
}

bool apply_mica_backdrop(HWND hwnd, ResolvedTheme theme, bool enable_mica) noexcept {
    if (hwnd == nullptr) {
        return false;
    }

    // 1. Sync immersive dark mode flag with explicit resolvedAppTheme (0 flash).
    const BOOL dark_mode = (theme == ResolvedTheme::Dark) ? TRUE : FALSE;
    DwmSetWindowAttribute(
        hwnd, kDwmwaUseImmersiveDarkMode, &dark_mode, sizeof(dark_mode));

    // 2. Native Windows 11 rounded corners (DWMWCP_ROUND = 2).
    const INT corner = kDwmwcpRound;
    DwmSetWindowAttribute(
        hwnd, kDwmwaWindowCornerPreference, &corner, sizeof(corner));

    if (!enable_mica) {
        return true;
    }

    // 3. Extend DWM glass frame across full client area so transparent sidebar reveals Mica,
    //    while WARP Direct2D paints right canvas 100% opaque #0A0A0A / #FAFAFB.
    const MARGINS margins{-1, -1, -1, -1};
    DwmExtendFrameIntoClientArea(hwnd, &margins);

    // 4. Windows 11 native Mica backdrop (DWMSBT_MAINWINDOW = 2).
    const INT backdrop = kDwmsbtMainWindow;
    const HRESULT hr = DwmSetWindowAttribute(
        hwnd, kDwmwaSystemBackdropType, &backdrop, sizeof(backdrop));
    return SUCCEEDED(hr);
}

} // namespace lux::win32

#endif // _WIN32
