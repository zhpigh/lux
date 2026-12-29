// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.IntRect
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Popup
import androidx.compose.ui.window.PopupPositionProvider
import androidx.compose.ui.window.PopupProperties
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import dev.luxui.tokens.LuxFormFactors
import dev.luxui.tokens.LuxMetrics as GenMetrics

@Immutable
data class LuxMenuItem(
    val id: String,
    val label: String,
    val subtitle: String? = null,
    val icon: LuxIconGlyph? = null,
    val selected: Boolean = false,
    val destructive: Boolean = false,
    val enabled: Boolean = true
)

private class LuxAnchoredPopoverPositionProvider(
    private val marginPx: Int,
    private val extraOffset: IntOffset
) : PopupPositionProvider {
    override fun calculatePosition(
        anchorBounds: IntRect,
        windowSize: IntSize,
        layoutDirection: LayoutDirection,
        popupContentSize: IntSize
    ): IntOffset {
        val preferredX = if (layoutDirection == LayoutDirection.Rtl) {
            anchorBounds.left + extraOffset.x
        } else {
            anchorBounds.right - popupContentSize.width + extraOffset.x
        }
        val clampedX = preferredX.coerceIn(
            marginPx,
            (windowSize.width - popupContentSize.width - marginPx).coerceAtLeast(marginPx)
        )
        val belowY = anchorBounds.bottom + extraOffset.y
        val aboveY = anchorBounds.top - popupContentSize.height - extraOffset.y
        val y = if (belowY + popupContentSize.height <= windowSize.height - marginPx) {
            belowY
        } else {
            aboveY.coerceAtLeast(marginPx)
        }
        return IntOffset(clampedX, y)
    }
}

/**
 * 100% opaque floating Anchored Popover menu (#222224 Dark / #FFFFFF Light) with top caret
 * and viewport edge-collision avoidance. Never inherits ancestor alpha < 1.
 */
@Composable
fun LuxPopMenu(
    expanded: Boolean,
    items: List<LuxMenuItem>,
    onDismiss: () -> Unit,
    onSelect: (LuxMenuItem) -> Unit,
    modifier: Modifier = Modifier,
    offset: IntOffset = IntOffset.Zero,
    showCaret: Boolean = true
) {
    if (!expanded) return
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val density = LocalDensity.current
    val shape = RoundedCornerShape(GenMetrics.radiusMd.dp)
    val itemShape = RoundedCornerShape(GenMetrics.radiusXs.dp)
    val marginPx = with(density) { GenMetrics.space2.dp.roundToPx() }
    val positionProvider = remember(marginPx, offset) {
        LuxAnchoredPopoverPositionProvider(marginPx, offset)
    }

    Popup(
        popupPositionProvider = positionProvider,
        onDismissRequest = onDismiss,
        properties = PopupProperties(focusable = true)
    ) {
        Column(
            modifier = modifier.widthIn(
                min = LuxAndroidSpec.POP_MENU_MIN_WIDTH_DP.dp,
                max = LuxFormFactors.Tablet.popoverMaxWidth.dp
            ),
            horizontalAlignment = Alignment.End
        ) {
            if (showCaret) {
                Canvas(
                    modifier = Modifier
                        .padding(end = GenMetrics.space4.dp)
                        .height(7.dp)
                        .widthIn(min = 14.dp)
                ) {
                    val caretPath = Path().apply {
                        moveTo(0f, size.height)
                        lineTo(size.width * 0.5f, 0f)
                        lineTo(size.width, size.height)
                        close()
                    }
                    drawPath(caretPath, color = colors.bgElevated)
                    val borderPath = Path().apply {
                        moveTo(0f, size.height)
                        lineTo(size.width * 0.5f, 0f)
                        lineTo(size.width, size.height)
                    }
                    drawPath(
                        path = borderPath,
                        color = colors.borderStrong,
                        style = Stroke(width = GenMetrics.hairline2x.dp.toPx())
                    )
                }
            }
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .shadow(
                        elevation = LuxAndroidSpec.OVERLAY_ELEVATION_DP.dp,
                        shape = shape,
                        ambientColor = colors.shadowSubtle,
                        spotColor = colors.shadowSubtle
                    )
                    .clip(shape)
                    .background(colors.bgElevated, shape)
                    .border(LuxTheme.metrics.hairline, colors.borderStrong, shape)
                    .verticalScroll(rememberScrollState())
                    .padding((GenMetrics.space1 + 2f).dp),
                verticalArrangement = Arrangement.spacedBy(2.dp)
            ) {
                items.forEach { item ->
                    LuxMenuOptionRow(
                        item = item,
                        itemShape = itemShape,
                        minHeightDp = 0f,
                        onSelect = {
                            onSelect(item)
                            onDismiss()
                        }
                    )
                }
            }
        }
    }
}

