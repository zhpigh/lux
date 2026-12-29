// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import dev.luxui.tokens.LuxMetrics as GenMetrics
import dev.luxui.tokens.LuxMotion as GenMotion

enum class LuxStatusTone {
    SUCCESS,
    INFO,
    WARNING,
    DANGER,
    NEUTRAL
}

/** Jewel-bright 6.dp / 7.dp status dot (0% CPU when not pulsing or reduced motion active). */
@Composable
fun LuxStatusDot(
    tone: LuxStatusTone,
    modifier: Modifier = Modifier,
    size: Dp = GenMetrics.statusDotSize.dp,
    pulsing: Boolean = false,
    ringColor: Color? = null,
    overrideColor: Color? = null
) {
    val colors = LuxTheme.colors
    val reducedMotion = LuxTheme.motion.reducedMotion

    val dotColor = overrideColor ?: when (tone) {
        LuxStatusTone.SUCCESS -> colors.statusSuccess
        LuxStatusTone.INFO -> colors.statusInfo
        LuxStatusTone.WARNING -> colors.statusWarning
        LuxStatusTone.DANGER -> colors.statusDanger
        LuxStatusTone.NEUTRAL -> colors.textMuted
    }

    val pulseAlpha = if (pulsing && !reducedMotion) {
        val transition = rememberInfiniteTransition(label = "luxDotPulse")
        val animated by transition.animateFloat(
            initialValue = 0.55f,
            targetValue = 1f,
            animationSpec = infiniteRepeatable(
                animation = tween(durationMillis = GenMotion.orbApprovalBreathMs / 2),
                repeatMode = RepeatMode.Reverse
            ),
            label = "luxDotAlpha"
        )
        animated
    } else {
        1f
    }

    val borderMod = if (ringColor != null) {
        Modifier.border(LuxAndroidSpec.FOCUS_RING_DP.dp, ringColor, CircleShape)
    } else {
        Modifier
    }

    Box(
        modifier = modifier
            .size(size)
            .alpha(pulseAlpha)
            .clip(CircleShape)
            .background(dotColor, CircleShape)
            .then(borderMod)
    )
}
