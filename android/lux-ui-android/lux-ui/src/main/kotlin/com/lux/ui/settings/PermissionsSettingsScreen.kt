// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.settings

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxBadgeTone
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCardRow
import com.lux.ui.components.LuxListCard
import com.lux.ui.components.LuxStatusDot
import com.lux.ui.components.LuxStatusTone
import com.lux.ui.shell.LuxSettingsPageScaffold
import com.lux.ui.tokens.LuxTokens

/**
 * Universal Settings 4/7: System Permissions (系统权限).
 * - Pins ungranted OS permissions at the top.
 * - Single-line crisp subtitle; top-right Refresh button matches row action width/height (78x28.dp).
 */
@Composable
fun PermissionsSettingsScreen(
    permissions: List<LuxPermissionItem>,
    onRefresh: () -> Unit,
    onRequestPermission: (LuxPermissionItem) -> Unit,
    modifier: Modifier = Modifier
) {
    val sorted = LuxSettingsLogic.sortedPermissions(permissions)

    LuxSettingsPageScaffold(
        title = "系统权限",
        subtitle = "仅在使用对应功能时引导开启，启动时不打扰。",
        modifier = modifier,
        headerAction = {
            LuxButton(
                text = "刷新状态",
                size = LuxButtonSize.SM,
                variant = LuxButtonVariant.SECONDARY,
                onClick = onRefresh,
                modifier = Modifier.width(LuxTokens.Spacing.ACTION_BTN_WIDTH_DP.dp)
            )
        }
    ) {
        LuxListCard {
            sorted.forEachIndexed { idx, perm ->
                LuxCardRow(
                    title = perm.title,
                    subtitle = perm.purpose,
                    showDivider = idx < sorted.lastIndex,
                    leading = {
                        LuxStatusDot(
                            tone = if (perm.granted) LuxStatusTone.SUCCESS else LuxStatusTone.WARNING
                        )
                    },
                    trailing = {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(LuxTokens.Spacing.S2_DP.dp)
                        ) {
                            if (perm.granted) {
                                LuxBadge(text = "已授权", tone = LuxBadgeTone.NEUTRAL)
                            } else {
                                LuxButton(
                                    text = "去授权",
                                    size = LuxButtonSize.SM,
                                    variant = LuxButtonVariant.PRIMARY,
                                    onClick = { onRequestPermission(perm) },
                                    modifier = Modifier.width(LuxTokens.Spacing.ACTION_BTN_WIDTH_DP.dp)
                                )
                            }
                        }
                    }
                )
            }
        }
    }
}
