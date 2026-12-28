// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectVerticalDragGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens
import kotlin.math.roundToInt

/**
 * 100% opaque native BottomSheet (#222224 Dark / #FFFFFF Light, 20.dp top corners).
 * Renders inside a full-bleed Dialog so mobile TabBar is automatically obscured.
 */
@Composable
fun LuxBottomSheet(
    visible: Boolean,
    title: String,
    onDismiss: () -> Unit,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
    content: @Composable ColumnScope.() -> Unit
) {
    if (!visible) return
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val sheetShape = RoundedCornerShape(
        topStart = LuxTokens.Radii.SHEET_DP.dp,
        topEnd = LuxTokens.Radii.SHEET_DP.dp
    )
    var dragOffsetPx by remember { mutableFloatStateOf(0f) }

    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(
            usePlatformDefaultWidth = false,
            decorFitsSystemWindows = false
        )
    ) {
        val scrimSource = remember { MutableInteractionSource() }
        val sheetSource = remember { MutableInteractionSource() }
        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(colors.scrim)
                .clickable(interactionSource = scrimSource, indication = null, onClick = onDismiss),
            contentAlignment = Alignment.BottomCenter
        ) {
            Column(
                modifier = modifier
                    .fillMaxWidth()
                    .offset { IntOffset(0, dragOffsetPx.roundToInt().coerceAtLeast(0)) }
                    .clip(sheetShape)
                    .background(colors.bgElevated, sheetShape)
                    .border(LuxTheme.metrics.hairline, colors.borderStrong, sheetShape)
                    .clickable(interactionSource = sheetSource, indication = null) {}
                    .pointerInput(Unit) {
                        detectVerticalDragGestures(
                            onDragEnd = {
                                if (dragOffsetPx > 140f) {
                                    onDismiss()
                                }
                                dragOffsetPx = 0f
                            },
                            onDragCancel = { dragOffsetPx = 0f },
                            onVerticalDrag = { _, dragAmount ->
                                dragOffsetPx = (dragOffsetPx + dragAmount).coerceAtLeast(0f)
                            }
                        )
                    }
                    .navigationBarsPadding()
                    .padding(horizontal = LuxTheme.metrics.s4, vertical = LuxTheme.metrics.s3),
                verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)
            ) {
                Box(
                    modifier = Modifier.fillMaxWidth(),
                    contentAlignment = Alignment.Center
                ) {
                    Box(
                        modifier = Modifier
                            .size(
                                width = LuxTokens.Heights.SHEET_HANDLE_W_DP.dp,
                                height = LuxTokens.Heights.SHEET_HANDLE_H_DP.dp
                            )
                            .clip(CircleShape)
                            .background(colors.borderStrong)
                    )
                }

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        BasicText(
                            text = title,
                            style = typography.sectionTitle.copy(color = colors.textPrimary)
                        )
                        if (!subtitle.isNullOrEmpty()) {
                            BasicText(
                                text = subtitle,
                                style = typography.caption.copy(color = colors.textSecondary)
                            )
                        }
                    }
                    LuxIconButton(
                        glyph = LuxIconGlyph.CLOSE,
                        contentDescription = "关闭",
                        outlined = false,
                        onClick = onDismiss
                    )
                }

                Column(
                    modifier = Modifier.fillMaxWidth(),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2),
                    content = content
                )
            }
        }
    }
}
