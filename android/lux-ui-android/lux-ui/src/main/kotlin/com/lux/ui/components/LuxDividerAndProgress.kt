// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/** True 0.5.dp hairline divider (horizontal or vertical). */
@Composable
fun LuxDivider(
    modifier: Modifier = Modifier,
    vertical: Boolean = false,
    color: Color = LuxTheme.colors.border
) {
    val hairline = LuxTheme.metrics.hairline
    val sizeMod = if (vertical) {
        modifier.fillMaxHeight().width(hairline)
    } else {
        modifier.fillMaxWidth().height(hairline)
    }
    Box(modifier = sizeMod.background(color))
}

/**
 * Minimalist 2.dp progress bar (monochrome by default; jewel semantic tones only when explicitly active/alert).
 */
@Composable
fun LuxProgressBar(
    progress: Float,
    modifier: Modifier = Modifier,
    height: Dp = LuxTokens.Heights.PROGRESS_THIN_DP.dp,
    fillColor: Color = LuxTheme.colors.textSecondary,
    trackColor: Color = LuxTheme.colors.border
) {
    val clamped = progress.coerceIn(0f, 1f)
    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(height)
            .clip(CircleShape)
            .background(trackColor)
    ) {
        Box(
            modifier = Modifier
                .fillMaxWidth(clamped)
                .fillMaxHeight()
                .clip(CircleShape)
                .background(fillColor)
        )
    }
}

/**
 * Honest 3-stage circular quota ring used in AI & Models unified selector.
 * Normal usage uses crisp neutral gray; >=80% amber; >=95% danger red.
 */
@Composable
fun LuxCircularQuotaRing(
    usedFraction: Float,
    modifier: Modifier = Modifier,
    size: Dp = LuxTokens.Icons.NAV_DP.dp,
    strokeWidth: Dp = LuxTokens.Heights.PROGRESS_THIN_DP.dp
) {
    val clamped = usedFraction.coerceIn(0f, 1f)
    val colors = LuxTheme.colors
    val ringColor = when {
        clamped >= 0.95f -> colors.statusDanger
        clamped >= 0.80f -> colors.statusWarning
        else -> colors.textSecondary
    }
    Canvas(modifier = modifier.size(size)) {
        val sw = strokeWidth.toPx()
        val inset = sw / 2f
        val arcSize = Size(this.size.width - sw, this.size.height - sw)
        drawArc(
            color = colors.border,
            startAngle = 0f,
            sweepAngle = 360f,
            useCenter = false,
            topLeft = Offset(inset, inset),
            size = arcSize,
            style = Stroke(width = sw, cap = StrokeCap.Round)
        )
        drawArc(
            color = ringColor,
            startAngle = -90f,
            sweepAngle = 360f * clamped,
            useCenter = false,
            topLeft = Offset(inset, inset),
            size = arcSize,
            style = Stroke(width = sw, cap = StrokeCap.Round)
        )
    }
}
