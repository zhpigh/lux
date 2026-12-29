// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.theme

import androidx.compose.runtime.Immutable
import androidx.compose.ui.graphics.Color
import dev.luxui.tokens.LuxPalette
import dev.luxui.tokens.LuxRgba
import dev.luxui.tokens.LuxTheme as LuxTokenTheme
import dev.luxui.tokens.LuxTokens as GeneratedTokens

/** Three-state appearance mode matching SSOT: System (default) / Light / Dark. */
enum class LuxAppearanceMode {
    SYSTEM,
    LIGHT,
    DARK;

    fun next(): LuxAppearanceMode = when (this) {
        SYSTEM -> LIGHT
        LIGHT -> DARK
        DARK -> SYSTEM
    }
}

enum class LuxContrastMode {
    STANDARD,
    HIGH
}

enum class LuxSurfaceProfile {
    STANDARD,
    OLED_BLACK,
    LIVING_ROOM_DARK
}

fun LuxRgba.toComposeColor(): Color = Color(argb)

/** Resolves [LuxAppearanceMode] against system dark mode without Material You color tint. */
fun resolveLuxDarkTheme(mode: LuxAppearanceMode, systemDark: Boolean): Boolean = when (mode) {
    LuxAppearanceMode.SYSTEM -> systemDark
    LuxAppearanceMode.LIGHT -> false
    LuxAppearanceMode.DARK -> true
}

/** Resolves all 5 v2 palettes from the 4D LuxThemeEnv axes. */
fun resolveLuxTokenTheme(
    appearanceMode: LuxAppearanceMode,
    systemDark: Boolean,
    contrastMode: LuxContrastMode = LuxContrastMode.STANDARD,
    surfaceProfile: LuxSurfaceProfile = LuxSurfaceProfile.STANDARD
): LuxTokenTheme {
    if (surfaceProfile == LuxSurfaceProfile.OLED_BLACK) return LuxTokenTheme.OLED_WATCH
    val isDark = resolveLuxDarkTheme(appearanceMode, systemDark)
    return when {
        isDark && contrastMode == LuxContrastMode.HIGH -> LuxTokenTheme.DARK_HIGH_CONTRAST
        !isDark && contrastMode == LuxContrastMode.HIGH -> LuxTokenTheme.LIGHT_HIGH_CONTRAST
        isDark -> LuxTokenTheme.DARK
        else -> LuxTokenTheme.LIGHT
    }
}

@Immutable
data class LuxColorScheme(
    val tokenTheme: LuxTokenTheme,
    val isDark: Boolean,
    val isHighContrast: Boolean,
    val transparent: Color,
    val bgCanvas: Color,
    val bgCanvasGrouped: Color,
    val bgSidebar: Color,
    val bgCard: Color,
    val bgCard2: Color,
    val bgBtnHover: Color,
    val bgTrack: Color,
    val bgElevated: Color,
    val bgInput: Color,
    val segThumb: Color,
    val textPrimary: Color,
    val textSecondary: Color,
    val textMuted: Color,
    val textDisabled: Color,
    val border: Color,
    val borderStrong: Color,
    val segTrackBorder: Color,
    val cardCatchlight: Color,
    val segThumbCatchlight: Color,
    val navHover: Color,
    val navActive: Color,
    val focusRing: Color,
    val switchOffTrack: Color,
    val switchOffKnob: Color,
    val switchMonoOnTrack: Color,
    val switchMonoOnKnob: Color,
    val switchMonoOffTrack: Color,
    val switchMonoOffKnob: Color,
    val switchGreenOnTrack: Color,
    val switchGreenOnKnob: Color,
    val switchGreenOffTrack: Color,
    val switchGreenOffKnob: Color,
    val pillActive: Color,
    val pillActiveText: Color,
    val scrim: Color,
    val shadowSubtle: Color,
    val statusSuccess: Color,
    val statusInfo: Color,
    val statusWarning: Color,
    val statusDanger: Color,
    val statusSuccessSoft: Color,
    val statusInfoSoft: Color,
    val statusWarningSoft: Color,
    val statusDangerSoft: Color,
    val oledBlack: Color,
    val orbBg: Color,
    val orbBorder: Color,
    val islandTextPrimary: Color,
    val islandTextSecondary: Color,
    val islandTextMuted: Color,
    val resizerIdle: Color,
    val resizerHover: Color,
    val resizerActive: Color,
    val pressOverlay: Color,
    val dangerOnSolid: Color
)

