// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import dev.luxui.tokens.LuxMetrics as GenMetrics

enum class LuxBadgeTone {
    NEUTRAL,
    OUTLINED,
    SUCCESS_SOFT,
    INFO_SOFT,
    WARNING_SOFT,
    DANGER_SOFT
}

/** Monochrome or low-saturation soft semantic badge/pill. */
@Composable
fun LuxBadge(
    text: String,
    modifier: Modifier = Modifier,
    tone: LuxBadgeTone = LuxBadgeTone.NEUTRAL,
    leadingIcon: LuxIconGlyph? = null
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val shape = RoundedCornerShape(GenMetrics.radiusXs.dp)

    val bg: Color = when (tone) {
        LuxBadgeTone.NEUTRAL -> colors.bgCard2
        LuxBadgeTone.OUTLINED -> colors.transparent
        LuxBadgeTone.SUCCESS_SOFT -> colors.statusSuccessSoft
        LuxBadgeTone.INFO_SOFT -> colors.statusInfoSoft
        LuxBadgeTone.WARNING_SOFT -> colors.statusWarningSoft
        LuxBadgeTone.DANGER_SOFT -> colors.statusDangerSoft
    }
    val fg: Color = when (tone) {
        LuxBadgeTone.NEUTRAL -> colors.textSecondary
        LuxBadgeTone.OUTLINED -> colors.textPrimary
        LuxBadgeTone.SUCCESS_SOFT -> colors.statusSuccess
        LuxBadgeTone.INFO_SOFT -> colors.statusInfo
        LuxBadgeTone.WARNING_SOFT -> colors.statusWarning
        LuxBadgeTone.DANGER_SOFT -> colors.statusDanger
    }
    val borderMod = if (tone == LuxBadgeTone.OUTLINED) {
        Modifier.border(LuxTheme.metrics.hairline, colors.borderStrong, shape)
    } else {
        Modifier
    }

    Row(
        modifier = modifier
            .height(LuxAndroidSpec.BADGE_HEIGHT_DP.dp)
            .clip(shape)
            .background(bg, shape)
            .then(borderMod)
            .padding(horizontal = GenMetrics.space2.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(GenMetrics.space1.dp)
    ) {
        if (leadingIcon != null) {
            LuxIcon(
                glyph = leadingIcon,
                size = 12.dp,
                tint = fg
            )
        }
        BasicText(
            text = text,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            style = typography.micro.copy(
                color = fg,
                fontFeatureSettings = LuxAndroidSpec.TABULAR_NUMS_FEATURE
            )
        )
    }
}

/** 6.dp-radius keyboard shortcut keycap (e.g. "Ctrl+K", "Esc"). */
@Composable
fun LuxKeycap(
    label: String,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val shape = RoundedCornerShape(GenMetrics.radiusXs.dp)
    Box(
        modifier = modifier
            .clip(shape)
            .background(colors.bgCard2, shape)
            .border(LuxTheme.metrics.hairline, colors.border, shape)
            .padding(horizontal = (GenMetrics.space1 + 2f).dp, vertical = 2.dp),
        contentAlignment = Alignment.Center
    ) {
        BasicText(
            text = label,
            maxLines = 1,
            style = LuxTheme.typography.micro.copy(color = colors.textSecondary)
        )
    }
}

/** Enforces tabular numerals ("tnum") + BiDi LTR isolation for live metrics, speeds, latencies, and versions. */
@Composable
fun LuxNumericText(
    text: String,
    modifier: Modifier = Modifier,
    style: TextStyle = LuxTheme.typography.numericBody,
    color: Color = style.color,
    maxLines: Int = 1,
    isolateBidiLtr: Boolean = true
) {
    val display = if (isolateBidiLtr) LuxTheme.locale.bidiIsolateLtr(text) else text
    BasicText(
        text = display,
        modifier = modifier,
        maxLines = maxLines,
        overflow = TextOverflow.Ellipsis,
        style = style.copy(
            color = color,
            fontFeatureSettings = LuxAndroidSpec.TABULAR_NUMS_FEATURE
        )
    )
}
