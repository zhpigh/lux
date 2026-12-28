// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.theme

import androidx.compose.runtime.Immutable
import androidx.compose.ui.graphics.Color
import com.lux.ui.tokens.LuxTokens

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

/**
 * Resolves [LuxAppearanceMode] against system dark mode without Material You color tint.
 */
fun resolveLuxDarkTheme(mode: LuxAppearanceMode, systemDark: Boolean): Boolean = when (mode) {
    LuxAppearanceMode.SYSTEM -> systemDark
    LuxAppearanceMode.LIGHT -> false
    LuxAppearanceMode.DARK -> true
}

@Immutable
data class LuxColorScheme(
    val isDark: Boolean,
    val bgCanvas: Color,
    val bgCanvasGrouped: Color,
    val bgSidebar: Color,
    val bgCard: Color,
    val bgCard2: Color,
    val bgBtnHover: Color,
    val bgTrack: Color,
    val bgElevated: Color,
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
    val switchOffTrack: Color,
    val switchOffKnob: Color,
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

fun luxDarkColorScheme(): LuxColorScheme = LuxColorScheme(
    isDark = true,
    bgCanvas = Color(LuxTokens.Dark.BG_CANVAS),
    bgCanvasGrouped = Color(LuxTokens.Dark.BG_CANVAS_GROUPED),
    bgSidebar = Color(LuxTokens.Dark.BG_SIDEBAR),
    bgCard = Color(LuxTokens.Dark.BG_CARD),
    bgCard2 = Color(LuxTokens.Dark.BG_CARD_2),
    bgBtnHover = Color(LuxTokens.Dark.BG_BTN_HOVER),
    bgTrack = Color(LuxTokens.Dark.BG_TRACK),
    bgElevated = Color(LuxTokens.Dark.BG_ELEVATED),
    segThumb = Color(LuxTokens.Dark.SEG_THUMB),
    textPrimary = Color(LuxTokens.Dark.TEXT_PRIMARY),
    textSecondary = Color(LuxTokens.Dark.TEXT_SECONDARY),
    textMuted = Color(LuxTokens.Dark.TEXT_MUTED),
    textDisabled = Color(LuxTokens.Dark.TEXT_DISABLED),
    border = Color(LuxTokens.Dark.BORDER),
    borderStrong = Color(LuxTokens.Dark.BORDER_STRONG),
    segTrackBorder = Color(LuxTokens.Dark.SEG_TRACK_BORDER),
    cardCatchlight = Color(LuxTokens.Dark.CARD_CATCHLIGHT),
    segThumbCatchlight = Color(LuxTokens.Dark.SEG_THUMB_CATCHLIGHT),
    navHover = Color(LuxTokens.Dark.NAV_HOVER),
    navActive = Color(LuxTokens.Dark.NAV_ACTIVE),
    switchOffTrack = Color(LuxTokens.Dark.SWITCH_OFF_TRACK),
    switchOffKnob = Color(LuxTokens.Dark.SWITCH_OFF_KNOB),
    pillActive = Color(LuxTokens.Dark.PILL_ACTIVE),
    pillActiveText = Color(LuxTokens.Dark.PILL_ACTIVE_TEXT),
    scrim = Color(LuxTokens.Dark.SCRIM),
    shadowSubtle = Color(LuxTokens.Dark.SHADOW_SUBTLE),
    statusSuccess = Color(LuxTokens.Dark.STATUS_SUCCESS),
    statusInfo = Color(LuxTokens.Dark.STATUS_INFO),
    statusWarning = Color(LuxTokens.Dark.STATUS_WARNING),
    statusDanger = Color(LuxTokens.Dark.STATUS_DANGER),
    statusSuccessSoft = Color(LuxTokens.Dark.STATUS_SUCCESS_SOFT),
    statusInfoSoft = Color(LuxTokens.Dark.STATUS_INFO_SOFT),
    statusWarningSoft = Color(LuxTokens.Dark.STATUS_WARNING_SOFT),
    statusDangerSoft = Color(LuxTokens.Dark.STATUS_DANGER_SOFT),
    oledBlack = Color(LuxTokens.Dark.OLED_BLACK),
    orbBg = Color(LuxTokens.Dark.ORB_BG),
    orbBorder = Color(LuxTokens.Dark.ORB_BORDER),
    islandTextPrimary = Color(LuxTokens.Dark.ISLAND_TEXT_PRIMARY),
    islandTextSecondary = Color(LuxTokens.Dark.ISLAND_TEXT_SECONDARY),
    islandTextMuted = Color(LuxTokens.Dark.ISLAND_TEXT_MUTED),
    resizerIdle = Color(LuxTokens.Shared.RESIZER_IDLE),
    resizerHover = Color(LuxTokens.Shared.RESIZER_HOVER),
    resizerActive = Color(LuxTokens.Shared.RESIZER_ACTIVE),
    pressOverlay = Color(LuxTokens.Shared.PRESS_OVERLAY_DARK),
    dangerOnSolid = Color(LuxTokens.Shared.DANGER_ON_SOLID)
)

fun luxLightColorScheme(): LuxColorScheme = LuxColorScheme(
    isDark = false,
    bgCanvas = Color(LuxTokens.Light.BG_CANVAS),
    bgCanvasGrouped = Color(LuxTokens.Light.BG_CANVAS_GROUPED),
    bgSidebar = Color(LuxTokens.Light.BG_SIDEBAR),
    bgCard = Color(LuxTokens.Light.BG_CARD),
    bgCard2 = Color(LuxTokens.Light.BG_CARD_2),
    bgBtnHover = Color(LuxTokens.Light.BG_BTN_HOVER),
    bgTrack = Color(LuxTokens.Light.BG_TRACK),
    bgElevated = Color(LuxTokens.Light.BG_ELEVATED),
    segThumb = Color(LuxTokens.Light.SEG_THUMB),
    textPrimary = Color(LuxTokens.Light.TEXT_PRIMARY),
    textSecondary = Color(LuxTokens.Light.TEXT_SECONDARY),
    textMuted = Color(LuxTokens.Light.TEXT_MUTED),
    textDisabled = Color(LuxTokens.Light.TEXT_DISABLED),
    border = Color(LuxTokens.Light.BORDER),
    borderStrong = Color(LuxTokens.Light.BORDER_STRONG),
    segTrackBorder = Color(LuxTokens.Light.SEG_TRACK_BORDER),
    cardCatchlight = Color(LuxTokens.Light.CARD_CATCHLIGHT),
    segThumbCatchlight = Color(LuxTokens.Light.SEG_THUMB_CATCHLIGHT),
    navHover = Color(LuxTokens.Light.NAV_HOVER),
    navActive = Color(LuxTokens.Light.NAV_ACTIVE),
    switchOffTrack = Color(LuxTokens.Light.SWITCH_OFF_TRACK),
    switchOffKnob = Color(LuxTokens.Light.SWITCH_OFF_KNOB),
    pillActive = Color(LuxTokens.Light.PILL_ACTIVE),
    pillActiveText = Color(LuxTokens.Light.PILL_ACTIVE_TEXT),
    scrim = Color(LuxTokens.Light.SCRIM),
    shadowSubtle = Color(LuxTokens.Light.SHADOW_SUBTLE),
    statusSuccess = Color(LuxTokens.Light.STATUS_SUCCESS),
    statusInfo = Color(LuxTokens.Light.STATUS_INFO),
    statusWarning = Color(LuxTokens.Light.STATUS_WARNING),
    statusDanger = Color(LuxTokens.Light.STATUS_DANGER),
    statusSuccessSoft = Color(LuxTokens.Light.STATUS_SUCCESS_SOFT),
    statusInfoSoft = Color(LuxTokens.Light.STATUS_INFO_SOFT),
    statusWarningSoft = Color(LuxTokens.Light.STATUS_WARNING_SOFT),
    statusDangerSoft = Color(LuxTokens.Light.STATUS_DANGER_SOFT),
    oledBlack = Color(LuxTokens.Light.OLED_BLACK),
    orbBg = Color(LuxTokens.Light.ORB_BG),
    orbBorder = Color(LuxTokens.Light.ORB_BORDER),
    islandTextPrimary = Color(LuxTokens.Light.ISLAND_TEXT_PRIMARY),
    islandTextSecondary = Color(LuxTokens.Light.ISLAND_TEXT_SECONDARY),
    islandTextMuted = Color(LuxTokens.Light.ISLAND_TEXT_MUTED),
    resizerIdle = Color(LuxTokens.Shared.RESIZER_IDLE),
    resizerHover = Color(LuxTokens.Shared.RESIZER_HOVER),
    resizerActive = Color(LuxTokens.Shared.RESIZER_ACTIVE),
    pressOverlay = Color(LuxTokens.Shared.PRESS_OVERLAY_LIGHT),
    dangerOnSolid = Color(LuxTokens.Shared.DANGER_ON_SOLID)
)
