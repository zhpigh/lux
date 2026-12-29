// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxFormFactors
import dev.luxui.tokens.LuxMetrics as GenMetrics
import kotlinx.coroutines.delay

/**
 * 100% opaque elevated Modal (#222224 Dark / #FFFFFF Light, 16.dp radius, 0.5.dp border).
 * Supports Tablet 540.dp centered Form Sheet mode via [formSheet] = true.
 */
@Composable
fun LuxModal(
    visible: Boolean,
    title: String,
    onDismiss: () -> Unit,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
    badgeText: String? = null,
    formSheet: Boolean = false,
    footer: @Composable () -> Unit,
    content: @Composable ColumnScope.() -> Unit
) {
    if (!visible) return
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val motion = LuxTheme.motion
    var entered by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) { entered = true }

    val scale by animateFloatAsState(
        targetValue = if (entered) 1f else 0.97f,
        animationSpec = motion.normalTween(),
        label = "luxModalScale"
    )
    val shape = RoundedCornerShape(GenMetrics.radiusLg.dp)
    val maxWidthDp = if (formSheet) LuxFormFactors.Tablet.formSheetWidth else GenMetrics.modalWidth

    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false)
    ) {
        val backdropSource = remember { MutableInteractionSource() }
        val cardSource = remember { MutableInteractionSource() }
        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(colors.scrim)
                .clickable(interactionSource = backdropSource, indication = null, onClick = onDismiss)
                .padding(LuxTheme.metrics.s4),
            contentAlignment = Alignment.Center
        ) {
            Column(
                modifier = modifier
                    .widthIn(max = maxWidthDp.dp)
                    .fillMaxWidth()
                    .scale(scale)
                    .shadow(
                        elevation = LuxAndroidSpec.OVERLAY_ELEVATION_DP.dp,
                        shape = shape,
                        ambientColor = colors.shadowSubtle,
                        spotColor = colors.shadowSubtle
                    )
                    .clip(shape)
                    .background(colors.bgElevated, shape)
                    .border(LuxTheme.metrics.hairline, colors.borderStrong, shape)
                    .clickable(interactionSource = cardSource, indication = null) {}
                    .padding(LuxTheme.metrics.s5),
                verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s4)
            ) {
                Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        BasicText(
                            text = title,
                            style = typography.sectionTitle.copy(color = colors.textPrimary),
                            modifier = Modifier.weight(1f)
                        )
                        if (!badgeText.isNullOrEmpty()) {
                            LuxBadge(text = badgeText, tone = LuxBadgeTone.NEUTRAL)
                        }
                    }
                    if (!subtitle.isNullOrEmpty()) {
                        BasicText(
                            text = subtitle,
                            style = typography.caption.copy(color = colors.textSecondary)
                        )
                    }
                }

                Column(
                    modifier = Modifier.fillMaxWidth(),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2),
                    content = content
                )

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2, Alignment.End),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    footer()
                }
            }
        }
    }
}

/**
 * Adaptive modal conforming to 4D LuxDeviceEnv:
 * - Phone (<600dp): centered Alert ONLY when [isHighRiskAlert] == true; forms auto-present as [LuxBottomSheet].
 * - Tablet (>=600dp): centered 540.dp Form Sheet [LuxModal].
 */
@Composable
fun LuxAdaptiveModal(
    visible: Boolean,
    title: String,
    onDismiss: () -> Unit,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
    badgeText: String? = null,
    isHighRiskAlert: Boolean = false,
    footer: @Composable () -> Unit,
    content: @Composable ColumnScope.() -> Unit
) {
    if (!visible) return
    val isPhone = LuxTheme.device.isPhone
    if (isPhone && !isHighRiskAlert) {
        LuxBottomSheet(
            visible = true,
            title = title,
            subtitle = subtitle,
            onDismiss = onDismiss,
            modifier = modifier
        ) {
            content()
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = LuxTheme.metrics.s2),
                horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2, Alignment.End),
                verticalAlignment = Alignment.CenterVertically
            ) {
                footer()
            }
        }
    } else {
        LuxModal(
            visible = true,
            title = title,
            subtitle = subtitle,
            badgeText = badgeText,
            formSheet = !isPhone,
            onDismiss = onDismiss,
            modifier = modifier,
            footer = footer,
            content = content
        )
    }
}

/**
 * Merged confirmation modal supporting standard R2 and guarded R3 destructive actions
 * (3-second anti-misclick cooldown, localized labels).
 */
@Composable
fun LuxConfirmModal(
    visible: Boolean,
    title: String,
    description: String,
    confirmLabel: String,
    cancelLabel: String = luxString("cancel"),
    destructive: Boolean = false,
    cooldownSeconds: Int = if (destructive) LuxAndroidSpec.R3_COOLDOWN_SEC else 0,
    onDismiss: () -> Unit,
    onConfirm: () -> Unit
) {
    var remaining by remember(visible, cooldownSeconds) { mutableIntStateOf(cooldownSeconds) }
    LaunchedEffect(visible, cooldownSeconds) {
        remaining = cooldownSeconds
        while (visible && remaining > 0) {
            delay(1000L)
            remaining -= 1
        }
    }

    val activeConfirmText = if (remaining > 0) "$confirmLabel ($remaining)" else confirmLabel

    LuxModal(
        visible = visible,
        title = title,
        subtitle = description,
        badgeText = if (destructive) luxString("opLogHighRisk") else null,
        onDismiss = onDismiss,
        footer = {
            LuxButton(
                text = cancelLabel,
                size = LuxButtonSize.MD,
                variant = LuxButtonVariant.SECONDARY,
                onClick = onDismiss
            )
            LuxButton(
                text = activeConfirmText,
                size = LuxButtonSize.MD,
                variant = if (destructive) LuxButtonVariant.DANGER else LuxButtonVariant.PRIMARY,
                enabled = remaining == 0,
                onClick = {
                    onConfirm()
                    onDismiss()
                }
            )
        }
    ) {}
}
