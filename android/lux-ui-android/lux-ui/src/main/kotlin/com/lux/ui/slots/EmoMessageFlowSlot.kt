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
import com.lux.ui.components.LuxAvatar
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
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxMetrics as GenMetrics

@Immutable
data class EmoChannelSummary(
    val id: String,
    val name: String,
    val lastSnippet: String,
    val unreadCount: Int = 0,
    val channelIconKey: String? = "thirdParty.telegram"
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
 * Exclusive Business Slot 7/8 (emo): Adaptive 3-pane (Tablet) / single-stack (Phone)
 * message stream with LuxAvatar channel badges & IME-aware composer bar.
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
    val shape = RoundedCornerShape(GenMetrics.radiusMd.dp)

    BoxWithConstraints(
        modifier = modifier
            .fillMaxWidth()
            .clip(shape)
            .background(colors.bgCard, shape)
            .border(LuxTheme.metrics.hairline, colors.border, shape)
    ) {
        val threePane = LuxShellMath.supportsThreePane(maxWidth.value)

        Row(modifier = Modifier.fillMaxWidth()) {
            if (threePane) {
                Column(
                    modifier = Modifier
                        .width(GenMetrics.settingsSidebarDefaultWidth.dp)
                        .padding(LuxTheme.metrics.s2),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)
                ) {
                    channels.forEach { ch ->
                        val selected = ch.id == selectedChannelId
                        val itemShape = RoundedCornerShape(GenMetrics.navItemRadius.dp)
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clip(itemShape)
                                .background(if (selected) colors.navActive else colors.bgCard, itemShape)
                                .clickable { onSelectChannel(ch.id) }
                                .padding(LuxTheme.metrics.s2),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                        ) {
                            LuxAvatar(
                                initials = ch.name.take(2),
                                size = 30.dp,
                                channelIconName = ch.channelIconKey
                            )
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
                LuxDivider(vertical = true, modifier = Modifier.heightIn(min = LuxAndroidSpec.SCANNER_MIN_DP.dp))
            }

            Column(
                modifier = Modifier
                    .weight(1f)
                    .padding(LuxTheme.metrics.s3),
                verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
            ) {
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
                        val bubbleShape = RoundedCornerShape(GenMetrics.radiusSm.dp)
                        val align = if (msg.fromSelf) Alignment.End else Alignment.Start
                        Column(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalAlignment = align
                        ) {
                            Column(
                                modifier = Modifier
                                    .clip(bubbleShape)
                                    .background(if (msg.fromSelf) colors.navActive else colors.bgCard2, bubbleShape)
                                    .padding(horizontal = LuxTheme.metrics.s3, vertical = LuxTheme.metrics.s2),
                                verticalArrangement = Arrangement.spacedBy(2.dp)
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
                        placeholder = luxString("search"),
                        compact = true,
                        modifier = Modifier.weight(1f)
                    )
                    LuxIconButton(
                        glyph = LuxIconGlyph.SEND,
                        contentDescription = luxString("confirm"),
                        enabled = draftText.isNotBlank(),
                        onClick = onSendMessage
                    )
                }
            }

            if (threePane) {
                LuxDivider(vertical = true, modifier = Modifier.heightIn(min = LuxAndroidSpec.SCANNER_MIN_DP.dp))
                Column(
                    modifier = Modifier
                        .width(GenMetrics.sidebarDefaultWidth.dp)
                        .padding(LuxTheme.metrics.s3),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)
                    ) {
                        LuxStatusDot(tone = LuxStatusTone.SUCCESS)
                        BasicText(
                            text = luxString("aiAssistant"),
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
