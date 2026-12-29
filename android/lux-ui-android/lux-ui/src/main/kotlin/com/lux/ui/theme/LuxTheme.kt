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
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.luxui.tokens.LuxFormFactor
import dev.luxui.tokens.LuxMetrics as GenMetrics
import dev.luxui.tokens.LuxMotion as GenMotion
import dev.luxui.tokens.LuxTextStyle
import dev.luxui.tokens.LuxTypography as GenTypography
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

private fun LuxTextStyle.toComposeStyle(
    color: Color,
    weightOverride: FontWeight? = null,
    fontFamily: FontFamily = FontFamily.SansSerif,
    tabular: Boolean = false
): TextStyle = TextStyle(
    fontFamily = fontFamily,
    fontWeight = weightOverride ?: when {
        weight >= 600 -> FontWeight.SemiBold
        weight >= 500 -> FontWeight.Medium
        else -> FontWeight.Normal
    },
    fontSize = size.sp,
    lineHeight = (size * lineHeight).sp,
    letterSpacing = if (trackingEm != 0f) (size * trackingEm).sp else 0.sp,
    fontFeatureSettings = if (tabular) LuxAndroidSpec.TABULAR_NUMS_FEATURE else null,
    color = color
)

@Immutable
data class LuxMotionSpec(val reducedMotion: Boolean) {
    val easeOut: CubicBezierEasing = CubicBezierEasing(
        GenMotion.easeOut.x1, GenMotion.easeOut.y1, GenMotion.easeOut.x2, GenMotion.easeOut.y2
    )

    val brandEase: CubicBezierEasing = CubicBezierEasing(
        GenMotion.spiritEase.x1, GenMotion.spiritEase.y1, GenMotion.spiritEase.x2, GenMotion.spiritEase.y2
    )

    fun <T> crispSpring(): SpringSpec<T> = spring(
        dampingRatio = GenMotion.spring120Hz.appleDampingFraction,
        stiffness = if (reducedMotion) GenMotion.spring120Hz.stiffness * 8f else GenMotion.spring120Hz.stiffness
    )

    fun <T> fastTween(): TweenSpec<T> = tween(
        durationMillis = if (reducedMotion) LuxAndroidSpec.REDUCED_MOTION_MAX_MS else GenMotion.fastMs,
        easing = easeOut
    )

    fun <T> normalTween(): TweenSpec<T> = tween(
        durationMillis = if (reducedMotion) LuxAndroidSpec.REDUCED_MOTION_MAX_MS else GenMotion.normalMs,
        easing = easeOut
    )

    fun <T> slowTween(): TweenSpec<T> = tween(
        durationMillis = if (reducedMotion) LuxAndroidSpec.REDUCED_MOTION_MAX_MS else GenMotion.slowMs,
        easing = easeOut
    )
}

@Immutable
data class LuxMetrics(
    val hairline: Dp = GenMetrics.hairline2x.dp,
    val zeroBorder: Dp = GenMetrics.segmentThumbBorderWidth.dp,
    val radiusXs: Dp = GenMetrics.radiusXs.dp,
    val radiusControl: Dp = GenMetrics.segmentRadius.dp,
    val radiusSm: Dp = GenMetrics.radiusSm.dp,
    val radiusMd: Dp = GenMetrics.radiusMd.dp,
    val radiusLg: Dp = GenMetrics.radiusLg.dp,
    val radiusSheet: Dp = GenMetrics.radiusSheet.dp,
    val radiusPill: Dp = GenMetrics.radiusPill.dp,
    val s1: Dp = GenMetrics.space1.dp,
    val s2: Dp = GenMetrics.space2.dp,
    val s3: Dp = GenMetrics.space3.dp,
    val s4: Dp = GenMetrics.space4.dp,
    val s5: Dp = GenMetrics.space5.dp,
    val s6: Dp = GenMetrics.space6.dp
)

