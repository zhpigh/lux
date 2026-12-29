// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.theme

import androidx.compose.runtime.Immutable
import androidx.compose.runtime.staticCompositionLocalOf
import dev.luxui.tokens.LuxDensityTier
import dev.luxui.tokens.LuxFormFactor
import dev.luxui.tokens.LuxFormFactorSpec
import dev.luxui.tokens.LuxFormFactors
import dev.luxui.tokens.LuxInputModality

/**
 * Orthogonal LuxDeviceEnv axis for 4D lux-ui v2.0 architecture.
 * Drives adaptive Phone (<600dp) vs Tablet/Foldable (>=600dp) vs Landscape Master-Detail (>=900dp)
 * behavior without ad-hoc platform conditionals inside shared components.
 */
@Immutable
data class LuxDeviceEnv(
    val formFactor: LuxFormFactor,
    val spec: LuxFormFactorSpec,
    val viewportWidthDp: Float,
    val viewportHeightDp: Float,
    val isLandscape: Boolean
) {
    val isPhone: Boolean get() = formFactor == LuxFormFactor.PHONE
    val isTabletOrDesktop: Boolean get() = formFactor == LuxFormFactor.TABLET || formFactor == LuxFormFactor.DESKTOP
    val supportsMasterDetail: Boolean get() = viewportWidthDp >= LuxFormFactors.Tablet.masterDetailBreakpoint
    val inputModality: LuxInputModality get() = spec.inputModality
    val densityTier: LuxDensityTier get() = spec.densityTier

    companion object {
        fun fromViewport(
            widthDp: Float,
            heightDp: Float,
            overrideFormFactor: LuxFormFactor? = null
        ): LuxDeviceEnv {
            val ff = overrideFormFactor ?: if (widthDp >= LuxFormFactors.Browser.tabletMin.toFloat()) {
                LuxFormFactor.TABLET
            } else {
                LuxFormFactor.PHONE
            }
            return LuxDeviceEnv(
                formFactor = ff,
                spec = LuxFormFactors.spec(ff),
                viewportWidthDp = widthDp,
                viewportHeightDp = heightDp,
                isLandscape = widthDp > heightDp
            )
        }
    }
}

val LocalLuxDevice = staticCompositionLocalOf {
    LuxDeviceEnv.fromViewport(widthDp = 411f, heightDp = 914f)
}

/**
 * Android-only non-color layout helpers complementing generated [dev.luxui.tokens.LuxMetrics]
 * and [dev.luxui.tokens.LuxFormFactors]. Zero magic colors.
 */
object LuxAndroidSpec {
    const val TOP_BAR_DP: Float = 52f
    const val INPUT_COMPACT_DP: Float = 32f
    const val INPUT_MOBILE_DP: Float = 44f
    const val TOAST_DP: Float = 44f
    const val BADGE_HEIGHT_DP: Float = 22f
    const val IME_BAR_DP: Float = 42f
    const val IME_GUIDE_DP: Float = 40f
    const val SPARKLINE_MIN_DP: Float = 72f
    const val MIRROR_MIN_DP: Float = 200f
    const val SCANNER_MIN_DP: Float = 220f
    const val SEN_HOST_MIN_DP: Float = 180f
    const val POP_MENU_MIN_WIDTH_DP: Float = 180f
    const val ACTION_BTN_WIDTH_DP: Float = 78f
    const val BADGE_ACTOR_WIDTH_DP: Float = 48f
    const val CARD_ELEVATION_LIGHT_DP: Float = 1f
    const val OVERLAY_ELEVATION_DP: Float = 12f
    const val KNOB_INSET_DP: Float = 2f
    const val RESIZER_VISUAL_DP: Float = 2f
    const val FOCUS_RING_DP: Float = 1.5f
    const val SCAN_CORNER_DP: Float = 2f
    const val SLIDER_TRACK_HEIGHT_DP: Float = 4f
    const val SLIDER_THUMB_DP: Float = 18f
    const val AVATAR_DEFAULT_DP: Float = 36f
    const val AVATAR_BADGE_DP: Float = 14f
    const val UNDO_TOAST_MS: Long = 5000L
    const val DEADMAN_ROLLBACK_SEC: Int = 15
    const val R3_COOLDOWN_SEC: Int = 3
    const val REDUCED_MOTION_MAX_MS: Int = 60
    const val THREE_PANE_BREAKPOINT_DP: Float = 840f
    const val TABULAR_NUMS_FEATURE: String = "tnum"
}
