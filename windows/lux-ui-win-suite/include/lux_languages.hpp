// SPDX-License-Identifier: MIT OR Apache-2.0
#pragma once

// Consumes the generated 30-locale SSOT catalog directly (zero hardcoded CJK strings).
#if defined(__GNUC__) && !defined(__clang__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wmisleading-indentation"
#endif
#include "../../../tokens/generated/windows/lux_strings.hpp"
#if defined(__GNUC__) && !defined(__clang__)
#pragma GCC diagnostic pop
#endif

#include <string_view>

namespace lux::tokens {

inline constexpr const auto& kLanguages = lux::i18n::kLocales;

constexpr std::string_view normalize_language_code(std::string_view code) noexcept {
    return lux::i18n::normalize_locale(code);
}

constexpr bool is_language_rtl(std::string_view code) noexcept {
    return lux::i18n::is_rtl(code);
}

} // namespace lux::tokens
