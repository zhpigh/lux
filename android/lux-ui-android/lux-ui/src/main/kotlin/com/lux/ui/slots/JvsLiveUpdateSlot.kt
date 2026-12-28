// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.slots

import android.app.Notification
import android.content.Context
import android.os.Build
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.dp
import androidx.core.app.NotificationCompat
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxBadgeTone
import com.lux.ui.components.LuxBrandMotion
import com.lux.ui.components.LuxBrandProduct
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxNumericText
import com.lux.ui.components.LuxProgressBar
import com.lux.ui.components.LuxStatusDot
import com.lux.ui.components.LuxStatusTone
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/**
 * Native Android Live Updates notification builder (Android 16 Progress-centric / NotificationCompat).
 */
object JvsAndroidLiveUpdateBridge {
    fun buildNotification(
        context: Context,
        channelId: String,
        state: JvsLiveUpdateState
    ): Notification {
        val builder = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(android.R.drawable.ic_media_play)
            .setContentTitle(
                if (state.mode == JvsLiveUpdateMode.NEEDS_APPROVAL) "等你点头 · 确认执行" else "jvs 正在控机"
            )
            .setContentText(
                if (state.mode == JvsLiveUpdateMode.NEEDS_APPROVAL) state.approvalSummary
                else "${state.targetApp} · ${state.humanAction}"
            )
            .setOngoing(state.mode == JvsLiveUpdateMode.CONTROLLING || state.mode == JvsLiveUpdateMode.NEEDS_APPROVAL)
            .setOnlyAlertOnce(true)
            .setProgress(state.totalSteps.coerceAtLeast(1), state.currentStep.coerceAtLeast(0), false)
            .setCategory(NotificationCompat.CATEGORY_PROGRESS)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)

        if (Build.VERSION.SDK_INT >= 36) {
            builder.extras.putBoolean("android.requestPromotedOngoing", true)
        }
        return builder.build()
    }
}

/**
 * Exclusive Business Slot 2/8 (jvs): Android Live Updates OLED control capsule & corner mini-bar.
 * Strictly pure OLED black #000000, zero fake border, 38.dp dual action capsules, 0ms human handoff.
 */
@Composable
fun JvsLiveUpdateCapsuleSlot(
    state: JvsLiveUpdateState,
    onToggleExpand: () -> Unit,
    onPauseResume: () -> Unit,
    onTakeover: () -> Unit,
    onReject: () -> Unit,
    onApprove: () -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val isApproval = state.mode == JvsLiveUpdateMode.NEEDS_APPROVAL

    if (!state.expanded) {
        // Compact edge floating bar / capsule (18.dp concentric corners)
        val compactShape = RoundedCornerShape(LuxTokens.Radii.ISLAND_COMPACT_DP.dp)
        Row(
            modifier = modifier
                .clip(compactShape)
                .background(colors.oledBlack, compactShape)
                .clickable(onClick = onToggleExpand)
                .padding(horizontal = LuxTheme.metrics.s3, vertical = LuxTheme.metrics.s2),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
        ) {
            LuxBrandMotion(
                product = LuxBrandProduct.JVS,
                size = LuxTokens.Icons.SETTINGS_DP.dp,
                tint = colors.islandTextPrimary,
                clickable = false
            )
            LuxStatusDot(
                tone = if (isApproval) LuxStatusTone.WARNING else LuxStatusTone.SUCCESS,
                pulsing = true
            )
            BasicText(
                text = if (isApproval) "待确认" else state.targetApp,
                style = typography.captionMedium.copy(color = colors.islandTextPrimary)
            )
            LuxNumericText(
                text = "${state.currentStep}/${state.totalSteps}",
                style = typography.numericCaption.copy(color = colors.islandTextSecondary)
            )
        }
        return
    }

    // Expanded Live Updates control card (pure OLED #000000, 20.dp/concentric inner capsules)
    val expandedShape = RoundedCornerShape(LuxTokens.Radii.SHEET_DP.dp)
    Column(
        modifier = modifier
            .fillMaxWidth()
            .clip(expandedShape)
            .background(colors.oledBlack, expandedShape)
            .padding(LuxTheme.metrics.s4),
        verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth().clickable(onClick = onToggleExpand),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
            ) {
                Box(
                    modifier = Modifier
                        .size(LuxTokens.Heights.BUTTON_SM_DP.dp)
                        .clip(CircleShape)
                        .background(colors.bgCard2),
                    contentAlignment = Alignment.Center
                ) {
                    LuxBrandMotion(
                        product = LuxBrandProduct.JVS,
                        size = LuxTokens.Icons.NAV_DP.dp,
                        tint = colors.islandTextPrimary,
                        clickable = false
                    )
                }
                LuxStatusDot(
                    tone = when (state.mode) {
                        JvsLiveUpdateMode.NEEDS_APPROVAL -> LuxStatusTone.WARNING
                        JvsLiveUpdateMode.CONTROLLING -> LuxStatusTone.SUCCESS
                        JvsLiveUpdateMode.PAUSED -> LuxStatusTone.INFO
                        else -> LuxStatusTone.NEUTRAL
                    },
                    pulsing = state.mode == JvsLiveUpdateMode.CONTROLLING || isApproval
                )
                BasicText(
                    text = if (isApproval) "等你点头 · 确认发送" else "jvs 正在控机",
                    style = typography.bodyMedium.copy(color = colors.islandTextPrimary)
                )
            }
            if (isApproval) {
                LuxBadge(text = "高敏操作", tone = LuxBadgeTone.WARNING_SOFT)
            } else {
                LuxNumericText(
                    text = "第 ${state.currentStep}/${state.totalSteps} 步 · ${state.elapsedLabel}",
                    style = typography.numericCaption.copy(color = colors.islandTextSecondary)
                )
            }
        }

        if (isApproval) {
            BasicText(
                text = state.approvalSummary,
                style = typography.bodyCompact.copy(color = colors.islandTextPrimary)
            )
        } else {
            Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)) {
                BasicText(
                    text = "${state.targetApp} · ${state.humanAction}",
                    style = typography.bodyCompact.copy(color = colors.islandTextSecondary)
                )
                LuxProgressBar(
                    progress = state.progressFraction,
                    height = LuxTokens.Heights.PROGRESS_THIN_DP.dp,
                    fillColor = colors.statusSuccess,
                    trackColor = colors.bgCard2
                )
            }
        }

        // Bottom 38.dp dual pill actions
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
        ) {
            if (isApproval) {
                LuxButton(
                    text = "拒绝",
                    size = LuxButtonSize.MD,
                    variant = LuxButtonVariant.SECONDARY,
                    onClick = onReject,
                    modifier = Modifier.weight(1f).height(LuxTokens.Heights.ISLAND_CAPSULE_DP.dp)
                )
                LuxButton(
                    text = "确认执行",
                    size = LuxButtonSize.MD,
                    variant = LuxButtonVariant.PRIMARY,
                    onClick = onApprove,
                    modifier = Modifier.weight(1f).height(LuxTokens.Heights.ISLAND_CAPSULE_DP.dp)
                )
            } else {
                LuxButton(
                    text = if (state.mode == JvsLiveUpdateMode.PAUSED) "继续" else "暂停",
                    size = LuxButtonSize.MD,
                    variant = LuxButtonVariant.SECONDARY,
                    onClick = onPauseResume,
                    modifier = Modifier.weight(1f).height(LuxTokens.Heights.ISLAND_CAPSULE_DP.dp)
                )
                LuxButton(
                    text = "立即接管",
                    size = LuxButtonSize.MD,
                    variant = LuxButtonVariant.DANGER_SOFT,
                    onClick = onTakeover,
                    modifier = Modifier.weight(1f).height(LuxTokens.Heights.ISLAND_CAPSULE_DP.dp)
                )
            }
        }
    }
}

