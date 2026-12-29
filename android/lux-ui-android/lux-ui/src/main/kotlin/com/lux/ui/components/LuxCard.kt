// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import dev.luxui.tokens.LuxFormFactors
import dev.luxui.tokens.LuxMetrics as GenMetrics

/**
 * Static Lux Card featuring true 0.5.dp hairline border and dark-mode 0.5.dp top catchlight.
 */
@Composable
fun LuxCard(
    modifier: Modifier = Modifier,
    backgroundColor: Color = LuxTheme.colors.bgCard,
    borderColor: Color = LuxTheme.colors.border,
    cornerRadius: Dp = LuxTheme.metrics.radiusMd,
    contentPadding: PaddingValues = PaddingValues(LuxTheme.metrics.s4),
    onClick: (() -> Unit)? = null,
    content: @Composable ColumnScope.() -> Unit
) {
    val colors = LuxTheme.colors
    val hairline = LuxTheme.metrics.hairline
    val shape = RoundedCornerShape(cornerRadius)

    val lightShadowModifier = if (!colors.isDark) {
        Modifier.shadow(
            elevation = LuxAndroidSpec.CARD_ELEVATION_LIGHT_DP.dp,
            shape = shape,
            ambientColor = colors.shadowSubtle,
            spotColor = colors.shadowSubtle
        )
    } else {
        Modifier
    }

    val clickModifier = if (onClick != null) {
        Modifier.clickable(onClick = onClick)
    } else {
        Modifier
    }

    Column(
        modifier = modifier
            .then(lightShadowModifier)
            .clip(shape)
            .background(backgroundColor, shape)
            .border(width = hairline, color = borderColor, shape = shape)
            .drawWithContent {
                drawContent()
                if (colors.isDark && colors.cardCatchlight.alpha > 0f) {
                    val strokePx = hairline.toPx()
                    val insetPx = cornerRadius.toPx() * 0.4f
                    drawLine(
                        color = colors.cardCatchlight,
                        start = Offset(insetPx, strokePx),
                        end = Offset(size.width - insetPx, strokePx),
                        strokeWidth = strokePx
                    )
                }
            }
            .then(clickModifier)
            .padding(contentPadding),
        content = content
    )
}

/** Grouped list card with zero inner outer-padding so rows sit edge-to-edge under hairlines. */
@Composable
fun LuxListCard(
    modifier: Modifier = Modifier,
    content: @Composable ColumnScope.() -> Unit
) {
    LuxCard(
        modifier = modifier.fillMaxWidth(),
        contentPadding = PaddingValues(0.dp),
        content = content
    )
}

/**
 * Standard horizontal row inside a [LuxListCard] with single-line alignment and optional divider.
 * On Phone inset grouped lists, enforces >= 52.dp row height when [minHeight] is provided.
 */
@Composable
fun LuxCardRow(
    title: String,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
    showDivider: Boolean = true,
    minHeight: Dp = if (LuxTheme.device.isPhone) LuxFormFactors.Phone.insetGroupedRowMinHeight.dp else 0.dp,
    onClick: (() -> Unit)? = null,
    leading: (@Composable () -> Unit)? = null,
    trailing: @Composable () -> Unit
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val rowMod = if (onClick != null) modifier.clickable(onClick = onClick) else modifier

    Column(modifier = rowMod.fillMaxWidth()) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = minHeight)
                .padding(
                    horizontal = LuxTheme.metrics.s4,
                    vertical = LuxTheme.metrics.s3
                ),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)
        ) {
            if (leading != null) {
                leading()
            }
            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy((GenMetrics.space1 / 2f).dp)
            ) {
                BasicText(
                    text = title,
                    style = typography.bodyMedium.copy(color = colors.textPrimary)
                )
                if (!subtitle.isNullOrEmpty()) {
                    BasicText(
                        text = subtitle,
                        style = typography.caption.copy(color = colors.textSecondary)
                    )
                }
            }
            trailing()
        }
        if (showDivider) {
            LuxDivider(
                modifier = Modifier.padding(horizontal = LuxTheme.metrics.s4)
            )
        }
    }
}
