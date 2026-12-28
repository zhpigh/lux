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
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCard
import com.lux.ui.components.LuxCardRow
import com.lux.ui.components.LuxCircularQuotaRing
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxListCard
import com.lux.ui.components.LuxModal
import com.lux.ui.components.LuxNumericText
import com.lux.ui.components.LuxProgressBar
import com.lux.ui.components.LuxSegmentedControl
import com.lux.ui.components.LuxSwitch
import com.lux.ui.components.LuxTextInput
import com.lux.ui.shell.LuxSettingsPageScaffold
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/**
 * Universal Settings 2/7: AI & Models (AI 与模型).
 * Two-stage SSOT layout: top single-row AI Assistant card with quota ring +
 * Local Tools / Cloud Models 2-tab switcher + auto-fallback + honest 3-stage quota bars.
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
        title = "AI 与模型",
        subtitle = "未配置密钥时全部基础功能仍可离线使用。",
        modifier = modifier
    ) {
        // Stage 1: Single-row AI Assistant master card
        LuxListCard {
            LuxCardRow(
                title = "AI 助手",
                subtitle = selectedAccount?.name ?: "尚未选择模型",
                showDivider = false,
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
        }

        // Stage 2: Local Tools | Cloud Models 2-Tab toolbar (all 28.dp height parity)
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            LuxSegmentedControl(
                options = listOf("本机工具", "云端模型"),
                selectedIndex = state.activeTab,
                onSelect = { onStateChange(state.copy(activeTab = it)) }
            )
            LuxButton(
                text = "添加模型",
                size = LuxButtonSize.SM,
                variant = LuxButtonVariant.SECONDARY,
                leadingIcon = LuxIconGlyph.PLUS,
                onClick = { addModalVisible = true }
            )
        }

        LuxListCard {
            LuxCardRow(
                title = "额度不足自动切换",
                subtitle = "当前账号接近上限时平滑切换至备用模型",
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
                        Column(modifier = Modifier.weight(1f)) {
                            BasicText(
                                text = account.name,
                                style = typography.bodyMedium.copy(color = colors.textPrimary)
                            )
                            LuxNumericText(
                                text = "${account.provider} · ${account.quotaLabel}",
                                style = typography.numericCaption.copy(color = colors.textSecondary)
                            )
                        }
                        LuxButton(
                            text = if (state.selectedModelId == account.id) "当前使用" else "选用",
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
                        height = LuxTokens.Heights.PROGRESS_THIN_DP.dp,
                        fillColor = barColor
                    )

                    if (isExpanded && account.models.isNotEmpty()) {
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                        ) {
                            account.models.forEach { modelName ->
                                LuxBadge(text = modelName)
                            }
                        }
                    }
                }
            }
        }
    }

    LuxModal(
        visible = addModalVisible,
        title = "添加云端模型",
        subtitle = "填入接口名称后即可加入可用列表",
        onDismiss = { addModalVisible = false },
        footer = {
            LuxButton(
                text = "取消",
                size = LuxButtonSize.MD,
                variant = LuxButtonVariant.SECONDARY,
                onClick = { addModalVisible = false }
            )
            LuxButton(
                text = "保存模型",
                size = LuxButtonSize.MD,
                variant = LuxButtonVariant.PRIMARY,
                enabled = newProviderName.isNotBlank(),
                onClick = {
                    val created = LuxModelAccount(
                        id = "cloud-${state.accounts.size + 1}",
                        name = newProviderName.trim(),
                        provider = "自定义云端",
                        isLocalTool = false,
                        usedFraction = 0.05f,
                        quotaLabel = "5% 本月额度",
                        models = listOf("默认模型")
                    )
                    onStateChange(
                        state.copy(
                            activeTab = 1,
                            accounts = state.accounts + created
                        )
                    )
                    newProviderName = ""
                    addModalVisible = false
                }
            )
        }
    ) {
        LuxTextInput(
            value = newProviderName,
            onValueChange = { newProviderName = it },
            placeholder = "输入模型服务名称",
            compact = true
        )
    }
}
