#ifdef _WIN32

#include "win32_shell.hpp"

#include <cmath>
#include <cstring>

namespace lux::win32 {

namespace {
constexpr int kIconSize = 32;
constexpr float kDegToRad = 3.14159265358979323846f / 180.0f;

// Synthesizes a crisp 32x32 ARGB HICON aligned strictly to `ResolvedTheme`
// (Dark: obsidian plate #141416 + crisp white mark #F5F5F5; Light: porcelain #FFFFFF + ink #0F1115)
// so clicking the taskbar/tray NEVER flashes dark<->light.
HICON create_spirit_frame_icon(ResolvedTheme theme, const SpiritClickPose& pose) noexcept {
    BITMAPV5HEADER bi{};
    bi.bV5Size = sizeof(BITMAPV5HEADER);
    bi.bV5Width = kIconSize;
    bi.bV5Height = -kIconSize; // top-down DIB
    bi.bV5Planes = 1;
    bi.bV5BitCount = 32;
    bi.bV5Compression = BI_BITFIELDS;
    bi.bV5RedMask = 0x00FF0000U;
    bi.bV5GreenMask = 0x0000FF00U;
    bi.bV5BlueMask = 0x000000FFU;
    bi.bV5AlphaMask = 0xFF000000U;

    void* bits = nullptr;
    HDC hdc = GetDC(nullptr);
    HBITMAP color_bmp = CreateDIBSection(
        hdc, reinterpret_cast<BITMAPINFO*>(&bi), DIB_RGB_COLORS, &bits, nullptr, 0);
    ReleaseDC(nullptr, hdc);
    if (color_bmp == nullptr || bits == nullptr) {
        return nullptr;
    }

    auto* pixels = static_cast<uint32_t*>(bits);
    const Palette& pal = tokens::palette_for(theme);
    const ColorRgba bg = pal.orb_bg;
    const ColorRgba fg = pal.text_primary;

    const float rad = pose.primary.rotate_deg * kDegToRad;
    const float cs = std::cos(rad);
    const float sn = std::sin(rad);
    const float tx = pose.primary.translate_x * (static_cast<float>(kIconSize) / 512.0f);
    const float ty = pose.primary.translate_y * (static_cast<float>(kIconSize) / 512.0f);

    const float half = static_cast<float>(kIconSize) * 0.5f;
    for (int y = 0; y < kIconSize; ++y) {
        for (int x = 0; x < kIconSize; ++x) {
            const float dx = (static_cast<float>(x) + 0.5f) - half;
            const float dy = (static_cast<float>(y) + 0.5f) - half;
            const float dist = std::sqrt(dx * dx + dy * dy);
            if (dist > half - 1.0f) {
                pixels[y * kIconSize + x] = 0x00000000U;
                continue;
            }
            const float rx = (dx - tx) * cs + (dy - ty) * sn;
            const float ry = -(dx - tx) * sn + (dy - ty) * cs;
            const bool on_crest = (std::fabs(rx) < 6.0f && std::fabs(ry) < 7.0f) &&
                                  ((rx * rx) / 36.0f + (ry * ry) / 49.0f <= 1.0f);
            const ColorRgba px = on_crest ? fg : bg;
            pixels[y * kIconSize + x] =
                (static_cast<uint32_t>(px.a) << 24U) |
                (static_cast<uint32_t>(px.r) << 16U) |
                (static_cast<uint32_t>(px.g) << 8U) |
                static_cast<uint32_t>(px.b);
        }
    }

    HBITMAP mask_bmp = CreateBitmap(kIconSize, kIconSize, 1, 1, nullptr);
    ICONINFO ii{};
    ii.fIcon = TRUE;
    ii.hbmColor = color_bmp;
    ii.hbmMask = mask_bmp;
    HICON icon = CreateIconIndirect(&ii);

    DeleteObject(color_bmp);
    DeleteObject(mask_bmp);
    return icon;
}
} // namespace

TrayIconController::~TrayIconController() {
    detach();
    destroy_icon_frames();
}

void TrayIconController::destroy_icon_frames() noexcept {
    for (HICON& icon : frames_) {
        if (icon != nullptr) {
            DestroyIcon(icon);
            icon = nullptr;
        }
    }
    if (static_icon_ != nullptr) {
        DestroyIcon(static_icon_);
        static_icon_ = nullptr;
    }
}

void TrayIconController::rebuild_icon_frames() noexcept {
    destroy_icon_frames();
    const auto sampled = sample_spirit_win_icon_frames(brand_, false);
    for (size_t i = 0; i < frames_.size(); ++i) {
        frames_[i] = create_spirit_frame_icon(theme_, sampled[i]);
    }
    static_icon_ = create_spirit_frame_icon(theme_, SpiritClickPose{});
}

void TrayIconController::apply_icon(HICON icon) noexcept {
    if (hwnd_ == nullptr || icon == nullptr) {
        return;
    }
    SendMessageW(hwnd_, WM_SETICON, ICON_SMALL, reinterpret_cast<LPARAM>(icon));
    SendMessageW(hwnd_, WM_SETICON, ICON_BIG, reinterpret_cast<LPARAM>(icon));

    if (attached_) {
        NOTIFYICONDATAW nid{};
        nid.cbSize = sizeof(NOTIFYICONDATAW);
        nid.hWnd = hwnd_;
        nid.uID = 1U;
        nid.uFlags = NIF_ICON;
        nid.hIcon = icon;
        Shell_NotifyIconW(NIM_MODIFY, &nid);
    }
}

bool TrayIconController::attach(
    HWND hwnd,
    AppBrand brand,
    ResolvedTheme theme,
    const std::wstring& tooltip) {
    hwnd_ = hwnd;
    brand_ = brand;
    theme_ = theme;
    tooltip_ = tooltip;
    click_ctrl_ = SpiritClickController(brand);
    rebuild_icon_frames();

    NOTIFYICONDATAW nid{};
    nid.cbSize = sizeof(NOTIFYICONDATAW);
    nid.hWnd = hwnd_;
    nid.uID = 1U;
    nid.uFlags = NIF_MESSAGE | NIF_ICON | NIF_TIP;
    nid.uCallbackMessage = kWmTrayCallback;
    nid.hIcon = static_icon_;
    (void)wcsncpy_s(nid.szTip, ARRAYSIZE(nid.szTip), tooltip_.c_str(), _TRUNCATE);

    attached_ = (Shell_NotifyIconW(NIM_ADD, &nid) == TRUE);
    apply_icon(static_icon_);
    return attached_;
}

void TrayIconController::detach() noexcept {
    if (attached_ && hwnd_ != nullptr) {
        KillTimer(hwnd_, kTimerSpiritIconId);
        NOTIFYICONDATAW nid{};
        nid.cbSize = sizeof(NOTIFYICONDATAW);
        nid.hWnd = hwnd_;
        nid.uID = 1U;
        Shell_NotifyIconW(NIM_DELETE, &nid);
        attached_ = false;
    }
}

void TrayIconController::set_theme(ResolvedTheme theme) noexcept {
    if (theme == theme_ && static_icon_ != nullptr) {
        return;
    }
    theme_ = theme;
    rebuild_icon_frames();
    apply_icon(static_icon_);
}

bool TrayIconController::trigger_click_motion(uint64_t now_ms, bool reduced_motion) noexcept {
    if (hwnd_ == nullptr || !click_ctrl_.trigger(now_ms, reduced_motion)) {
        return false;
    }
    // 10 frames across 360-420ms (~38ms/frame), killed immediately on finish (0% idle CPU).
    SetTimer(hwnd_, kTimerSpiritIconId, 38U, nullptr);
    return true;
}

bool TrayIconController::on_timer_tick(uint64_t now_ms, bool reduced_motion) noexcept {
    if (hwnd_ == nullptr) {
        return false;
    }
    click_ctrl_.advance(now_ms, reduced_motion);
    if (!click_ctrl_.is_animating()) {
        KillTimer(hwnd_, kTimerSpiritIconId);
        apply_icon(static_icon_);
        return false;
    }
    const uint32_t idx = click_ctrl_.current_win_frame_index(now_ms);
    if (idx < frames_.size() && frames_[idx] != nullptr) {
        apply_icon(frames_[idx]);
    }
    return true;
}

} // namespace lux::win32

#endif // _WIN32
