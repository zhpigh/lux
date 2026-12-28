// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.theme

import android.provider.Settings
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.SpringSpec
import androidx.compose.animation.core.TweenSpec
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.IndicationNodeFactory
import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.interaction.InteractionSource
import androidx.compose.foundation.interaction.PressInteraction
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.ReadOnlyComposable
import androidx.compose.runtime.Stable
import androidx.compose.runtime.remember
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.ContentDrawScope
import androidx.compose.ui.node.DelegatableNode
import androidx.compose.ui.node.DrawModifierNode
import androidx.compose.ui.node.invalidateDraw
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.lux.ui.tokens.LuxTokens
import kotlinx.coroutines.launch

@Immutable
data class LuxTypography(
    val display: TextStyle,
    val pageTitle: TextStyle,
    val sectionTitle: TextStyle,
    val body: TextStyle,
    val bodyMedium: TextStyle,
    val bodyCompact: TextStyle,
    val buttonMd: TextStyle,
    val caption: TextStyle,
    val captionMedium: TextStyle,
    val buttonXs: TextStyle,
    val micro: TextStyle,
    val mono: TextStyle,
    val numericBody: TextStyle,
    val numericCaption: TextStyle,
    val numericTitle: TextStyle
)

@Immutable
data class LuxMotionSpec(val reducedMotion: Boolean) {
    val easeOut: CubicBezierEasing = CubicBezierEasing(
        LuxTokens.Motion.EASE_OUT_X1,
        LuxTokens.Motion.EASE_OUT_Y1,
        LuxTokens.Motion.EASE_OUT_X2,
        LuxTokens.Motion.EASE_OUT_Y2
    )

    val brandEase: CubicBezierEasing = CubicBezierEasing(
        LuxTokens.Motion.BRAND_EASE_X1,
        LuxTokens.Motion.BRAND_EASE_Y1,
        LuxTokens.Motion.BRAND_EASE_X2,
        LuxTokens.Motion.BRAND_EASE_Y2
    )

    fun <T> crispSpring(): SpringSpec<T> = spring(
        dampingRatio = LuxTokens.Motion.SPRING_DAMPING_RATIO,
        stiffness = if (reducedMotion) LuxTokens.Motion.SPRING_STIFFNESS * 8f else LuxTokens.Motion.SPRING_STIFFNESS
    )

    fun <T> fastTween(): TweenSpec<T> = tween(
        durationMillis = if (reducedMotion) LuxTokens.Motion.REDUCED_MOTION_MAX_MS else LuxTokens.Motion.FAST_MS,
        easing = easeOut
    )

    fun <T> normalTween(): TweenSpec<T> = tween(
        durationMillis = if (reducedMotion) LuxTokens.Motion.REDUCED_MOTION_MAX_MS else LuxTokens.Motion.NORMAL_MS,
        easing = easeOut
    )

    fun <T> slowTween(): TweenSpec<T> = tween(
        durationMillis = if (reducedMotion) LuxTokens.Motion.REDUCED_MOTION_MAX_MS else LuxTokens.Motion.SLOW_MS,
        easing = easeOut
    )
}

@Immutable
data class LuxMetrics(
    val hairline: Dp = LuxTokens.Border.HAIRLINE_DP.dp,
    val zeroBorder: Dp = LuxTokens.Border.ZERO_DP.dp,
    val radiusXs: Dp = LuxTokens.Radii.XS_DP.dp,
    val radiusControl: Dp = LuxTokens.Radii.CONTROL_DP.dp,
    val radiusSm: Dp = LuxTokens.Radii.SM_DP.dp,
    val radiusMd: Dp = LuxTokens.Radii.MD_DP.dp,
    val radiusLg: Dp = LuxTokens.Radii.LG_DP.dp,
    val radiusSheet: Dp = LuxTokens.Radii.SHEET_DP.dp,
    val radiusPill: Dp = LuxTokens.Radii.PILL_DP.dp,
    val s1: Dp = LuxTokens.Spacing.S1_DP.dp,
    val s2: Dp = LuxTokens.Spacing.S2_DP.dp,
    val s3: Dp = LuxTokens.Spacing.S3_DP.dp,
    val s4: Dp = LuxTokens.Spacing.S4_DP.dp,
    val s5: Dp = LuxTokens.Spacing.S5_DP.dp,
    val s6: Dp = LuxTokens.Spacing.S6_DP.dp
)

