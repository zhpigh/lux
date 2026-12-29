// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.absoluteOffset
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.AbsoluteAlignment
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxString
import kotlin.math.roundToInt

/** Pure-Kotlin discrete step snapping for [LuxSlider] (RTL-safe). */
fun luxSliderSnapFraction(rawFraction: Float, steps: Int): Float {
    val clamped = rawFraction.coerceIn(0f, 1f)
    if (steps <= 1) return clamped
    val idx = (clamped * (steps - 1)).roundToInt().coerceIn(0, steps - 1)
    return idx.toFloat() / (steps - 1).toFloat()
}

/**
 * Monochrome Lux Slider supporting continuous or stepped discrete levels (e.g. 4-level AI thinking effort).
 * Supports tap, horizontal drag, tick marks, and automatic RTL mirroring.
 */
@Composable
fun LuxSlider(
    value: Float,
    onValueChange: (Float) -> Unit,
    modifier: Modifier = Modifier,
    steps: Int = 0,
    labels: List<String> = emptyList(),
    enabled: Boolean = true
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val isRtl = LocalLayoutDirection.current == LayoutDirection.Rtl
    val snapped = if (steps > 1) luxSliderSnapFraction(value, steps) else value.coerceIn(0f, 1f)
    val visualFraction = if (isRtl) 1f - snapped else snapped
    val thumbDp = LuxAndroidSpec.SLIDER_THUMB_DP.dp
    val trackHeightDp = LuxAndroidSpec.SLIDER_TRACK_HEIGHT_DP.dp
    var widthPx by remember { mutableFloatStateOf(1f) }

    fun updateFromPx(xPx: Float) {
        if (!enabled || widthPx <= 0f) return
        val raw = (xPx / widthPx).coerceIn(0f, 1f)
        val logical = if (isRtl) 1f - raw else raw
        val next = if (steps > 1) luxSliderSnapFraction(logical, steps) else logical
        onValueChange(next)
    }

    Column(
        modifier = modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
    ) {
        BoxWithConstraints(
            modifier = Modifier
                .fillMaxWidth()
                .height(thumbDp + LuxTheme.metrics.s2)
                .onSizeChanged { widthPx = it.width.toFloat().coerceAtLeast(1f) }
                .pointerInput(enabled, steps, isRtl) {
                    detectTapGestures { offset -> updateFromPx(offset.x) }
                }
                .pointerInput(enabled, steps, isRtl) {
                    detectHorizontalDragGestures { change, _ ->
                        change.consume()
                        updateFromPx(change.position.x)
                    }
                },
            contentAlignment = AbsoluteAlignment.CenterLeft
        ) {
            val travelDp = (maxWidth - thumbDp).coerceAtLeast(0.dp)

            // Inactive track
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(trackHeightDp)
                    .clip(CircleShape)
                    .background(colors.bgTrack)
                    .border(LuxTheme.metrics.hairline, colors.border, CircleShape)
            )

            // Active fill (RTL-aware via Alignment.CenterStart)
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(trackHeightDp),
                contentAlignment = Alignment.CenterStart
            ) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth(snapped)
                        .height(trackHeightDp)
                        .clip(CircleShape)
                        .background(colors.pillActive)
                )
            }

            // Discrete tick dots
            if (steps > 1) {
                for (i in 0 until steps) {
                    val f = i.toFloat() / (steps - 1).toFloat()
                    val dotVisual = if (isRtl) 1f - f else f
                    Box(
                        modifier = Modifier
                            .absoluteOffset {
                                val x = (thumbDp.toPx() * 0.5f + travelDp.toPx() * dotVisual - 2.dp.toPx()).roundToInt()
                                IntOffset(x, 0)
                            }
                            .size(4.dp)
                            .clip(CircleShape)
                            .background(if (f <= snapped) colors.pillActiveText else colors.textMuted)
                    )
                }
            }

            // Thumb knob
            Box(
                modifier = Modifier
                    .absoluteOffset {
                        val x = (travelDp.toPx() * visualFraction).roundToInt()
                        IntOffset(x, 0)
                    }
                    .size(thumbDp)
                    .clip(CircleShape)
                    .background(colors.pillActive, CircleShape)
                    .border(LuxTheme.metrics.hairline, colors.borderStrong, CircleShape)
            )
        }

        if (labels.isNotEmpty()) {
            val activeIdx = if (labels.size > 1) {
                (snapped * (labels.size - 1)).roundToInt().coerceIn(0, labels.lastIndex)
            } else {
                0
            }
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                labels.forEachIndexed { idx, label ->
                    val selected = idx == activeIdx
                    BasicText(
                        text = label,
                        style = typography.micro.copy(
                            color = if (selected) colors.textPrimary else colors.textMuted
                        ),
                        modifier = Modifier
                            .semantics { role = Role.Button }
                            .clickable(enabled = enabled) {
                                if (labels.size > 1) {
                                    onValueChange(idx.toFloat() / (labels.size - 1).toFloat())
                                }
                            }
                    )
                }
            }
        }
    }
}

/** 4-level AI thinking effort knob (Low / Medium / High / Maximum) backed by LuxStrings. */
@Composable
fun LuxThinkingEffortSlider(
    levelIndex: Int,
    onLevelChange: (Int) -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true
) {
    val clamped = levelIndex.coerceIn(0, 3)
    val labels = listOf(
        luxString("aiThinkingLow"),
        luxString("aiThinkingMedium"),
        luxString("aiThinkingHigh"),
        luxString("aiThinkingXhigh")
    )
    LuxSlider(
        value = clamped / 3f,
        onValueChange = { f -> onLevelChange((f * 3f).roundToInt().coerceIn(0, 3)) },
        steps = 4,
        labels = labels,
        enabled = enabled,
        modifier = modifier
    )
}
