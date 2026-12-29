// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.settings

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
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
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxLocaleCatalog
import dev.luxui.tokens.LuxMetrics as GenMetrics

/**
 * Universal Settings 1/7: General.
 * Single compact grouped card: launch at login, silent start, 3-state appearance,
 * and 30-locale instant hot-switch Language Sheet (including RTL ar/fa/he).
 */
@Composable
fun GeneralSettingsScreen(
    state: LuxGeneralSettingsState,
    onStateChange: (LuxGeneralSettingsState) -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val locale = LuxTheme.locale
    var languageSheetOpen by remember { mutableStateOf(false) }
    var appliedFlag by remember { mutableStateOf(false) }

    fun update(next: LuxGeneralSettingsState) {
        appliedFlag = true
        onStateChange(next)
    }

    LuxSettingsPageScaffold(
        title = luxString("settingsGeneral"),
        subtitle = luxString("settingsGeneralSubtitle"),
        modifier = modifier,
        headerAction = if (appliedFlag) {
            { LuxBadge(text = luxString("done"), tone = LuxBadgeTone.SUCCESS_SOFT) }
        } else null
    ) {
        LuxListCard {
            LuxCardRow(
                title = luxString("launchAtLogin"),
                subtitle = luxString("launchAtLoginDesc"),
                trailing = {
                    LuxSwitch(
                        checked = state.launchAtBoot,
                        onCheckedChange = { update(state.copy(launchAtBoot = it)) }
                    )
                }
            )
            LuxCardRow(
                title = luxString("silentLaunchToTray"),
                subtitle = luxString("silentLaunchToTrayDesc"),
                trailing = {
                    LuxSwitch(
                        checked = state.silentBackgroundStart,
                        onCheckedChange = { update(state.copy(silentBackgroundStart = it)) }
                    )
                }
            )
            LuxCardRow(
                title = luxString("appearance"),
                subtitle = luxString("appearanceDesc"),
                trailing = {
                    LuxSegmentedControl(
                        options = listOf(
                            luxString("themeSystem"),
                            luxString("themeLight"),
                            luxString("themeDark")
                        ),
                        selectedIndex = state.appearanceMode.ordinal,
                        onSelect = { idx ->
                            update(state.copy(appearanceMode = LuxAppearanceMode.entries[idx]))
                        },
                        modifier = Modifier.width(GenMetrics.sidebarDefaultWidth.dp)
                    )
                }
            )
            LuxCardRow(
                title = luxString("language"),
                subtitle = luxString("languageDesc"),
                showDivider = false,
                onClick = { languageSheetOpen = true },
                trailing = {
                    LuxButton(
                        text = locale.localeNativeName(state.languageCode),
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.SECONDARY,
                        leadingIcon = LuxIconGlyph.TRANSLATE,
                        onClick = { languageSheetOpen = true }
                    )
                }
            )
        }
    }

    LuxBottomSheet(
        visible = languageSheetOpen,
        title = luxString("language"),
        subtitle = luxString("languageDesc"),
        onDismiss = { languageSheetOpen = false }
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(max = GenMetrics.modalWidth.dp)
                .verticalScroll(rememberScrollState())
        ) {
            val normalizedCurrent = LuxLocaleCatalog.normalize(state.languageCode)
            LuxSettingsLogic.supportedLanguages.forEachIndexed { idx, lang ->
                val selected = lang.code == normalizedCurrent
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
                        text = if (lang.code == "system") luxString("languageSystem") else lang.nativeName,
                        style = typography.body.copy(
                            color = if (selected) colors.textPrimary else colors.textSecondary
                        )
                    )
                    if (selected) {
                        LuxIcon(
                            glyph = LuxIconGlyph.CHECK,
                            size = GenMetrics.settingsIconSize.dp,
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
