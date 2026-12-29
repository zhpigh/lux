// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.settings

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxBadgeTone
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCard
import com.lux.ui.components.LuxConfirmModal
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxIcon
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxListCard
import com.lux.ui.components.LuxNumericText
import com.lux.ui.components.LuxSegmentedControl
import com.lux.ui.components.LuxStatusDot
import com.lux.ui.components.LuxStatusTone
import com.lux.ui.components.LuxTextInput
import com.lux.ui.shell.LuxSettingsPageScaffold
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxBidiLtr
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxMetrics as GenMetrics

/**
 * Universal Settings 5/7: Operation Log & Time Machine.
 */
@Composable
fun OpLogSettingsScreen(
    entries: List<LuxOpLogEntry>,
    onUndoEntry: (LuxOpLogEntry) -> Unit,
    onRestoreToEntry: (LuxOpLogEntry) -> Unit,
    onExportLogs: () -> Unit,
    onClearLogs: () -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    var filterIdx by remember { mutableIntStateOf(0) }
    var searchQuery by remember { mutableStateOf("") }
    var expandedId by remember { mutableStateOf<String?>(null) }
    var restoreTarget by remember { mutableStateOf<LuxOpLogEntry?>(null) }
    var confirmClear by remember { mutableStateOf(false) }

    val actorFilter = when (filterIdx) {
        1 -> LuxOpActor.HUMAN
        2 -> LuxOpActor.AI
        3 -> LuxOpActor.ERROR
        else -> null
    }
    val filtered = LuxSettingsLogic.filterOpLogs(entries, actorFilter, searchQuery)

    LuxSettingsPageScaffold(
        title = luxString("settingsOpLog"),
        subtitle = luxString("settingsOpLogSubtitle"),
        modifier = modifier,
        headerAction = {
            Row(horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)) {
                LuxButton(
                    text = luxString("opLogExport"),
                    size = LuxButtonSize.SM,
                    variant = LuxButtonVariant.SECONDARY,
                    onClick = onExportLogs
                )
                LuxButton(
                    text = luxString("opLogClear"),
                    size = LuxButtonSize.SM,
                    variant = LuxButtonVariant.DANGER_SOFT,
                    onClick = { confirmClear = true }
                )
            }
        },
        headerExtra = {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
            ) {
                LuxSegmentedControl(
                    options = listOf(
                        luxString("opLogAll"),
                        luxString("opLogHuman"),
                        luxString("opLogAi"),
                        luxString("opLogFailed")
                    ),
                    selectedIndex = filterIdx,
                    onSelect = { filterIdx = it }
                )
                LuxTextInput(
                    value = searchQuery,
                    onValueChange = { searchQuery = it },
                    placeholder = luxString("search"),
                    compact = true,
                    leadingIcon = LuxIconGlyph.SEARCH,
                    modifier = Modifier.weight(1f)
                )
            }
        }
    ) {
        if (filtered.isEmpty()) {
            LuxCard(modifier = Modifier.fillMaxWidth()) {
                BasicText(
                    text = luxString("settingsOpLogSubtitle"),
                    style = typography.bodyCompact.copy(color = colors.textSecondary)
                )
            }
        } else {
            LuxListCard {
                filtered.forEachIndexed { idx, entry ->
                    val expanded = expandedId == entry.id
                    val actorGlyph = when (entry.actor) {
                        LuxOpActor.HUMAN -> LuxIconGlyph.USER
                        LuxOpActor.AI -> LuxIconGlyph.AI_SPARKLE
                        LuxOpActor.ERROR -> LuxIconGlyph.ALERT
                        LuxOpActor.SYSTEM -> LuxIconGlyph.CLOCK
                    }
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { expandedId = if (expanded) null else entry.id }
                            .padding(horizontal = LuxTheme.metrics.s4, vertical = LuxTheme.metrics.s3),
                        verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                    ) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)
                        ) {
                            LuxBadge(
                                text = luxString(entry.actor.labelKey),
                                tone = if (entry.actor == LuxOpActor.HUMAN) {
                                    LuxBadgeTone.OUTLINED
                                } else {
                                    LuxBadgeTone.NEUTRAL
                                },
                                leadingIcon = actorGlyph,
                                modifier = Modifier.widthIn(min = LuxAndroidSpec.BADGE_ACTOR_WIDTH_DP.dp)
                            )
                            Column(modifier = Modifier.weight(1f)) {
                                BasicText(
                                    text = luxBidiLtr(entry.summary),
                                    style = typography.bodyCompact.copy(color = colors.textPrimary)
                                )
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                                ) {
                                    LuxNumericText(
                                        text = "${entry.timestamp} · ${luxString(entry.sourceKey)}",
                                        style = typography.numericCaption.copy(color = colors.textMuted)
                                    )
                                    if (entry.actor == LuxOpActor.ERROR) {
                                        LuxStatusDot(tone = LuxStatusTone.DANGER)
                                    }
                                }
                            }
                            if (entry.undone) {
                                BasicText(
                                    text = luxString("done"),
                                    style = typography.caption.copy(color = colors.textMuted)
                                )
                            } else if (entry.reversible) {
                                LuxButton(
                                    text = luxString("undo"),
                                    size = LuxButtonSize.XS,
                                    variant = LuxButtonVariant.SECONDARY,
                                    onClick = { onUndoEntry(entry) }
                                )
                            }
                            LuxIcon(
                                glyph = if (expanded) LuxIconGlyph.CHEVRON_DOWN else LuxIconGlyph.CHEVRON_RIGHT,
                                size = (GenMetrics.toolbarIconSize - 2f).dp,
                                tint = colors.textMuted
                            )
                        }

                        if (expanded) {
                            LuxCard(
                                modifier = Modifier.fillMaxWidth(),
                                backgroundColor = colors.bgCard2
                            ) {
                                BasicText(
                                    text = luxBidiLtr("${entry.beforeValue} -> ${entry.afterValue}"),
                                    style = typography.mono.copy(color = colors.textPrimary)
                                )
                                Row(
                                    modifier = Modifier.fillMaxWidth(),
                                    horizontalArrangement = Arrangement.End
                                ) {
                                    LuxButton(
                                        text = luxString("opLogRestorePoint"),
                                        size = LuxButtonSize.XS,
                                        variant = LuxButtonVariant.SECONDARY,
                                        onClick = { restoreTarget = entry }
                                    )
                                }
                            }
                        }
                    }
                    if (idx < filtered.lastIndex) {
                        LuxDivider(modifier = Modifier.padding(horizontal = LuxTheme.metrics.s4))
                    }
                }
            }
        }
    }

    val target = restoreTarget
    if (target != null) {
        val count = LuxSettingsLogic.timeMachineRevertCount(entries, target.id)
        LuxConfirmModal(
            visible = true,
            title = luxString("opLogRestorePoint"),
            description = "${luxString("undo")} ($count)",
            confirmLabel = luxString("confirm"),
            destructive = false,
            onDismiss = { restoreTarget = null },
            onConfirm = { onRestoreToEntry(target) }
        )
    }

    LuxConfirmModal(
        visible = confirmClear,
        title = luxString("opLogClear"),
        description = luxString("settingsOpLogSubtitle"),
        confirmLabel = luxString("delete"),
        destructive = true,
        onDismiss = { confirmClear = false },
        onConfirm = onClearLogs
    )
}
