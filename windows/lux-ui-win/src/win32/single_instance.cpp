#ifdef _WIN32

#include "win32_shell.hpp"

namespace lux::win32 {

SingleInstanceGuard::~SingleInstanceGuard() {
    release();
}

SingleInstanceStatus SingleInstanceGuard::acquire(AppBrand brand) {
    release();
    const SingleInstanceSpec spec = SingleInstanceSpec::for_brand(brand);
    const std::wstring w_mutex = utf8_to_wide(spec.mutex_name);
    const std::wstring w_class = utf8_to_wide(spec.window_class_name);
    const std::wstring w_wake = utf8_to_wide(spec.wake_message_name);

    wake_msg_ = RegisterWindowMessageW(w_wake.c_str());
    mutex_ = CreateMutexW(nullptr, TRUE, w_mutex.c_str());
    if (mutex_ == nullptr) {
        return SingleInstanceStatus::Error;
    }

    if (GetLastError() == ERROR_ALREADY_EXISTS) {
        CloseHandle(mutex_);
        mutex_ = nullptr;

        HWND existing = FindWindowW(w_class.c_str(), nullptr);
        if (existing != nullptr) {
            ShowWindow(existing, IsIconic(existing) ? SW_RESTORE : SW_SHOW);
            if (wake_msg_ != 0U) {
                DWORD_PTR ignored = 0U;
                SendMessageTimeoutW(
                    existing, wake_msg_, 0, 0, SMTO_ABORTIFHUNG, 1000U, &ignored);
            }
            SetForegroundWindow(existing);
            return SingleInstanceStatus::SecondaryWokePrimary;
        }
        return SingleInstanceStatus::SecondaryPrimaryNotFound;
    }

    return SingleInstanceStatus::AcquiredPrimary;
}

void SingleInstanceGuard::release() noexcept {
    if (mutex_ != nullptr) {
        ReleaseMutex(mutex_);
        CloseHandle(mutex_);
        mutex_ = nullptr;
    }
}

} // namespace lux::win32

#endif // _WIN32
