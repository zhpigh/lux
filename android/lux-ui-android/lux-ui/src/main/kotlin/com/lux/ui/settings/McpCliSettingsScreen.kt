// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.settings

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCard
import com.lux.ui.components.LuxCardRow
import com.lux.ui.components.LuxDeadManRollbackBanner
import com.lux.ui.components.LuxIconButton
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxListCard
import com.lux.ui.components.LuxSegmentedControl
import com.lux.ui.components.LuxSwitch
import com.lux.ui.shell.LuxSettingsPageScaffold
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxBidiLtr
import com.lux.ui.theme.luxString

/**
 * Universal Settings 3/7: MCP & CLI.
 * 3-tab segmented switch (MCP | CLI | Permissions), 4 equal-width permission cards,
 * collapsible permission guide, anti-lockout rollback banner, and access table with log jump.
 */
@Composable
fun McpCliSettingsScreen(
    state: LuxMcpCliState,
    onStateChange: (LuxMcpCliState) -> Unit,
    onJumpToOpLog: () -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    var guideExpanded by remember { mutableStateOf(false) }
    var previousPerm by remember { mutableStateOf<LuxGlobalPermissionLevel?>(null) }

    LuxSettingsPageScaffold(
        title = luxString("settingsMcpCli"),
        subtitle = luxString("settingsMcpCliSubtitle"),
        modifier = modifier,
        headerExtra = {
            LuxSegmentedControl(
                options = listOf(
                    luxString("tabMcp"),
                    luxString("tabCli"),
                    luxString("tabPermissions")
                ),
                selectedIndex = state.activeTab,
                onSelect = { onStateChange(state.copy(activeTab = it)) }
            )
        }
    ) {
        if (previousPerm != null) {
            LuxDeadManRollbackBanner(
                visible = true,
                initialSeconds = 10,
                onKeep = { previousPerm = null },
                onRevert = {
                    previousPerm?.let { old -> onStateChange(state.copy(globalPermission = old)) }
                    previousPerm = null
                }
            )
        }

        when (state.activeTab) {
            0 -> {
                LuxListCard {
                    LuxCardRow(
                        title = luxBidiLtr("MCP stdio"),
                        subtitle = luxString("settingsMcpCliSubtitle"),
                        trailing = {
                            LuxSwitch(
                                checked = state.stdioEnabled,
                                compact = true,
                                onCheckedChange = { onStateChange(state.copy(stdioEnabled = it)) }
                            )
                        }
                    )
                    LuxCardRow(
                        title = luxBidiLtr("HTTP 127.0.0.1:17890"),
                        subtitle = luxString("tabMcp"),
                        showDivider = false,
                        trailing = {
                            LuxSwitch(
                                checked = state.httpEnabled,
                                compact = true,
                                onCheckedChange = { onStateChange(state.copy(httpEnabled = it)) }
                            )
                        }
                    )
                }
            }
            1 -> {
                LuxListCard {
                    val entries = state.cliGroups.entries.toList()
                    entries.forEachIndexed { idx, (groupKey, enabled) ->
                        LuxCardRow(
                            title = luxString(groupKey),
                            showDivider = idx < entries.lastIndex,
                            trailing = {
                                LuxSwitch(
                                    checked = enabled,
                                    compact = true,
                                    onCheckedChange = { next ->
                                        onStateChange(
                                            state.copy(cliGroups = state.cliGroups + (groupKey to next))
                                        )
                                    }
                                )
                            }
                        )
                    }
                }
            }
            else -> {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                ) {
                    LuxGlobalPermissionLevel.entries.forEach { level ->
                        val selected = state.globalPermission == level
                        LuxCard(
                            modifier = Modifier.weight(1f),
                            backgroundColor = if (selected) colors.navActive else colors.bgCard,
                            borderColor = if (selected) colors.borderStrong else colors.border,
                            onClick = {
                                if (level == LuxGlobalPermissionLevel.DENY && state.globalPermission != level) {
                                    previousPerm = state.globalPermission
                                }
                                onStateChange(state.copy(globalPermission = level))
                            }
                        ) {
                            BasicText(
                                text = luxString(level.titleKey),
                                style = typography.captionMedium.copy(
                                    color = if (selected) colors.textPrimary else colors.textSecondary
                                )
                            )
                            BasicText(
                                text = luxString(level.descKey),
                                style = typography.micro.copy(color = colors.textMuted)
                            )
                        }
                    }
                }

                LuxButton(
                    text = luxString("tabPermissions"),
                    size = LuxButtonSize.XS,
                    variant = LuxButtonVariant.GHOST,
                    leadingIcon = if (guideExpanded) LuxIconGlyph.CHEVRON_DOWN else LuxIconGlyph.CHEVRON_RIGHT,
                    onClick = { guideExpanded = !guideExpanded }
                )

                if (guideExpanded) {
                    LuxCard(modifier = Modifier.fillMaxWidth()) {
                        Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)) {
                            LuxGlobalPermissionLevel.entries.forEach { level ->
                                BasicText(
                                    text = "${luxString(level.titleKey)} — ${luxString(level.descKey)}",
                                    style = typography.caption.copy(color = colors.textSecondary)
                                )
                            }
                        }
                    }
                }

                LuxListCard {
                    state.accessRows.forEachIndexed { idx, row ->
                        LuxCardRow(
                            title = luxBidiLtr(row.name),
                            subtitle = luxString(row.scopeKey),
                            showDivider = idx < state.accessRows.lastIndex,
                            trailing = {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                                ) {
                                    LuxBadge(text = luxString(row.policyKey))
                                    LuxIconButton(
                                        glyph = LuxIconGlyph.CLOCK,
                                        contentDescription = luxString("settingsOpLog"),
                                        outlined = false,
                                        onClick = onJumpToOpLog
                                    )
                                }
                            }
                        )
                    }
                }
            }
        }
    }
}
