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

std::string wide_to_utf8(std::wstring_view wide) {
    if (wide.empty()) {
        return {};
    }
    const int needed = WideCharToMultiByte(
        CP_UTF8, 0, wide.data(), static_cast<int>(wide.size()), nullptr, 0, nullptr, nullptr);
    if (needed <= 0) {
        return {};
    }
    std::string out(static_cast<size_t>(needed), '\0');
    WideCharToMultiByte(
        CP_UTF8, 0, wide.data(), static_cast<int>(wide.size()), out.data(), needed, nullptr, nullptr);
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
        return true;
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

    // 1. Sync immersive dark mode flag with explicit resolved theme (0ms flash).
    const BOOL dark_mode = (theme == ResolvedTheme::Dark) ? TRUE : FALSE;
    DwmSetWindowAttribute(
        hwnd, kDwmwaUseImmersiveDarkMode, &dark_mode, sizeof(dark_mode));

    // 2. Native Windows 11 rounded corners (DWMWCP_ROUND = 2).
    const INT corner = kDwmwcpRound;
    DwmSetWindowAttribute(
        hwnd, kDwmwaWindowCornerPreference, &corner, sizeof(corner));

    // 3. Coordinate glass margins and DWMWA_SYSTEMBACKDROP_TYPE atomically so Win11 24H2/26H2
    //    Mica never collapses to an opaque black frame.
    const MARGINS margins = enable_mica ? MARGINS{-1, -1, -1, -1} : MARGINS{0, 0, 0, 0};
    DwmExtendFrameIntoClientArea(hwnd, &margins);

    const INT backdrop = enable_mica ? kDwmsbtMainWindow : kDwmsbtNone;
    const HRESULT hr = DwmSetWindowAttribute(
        hwnd, kDwmwaSystemBackdropType, &backdrop, sizeof(backdrop));
    DwmFlush();
    return SUCCEEDED(hr) || !enable_mica;
}

bool set_capture_excluded(HWND hwnd, bool excluded) noexcept {
    if (hwnd == nullptr) {
        return false;
    }

    // Win11 24H2+: prefer SetWindowExclusionList so Mica backdrop composition stays intact
    // without black-screen corruption when capture exclusion is enabled.
    using SetWindowExclusionListFn = BOOL(WINAPI*)(HWND, UINT, const HWND*);
    HMODULE user32 = GetModuleHandleW(L"user32.dll");
    if (user32 != nullptr) {
        void* raw = reinterpret_cast<void*>(
            GetProcAddress(user32, tokens::materials::kWin11ExclusionApi.data()));
        auto fn = reinterpret_cast<SetWindowExclusionListFn>(raw);
        if (fn != nullptr) {
            const HWND self_list[1] = {hwnd};
            if (fn(hwnd, excluded ? 1U : 0U, excluded ? self_list : nullptr) != FALSE) {
                return true;
            }
        }
    }

    // Fallback for earlier Windows 11 / 10 builds.
    constexpr DWORD kWdaNone = 0x00000000U;
    constexpr DWORD kWdaExcludeFromCapture = 0x00000011U;
    return SetWindowDisplayAffinity(
        hwnd, excluded ? kWdaExcludeFromCapture : kWdaNone) != FALSE;
}

} // namespace lux::win32

#endif // _WIN32
