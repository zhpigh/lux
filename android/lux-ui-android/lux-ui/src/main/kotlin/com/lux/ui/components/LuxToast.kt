// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxMetrics as GenMetrics
import kotlinx.coroutines.delay

/**
 * 100% opaque single-line Toast & 5-second Undo Toast with 2.dp monochrome countdown bar.
 */
@Composable
fun LuxToast(
    message: String,
    visible: Boolean,
    onDismiss: () -> Unit,
    modifier: Modifier = Modifier,
    actionLabel: String? = null,
    onAction: (() -> Unit)? = null,
    tone: LuxStatusTone = LuxStatusTone.NEUTRAL,
    autoDismissMs: Long = LuxAndroidSpec.UNDO_TOAST_MS
) {
    if (!visible) return
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val shape = RoundedCornerShape((GenMetrics.radiusSm + 2f).dp)
    var progress by remember(visible, message) { mutableFloatStateOf(1f) }

    LaunchedEffect(visible, message, autoDismissMs) {
        if (autoDismissMs <= 0L) return@LaunchedEffect
        val steps = 50
        val stepDelay = (autoDismissMs / steps).coerceAtLeast(16L)
        for (i in steps downTo 0) {
            progress = i / steps.toFloat()
            if (i > 0) delay(stepDelay)
        }
        onDismiss()
    }

    Column(
        modifier = modifier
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
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = LuxAndroidSpec.TOAST_DP.dp)
                .padding(horizontal = LuxTheme.metrics.s3, vertical = LuxTheme.metrics.s2),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
        ) {
            if (tone != LuxStatusTone.NEUTRAL) {
                LuxStatusDot(tone = tone)
            }
            BasicText(
                text = message,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                style = typography.bodyCompact.copy(color = colors.textPrimary),
                modifier = Modifier.weight(1f)
            )
            if (!actionLabel.isNullOrEmpty() && onAction != null) {
                LuxButton(
                    text = actionLabel,
                    size = LuxButtonSize.XS,
                    variant = LuxButtonVariant.SECONDARY,
                    onClick = {
                        onAction()
                        onDismiss()
                    }
                )
            }
            LuxIconButton(
                glyph = LuxIconGlyph.CLOSE,
                contentDescription = luxString("close"),
                size = GenMetrics.buttonXsHeight.dp,
                iconSize = 12.dp,
                outlined = false,
                onClick = onDismiss
            )
        }
        if (autoDismissMs > 0L) {
            LuxProgressBar(
                progress = progress,
                height = GenMetrics.progressBarHeight.dp,
                fillColor = colors.textMuted,
                trackColor = colors.bgTrack
            )
        }
    }
}

/**
 * 15-second Dead-Man's Switch auto-rollback banner for high-impact changes.
 */
@Composable
fun LuxDeadManRollbackBanner(
    visible: Boolean,
    initialSeconds: Int = LuxAndroidSpec.DEADMAN_ROLLBACK_SEC,
    onKeep: () -> Unit,
    onRevert: () -> Unit,
    modifier: Modifier = Modifier
) {
    if (!visible) return
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val shape = RoundedCornerShape(GenMetrics.radiusMd.dp)
    var remainingSec by remember(visible, initialSeconds) { mutableIntStateOf(initialSeconds) }

    LaunchedEffect(visible, initialSeconds) {
        remainingSec = initialSeconds
        while (visible && remainingSec > 0) {
            delay(1000L)
            remainingSec -= 1
        }
        if (visible && remainingSec == 0) {
            onRevert()
        }
    }

    Row(
        modifier = modifier
            .fillMaxWidth()
            .clip(shape)
            .background(colors.bgElevated, shape)
            .border(LuxTheme.metrics.hairline, colors.statusWarning, shape)
            .padding(horizontal = LuxTheme.metrics.s4, vertical = LuxTheme.metrics.s3),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)
    ) {
        LuxStatusDot(
            tone = LuxStatusTone.WARNING,
            size = GenMetrics.orbBadgeSize.dp,
            pulsing = true
        )
        Column(modifier = Modifier.weight(1f)) {
            BasicText(
                text = luxString("confirm"),
                style = typography.bodyMedium.copy(color = colors.textPrimary)
            )
            LuxNumericText(
                text = "${luxString("undo")} (${remainingSec}s)",
                style = typography.numericCaption.copy(color = colors.textSecondary)
            )
        }
        LuxButton(
            text = luxString("undo"),
            size = LuxButtonSize.SM,
            variant = LuxButtonVariant.SECONDARY,
            onClick = onRevert
        )
        LuxButton(
            text = luxString("confirm"),
            size = LuxButtonSize.SM,
            variant = LuxButtonVariant.PRIMARY,
            onClick = onKeep
        )
    }
}
