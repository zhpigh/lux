// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Popup
import androidx.compose.ui.window.PopupProperties
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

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

/**
 * 100% opaque floating popover menu (#222224 Dark / #FFFFFF Light).
 * Never inherits ancestor alpha < 1 and never uses blurry translucent text backgrounds.
 */
@Composable
fun LuxPopMenu(
    expanded: Boolean,
    items: List<LuxMenuItem>,
    onDismiss: () -> Unit,
    onSelect: (LuxMenuItem) -> Unit,
    modifier: Modifier = Modifier,
    offset: IntOffset = IntOffset.Zero
) {
    if (!expanded) return
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val shape = RoundedCornerShape(LuxTokens.Radii.MD_DP.dp)
    val itemShape = RoundedCornerShape(LuxTokens.Radii.XS_DP.dp)

    Popup(
        alignment = Alignment.TopEnd,
        offset = offset,
        onDismissRequest = onDismiss,
        properties = PopupProperties(focusable = true)
    ) {
        Column(
            modifier = modifier
                .widthIn(
                    min = LuxTokens.Spacing.POP_MENU_MIN_WIDTH_DP.dp,
                    max = LuxTokens.Spacing.POP_MENU_MAX_WIDTH_DP.dp
                )
                .shadow(
                    elevation = LuxTokens.Spacing.OVERLAY_ELEVATION_DP.dp,
                    shape = shape,
                    ambientColor = colors.shadowSubtle,
                    spotColor = colors.shadowSubtle
                )
                .clip(shape)
                .background(colors.bgElevated, shape)
                .border(LuxTheme.metrics.hairline, colors.borderStrong, shape)
                .verticalScroll(rememberScrollState())
                .padding(LuxTokens.Spacing.S1_5_DP.dp),
            verticalArrangement = Arrangement.spacedBy(LuxTokens.Spacing.XXS_DP.dp)
        ) {
            items.forEach { item ->
                val textColor = when {
                    !item.enabled -> colors.textDisabled
                    item.destructive -> colors.statusDanger
                    else -> colors.textPrimary
                }
                val bgColor = if (item.selected) colors.navActive else colors.bgElevated
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(itemShape)
                        .background(bgColor, itemShape)
                        .clickable(enabled = item.enabled) {
                            onSelect(item)
                            onDismiss()
                        }
                        .padding(
                            horizontal = LuxTokens.Spacing.S2_5_DP.dp,
                            vertical = LuxTokens.Spacing.S2_DP.dp
                        ),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(LuxTokens.Spacing.S2_DP.dp)
                ) {
                    if (item.icon != null) {
                        LuxIcon(
                            glyph = item.icon,
                            size = LuxTokens.Icons.COMPACT_DP.dp,
                            tint = textColor
                        )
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
                        LuxIcon(
                            glyph = LuxIconGlyph.CHECK,
                            size = LuxTokens.Icons.COMPACT_DP.dp,
                            tint = colors.textPrimary
                        )
                    }
                }
            }
        }
    }
}