/**
 * 6-state edge floating orb (48.dp diameter, 24.dp BaiZe mark, 0% CPU when IDLE).
 */
@Composable
fun JvsFloatingOrb(
    state: JvsOrbState,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val reducedMotion = LuxTheme.motion.reducedMotion

    val sweepAngle = if (state == JvsOrbState.WORKING && !reducedMotion) {
        val inf = rememberInfiniteTransition(label = "jvsOrbSpin")
        val deg by inf.animateFloat(
            initialValue = 0f,
            targetValue = 360f,
            animationSpec = infiniteRepeatable(
                animation = tween(LuxTokens.Motion.ORB_WORKING_MS, easing = LinearEasing),
                repeatMode = RepeatMode.Restart
            ),
            label = "jvsOrbDeg"
        )
        deg
    } else {
        0f
    }

    Box(
        modifier = modifier
            .size(LuxTokens.Heights.ORB_DIAMETER_DP.dp)
            .clip(CircleShape)
            .background(colors.orbBg, CircleShape)
            .border(LuxTheme.metrics.hairline, colors.orbBorder, CircleShape)
            .clickable(onClick = onClick),
        contentAlignment = Alignment.Center
    ) {
        if (state == JvsOrbState.WORKING || state == JvsOrbState.LISTENING || state == JvsOrbState.REPLYING) {
            val ringColor = when (state) {
                JvsOrbState.LISTENING -> colors.statusInfo
                JvsOrbState.REPLYING -> colors.statusSuccess
                else -> colors.textSecondary
            }
            Canvas(modifier = Modifier.matchParentSize()) {
                val sw = LuxTokens.Border.ORB_RING_DP.dp.toPx()
                drawArc(
                    color = ringColor,
                    startAngle = sweepAngle,
                    sweepAngle = if (state == JvsOrbState.WORKING) 220f else 360f,
                    useCenter = false,
                    style = Stroke(width = sw, cap = StrokeCap.Round)
                )
            }
        }

        LuxBrandMotion(
            product = LuxBrandProduct.JVS,
            size = LuxTokens.Icons.ORB_MARK_DP.dp,
            triggerKey = if (state == JvsOrbState.WAKE) 1 else 0,
            clickable = false
        )

        if (state == JvsOrbState.NEEDS_APPROVAL) {
            LuxStatusDot(
                tone = LuxStatusTone.WARNING,
                size = LuxTokens.Spacing.STATUS_DOT_ORB_DP.dp,
                pulsing = true,
                ringColor = colors.bgCanvas,
                modifier = Modifier.align(Alignment.TopEnd).padding(LuxTokens.Spacing.XXS_DP.dp)
            )
        }
    }
}
