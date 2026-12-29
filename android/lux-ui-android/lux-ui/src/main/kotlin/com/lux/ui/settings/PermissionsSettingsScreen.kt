// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.settings

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.widthIn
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
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.luxString

/**
 * Universal Settings 4/7: System Permissions.
 * Pins ungranted OS permissions at the top with consistent 28.dp action height.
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
        title = luxString("settingsPermissions"),
        subtitle = luxString("settingsPermissionsSubtitle"),
        modifier = modifier,
        headerAction = {
            LuxButton(
                text = luxString("refresh"),
                size = LuxButtonSize.SM,
                variant = LuxButtonVariant.SECONDARY,
                onClick = onRefresh,
                modifier = Modifier.widthIn(min = LuxAndroidSpec.ACTION_BTN_WIDTH_DP.dp)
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
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            if (perm.granted) {
                                LuxBadge(text = luxString("permGranted"), tone = LuxBadgeTone.NEUTRAL)
                            } else {
                                LuxButton(
                                    text = luxString("permOpenSystemSettings"),
                                    size = LuxButtonSize.SM,
                                    variant = LuxButtonVariant.PRIMARY,
                                    onClick = { onRequestPermission(perm) },
                                    modifier = Modifier.widthIn(min = LuxAndroidSpec.ACTION_BTN_WIDTH_DP.dp)
                                )
                            }
                        }
                    }
                )
            }
        }
    }
}