fun luxDefaultTypography(colors: LuxColorScheme): LuxTypography = LuxTypography(
    display = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.SemiBold,
        fontSize = LuxTokens.Typography.DISPLAY_SP.sp, lineHeight = LuxTokens.Typography.DISPLAY_LINE_SP.sp,
        color = colors.textPrimary
    ),
    pageTitle = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.SemiBold,
        fontSize = LuxTokens.Typography.PAGE_TITLE_SP.sp, lineHeight = LuxTokens.Typography.PAGE_TITLE_LINE_SP.sp,
        color = colors.textPrimary
    ),
    sectionTitle = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.SemiBold,
        fontSize = LuxTokens.Typography.SECTION_TITLE_SP.sp, lineHeight = LuxTokens.Typography.SECTION_TITLE_LINE_SP.sp,
        color = colors.textPrimary
    ),
    body = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Normal,
        fontSize = LuxTokens.Typography.BODY_SP.sp, lineHeight = LuxTokens.Typography.BODY_LINE_SP.sp,
        color = colors.textPrimary
    ),
    bodyMedium = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium,
        fontSize = LuxTokens.Typography.BODY_SP.sp, lineHeight = LuxTokens.Typography.BODY_LINE_SP.sp,
        color = colors.textPrimary
    ),
    bodyCompact = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Normal,
        fontSize = LuxTokens.Typography.BODY_COMPACT_SP.sp, lineHeight = LuxTokens.Typography.BODY_COMPACT_LINE_SP.sp,
        color = colors.textPrimary
    ),
    buttonMd = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium,
        fontSize = LuxTokens.Typography.BUTTON_MD_SP.sp, lineHeight = LuxTokens.Typography.CAPTION_LINE_SP.sp,
        color = colors.textPrimary
    ),
    caption = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Normal,
        fontSize = LuxTokens.Typography.CAPTION_SP.sp, lineHeight = LuxTokens.Typography.CAPTION_LINE_SP.sp,
        color = colors.textSecondary
    ),
    captionMedium = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium,
        fontSize = LuxTokens.Typography.CAPTION_SP.sp, lineHeight = LuxTokens.Typography.CAPTION_LINE_SP.sp,
        color = colors.textPrimary
    ),
    buttonXs = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium,
        fontSize = LuxTokens.Typography.BUTTON_XS_SP.sp, lineHeight = LuxTokens.Typography.MICRO_LINE_SP.sp,
        color = colors.textPrimary
    ),
    micro = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium,
        fontSize = LuxTokens.Typography.MICRO_SP.sp, lineHeight = LuxTokens.Typography.MICRO_LINE_SP.sp,
        color = colors.textMuted
    ),
    mono = TextStyle(
        fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Normal,
        fontSize = LuxTokens.Typography.BODY_COMPACT_SP.sp, lineHeight = LuxTokens.Typography.BODY_COMPACT_LINE_SP.sp,
        fontFeatureSettings = LuxTokens.Typography.TABULAR_NUMS_FEATURE, color = colors.textPrimary
    ),
    numericBody = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium,
        fontSize = LuxTokens.Typography.BODY_SP.sp, lineHeight = LuxTokens.Typography.BODY_LINE_SP.sp,
        fontFeatureSettings = LuxTokens.Typography.TABULAR_NUMS_FEATURE, color = colors.textPrimary
    ),
    numericCaption = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium,
        fontSize = LuxTokens.Typography.CAPTION_SP.sp, lineHeight = LuxTokens.Typography.CAPTION_LINE_SP.sp,
        fontFeatureSettings = LuxTokens.Typography.TABULAR_NUMS_FEATURE, color = colors.textSecondary
    ),
    numericTitle = TextStyle(
        fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.SemiBold,
        fontSize = LuxTokens.Typography.PAGE_TITLE_SP.sp, lineHeight = LuxTokens.Typography.PAGE_TITLE_LINE_SP.sp,
        fontFeatureSettings = LuxTokens.Typography.TABULAR_NUMS_FEATURE, color = colors.textPrimary
    )
)

