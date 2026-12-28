// SPDX-License-Identifier: MIT OR Apache-2.0
#pragma once

#include <array>

namespace lux::tokens {

struct LanguageEntry {
    const char* code;
    const char* native_name;
    bool is_rtl;
};

// System + 30 world languages (native self-names, RTL marked)
inline constexpr std::array<LanguageEntry, 31> kLanguages = {{
    {"system", "System", false},
    {"zh-CN", "简体中文", false},
    {"zh-TW", "繁體中文", false},
    {"en", "English", false},
    {"ja", "日本語", false},
    {"ko", "한국어", false},
    {"es", "Español", false},
    {"fr", "Français", false},
    {"de", "Deutsch", false},
    {"pt-BR", "Português", false},
    {"ru", "Русский", false},
    {"it", "Italiano", false},
    {"nl", "Nederlands", false},
    {"pl", "Polski", false},
    {"tr", "Türkçe", false},
    {"ar", "العربية", true},
    {"he", "עברית", true},
    {"fa", "فارسی", true},
    {"ur", "اردو", true},
    {"hi", "हिन्दी", false},
    {"bn", "বাংলা", false},
    {"th", "ไทย", false},
    {"vi", "Tiếng Việt", false},
    {"id", "Bahasa Indonesia", false},
    {"ms", "Bahasa Melayu", false},
    {"uk", "Українська", false},
    {"cs", "Čeština", false},
    {"sv", "Svenska", false},
    {"da", "Dansk", false},
    {"fi", "Suomi", false},
    {"el", "Ελληνικά", false},
}};

} // namespace lux::tokens
