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
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxAdaptiveModal
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCard
import com.lux.ui.components.LuxCardRow
import com.lux.ui.components.LuxCircularQuotaRing
import com.lux.ui.components.LuxIcon
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxListCard
import com.lux.ui.components.LuxNumericText
import com.lux.ui.components.LuxProgressBar
import com.lux.ui.components.LuxSegmentedControl
import com.lux.ui.components.LuxSwitch
import com.lux.ui.components.LuxTextInput
import com.lux.ui.components.LuxThinkingEffortSlider
import com.lux.ui.shell.LuxSettingsPageScaffold
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxMetrics as GenMetrics

/**
 * Universal Settings 2/7: AI & Models.
 * Master AI Assistant card, 4-level Thinking Effort slider, Local Tools / Cloud Models 2-tab switch,
 * auto-failover toggle, and honest 3-stage quota bars with 3rd-party brand SVG icons.
 */
@Composable
fun AiModelsSettingsScreen(
    state: LuxAiModelsState,
    onStateChange: (LuxAiModelsState) -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    var addModalVisible by remember { mutableStateOf(false) }
    var newProviderName by remember { mutableStateOf("") }
    var expandedAccountId by remember { mutableStateOf<String?>(null) }

    val selectedAccount = state.accounts.firstOrNull { it.id == state.selectedModelId }
        ?: state.accounts.firstOrNull()

    LuxSettingsPageScaffold(
        title = luxString("settingsAiModels"),
        subtitle = luxString("settingsAiModelsSubtitle"),
        modifier = modifier
    ) {
        LuxListCard {
            LuxCardRow(
                title = luxString("aiAssistant"),
                subtitle = selectedAccount?.name ?: luxString("aiAssistantDesc"),
                leading = {
                    LuxCircularQuotaRing(usedFraction = selectedAccount?.usedFraction ?: 0f)
                },
                trailing = {
                    LuxSwitch(
                        checked = state.aiAssistantEnabled,
                        compact = true,
                        onCheckedChange = { onStateChange(state.copy(aiAssistantEnabled = it)) }
                    )
                }
            )
            LuxCardRow(
                title = luxString("aiAutoFailover"),
                subtitle = luxString("aiAutoFailoverDesc"),
                showDivider = false,
                trailing = {
                    LuxSwitch(
                        checked = state.autoFallbackOnQuota,
                        compact = true,
                        onCheckedChange = { onStateChange(state.copy(autoFallbackOnQuota = it)) }
                    )
                }
            )
        }

        // 4-level AI Thinking Effort knob
        LuxCard(modifier = Modifier.fillMaxWidth()) {
            Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)) {
                BasicText(
                    text = luxString("aiThinkingEffort"),
                    style = typography.bodyMedium.copy(color = colors.textPrimary)
                )
                LuxThinkingEffortSlider(
                    levelIndex = state.thinkingEffortLevel,
                    onLevelChange = { onStateChange(state.copy(thinkingEffortLevel = it)) }
                )
            }
        }

        // Local Tools | Cloud Models 2-Tab toolbar (strictly 28.dp height parity)
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            LuxSegmentedControl(
                options = listOf(luxString("aiLocalTools"), luxString("aiCloudModels")),
                selectedIndex = state.activeTab,
                onSelect = { onStateChange(state.copy(activeTab = it)) }
            )
            LuxButton(
                text = luxString("aiCloudModels"),
                size = LuxButtonSize.SM,
                variant = LuxButtonVariant.SECONDARY,
                leadingIcon = LuxIconGlyph.PLUS,
                onClick = { addModalVisible = true }
            )
        }

        val visibleAccounts = state.accounts.filter {
            if (state.activeTab == 0) it.isLocalTool else !it.isLocalTool
        }

        visibleAccounts.forEach { account ->
            val isExpanded = expandedAccountId == account.id
            val barColor = when {
                account.usedFraction >= 0.95f -> colors.statusDanger
                account.usedFraction >= 0.80f -> colors.statusWarning
                else -> colors.textSecondary
            }
            val pct = (account.usedFraction * 100f).toInt()
            LuxCard(
                modifier = Modifier.fillMaxWidth(),
                onClick = { expandedAccountId = if (isExpanded) null else account.id }
            ) {
                Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Row(
                            modifier = Modifier.weight(1f),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                        ) {
                            LuxIcon(
                                name = account.providerIconKey,
                                size = GenMetrics.sidebarIconSize.dp,
                                tint = colors.textPrimary
                            )
                            Column {
                                BasicText(
                                    text = account.name,
                                    style = typography.bodyMedium.copy(color = colors.textPrimary)
                                )
                                LuxNumericText(
                                    text = "${account.provider} · $pct% ${luxString(account.quotaKey)}",
                                    style = typography.numericCaption.copy(color = colors.textSecondary)
                                )
                            }
                        }
                        LuxButton(
                            text = if (state.selectedModelId == account.id) luxString("done") else luxString("apply"),
                            size = LuxButtonSize.XS,
                            variant = if (state.selectedModelId == account.id) {
                                LuxButtonVariant.PRIMARY
                            } else {
                                LuxButtonVariant.SECONDARY
                            },
                            onClick = { onStateChange(state.copy(selectedModelId = account.id)) }
                        )
                    }

                    LuxProgressBar(
                        progress = account.usedFraction,
                        height = GenMetrics.progressBarHeight.dp,
                        fillColor = barColor
                    )

                    if (isExpanded && account.models.isNotEmpty()) {
                        Row(horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)) {
                            account.models.forEach { modelName ->
                                LuxBadge(text = modelName)
                            }
                        }
                    }
                }
            }
        }
    }

    LuxAdaptiveModal(
        visible = addModalVisible,
        title = luxString("aiCloudModels"),
        subtitle = luxString("settingsAiModelsSubtitle"),
        onDismiss = { addModalVisible = false },
        footer = {
            LuxButton(
                text = luxString("cancel"),
                size = LuxButtonSize.MD,
                variant = LuxButtonVariant.SECONDARY,
                onClick = { addModalVisible = false }
            )
            LuxButton(
                text = luxString("save"),
                size = LuxButtonSize.MD,
                variant = LuxButtonVariant.PRIMARY,
                enabled = newProviderName.isNotBlank(),
                onClick = {
                    val created = LuxModelAccount(
                        id = "cloud-${state.accounts.size + 1}",
                        name = newProviderName.trim(),
                        provider = "OpenAI",
                        providerIconKey = "thirdParty.openai",
                        isLocalTool = false,
                        usedFraction = 0.05f,
                        quotaKey = "quotaMonthlyBudget",
                        models = listOf("default")
                    )
                    onStateChange(state.copy(activeTab = 1, accounts = state.accounts + created))
                    newProviderName = ""
                    addModalVisible = false
                }
            )
        }
    ) {
        LuxTextInput(
            value = newProviderName,
            onValueChange = { newProviderName = it },
            placeholder = luxString("aiCloudModels"),
            compact = true
        )
    }
}
