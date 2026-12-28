// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.slots

import android.content.Context
import android.view.View
import android.widget.FrameLayout
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxBadgeTone
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/**
 * Native content view provider for sen (e.g. GeckoView / Chromium native engine / reader Surface).
 */
fun interface SenNativeContentFactory {
    fun createHostView(context: Context): View
}

/**
 * Exclusive Business Slot 6/8 (sen): Native content host with restrained 3-layer AI aura glow.
 * - Idle: 0% CPU, clean 0.5.dp hairline frame.
 * - AI active: 3 concentric optical layers (outer whisper bloom + mid soft sweep + inner hairline)
 *   strictly respecting reduced motion.
 */
@Composable
fun SenNativeHostGlowSlot(
    title: String,
    urlDisplay: String,
    aiGlowActive: Boolean,
    onToggleAiGlow: () -> Unit,
    modifier: Modifier = Modifier,
    hostFactory: SenNativeContentFactory = SenNativeContentFactory { ctx -> FrameLayout(ctx) },
    overlayContent: @Composable () -> Unit = {}
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val reducedMotion = LuxTheme.motion.reducedMotion
    val shape = RoundedCornerShape(LuxTokens.Radii.MD_DP.dp)

    val phase = if (aiGlowActive && !reducedMotion) {
        val transition = rememberInfiniteTransition(label = "senAura")
        val p by transition.animateFloat(
            initialValue = 0f,
            targetValue = 1f,
            animationSpec = infiniteRepeatable(
                animation = tween(LuxTokens.Motion.ORB_APPROVAL_BREATHE_MS, easing = LinearEasing),
                repeatMode = RepeatMode.Reverse
            ),
            label = "senAuraPhase"
        )
        p
    } else {
        0.5f
    }

    Column(
        modifier = modifier
            .fillMaxWidth()
            .clip(shape)
            .background(colors.bgCard, shape)
            .border(LuxTheme.metrics.hairline, colors.border, shape)
            .padding(LuxTheme.metrics.s3),
        verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Column(modifier = Modifier.weight(1f)) {
                BasicText(
                    text = title,
                    style = typography.bodyMedium.copy(color = colors.textPrimary)
                )
                BasicText(
                    text = urlDisplay,
                    style = typography.micro.copy(color = colors.textMuted)
                )
            }
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
            ) {
                if (aiGlowActive) {
                    LuxBadge(text = "AI 审阅中", tone = LuxBadgeTone.INFO_SOFT)
                }
                LuxButton(
                    text = if (aiGlowActive) "停止光晕" else "AI 审阅",
                    size = LuxButtonSize.XS,
                    variant = LuxButtonVariant.SECONDARY,
                    onClick = onToggleAiGlow
                )
            }
        }

        Box(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = LuxTokens.Heights.SEN_HOST_MIN_DP.dp)
                .clip(RoundedCornerShape(LuxTokens.Radii.SM_DP.dp))
                .background(colors.bgCanvas)
        ) {
            AndroidView(
                factory = { ctx -> hostFactory.createHostView(ctx) },
                modifier = Modifier.fillMaxSize()
            )

            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(LuxTheme.metrics.s4),
                contentAlignment = Alignment.CenterStart
            ) {
                overlayContent()
            }

            if (aiGlowActive) {
                // 3-layer concentric AI optical aura (outer bloom -> mid diffusion -> crisp hairline)
                Canvas(modifier = Modifier.matchParentSize()) {
                    val corner = CornerRadius(LuxTokens.Radii.SM_DP.dp.toPx())
                    val info = colors.statusInfo
                    val silver = colors.textPrimary

                    val outerAlpha = 0.08f + 0.06f * phase
                    val midAlpha = 0.16f + 0.10f * phase
                    val innerAlpha = 0.42f + 0.18f * phase

                    // Layer 1: Outer whisper bloom
                    drawRoundRect(
                        brush = Brush.linearGradient(
                            colors = listOf(
                                info.copy(alpha = outerAlpha),
                                silver.copy(alpha = outerAlpha * 0.7f),
                                info.copy(alpha = outerAlpha)
                            ),
                            start = Offset(0f, 0f),
                            end = Offset(size.width, size.height)
                        ),
                        cornerRadius = corner,
                        style = Stroke(width = LuxTokens.Spacing.S2_DP.dp.toPx())
                    )
                    // Layer 2: Mid diffusion halo
                    drawRoundRect(
                        brush = Brush.linearGradient(
                            colors = listOf(
                                silver.copy(alpha = midAlpha),
                                info.copy(alpha = midAlpha),
                                silver.copy(alpha = midAlpha)
                            )
                        ),
                        topLeft = Offset(2f, 2f),
                        size = Size(size.width - 4f, size.height - 4f),
                        cornerRadius = corner,
                        style = Stroke(width = LuxTokens.Spacing.S1_DP.dp.toPx())
                    )
                    // Layer 3: Inner crisp optical hairline
                    drawRoundRect(
                        color = info.copy(alpha = innerAlpha),
                        topLeft = Offset(1f, 1f),
                        size = Size(size.width - 2f, size.height - 2f),
                        cornerRadius = corner,
                        style = Stroke(width = LuxTokens.Border.HAIRLINE_DP.dp.toPx() * 2f)
                    )
                }
            }
        }
    }
}