fun luxDefaultTypography(colors: LuxColorScheme): LuxTypography = LuxTypography(
    display = GenTypography.display.toComposeStyle(colors.textPrimary),
    pageTitle = GenTypography.pageTitle.toComposeStyle(colors.textPrimary),
    sectionTitle = GenTypography.sectionTitle.toComposeStyle(colors.textPrimary),
    body = GenTypography.body.toComposeStyle(colors.textPrimary),
    bodyMedium = GenTypography.body.toComposeStyle(colors.textPrimary, weightOverride = FontWeight.Medium),
    bodyCompact = GenTypography.navItem.toComposeStyle(colors.textPrimary, weightOverride = FontWeight.Normal),
    buttonMd = GenTypography.buttonMd.toComposeStyle(colors.textPrimary),
    caption = GenTypography.caption.toComposeStyle(colors.textSecondary, weightOverride = FontWeight.Normal),
    captionMedium = GenTypography.caption.toComposeStyle(colors.textPrimary, weightOverride = FontWeight.Medium),
    buttonXs = GenTypography.buttonXs.toComposeStyle(colors.textPrimary),
    micro = GenTypography.micro.toComposeStyle(colors.textMuted),
    mono = GenTypography.navItem.toComposeStyle(
        colors.textPrimary, weightOverride = FontWeight.Normal, fontFamily = FontFamily.Monospace, tabular = true
    ),
    numericBody = GenTypography.body.toComposeStyle(
        colors.textPrimary, weightOverride = FontWeight.Medium, tabular = true
    ),
    numericCaption = GenTypography.caption.toComposeStyle(
        colors.textSecondary, weightOverride = FontWeight.Medium, tabular = true
    ),
    numericTitle = GenTypography.pageTitle.toComposeStyle(colors.textPrimary, tabular = true)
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
    val locale: LuxLocaleEnv
        @Composable @ReadOnlyComposable get() = LocalLuxLocale.current
    val device: LuxDeviceEnv
        @Composable @ReadOnlyComposable get() = LocalLuxDevice.current
}

@Composable
fun LuxTheme(
    appearanceMode: LuxAppearanceMode = LuxAppearanceMode.SYSTEM,
    localeCode: String = "system",
    contrastMode: LuxContrastMode = LuxContrastMode.STANDARD,
    surfaceProfile: LuxSurfaceProfile = LuxSurfaceProfile.STANDARD,
    reducedMotionOverride: Boolean? = null,
    formFactorOverride: LuxFormFactor? = null,
    content: @Composable () -> Unit
) {
    val systemDark = isSystemInDarkTheme()
    val tokenTheme = remember(appearanceMode, systemDark, contrastMode, surfaceProfile) {
        resolveLuxTokenTheme(appearanceMode, systemDark, contrastMode, surfaceProfile)
    }
    val colors = remember(tokenTheme) { luxColorScheme(tokenTheme) }
    val typography = remember(colors) { luxDefaultTypography(colors) }
    val metrics = remember(colors.isHighContrast) {
        LuxMetrics(
            hairline = if (colors.isHighContrast) GenMetrics.hcBorderWidth.dp else GenMetrics.hairline2x.dp
        )
    }
    val config = LocalConfiguration.current
    val deviceEnv = remember(config.screenWidthDp, config.screenHeightDp, formFactorOverride) {
        LuxDeviceEnv.fromViewport(
            widthDp = config.screenWidthDp.toFloat(),
            heightDp = config.screenHeightDp.toFloat(),
            overrideFormFactor = formFactorOverride
        )
    }
    val localeEnv = remember(localeCode) { LuxLocaleEnv.fromCode(localeCode) }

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
        LocalLuxLocale provides localeEnv,
        LocalLuxDevice provides deviceEnv,
        LocalLayoutDirection provides localeEnv.layoutDirection,
        LocalIndication provides indication,
        content = content
    )
}
