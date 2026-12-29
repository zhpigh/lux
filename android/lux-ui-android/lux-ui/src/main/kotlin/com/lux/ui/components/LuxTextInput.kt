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
import androidx.compose.ui.unit.sp
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxFormFactors
import dev.luxui.tokens.LuxMetrics as GenMetrics

/**
 * Calm Lux text input with 0.5.dp subtle idle border and gentle focus border lift.
 * Uses 16.sp minimum font size on non-compact Phone fields per SSOT form-factor law.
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
    val isPhone = LuxTheme.device.isPhone
    var focused by remember { mutableStateOf(false) }

    val minHeight = if (compact) LuxAndroidSpec.INPUT_COMPACT_DP.dp else LuxAndroidSpec.INPUT_MOBILE_DP.dp
    val shape = RoundedCornerShape(GenMetrics.radiusSm.dp)
    val borderColor = if (focused) colors.borderStrong else colors.border
    val borderWidth = if (focused) LuxAndroidSpec.FOCUS_RING_DP.dp else LuxTheme.metrics.hairline
    val baseStyle = if (!compact && isPhone) {
        typography.body.copy(fontSize = LuxFormFactors.Phone.minInputFontSize.sp)
    } else {
        typography.bodyCompact
    }

    Row(
        modifier = modifier
            .fillMaxWidth()
            .heightIn(min = minHeight)
            .clip(shape)
            .background(colors.bgInput, shape)
            .border(width = borderWidth, color = borderColor, shape = shape)
            .padding(
                horizontal = GenMetrics.space3.dp,
                vertical = (GenMetrics.space1 + 2f).dp
            ),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(GenMetrics.space2.dp)
    ) {
        if (leadingIcon != null) {
            LuxIcon(
                glyph = leadingIcon,
                size = (GenMetrics.toolbarIconSize - 2f).dp,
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
                    style = baseStyle.copy(color = colors.textMuted)
                )
            }
            BasicTextField(
                value = value,
                onValueChange = onValueChange,
                enabled = enabled,
                singleLine = singleLine,
                textStyle = baseStyle.copy(color = colors.textPrimary),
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
                    .clip(RoundedCornerShape(GenMetrics.radiusXs.dp))
                    .clickable { onValueChange("") }
                    .padding(2.dp)
            ) {
                LuxIcon(
                    glyph = LuxIconGlyph.CLOSE,
                    size = 12.dp,
                    tint = colors.textMuted,
                    contentDescription = luxString("close")
                )
            }
        }
    }
}