/** Crisp, zero-purple monochrome press indication replacing Material Ripple. */
@Stable
private class LuxPressIndication(private val overlayColor: Color) : IndicationNodeFactory {
    override fun create(interactionSource: InteractionSource): DelegatableNode =
        LuxPressIndicationNode(interactionSource, overlayColor)

    override fun equals(other: Any?): Boolean =
        other is LuxPressIndication && other.overlayColor == overlayColor

    override fun hashCode(): Int = overlayColor.hashCode()
}

private class LuxPressIndicationNode(
    private val interactionSource: InteractionSource,
    private val overlayColor: Color
) : Modifier.Node(), DrawModifierNode {
    private var isPressed = false

    override fun onAttach() {
        coroutineScope.launch {
            interactionSource.interactions.collect { interaction ->
                val next = when (interaction) {
                    is PressInteraction.Press -> true
                    is PressInteraction.Release, is PressInteraction.Cancel -> false
                    else -> isPressed
                }
                if (next != isPressed) {
                    isPressed = next
                    invalidateDraw()
                }
            }
        }
    }

    override fun ContentDrawScope.draw() {
        drawContent()
        if (isPressed) drawRect(color = overlayColor)
    }
}

val LocalLuxColors = staticCompositionLocalOf { luxDarkColorScheme() }
val LocalLuxTypography = staticCompositionLocalOf { luxDefaultTypography(luxDarkColorScheme()) }
val LocalLuxMetrics = staticCompositionLocalOf { LuxMetrics() }
val LocalLuxMotion = staticCompositionLocalOf { LuxMotionSpec(reducedMotion = false) }
val LocalLuxAppearanceMode = staticCompositionLocalOf { LuxAppearanceMode.SYSTEM }

object LuxTheme {
    val colors: LuxColorScheme
        @Composable @ReadOnlyComposable get() = LocalLuxColors.current
    val typography: LuxTypography
        @Composable @ReadOnlyComposable get() = LocalLuxTypography.current
    val metrics: LuxMetrics
        @Composable @ReadOnlyComposable get() = LocalLuxMetrics.current
    val motion: LuxMotionSpec
        @Composable @ReadOnlyComposable get() = LocalLuxMotion.current
    val appearanceMode: LuxAppearanceMode
        @Composable @ReadOnlyComposable get() = LocalLuxAppearanceMode.current
}

@Composable
fun LuxTheme(
    appearanceMode: LuxAppearanceMode = LuxAppearanceMode.SYSTEM,
    reducedMotionOverride: Boolean? = null,
    content: @Composable () -> Unit
) {
    val systemDark = isSystemInDarkTheme()
    val isDark = resolveLuxDarkTheme(appearanceMode, systemDark)
    val colors = remember(isDark) { if (isDark) luxDarkColorScheme() else luxLightColorScheme() }
    val typography = remember(colors) { luxDefaultTypography(colors) }
    val metrics = remember { LuxMetrics() }
    val context = LocalContext.current
    val systemReducedMotion = remember(context) {
        val scale = try {
            Settings.Global.getFloat(
                context.contentResolver,
                Settings.Global.ANIMATOR_DURATION_SCALE,
                1f
            )
        } catch (_: Throwable) {
            1f
        }
        scale == 0f
    }
    val motion = remember(reducedMotionOverride, systemReducedMotion) {
        LuxMotionSpec(reducedMotion = reducedMotionOverride ?: systemReducedMotion)
    }
    val indication = remember(colors.pressOverlay) { LuxPressIndication(colors.pressOverlay) }

    CompositionLocalProvider(
        LocalLuxColors provides colors,
        LocalLuxTypography provides typography,
        LocalLuxMetrics provides metrics,
        LocalLuxMotion provides motion,
        LocalLuxAppearanceMode provides appearanceMode,
        LocalIndication provides indication,
        content = content
    )
}
