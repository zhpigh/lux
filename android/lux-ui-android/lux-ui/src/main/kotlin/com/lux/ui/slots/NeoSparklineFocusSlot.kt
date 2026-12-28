// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.slots

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCard
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxNumericText
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

@Immutable
data class NeoFocusCardItem(
    val id: String,
    val title: String,
    val author: String,
    val summary: String,
    val metricLabel: String,
    val metricValue: String,
    val sparkline: List<Float>,
    val primaryActionLabel: String = "一键安装"
)

/**
 * Exclusive Business Slot 8/8 (neo): Crisp monochrome Sparkline + Focus single-card stream.
 * Restrained single-card presentation with 0.5.dp top catchlight, tabular numerals,
 * and zero decorative rainbow tags.
 */
@Composable
fun NeoSparklineFocusSlot(
    card: NeoFocusCardItem,
    currentIndex: Int,
    totalCount: Int,
    onPrevious: () -> Unit,
    onNext: () -> Unit,
    onPrimaryAction: (NeoFocusCardItem) -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val normalized = LuxSlotsLogic.normalizeSparkline(card.sparkline)

    LuxCard(modifier = modifier.fillMaxWidth()) {
        Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Column(modifier = Modifier.weight(1f)) {
                    BasicText(
                        text = card.title,
                        style = typography.sectionTitle.copy(color = colors.textPrimary)
                    )
                    BasicText(
                        text = card.author,
                        style = typography.caption.copy(color = colors.textMuted)
                    )
                }
                LuxBadge(text = "${currentIndex + 1} / $totalCount")
            }

            BasicText(
                text = card.summary,
                style = typography.bodyCompact.copy(color = colors.textSecondary)
            )

            // Monochrome Canvas Sparkline with hairline baseline
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.Bottom,
                horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s4)
            ) {
                Column(verticalArrangement = Arrangement.spacedBy(LuxTokens.Spacing.XXS_DP.dp)) {
                    BasicText(
                        text = card.metricLabel,
                        style = typography.micro.copy(color = colors.textMuted)
                    )
                    LuxNumericText(
                        text = card.metricValue,
                        style = typography.numericTitle.copy(color = colors.textPrimary)
                    )
                }

                Canvas(
                    modifier = Modifier
                        .weight(1f)
                        .height(LuxTokens.Heights.SPARKLINE_MIN_DP.dp)
                ) {
                    val hairlinePx = LuxTokens.Border.HAIRLINE_DP.dp.toPx()
                    drawLine(
                        color = colors.border,
                        start = Offset(0f, size.height - hairlinePx),
                        end = Offset(size.width, size.height - hairlinePx),
                        strokeWidth = hairlinePx
                    )
                    if (normalized.size >= 2) {
                        val path = Path()
                        val stepX = size.width / (normalized.size - 1)
                        var lastX = 0f
                        var lastY = size.height / 2f
                        normalized.forEachIndexed { idx, value ->
                            val x = idx * stepX
                            val y = size.height * (0.9f - value * 0.78f)
                            if (idx == 0) path.moveTo(x, y) else path.lineTo(x, y)
                            lastX = x
                            lastY = y
                        }
                        drawPath(
                            path = path,
                            color = colors.textPrimary,
                            style = Stroke(
                                width = LuxTokens.Icons.STROKE_UI_DP.dp.toPx(),
                                cap = StrokeCap.Round,
                                join = StrokeJoin.Round
                            )
                        )
                        drawCircle(
                            color = colors.textPrimary,
                            radius = LuxTokens.Spacing.S1_DP.dp.toPx(),
                            center = Offset(lastX, lastY)
                        )
                    }
                }
            }

            LuxDivider()

            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Row(horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)) {
                    LuxButton(
                        text = "上一张",
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.SECONDARY,
                        enabled = currentIndex > 0,
                        onClick = onPrevious
                    )
                    LuxButton(
                        text = "下一张",
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.SECONDARY,
                        enabled = currentIndex < totalCount - 1,
                        onClick = onNext
                    )
                }
                LuxButton(
                    text = card.primaryActionLabel,
                    size = LuxButtonSize.SM,
                    variant = LuxButtonVariant.PRIMARY,
                    onClick = { onPrimaryAction(card) }
                )
            }
        }
    }
}
