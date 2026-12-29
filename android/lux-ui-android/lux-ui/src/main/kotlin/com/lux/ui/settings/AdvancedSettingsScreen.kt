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
import com.lux.ui.theme.luxBidiLtr
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxMetrics as GenMetrics

/**
 * Universal Settings 6/7: Advanced.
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
        title = luxString("settingsAdvanced"),
        subtitle = luxString("settingsAdvancedSubtitle"),
        modifier = modifier
    ) {
        LuxListCard {
            LuxCardRow(
                title = luxString("advOpenConfig"),
                subtitle = luxString("advOpenConfigDesc"),
                trailing = {
                    LuxSwitch(
                        checked = state.hardwareAcceleration,
                        onCheckedChange = { onStateChange(state.copy(hardwareAcceleration = it)) }
                    )
                }
            )
            LuxCardRow(
                title = luxString("advExportSnapshot"),
                subtitle = luxString("advImportSnapshot"),
                trailing = {
                    LuxSwitch(
                        checked = state.diagnosticLogEnabled,
                        onCheckedChange = { onStateChange(state.copy(diagnosticLogEnabled = it)) }
                    )
                }
            )
            LuxCardRow(
                title = luxBidiLtr("127.0.0.1"),
                subtitle = luxString("advOpenConfigDesc"),
                showDivider = false,
                trailing = {
                    LuxTextInput(
                        value = state.localSocketPort,
                        onValueChange = { onStateChange(state.copy(localSocketPort = it)) },
                        placeholder = "17890",
                        compact = true,
                        showClearButton = false,
                        modifier = Modifier.width((GenMetrics.sidebarCollapsedWidth + GenMetrics.space6).dp)
                    )
                }
            )
        }

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.End
        ) {
            LuxButton(
                text = luxString("advResetDefaults"),
                size = LuxButtonSize.MD,
                variant = LuxButtonVariant.SECONDARY,
                onClick = { confirmReset = true }
            )
        }
    }

    LuxConfirmModal(
        visible = confirmReset,
        title = luxString("advResetDefaults"),
        description = luxString("advResetDefaultsDesc"),
        confirmLabel = luxString("reset"),
        destructive = false,
        onDismiss = { confirmReset = false },
        onConfirm = onResetDefaults
    )
}
