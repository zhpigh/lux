// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.slots

import android.content.Context
import android.content.Intent
import android.net.VpnService
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCard
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxNumericText
import com.lux.ui.components.LuxStatusDot
import com.lux.ui.components.LuxStatusTone
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/**
 * Native Android VpnService permission preparation helper.
 */
object FlxVpnServiceBridge {
    fun prepareIntent(context: Context): Intent? = VpnService.prepare(context)
}

/**
 * Exclusive Business Slot 4/8 (flx): Native VpnService live throughput & tunnel status slot.
 * Strictly monochrome tabular numerals for speeds & latency (zero neon-green number spam);
 * jewel status dot reserved solely for the 6.dp active indicator.
 */
@Composable
fun FlxVpnRateSlot(
    telemetry: FlxVpnTelemetry,
    onToggleConnection: () -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography

    LuxCard(modifier = modifier.fillMaxWidth()) {
        Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                ) {
                    LuxStatusDot(
                        tone = if (telemetry.connected) LuxStatusTone.SUCCESS else LuxStatusTone.NEUTRAL
                    )
                    Column {
                        BasicText(
                            text = telemetry.nodeName,
                            style = typography.bodyMedium.copy(color = colors.textPrimary)
                        )
                        LuxNumericText(
                            text = "${LuxSlotsLogic.formatLatency(telemetry.latencyMs)} · ${telemetry.uptimeLabel}",
                            style = typography.numericCaption.copy(color = colors.textSecondary)
                        )
                    }
                }
                LuxButton(
                    text = if (telemetry.connected) "断开" else "连接",
                    size = LuxButtonSize.SM,
                    variant = if (telemetry.connected) LuxButtonVariant.SECONDARY else LuxButtonVariant.PRIMARY,
                    onClick = onToggleConnection
                )
            }

            LuxDivider()

            // Crisp tabular-nums RX / TX metrics in pure neutral gray
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Column(verticalArrangement = Arrangement.spacedBy(LuxTokens.Spacing.XXS_DP.dp)) {
                    BasicText(
                        text = "下载速率",
                        style = typography.micro.copy(color = colors.textMuted)
                    )
                    LuxNumericText(
                        text = LuxSlotsLogic.formatByteRate(telemetry.rxBytesPerSec),
                        style = typography.numericTitle.copy(color = colors.textPrimary)
                    )
                }
                Column(
                    horizontalAlignment = Alignment.End,
                    verticalArrangement = Arrangement.spacedBy(LuxTokens.Spacing.XXS_DP.dp)
                ) {
                    BasicText(
                        text = "上传速率",
                        style = typography.micro.copy(color = colors.textMuted)
                    )
                    LuxNumericText(
                        text = LuxSlotsLogic.formatByteRate(telemetry.txBytesPerSec),
                        style = typography.numericTitle.copy(color = colors.textSecondary)
                    )
                }
            }

            // Subtle monochrome throughput curve
            val points = LuxSlotsLogic.normalizeSparkline(telemetry.historySamples)
            if (points.size >= 2) {
                Canvas(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(LuxTokens.Heights.IME_BAR_DP.dp)
                ) {
                    val path = Path()
                    val stepX = size.width / (points.size - 1)
                    points.forEachIndexed { i, v ->
                        val x = i * stepX
                        val y = size.height * (1f - v * 0.85f) - size.height * 0.05f
                        if (i == 0) path.moveTo(x, y) else path.lineTo(x, y)
                    }
                    drawPath(
                        path = path,
                        color = if (telemetry.connected) colors.textPrimary else colors.textMuted,
                        style = Stroke(
                            width = LuxTokens.Icons.STROKE_SETTINGS_DP.dp.toPx(),
                            cap = StrokeCap.Round,
                            join = StrokeJoin.Round
                        )
                    )
                }
            }
        }
    }
}