/**
 * Adaptive menu conforming to 4D LuxDeviceEnv:
 * - Phone (<600dp): automatically downgrades to 100% opaque [LuxBottomSheet] with >=44.dp touch rows.
 * - Tablet (>=600dp): renders true floating [LuxPopMenu] with top caret & edge-collision avoidance.
 */
@Composable
fun LuxAdaptiveMenu(
    expanded: Boolean,
    title: String,
    items: List<LuxMenuItem>,
    onDismiss: () -> Unit,
    onSelect: (LuxMenuItem) -> Unit,
    modifier: Modifier = Modifier,
    offset: IntOffset = IntOffset.Zero
) {
    if (!expanded) return
    if (LuxTheme.device.isPhone) {
        val itemShape = RoundedCornerShape(GenMetrics.radiusSm.dp)
        LuxBottomSheet(
            visible = true,
            title = title,
            onDismiss = onDismiss
        ) {
            items.forEach { item ->
                LuxMenuOptionRow(
                    item = item,
                    itemShape = itemShape,
                    minHeightDp = LuxFormFactors.Tablet.touchMinTarget,
                    onSelect = {
                        onSelect(item)
                        onDismiss()
                    }
                )
            }
        }
    } else {
        LuxPopMenu(
            expanded = true,
            items = items,
            onDismiss = onDismiss,
            onSelect = onSelect,
            modifier = modifier,
            offset = offset,
            showCaret = true
        )
    }
}

@Composable
private fun LuxMenuOptionRow(
    item: LuxMenuItem,
    itemShape: RoundedCornerShape,
    minHeightDp: Float,
    onSelect: () -> Unit
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val textColor = when {
        !item.enabled -> colors.textDisabled
        item.destructive -> colors.statusDanger
        else -> colors.textPrimary
    }
    val bgColor = if (item.selected) colors.navActive else colors.bgElevated
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .heightIn(min = minHeightDp.dp)
            .clip(itemShape)
            .background(bgColor, itemShape)
            .clickable(enabled = item.enabled, onClick = onSelect)
            .padding(horizontal = (GenMetrics.space2 + 2f).dp, vertical = GenMetrics.space2.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(GenMetrics.space2.dp)
    ) {
        if (item.icon != null) {
            LuxIcon(glyph = item.icon, size = (GenMetrics.toolbarIconSize - 2f).dp, tint = textColor)
        }
        Column(modifier = Modifier.weight(1f)) {
            BasicText(
                text = item.label,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                style = typography.bodyCompact.copy(color = textColor)
            )
            if (!item.subtitle.isNullOrEmpty()) {
                BasicText(
                    text = item.subtitle,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    style = typography.micro.copy(color = colors.textMuted)
                )
            }
        }
        if (item.selected) {
            LuxIcon(glyph = LuxIconGlyph.CHECK, size = (GenMetrics.toolbarIconSize - 2f).dp, tint = colors.textPrimary)
        }
    }
}
