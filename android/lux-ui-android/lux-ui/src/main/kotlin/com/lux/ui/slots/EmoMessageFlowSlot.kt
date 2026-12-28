// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.slots

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxIconButton
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxNumericText
import com.lux.ui.components.LuxStatusDot
import com.lux.ui.components.LuxStatusTone
import com.lux.ui.components.LuxTextInput
import com.lux.ui.shell.LuxShellMath
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

@Immutable
data class EmoChannelSummary(
    val id: String,
    val name: String,
    val lastSnippet: String,
    val unreadCount: Int = 0
)

@Immutable
data class EmoMessageItem(
    val id: String,
    val sender: String,
    val timestamp: String,
    val body: String,
    val fromSelf: Boolean = false
)

/**
 * Exclusive Business Slot 7/8 (emo): Adaptive 3-pane (Tablet/Foldable) / single-stack (Phone)
 * message stream with IME-aware composer bar and zero "Enter to send" boilerplate.
 */
@Composable
fun EmoMessageFlowSlot(
    channels: List<EmoChannelSummary>,
    selectedChannelId: String,
    messages: List<EmoMessageItem>,
    draftText: String,
    contextSummary: String,
    onSelectChannel: (String) -> Unit,
    onDraftChange: (String) -> Unit,
    onSendMessage: () -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val shape = RoundedCornerShape(LuxTokens.Radii.MD_DP.dp)

    BoxWithConstraints(
        modifier = modifier
            .fillMaxWidth()
            .clip(shape)
            .background(colors.bgCard, shape)
            .border(LuxTheme.metrics.hairline, colors.border, shape)
    ) {
        val threePane = LuxShellMath.supportsThreePane(maxWidth.value)

        Row(modifier = Modifier.fillMaxWidth()) {
            // Pane 1: Channel list (visible inline on tablet/foldable >= 840.dp)
            if (threePane) {
                Column(
                    modifier = Modifier
                        .width(LuxTokens.Sidebar.SETTINGS_DEFAULT_DP.dp)
                        .padding(LuxTheme.metrics.s2),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)
                ) {
                    channels.forEach { ch ->
                        val selected = ch.id == selectedChannelId
                        val itemShape = RoundedCornerShape(LuxTokens.Radii.CONTROL_DP.dp)
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clip(itemShape)
                                .background(
                                    if (selected) colors.navActive else colors.bgCard,
                                    itemShape
                                )
                                .clickable { onSelectChannel(ch.id) }
                                .padding(LuxTheme.metrics.s2),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Column(modifier = Modifier.weight(1f)) {
                                BasicText(
                                    text = ch.name,
                                    style = typography.bodyCompact.copy(color = colors.textPrimary)
                                )
                                BasicText(
                                    text = ch.lastSnippet,
                                    maxLines = 1,
                                    style = typography.micro.copy(color = colors.textMuted)
                                )
                            }
                            if (ch.unreadCount > 0) {
                                LuxBadge(text = ch.unreadCount.toString())
                            }
                        }
                    }
                }
                LuxDivider(vertical = true, modifier = Modifier.heightIn(min = LuxTokens.Heights.SCANNER_MIN_DP.dp))
            }

            // Pane 2: Active message stream + IME-aware composer
            Column(
                modifier = Modifier
                    .weight(1f)
                    .padding(LuxTheme.metrics.s3),
                verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
            ) {
                // Single-stack channel chips on phone/compact widths
                if (!threePane && channels.isNotEmpty()) {
                    Row(horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)) {
                        channels.take(3).forEach { ch ->
                            val selected = ch.id == selectedChannelId
                            LuxButton(
                                text = ch.name,
                                size = LuxButtonSize.XS,
                                variant = if (selected) LuxButtonVariant.PRIMARY else LuxButtonVariant.SECONDARY,
                                onClick = { onSelectChannel(ch.id) }
                            )
                        }
                    }
                }

                Column(
                    modifier = Modifier.fillMaxWidth(),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                ) {
                    messages.forEach { msg ->
                        val bubbleShape = RoundedCornerShape(LuxTokens.Radii.SM_DP.dp)
                        val align = if (msg.fromSelf) Alignment.End else Alignment.Start
                        Column(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalAlignment = align
                        ) {
                            Column(
                                modifier = Modifier
                                    .clip(bubbleShape)
                                    .background(
                                        if (msg.fromSelf) colors.navActive else colors.bgCard2,
                                        bubbleShape
                                    )
                                    .padding(
                                        horizontal = LuxTheme.metrics.s3,
                                        vertical = LuxTheme.metrics.s2
                                    ),
                                verticalArrangement = Arrangement.spacedBy(LuxTokens.Spacing.XXS_DP.dp)
                            ) {
                                Row(
                                    horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2),
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    BasicText(
                                        text = msg.sender,
                                        style = typography.micro.copy(color = colors.textSecondary)
                                    )
                                    LuxNumericText(
                                        text = msg.timestamp,
                                        style = typography.micro.copy(color = colors.textMuted)
                                    )
                                }
                                BasicText(
                                    text = msg.body,
                                    style = typography.bodyCompact.copy(color = colors.textPrimary)
                                )
                            }
                        }
                    }
                }

                LuxDivider()

                // Composer bar (zero "Press Enter to send" boilerplate, IME padding aware)
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .imePadding(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                ) {
                    LuxTextInput(
                        value = draftText,
                        onValueChange = onDraftChange,
                        placeholder = "输入消息…",
                        compact = true,
                        modifier = Modifier.weight(1f)
                    )
                    LuxIconButton(
                        glyph = LuxIconGlyph.SEND,
                        contentDescription = "发送",
                        enabled = draftText.isNotBlank(),
                        onClick = onSendMessage
                    )
                }
            }

            // Pane 3: Relationship / thread context (visible on >= 840.dp)
            if (threePane) {
                LuxDivider(vertical = true, modifier = Modifier.heightIn(min = LuxTokens.Heights.SCANNER_MIN_DP.dp))
                Column(
                    modifier = Modifier
                        .width(LuxTokens.Sidebar.EXPANDED_DEFAULT_DP.dp)
                        .padding(LuxTheme.metrics.s3),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)
                    ) {
                        LuxStatusDot(tone = LuxStatusTone.SUCCESS)
                        BasicText(
                            text = "上下文摘要",
                            style = typography.captionMedium.copy(color = colors.textPrimary)
                        )
                    }
                    BasicText(
                        text = contextSummary,
                        style = typography.caption.copy(color = colors.textSecondary)
                    )
                }
            }
        }
    }
}
