// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.animation.core.animateDpAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/**
 * SSOT 28.dp Segmented Control:
 * - Outer track height: strictly 28.dp
 * - Outer track border: 0.5.dp hairline (Dark 0.08 white / Light 0.07 ink)
 * - Outer padding / inner gap: 2.dp / 2.dp
 * - Inner sliding thumb: strictly 0.dp border, 5.dp radius, 120Hz crisp spring slide
 */
@Composable
fun LuxSegmentedControl(
    options: List<String>,
    selectedIndex: Int,
    onSelect: (Int) -> Unit,
    modifier: Modifier = Modifier,
    fillWidth: Boolean = false
) {
    if (options.isEmpty()) return
    val clampedIndex = selectedIndex.coerceIn(0, options.lastIndex)
    val colors = LuxTheme.colors
    val motion = LuxTheme.motion
    val typography = LuxTheme.typography
    val trackShape = RoundedCornerShape(LuxTokens.Radii.CONTROL_DP.dp)
    val thumbShape = RoundedCornerShape(LuxTokens.Radii.SEG_THUMB_DP.dp)
    val trackPad = LuxTokens.Spacing.SEG_PAD_DP.dp
    val gap = LuxTokens.Spacing.SEG_GAP_DP.dp
    val hairline = LuxTheme.metrics.hairline

    val widthMod = if (fillWidth) modifier.fillMaxWidth() else modifier

    BoxWithConstraints(
        modifier = widthMod
            .height(LuxTokens.Heights.SEGMENT_DP.dp)
            .clip(trackShape)
            .background(colors.bgTrack, trackShape)
            .border(width = hairline, color = colors.segTrackBorder, shape = trackShape)
            .padding(trackPad)
    ) {
        val count = options.size
        val totalGaps = gap * (count - 1).coerceAtLeast(0)
        val itemWidth = (maxWidth - totalGaps) / count
        val targetOffset = (itemWidth + gap) * clampedIndex
        val animatedOffset by animateDpAsState(
            targetValue = targetOffset,
            animationSpec = motion.crispSpring(),
            label = "luxSegThumb"
        )

        // Sliding thumb — zero border (border: none per SSOT)
        Box(
            modifier = Modifier
                .offset(x = animatedOffset)
                .width(itemWidth)
                .fillMaxHeight()
                .shadow(
                    elevation = LuxTokens.Spacing.CARD_ELEVATION_LIGHT_DP.dp,
                    shape = thumbShape,
                    ambientColor = colors.shadowSubtle,
                    spotColor = colors.shadowSubtle
                )
                .clip(thumbShape)
                .background(colors.segThumb, thumbShape)
                .drawWithContent {
                    drawContent()
                    if (colors.isDark && colors.segThumbCatchlight.alpha > 0f) {
                        val px = hairline.toPx()
                        drawLine(
                            color = colors.segThumbCatchlight,
                            start = Offset(px * 4f, px),
                            end = Offset(size.width - px * 4f, px),
                            strokeWidth = px
                        )
                    }
                }
        )

        Row(modifier = Modifier.fillMaxWidth().fillMaxHeight()) {
            options.forEachIndexed { index, label ->
                val isSelected = index == clampedIndex
                val interactionSource = remember { MutableInteractionSource() }
                Box(
                    modifier = Modifier
                        .width(itemWidth)
                        .fillMaxHeight()
                        .padding(end = if (index < count - 1) gap else LuxTokens.Spacing.ZERO_DP.dp)
                        .clip(thumbShape)
                        .semantics {
                            role = Role.Tab
                            selected = isSelected
                        }
                        .clickable(
                            interactionSource = interactionSource,
                            indication = null
                        ) { onSelect(index) },
                    contentAlignment = Alignment.Center
                ) {
                    BasicText(
                        text = label,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        style = typography.captionMedium.copy(
                            color = if (isSelected) colors.textPrimary else colors.textSecondary
                        )
                    )
                }
            }
        }
    }
}

/**
 * Icon-only 3-state segmented control used in sidebar footer ([🖥 | ☀ | ☾]).
 * Shares identical 28.dp geometry, 0.5.dp outer track border, and 0.dp thumb border.
 */
@Composable
fun LuxIconSegmentedControl(
    glyphs: List<LuxIconGlyph>,
    contentDescriptions: List<String>,
    selectedIndex: Int,
    onSelect: (Int) -> Unit,
    modifier: Modifier = Modifier
) {
    if (glyphs.isEmpty()) return
    val clampedIndex = selectedIndex.coerceIn(0, glyphs.lastIndex)
    val colors = LuxTheme.colors
    val motion = LuxTheme.motion
    val trackShape = RoundedCornerShape(LuxTokens.Radii.CONTROL_DP.dp)
    val thumbShape = RoundedCornerShape(LuxTokens.Radii.SEG_THUMB_DP.dp)
    val trackPad = LuxTokens.Spacing.SEG_PAD_DP.dp
    val gap = LuxTokens.Spacing.SEG_GAP_DP.dp
    val hairline = LuxTheme.metrics.hairline

    BoxWithConstraints(
        modifier = modifier
            .fillMaxWidth()
            .height(LuxTokens.Heights.SEGMENT_DP.dp)
            .clip(trackShape)
            .background(colors.bgTrack, trackShape)
            .border(width = hairline, color = colors.segTrackBorder, shape = trackShape)
            .padding(trackPad)
    ) {
        val count = glyphs.size
        val totalGaps = gap * (count - 1).coerceAtLeast(0)
        val itemWidth = (maxWidth - totalGaps) / count
        val animatedOffset by animateDpAsState(
            targetValue = (itemWidth + gap) * clampedIndex,
            animationSpec = motion.crispSpring(),
            label = "luxIconSegThumb"
        )

        Box(
            modifier = Modifier
                .offset(x = animatedOffset)
                .width(itemWidth)
                .fillMaxHeight()
                .clip(thumbShape)
                .background(colors.segThumb, thumbShape)
        )

        Row(modifier = Modifier.fillMaxWidth().fillMaxHeight()) {
            glyphs.forEachIndexed { index, glyph ->
                val isSelected = index == clampedIndex
                val interactionSource = remember { MutableInteractionSource() }
                Box(
                    modifier = Modifier
                        .width(itemWidth)
                        .fillMaxHeight()
                        .padding(end = if (index < count - 1) gap else LuxTokens.Spacing.ZERO_DP.dp)
                        .clip(thumbShape)
                        .semantics {
                            role = Role.Tab
                            selected = isSelected
                        }
                        .clickable(
                            interactionSource = interactionSource,
                            indication = null
                        ) { onSelect(index) },
                    contentAlignment = Alignment.Center
                ) {
                    LuxIcon(
                        glyph = glyph,
                        size = LuxTokens.Icons.COMPACT_DP.dp,
                        tint = if (isSelected) colors.textPrimary else colors.textMuted,
                        contentDescription = contentDescriptions.getOrNull(index)
                    )
                }
            }
        }
    }
}
