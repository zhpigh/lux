// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.theme

import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.ReadOnlyComposable
import androidx.compose.runtime.Stable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.unit.LayoutDirection
import dev.luxui.tokens.LuxLocaleCatalog
import dev.luxui.tokens.LuxLocaleInfo
import dev.luxui.tokens.LuxStringTier
import dev.luxui.tokens.LuxStrings
import java.util.Locale

/**
 * Orthogonal LuxLocaleEnv axis for 4D lux-ui v2.0 architecture.
 * Supports all 30 locales from generated [LuxLocaleCatalog] with instant live switching,
 * deterministic `locale -> en -> key` fallback, RTL mirroring, and BiDi LTR isolation.
 */
@Immutable
data class LuxLocaleEnv(
    val selectedCode: String,
    val resolvedCode: String,
    val bcp47Tag: String,
    val isRtl: Boolean
) {
    val layoutDirection: LayoutDirection
        get() = if (isRtl) LayoutDirection.Rtl else LayoutDirection.Ltr

    fun str(key: String, tier: LuxStringTier = LuxStringTier.DEFAULT): String =
        LuxStrings.get(resolvedCode, key, tier)

    fun bidiIsolateLtr(text: String): String = LuxStrings.bidiIsolateLtr(text)

    fun localeNativeName(code: String): String {
        val norm = LuxLocaleCatalog.normalize(code)
        if (norm == "system") return str("languageSystem")
        return LuxLocaleCatalog.all.firstOrNull { it.code == norm }?.nativeName
            ?: str("languageSystem")
    }

    companion object {
        val allLocales: List<LuxLocaleInfo> = LuxLocaleCatalog.all

        fun resolveSystemLocale(deviceLocale: Locale = Locale.getDefault()): String {
            val tag = deviceLocale.toLanguageTag()
            val lang = deviceLocale.language.lowercase(Locale.ROOT)
            val script = deviceLocale.script
            val country = deviceLocale.country.uppercase(Locale.ROOT)
            val candidate = when {
                lang == "zh" && (script.equals("Hant", true) || country in setOf("TW", "HK", "MO")) -> "zh-Hant"
                lang == "zh" -> "zh-Hans"
                lang == "pt" -> "pt-BR"
                tag.isNotBlank() -> LuxLocaleCatalog.normalize(tag)
                else -> "en"
            }
            val supported = LuxLocaleCatalog.all.firstOrNull {
                it.code.equals(candidate, ignoreCase = true) || it.code.equals(lang, ignoreCase = true)
            }
            return supported?.code ?: "en"
        }

        fun fromCode(
            selectedCode: String,
            deviceLocale: Locale = Locale.getDefault()
        ): LuxLocaleEnv {
            val normalized = LuxLocaleCatalog.normalize(selectedCode)
            val resolved = if (normalized == "system" || normalized.isBlank()) {
                resolveSystemLocale(deviceLocale)
            } else {
                val exact = LuxLocaleCatalog.all.firstOrNull { it.code == normalized }?.code
                exact ?: "en"
            }
            val info = LuxLocaleCatalog.all.firstOrNull { it.code == resolved }
            return LuxLocaleEnv(
                selectedCode = normalized.ifBlank { "system" },
                resolvedCode = resolved,
                bcp47Tag = info?.bcp47 ?: resolved,
                isRtl = LuxLocaleCatalog.isRtl(resolved)
            )
        }
    }
}

/** Mutable live controller for instant locale switching with zero restart. */
@Stable
class LuxLocaleController(initialCode: String = "system") {
    var localeCode: String by mutableStateOf(LuxLocaleCatalog.normalize(initialCode))
        private set

    fun setLocale(code: String) {
        localeCode = LuxLocaleCatalog.normalize(code)
    }

    fun resolve(deviceLocale: Locale = Locale.getDefault()): LuxLocaleEnv =
        LuxLocaleEnv.fromCode(localeCode, deviceLocale)
}

@Composable
fun rememberLuxLocaleController(initialCode: String = "system"): LuxLocaleController =
    remember(initialCode) { LuxLocaleController(initialCode) }

val LocalLuxLocale = staticCompositionLocalOf { LuxLocaleEnv.fromCode("en") }

@Composable
@ReadOnlyComposable
fun luxString(key: String, tier: LuxStringTier = LuxStringTier.DEFAULT): String =
    LocalLuxLocale.current.str(key, tier)

@Composable
@ReadOnlyComposable
fun luxBidiLtr(text: String): String =
    LocalLuxLocale.current.bidiIsolateLtr(text)
