// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.withTransform
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/**
 * Pure-vector Compose Canvas brand mark with 380ms click micro-motion (zero Lottie/Rive overhead).
 * - Honors 1.2s throttle and Android ANIMATOR_DURATION_SCALE reduced motion.
 * - Zero idle CPU: returns immediately to static mark once the single round finishes.
 * - Matches jvs BaiZe B5 dual-layer pivots (242,278) and (204,262) + 30ms mane delay.
 */
@Composable
fun LuxBrandMotion(
    product: LuxBrandProduct = LuxBrandProduct.JVS,
    modifier: Modifier = Modifier,
    size: Dp = LuxTokens.Icons.ORB_MARK_DP.dp,
    tint: Color = LuxTheme.colors.textPrimary,
    triggerKey: Int = 0,
    clickable: Boolean = true,
    onTriggered: (() -> Unit)? = null
) {
    val motion = LuxTheme.motion
    var localTrigger by remember { mutableIntStateOf(0) }
    var lastTriggerMs by remember { mutableLongStateOf(-1L) }
    val progress = remember { Animatable(0f) }

    LaunchedEffect(triggerKey, localTrigger) {
        if (triggerKey == 0 && localTrigger == 0) return@LaunchedEffect
        val now = System.currentTimeMillis()
        if (!LuxBrandMotionMath.canTrigger(lastTriggerMs, now, motion.reducedMotion)) return@LaunchedEffect
        lastTriggerMs = now
        onTriggered?.invoke()
        progress.snapTo(0f)
        progress.animateTo(
            targetValue = 1f,
            animationSpec = tween(
                durationMillis = product.durationMs,
                easing = motion.brandEase
            )
        )
        progress.snapTo(0f)
    }

    val frame = LuxBrandMotionMath.evaluate(product, progress.value)
    val interactionSource = remember { MutableInteractionSource() }
    val clickMod = if (clickable) {
        Modifier
            .semantics {
                role = Role.Button
                contentDescription = product.lowercaseName
            }
            .clickable(interactionSource = interactionSource, indication = null) {
                localTrigger += 1
            }
    } else {
        Modifier
    }

    Canvas(modifier = modifier.size(size).then(clickMod)) {
        val s = this.size.minDimension / LuxBrandMotionMath.VIEWBOX
        val secondaryTint = tint.copy(alpha = 0.54f)
        drawBrandSpirit(product, s, tint, secondaryTint, frame)
    }
}

