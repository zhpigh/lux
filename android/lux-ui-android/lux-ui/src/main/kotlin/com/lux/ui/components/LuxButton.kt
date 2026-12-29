// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxTheme
import dev.luxui.tokens.LuxMetrics as GenMetrics

enum class LuxButtonSize { XS, SM, MD }

enum class LuxButtonVariant {
    PRIMARY,
    SECONDARY,
    GHOST,
    DANGER,
    DANGER_SOFT
}

/**
 * Monochrome-first Lux button strictly adhering to 24 / 28 / 32.dp height tiers.
 * Single primary CTA per screen; zero Material shadows or purple tint.
 */
@Composable
fun LuxButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    size: LuxButtonSize = LuxButtonSize.MD,
    variant: LuxButtonVariant = LuxButtonVariant.SECONDARY,
    leadingIcon: LuxIconGlyph? = null,
    enabled: Boolean = true,
    loading: Boolean = false
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val hairline = LuxTheme.metrics.hairline

    val heightDp: Dp = when (size) {
        LuxButtonSize.XS -> GenMetrics.buttonXsHeight.dp
        LuxButtonSize.SM -> GenMetrics.buttonSmHeight.dp
        LuxButtonSize.MD -> GenMetrics.buttonMdHeight.dp
    }
    val radiusDp: Dp = when (size) {
        LuxButtonSize.XS -> GenMetrics.buttonXsRadius.dp
        LuxButtonSize.SM -> GenMetrics.buttonSmRadius.dp
        LuxButtonSize.MD -> GenMetrics.buttonMdRadius.dp
    }
    val horizontalPad: Dp = when (size) {
        LuxButtonSize.XS -> GenMetrics.buttonXsPaddingX.dp
        LuxButtonSize.SM -> GenMetrics.buttonSmPaddingX.dp
        LuxButtonSize.MD -> GenMetrics.buttonMdPaddingX.dp
    }
    val textStyle = when (size) {
        LuxButtonSize.XS -> typography.buttonXs
        LuxButtonSize.SM -> typography.captionMedium
        LuxButtonSize.MD -> typography.buttonMd
    }

    val bgColor: Color = when (variant) {
        LuxButtonVariant.PRIMARY -> colors.pillActive
        LuxButtonVariant.SECONDARY -> if (colors.isDark) colors.bgCard2 else colors.bgCard
        LuxButtonVariant.GHOST -> colors.transparent
        LuxButtonVariant.DANGER -> colors.statusDanger
        LuxButtonVariant.DANGER_SOFT -> colors.statusDangerSoft
    }
    val fgColor: Color = when (variant) {
        LuxButtonVariant.PRIMARY -> colors.pillActiveText
        LuxButtonVariant.SECONDARY -> colors.textPrimary
        LuxButtonVariant.GHOST -> colors.textSecondary
        LuxButtonVariant.DANGER -> colors.dangerOnSolid
        LuxButtonVariant.DANGER_SOFT -> colors.statusDanger
    }
    val borderColor: Color? = when (variant) {
        LuxButtonVariant.SECONDARY -> colors.border
        else -> null
    }

    val shape = RoundedCornerShape(radiusDp)
    val borderMod = if (borderColor != null) {
        Modifier.border(width = hairline, color = borderColor, shape = shape)
    } else {
        Modifier
    }

    Box(
        modifier = modifier
            .height(heightDp)
            .alpha(if (enabled) 1f else 0.45f)
            .clip(shape)
            .background(bgColor, shape)
            .then(borderMod)
            .semantics { role = Role.Button }
            .clickable(enabled = enabled && !loading, onClick = onClick)
            .padding(horizontal = horizontalPad),
        contentAlignment = Alignment.Center
    ) {
        Row(
            modifier = Modifier.alpha(if (loading) 0f else 1f),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy((GenMetrics.space1 + 2f).dp)
        ) {
            if (leadingIcon != null) {
                LuxIcon(
                    glyph = leadingIcon,
                    size = (GenMetrics.toolbarIconSize - 2f).dp,
                    tint = fgColor
                )
            }
            BasicText(
                text = text,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                style = textStyle.copy(color = fgColor)
            )
        }
        if (loading) {
            LuxStatusDot(
                tone = LuxStatusTone.NEUTRAL,
                pulsing = true,
                overrideColor = fgColor
            )
        }
    }
}

/**
 * Toolbar-aligned 28x28.dp icon button (0.dp height delta next to 28.dp LuxSegmentedControl).
 */
@Composable
fun LuxIconButton(
    glyph: LuxIconGlyph,
    contentDescription: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    size: Dp = GenMetrics.buttonSmHeight.dp,
    iconSize: Dp = (GenMetrics.toolbarIconSize - 2f).dp,
    outlined: Boolean = true,
    enabled: Boolean = true
) {
    val colors = LuxTheme.colors
    val shape = RoundedCornerShape(GenMetrics.buttonSmRadius.dp)
    val bg = if (outlined) (if (colors.isDark) colors.bgCard2 else colors.bgCard) else colors.transparent
    val borderMod = if (outlined) {
        Modifier.border(LuxTheme.metrics.hairline, colors.border, shape)
    } else {
        Modifier
    }

    Box(
        modifier = modifier
            .size(size)
            .alpha(if (enabled) 1f else 0.45f)
            .clip(shape)
            .background(bg, shape)
            .then(borderMod)
            .semantics { role = Role.Button }
            .clickable(enabled = enabled, onClick = onClick),
        contentAlignment = Alignment.Center
    ) {
        LuxIcon(
            glyph = glyph,
            size = iconSize,
            tint = colors.textPrimary,
            contentDescription = contentDescription
        )
    }
}
