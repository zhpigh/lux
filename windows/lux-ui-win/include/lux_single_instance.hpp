#pragma once
// Clean-room MIT / Apache-2.0 — Deterministic Single-Instance Protocol.
// Pure C++20 protocol naming & status shared across macOS tests and Win32 CreateMutexW.

#include "lux_tokens.hpp"

#include <string>

namespace lux {

enum class SingleInstanceStatus : uint8_t {
    AcquiredPrimary = 0,
    SecondaryWokePrimary = 1,
    SecondaryPrimaryNotFound = 2,
    Error = 3,
};

struct SingleInstanceSpec {
    AppBrand brand = AppBrand::Jvs;
    std::string mutex_name;
    std::string window_class_name;
    std::string wake_message_name;

    static SingleInstanceSpec for_brand(AppBrand brand);
};

} // namespace lux