private fun DrawScope.drawBrandSpirit(
    product: LuxBrandProduct,
    s: Float,
    primaryColor: Color,
    secondaryColor: Color,
    frame: LuxBrandMotionFrame
) {
    when (product) {
        LuxBrandProduct.JVS -> {
            // Layer 2: Flowing titanium-silver mane (pivot 204, 262)
            withTransform({
                translate(frame.secondary.translateX * s, frame.secondary.translateY * s)
                rotate(
                    degrees = frame.secondary.rotationDeg,
                    pivot = Offset(
                        LuxBrandMotionMath.JVS_MANE_PIVOT_X * s,
                        LuxBrandMotionMath.JVS_MANE_PIVOT_Y * s
                    )
                )
                scale(
                    scaleX = frame.secondary.scale,
                    scaleY = frame.secondary.scale,
                    pivot = Offset(
                        LuxBrandMotionMath.JVS_MANE_PIVOT_X * s,
                        LuxBrandMotionMath.JVS_MANE_PIVOT_Y * s
                    )
                )
            }) {
                val mane = Path().apply {
                    moveTo(208f * s, 198f * s)
                    cubicTo(156f * s, 214f * s, 118f * s, 262f * s, 126f * s, 316f * s)
                    cubicTo(148f * s, 286f * s, 178f * s, 276f * s, 214f * s, 274f * s)
                    cubicTo(176f * s, 294f * s, 146f * s, 330f * s, 154f * s, 372f * s)
                    cubicTo(188f * s, 344f * s, 224f * s, 330f * s, 262f * s, 326f * s)
                    close()
                }
                drawPath(mane, secondaryColor)
            }
            // Layer 1: BaiZe head & twin horns (pivot 242, 278)
            withTransform({
                translate(frame.primary.translateX * s, frame.primary.translateY * s)
                rotate(
                    degrees = frame.primary.rotationDeg,
                    pivot = Offset(
                        LuxBrandMotionMath.JVS_HEAD_PIVOT_X * s,
                        LuxBrandMotionMath.JVS_HEAD_PIVOT_Y * s
                    )
                )
            }) {
                val head = Path().apply {
                    moveTo(234f * s, 112f * s)
                    cubicTo(256f * s, 134f * s, 262f * s, 166f * s, 258f * s, 192f * s)
                    cubicTo(286f * s, 168f * s, 318f * s, 146f * s, 348f * s, 136f * s)
                    cubicTo(334f * s, 172f * s, 316f * s, 200f * s, 296f * s, 218f * s)
                    cubicTo(340f * s, 228f * s, 376f * s, 256f * s, 386f * s, 292f * s)
                    cubicTo(354f * s, 304f * s, 322f * s, 306f * s, 296f * s, 300f * s)
                    cubicTo(304f * s, 336f * s, 286f * s, 378f * s, 246f * s, 404f * s)
                    cubicTo(234f * s, 356f * s, 216f * s, 322f * s, 198f * s, 294f * s)
                    cubicTo(192f * s, 244f * s, 204f * s, 174f * s, 234f * s, 112f * s)
                    close()
                }
                drawPath(head, primaryColor)
            }
        }
        LuxBrandProduct.NEO -> {
            // Han-ba-dao symmetric jade cicada: diamond crown + twin wings + silver core
            val cx = 256f * s
            withTransform({
                translate(0f, frame.secondary.translateY * s)
                scale(frame.secondary.scale, frame.secondary.scale, Offset(cx, 282f * s))
            }) {
                val core = Path().apply {
                    moveTo(cx, 198f * s)
                    lineTo(290f * s, 282f * s)
                    lineTo(cx, 396f * s)
                    lineTo(222f * s, 282f * s)
                    close()
                }
                drawPath(core, secondaryColor)
            }
            val crown = Path().apply {
                moveTo(cx, 108f * s)
                lineTo(294f * s, 152f * s)
                lineTo(cx, 184f * s)
                lineTo(218f * s, 152f * s)
                close()
            }
            drawPath(crown, primaryColor)
            // Left wing
            withTransform({
                translate(0f, frame.primary.translateY * s)
                rotate(-frame.primary.rotationDeg, Offset(214f * s, 174f * s))
            }) {
                val leftWing = Path().apply {
                    moveTo(214f * s, 174f * s)
                    lineTo(132f * s, 232f * s)
                    lineTo(168f * s, 368f * s)
                    lineTo(212f * s, 294f * s)
                    close()
                }
                drawPath(leftWing, primaryColor)
            }
            // Right wing (strictly 0.000px symmetric)
            withTransform({
                translate(0f, frame.primary.translateY * s)
                rotate(frame.primary.rotationDeg, Offset(298f * s, 174f * s))
            }) {
                val rightWing = Path().apply {
                    moveTo(298f * s, 174f * s)
                    lineTo(380f * s, 232f * s)
                    lineTo(344f * s, 368f * s)
                    lineTo(300f * s, 294f * s)
                    close()
                }
                drawPath(rightWing, primaryColor)
            }
        }
        else -> {
            // Unified geometric dual-plane silhouette for ori / emo / flx / mgo / sen
            val center = Offset(256f * s, 256f * s)
            withTransform({
                translate(frame.secondary.translateX * s, frame.secondary.translateY * s)
                rotate(frame.secondary.rotationDeg, center)
                scale(frame.secondary.scale, frame.secondary.scale, center)
            }) {
                val accent = Path().apply {
                    moveTo(156f * s, 168f * s)
                    lineTo(256f * s, 118f * s)
                    lineTo(356f * s, 168f * s)
                    lineTo(256f * s, 224f * s)
                    close()
                }
                drawPath(accent, secondaryColor)
            }
            withTransform({
                translate(frame.primary.translateX * s, frame.primary.translateY * s)
                rotate(frame.primary.rotationDeg, center)
                scale(frame.primary.scale, frame.primary.scaleY, center)
            }) {
                val body = Path().apply {
                    moveTo(136f * s, 240f * s)
                    lineTo(256f * s, 168f * s)
                    lineTo(376f * s, 240f * s)
                    lineTo(256f * s, 392f * s)
                    close()
                }
                drawPath(body, primaryColor)
            }
        }
    }
}
