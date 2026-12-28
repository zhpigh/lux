// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.settings

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCardRow
import com.lux.ui.components.LuxConfirmModal
import com.lux.ui.components.LuxListCard
import com.lux.ui.components.LuxSwitch
import com.lux.ui.components.LuxTextInput
import com.lux.ui.shell.LuxSettingsPageScaffold
import com.lux.ui.tokens.LuxTokens

/**
 * Universal Settings 6/7: Advanced (高级).
 * Plain human subtitle ("日常使用保持默认即可"), low-frequency controls only,
 * and a guarded "恢复默认设置" action preserving core user data.
 */
@Composable
fun AdvancedSettingsScreen(
    state: LuxAdvancedSettingsState,
    onStateChange: (LuxAdvancedSettingsState) -> Unit,
    onResetDefaults: () -> Unit,
    modifier: Modifier = Modifier
) {
    var confirmReset by remember { mutableStateOf(false) }

    LuxSettingsPageScaffold(
        title = "高级",
        subtitle = "日常使用保持默认即可。",
        modifier = modifier
    ) {
        LuxListCard {
            LuxCardRow(
                title = "硬件图形加速",
                subtitle = "高刷新率与视频画面优先使用 GPU 合成",
                trailing = {
                    LuxSwitch(
                        checked = state.hardwareAcceleration,
                        onCheckedChange = { onStateChange(state.copy(hardwareAcceleration = it)) }
                    )
                }
            )
            LuxCardRow(
                title = "记录诊断信息",
                subtitle = "排查问题时短暂开启，默认自动脱敏",
                trailing = {
                    LuxSwitch(
                        checked = state.diagnosticLogEnabled,
                        onCheckedChange = { onStateChange(state.copy(diagnosticLogEnabled = it)) }
                    )
                }
            )
            LuxCardRow(
                title = "本机服务端口",
                subtitle = "仅在本机回环地址生效",
                showDivider = false,
                trailing = {
                    LuxTextInput(
                        value = state.localSocketPort,
                        onValueChange = { onStateChange(state.copy(localSocketPort = it)) },
                        placeholder = "17890",
                        compact = true,
                        showClearButton = false,
                        modifier = Modifier.width(LuxTokens.Sidebar.COLLAPSED_DP.dp + LuxTokens.Spacing.S6_DP.dp)
                    )
                }
            )
        }

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.End
        ) {
            LuxButton(
                text = "恢复默认设置",
                size = LuxButtonSize.MD,
                variant = LuxButtonVariant.SECONDARY,
                onClick = { confirmReset = true }
            )
        }
    }

    LuxConfirmModal(
        visible = confirmReset,
        title = "恢复全部默认设置？",
        description = "仅重置应用偏好项，你的本地数据与记录会被完整保留。",
        confirmLabel = "确认恢复",
        destructive = false,
        onDismiss = { confirmReset = false },
        onConfirm = onResetDefaults
    )
}
