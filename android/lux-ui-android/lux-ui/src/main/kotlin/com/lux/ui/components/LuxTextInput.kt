// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/**
 * Calm Lux text input with 0.5.dp subtle idle border and gentle focus border lift.
 * Never shows harsh idle white ring or "Press Enter to send" boilerplate.
 */
@Composable
fun LuxTextInput(
    value: String,
    onValueChange: (String) -> Unit,
    placeholder: String,
    modifier: Modifier = Modifier,
    compact: Boolean = false,
    singleLine: Boolean = true,
    enabled: Boolean = true,
    leadingIcon: LuxIconGlyph? = null,
    showClearButton: Boolean = true,
    keyboardOptions: KeyboardOptions = KeyboardOptions.Default,
    keyboardActions: KeyboardActions = KeyboardActions.Default,
    visualTransformation: VisualTransformation = VisualTransformation.None
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    var focused by remember { mutableStateOf(false) }

    val minHeight = if (compact) LuxTokens.Heights.INPUT_COMPACT_DP.dp else LuxTokens.Heights.INPUT_MOBILE_DP.dp
    val shape = RoundedCornerShape(LuxTokens.Radii.SM_DP.dp)
    val borderColor = if (focused) colors.borderStrong else colors.border
    val borderWidth = if (focused) LuxTokens.Border.FOCUS_RING_DP.dp else LuxTheme.metrics.hairline
    val bgColor = if (colors.isDark) colors.bgCard else colors.bgCard

    Row(
        modifier = modifier
            .fillMaxWidth()
            .heightIn(min = minHeight)
            .clip(shape)
            .background(bgColor, shape)
            .border(width = borderWidth, color = borderColor, shape = shape)
            .padding(
                horizontal = LuxTokens.Spacing.S3_DP.dp,
                vertical = LuxTokens.Spacing.S1_5_DP.dp
            ),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(LuxTokens.Spacing.S2_DP.dp)
    ) {
        if (leadingIcon != null) {
            LuxIcon(
                glyph = leadingIcon,
                size = LuxTokens.Icons.COMPACT_DP.dp,
                tint = colors.textMuted
            )
        }

        Box(
            modifier = Modifier.weight(1f),
            contentAlignment = Alignment.CenterStart
        ) {
            if (value.isEmpty()) {
                BasicText(
                    text = placeholder,
                    maxLines = if (singleLine) 1 else 3,
                    style = typography.bodyCompact.copy(color = colors.textMuted)
                )
            }
            BasicTextField(
                value = value,
                onValueChange = onValueChange,
                enabled = enabled,
                singleLine = singleLine,
                textStyle = typography.bodyCompact.copy(color = colors.textPrimary),
                cursorBrush = SolidColor(colors.textPrimary),
                keyboardOptions = keyboardOptions,
                keyboardActions = keyboardActions,
                visualTransformation = visualTransformation,
                modifier = Modifier
                    .fillMaxWidth()
                    .onFocusChanged { focused = it.isFocused }
            )
        }

        if (showClearButton && value.isNotEmpty() && enabled) {
            Box(
                modifier = Modifier
                    .clip(RoundedCornerShape(LuxTokens.Radii.XS_DP.dp))
                    .clickable { onValueChange("") }
                    .padding(LuxTokens.Spacing.XXS_DP.dp)
            ) {
                LuxIcon(
                    glyph = LuxIconGlyph.CLOSE,
                    size = LuxTokens.Icons.MICRO_DP.dp,
                    tint = colors.textMuted,
                    contentDescription = "清除"
                )
            }
        }
    }
}