fun luxColorScheme(tokenTheme: LuxTokenTheme): LuxColorScheme {
    val p: LuxPalette = GeneratedTokens.palette(tokenTheme)
    val isDark = tokenTheme != LuxTokenTheme.LIGHT && tokenTheme != LuxTokenTheme.LIGHT_HIGH_CONTRAST
    val isHc = tokenTheme == LuxTokenTheme.DARK_HIGH_CONTRAST || tokenTheme == LuxTokenTheme.LIGHT_HIGH_CONTRAST
    val onOled = p.textOnOled.toComposeColor()
    return LuxColorScheme(
        tokenTheme = tokenTheme,
        isDark = isDark,
        isHighContrast = isHc,
        transparent = p.transparent.toComposeColor(),
        bgCanvas = p.bgCanvas.toComposeColor(),
        bgCanvasGrouped = p.bgCanvasMobileGroup.toComposeColor(),
        bgSidebar = p.bgSidebar.toComposeColor(),
        bgCard = p.bgCard.toComposeColor(),
        bgCard2 = p.bgCardSecondary.toComposeColor(),
        bgBtnHover = p.bgCardSecondaryHover.toComposeColor(),
        bgTrack = p.bgTrack.toComposeColor(),
        bgElevated = p.bgElevated.toComposeColor(),
        bgInput = p.bgInput.toComposeColor(),
        segThumb = p.segThumb.toComposeColor(),
        textPrimary = p.textPrimary.toComposeColor(),
        textSecondary = p.textSecondary.toComposeColor(),
        textMuted = p.textMuted.toComposeColor(),
        textDisabled = p.textDisabled.toComposeColor(),
        border = p.border.toComposeColor(),
        borderStrong = p.borderStrong.toComposeColor(),
        segTrackBorder = p.segBorder.toComposeColor(),
        cardCatchlight = p.cardCatchlight.toComposeColor(),
        segThumbCatchlight = p.segThumbCatchlight.toComposeColor(),
        navHover = p.navHover.toComposeColor(),
        navActive = p.navActive.toComposeColor(),
        focusRing = p.focusRing.toComposeColor(),
        switchOffTrack = p.switchOffTrack.toComposeColor(),
        switchOffKnob = p.switchOffKnob.toComposeColor(),
        switchMonoOnTrack = p.switchMonoOnTrack.toComposeColor(),
        switchMonoOnKnob = p.switchMonoOnKnob.toComposeColor(),
        switchMonoOffTrack = p.switchMonoOffTrack.toComposeColor(),
        switchMonoOffKnob = p.switchMonoOffKnob.toComposeColor(),
        switchGreenOnTrack = p.switchGreenOnTrack.toComposeColor(),
        switchGreenOnKnob = p.switchGreenOnKnob.toComposeColor(),
        switchGreenOffTrack = p.switchGreenOffTrack.toComposeColor(),
        switchGreenOffKnob = p.switchGreenOffKnob.toComposeColor(),
        pillActive = p.pillActiveBg.toComposeColor(),
        pillActiveText = p.pillActiveText.toComposeColor(),
        scrim = p.scrim.toComposeColor(),
        shadowSubtle = p.shadowAmbient.toComposeColor(),
        statusSuccess = p.statusSuccess.toComposeColor(),
        statusInfo = p.statusInfo.toComposeColor(),
        statusWarning = p.statusWarning.toComposeColor(),
        statusDanger = p.statusDanger.toComposeColor(),
        statusSuccessSoft = p.statusSuccessSoft.toComposeColor(),
        statusInfoSoft = p.statusInfoSoft.toComposeColor(),
        statusWarningSoft = p.statusWarningSoft.toComposeColor(),
        statusDangerSoft = p.statusDangerSoft.toComposeColor(),
        oledBlack = p.bgOled.toComposeColor(),
        orbBg = p.orbSurface.toComposeColor(),
        orbBorder = p.orbBorder.toComposeColor(),
        islandTextPrimary = onOled,
        islandTextSecondary = onOled.copy(alpha = 0.68f),
        islandTextMuted = onOled.copy(alpha = 0.45f),
        resizerIdle = p.transparent.toComposeColor(),
        resizerHover = p.resizerHover.toComposeColor(),
        resizerActive = p.resizerActive.toComposeColor(),
        pressOverlay = p.navHover.toComposeColor(),
        dangerOnSolid = onOled
    )
}

fun luxDarkColorScheme(): LuxColorScheme = luxColorScheme(LuxTokenTheme.DARK)
fun luxLightColorScheme(): LuxColorScheme = luxColorScheme(LuxTokenTheme.LIGHT)
fun luxDarkHighContrastColorScheme(): LuxColorScheme = luxColorScheme(LuxTokenTheme.DARK_HIGH_CONTRAST)
fun luxLightHighContrastColorScheme(): LuxColorScheme = luxColorScheme(LuxTokenTheme.LIGHT_HIGH_CONTRAST)
fun luxOledWatchColorScheme(): LuxColorScheme = luxColorScheme(LuxTokenTheme.OLED_WATCH)
