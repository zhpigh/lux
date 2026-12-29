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
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.withTransform
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxTheme
import dev.luxui.tokens.LuxIconCatalog
import dev.luxui.tokens.LuxMetrics as GenMetrics

/**
 * Pure-vector Compose Canvas brand mark backed directly by generated [LuxIconCatalog] SVG paths
 * for all 8 Eastern Spirit marks (ori / emo / flx / mgo / mgo-mirror / sen / jvs / neo).
 * - 360-420ms click micro-motion, 1.2s throttle, reduced-motion compliant, zero idle CPU.
 */
@Composable
fun LuxBrandMotion(
    product: LuxBrandProduct = LuxBrandProduct.JVS,
    modifier: Modifier = Modifier,
    size: Dp = GenMetrics.orbMarkSize.dp,
    tint: Color = LuxTheme.colors.textPrimary,
    triggerKey: Int = 0,
    clickable: Boolean = true,
    onTriggered: (() -> Unit)? = null
) {
    val motion = LuxTheme.motion
    var localTrigger by remember { mutableIntStateOf(0) }
    var lastTriggerMs by remember { mutableLongStateOf(-1L) }
    val progress = remember { Animatable(0f) }

    val vector = remember(product) { LuxIconCatalog.find(product.iconKey) ?: LuxIconCatalog.jvsMarkMono }
    val compiledPaths = remember(vector) {
        vector.paths.map { vp -> vp to LuxSvgPathCache.parsePath(vp.d, vp.evenOdd) }
    }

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

    val sm = product.spiritMotion
    Canvas(modifier = modifier.size(size).then(clickMod)) {
        val s = this.size.minDimension / LuxBrandMotionMath.VIEWBOX
        withTransform({ scale(scaleX = s, scaleY = s, pivot = Offset.Zero) }) {
            compiledPaths.forEach { (vp, path) ->
                val isSecondary = vp.opacity < 0.9f
                val transform = if (isSecondary) frame.secondary else frame.primary
                val pivot = if (isSecondary) {
                    Offset(sm.pivotSecondaryX, sm.pivotSecondaryY)
                } else {
                    Offset(sm.pivotPrimaryX, sm.pivotPrimaryY)
                }
                val color = tint.copy(alpha = tint.alpha * vp.opacity)
                withTransform({
                    translate(left = transform.translateX, top = transform.translateY)
                    rotate(degrees = transform.rotationDeg, pivot = pivot)
                    scale(scaleX = transform.scale, scaleY = transform.scaleY, pivot = pivot)
                }) {
                    if (vp.isFill) {
                        drawPath(path = path, color = color)
                    } else {
                        drawPath(
                            path = path,
                            color = color,
                            style = Stroke(
                                width = vp.strokeWidth.takeIf { it > 0f } ?: 17f,
                                cap = StrokeCap.Round,
                                join = StrokeJoin.Round
                            )
                        )
                    }
                }
            }
        }
    }
}
