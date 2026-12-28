// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.settings

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxBadgeTone
import com.lux.ui.components.LuxBottomSheet
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCardRow
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxIcon
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxListCard
import com.lux.ui.components.LuxSegmentedControl
import com.lux.ui.components.LuxSwitch
import com.lux.ui.shell.LuxSettingsPageScaffold
import com.lux.ui.theme.LuxAppearanceMode
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/**
 * Universal Settings 1/7: General (通用).
 * Single compact grouped card: Boot launch, Silent start, 3-state Appearance, and real Language Sheet.
 */
@Composable
fun GeneralSettingsScreen(
    state: LuxGeneralSettingsState,
    onStateChange: (LuxGeneralSettingsState) -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    var languageSheetOpen by remember { mutableStateOf(false) }
    var appliedFlag by remember { mutableStateOf(false) }

    fun update(next: LuxGeneralSettingsState) {
        appliedFlag = true
        onStateChange(next)
    }

    LuxSettingsPageScaffold(
        title = "通用",
        subtitle = "基础启动、外观与语言偏好，修改后即时生效。",
        modifier = modifier,
        headerAction = if (appliedFlag) {
            { LuxBadge(text = "已生效", tone = LuxBadgeTone.SUCCESS_SOFT) }
        } else null
    ) {
        LuxListCard {
            LuxCardRow(
                title = "开机自动启动",
                subtitle = "设备开机后自动恢复后台服务",
                trailing = {
                    LuxSwitch(
                        checked = state.launchAtBoot,
                        onCheckedChange = { update(state.copy(launchAtBoot = it)) }
                    )
                }
            )
            LuxCardRow(
                title = "静默启动到后台",
                subtitle = "启动时不主动弹出主窗口打扰当前操作",
                trailing = {
                    LuxSwitch(
                        checked = state.silentBackgroundStart,
                        onCheckedChange = { update(state.copy(silentBackgroundStart = it)) }
                    )
                }
            )
            LuxCardRow(
                title = "外观",
                subtitle = "跟随系统或手动锁定浅色与深色",
                trailing = {
                    LuxSegmentedControl(
                        options = listOf("系统", "浅色", "深色"),
                        selectedIndex = state.appearanceMode.ordinal,
                        onSelect = { idx ->
                            update(state.copy(appearanceMode = LuxAppearanceMode.entries[idx]))
                        },
                        modifier = Modifier.width(LuxTokens.Sidebar.EXPANDED_DEFAULT_DP.dp)
                    )
                }
            )
            LuxCardRow(
                title = "语言",
                subtitle = "实时切换界面语言，无需重启",
                showDivider = false,
                onClick = { languageSheetOpen = true },
                trailing = {
                    LuxButton(
                        text = LuxSettingsLogic.languageLabel(state.languageCode),
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.SECONDARY,
                        onClick = { languageSheetOpen = true }
                    )
                }
            )
        }
    }

    LuxBottomSheet(
        visible = languageSheetOpen,
        title = "语言",
        subtitle = "选择后立即生效",
        onDismiss = { languageSheetOpen = false }
    ) {
        androidx.compose.foundation.layout.Column(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(max = LuxTokens.Spacing.MODAL_MAX_WIDTH_DP.dp)
                .verticalScroll(rememberScrollState())
        ) {
            LuxSettingsLogic.supportedLanguages.forEachIndexed { idx, lang ->
                val selected = lang.code == state.languageCode
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable {
                            update(state.copy(languageCode = lang.code))
                            languageSheetOpen = false
                        }
                        .padding(vertical = LuxTheme.metrics.s3, horizontal = LuxTheme.metrics.s2),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    BasicText(
                        text = lang.nativeName,
                        style = typography.body.copy(
                            color = if (selected) colors.textPrimary else colors.textSecondary
                        )
                    )
                    if (selected) {
                        LuxIcon(
                            glyph = LuxIconGlyph.CHECK,
                            size = LuxTokens.Icons.SETTINGS_DP.dp,
                            tint = colors.textPrimary
                        )
                    }
                }
                if (idx < LuxSettingsLogic.supportedLanguages.lastIndex) {
                    LuxDivider()
                }
            }
        }
    }
}
