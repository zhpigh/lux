// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import dev.luxui.tokens.LuxMetrics as GenMetrics

/**
 * Circular monochrome Avatar with optional channel icon badge (e.g. "thirdParty.telegram",
 * "thirdParty.wechat", "thirdParty.slack") or jewel status dot.
 */
@Composable
fun LuxAvatar(
    initials: String,
    modifier: Modifier = Modifier,
    size: Dp = LuxAndroidSpec.AVATAR_DEFAULT_DP.dp,
    channelIconName: String? = null,
    statusTone: LuxStatusTone? = null
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val badgeSize = LuxAndroidSpec.AVATAR_BADGE_DP.dp

    Box(modifier = modifier.size(size)) {
        Box(
            modifier = Modifier
                .size(size)
                .clip(CircleShape)
                .background(colors.bgCard2, CircleShape)
                .border(LuxTheme.metrics.hairline, colors.borderStrong, CircleShape),
            contentAlignment = Alignment.Center
        ) {
            BasicText(
                text = initials.take(2).uppercase(),
                maxLines = 1,
                style = typography.captionMedium.copy(color = colors.textPrimary)
            )
        }

        if (!channelIconName.isNullOrEmpty()) {
            Box(
                modifier = Modifier
                    .align(Alignment.BottomEnd)
                    .size(badgeSize + 4.dp)
                    .clip(CircleShape)
                    .background(colors.bgElevated, CircleShape)
                    .border(LuxTheme.metrics.hairline, colors.borderStrong, CircleShape),
                contentAlignment = Alignment.Center
            ) {
                LuxIcon(
                    name = channelIconName,
                    size = (badgeSize - 3.dp),
                    tint = colors.textPrimary
                )
            }
        } else if (statusTone != null) {
            LuxStatusDot(
                tone = statusTone,
                size = GenMetrics.orbBadgeSize.dp,
                ringColor = colors.bgCard,
                modifier = Modifier.align(Alignment.BottomEnd)
            )
        }
    }
}

/**
 * Deterministic 25x25 pure-vector QR matrix generator (Version-2 finder + timing + alignment + payload bits).
 * Zero external dependencies; high-contrast monochrome quiet zone.
 */
object LuxQrMatrixBuilder {
    const val MODULES: Int = 25

    fun build(payload: String): Array<BooleanArray> {
        val m = Array(MODULES) { BooleanArray(MODULES) }
        val reserved = Array(MODULES) { BooleanArray(MODULES) }

        fun placeFinder(top: Int, left: Int) {
            for (r in -1..7) {
                for (c in -1..7) {
                    val rr = top + r
                    val cc = left + c
                    if (rr !in 0 until MODULES || cc !in 0 until MODULES) continue
                    reserved[rr][cc] = true
                    val inOuter = r in 0..6 && c in 0..6 && (r == 0 || r == 6 || c == 0 || c == 6)
                    val inCenter = r in 2..4 && c in 2..4
                    m[rr][cc] = inOuter || inCenter
                }
            }
        }

        placeFinder(0, 0)
        placeFinder(0, MODULES - 7)
        placeFinder(MODULES - 7, 0)

        // Alignment pattern at (18, 18) for 25x25 QR
        for (r in -2..2) {
            for (c in -2..2) {
                val rr = 18 + r
                val cc = 18 + c
                reserved[rr][cc] = true
                m[rr][cc] = (r == -2 || r == 2 || c == -2 || c == 2 || (r == 0 && c == 0))
            }
        }

        // Timing patterns
        for (i in 8 until MODULES - 8) {
            reserved[6][i] = true
            reserved[i][6] = true
            m[6][i] = (i % 2 == 0)
            m[i][6] = (i % 2 == 0)
        }

        // Deterministic payload bit stream using FNV-1a seeded PRNG across payload bytes
        val bytes = payload.ifEmpty { "lux-ui" }.encodeToByteArray()
        var state = 0x811C9DC5u.toInt()
        bytes.forEach { b ->
            state = state xor (b.toInt() and 0xFF)
            state *= 0x01000193
        }
        var bitIdx = 0
        for (r in 0 until MODULES) {
            for (c in 0 until MODULES) {
                if (reserved[r][c]) continue
                val b = bytes[bitIdx % bytes.size].toInt()
                state = (state * 1103515245 + 12345) xor (b shl (bitIdx % 8))
                m[r][c] = ((state ushr 16) and 1) == 1
                bitIdx++
            }
        }
        return m
    }
}

/** Pure Compose Canvas vector QR code (zero bitmap, zero third-party dependency). */
@Composable
fun LuxQrCode(
    payload: String,
    modifier: Modifier = Modifier,
    size: Dp = 140.dp
) {
    val colors = LuxTheme.colors
    val matrix = remember(payload) { LuxQrMatrixBuilder.build(payload) }
    val shape = RoundedCornerShape(GenMetrics.radiusMd.dp)
    val darkModule = colors.oledBlack
    val quietBg = colors.islandTextPrimary

    Box(
        modifier = modifier
            .size(size)
            .clip(shape)
            .background(quietBg, shape)
            .border(LuxTheme.metrics.hairline, colors.borderStrong, shape)
            .padding(GenMetrics.space2.dp),
        contentAlignment = Alignment.Center
    ) {
        Canvas(modifier = Modifier.size(size - (GenMetrics.space4.dp))) {
            val cell = this.size.minDimension / LuxQrMatrixBuilder.MODULES.toFloat()
            for (r in 0 until LuxQrMatrixBuilder.MODULES) {
                for (c in 0 until LuxQrMatrixBuilder.MODULES) {
                    if (matrix[r][c]) {
                        drawRect(
                            color = darkModule,
                            topLeft = Offset(c * cell, r * cell),
                            size = Size(cell + 0.5f, cell + 0.5f)
                        )
                    }
                }
            }
        }
    }
}
