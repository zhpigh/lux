// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.settings

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxBrandMotion
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCard
import com.lux.ui.components.LuxCardRow
import com.lux.ui.components.LuxIconButton
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxListCard
import com.lux.ui.components.LuxNumericText
import com.lux.ui.shell.LuxSettingsPageScaffold
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxBidiLtr
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxMetrics as GenMetrics

/**
 * Universal Settings 7/7: About.
 */
@Composable
fun AboutSettingsScreen(
    state: LuxAboutState,
    onCheckUpdates: () -> Unit,
    onOpenProjectHome: () -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography

    LuxSettingsPageScaffold(
        title = luxString("settingsAbout"),
        subtitle = luxString("settingsAboutSubtitle"),
        modifier = modifier
    ) {
        LuxCard(modifier = Modifier.fillMaxWidth()) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s4)
            ) {
                LuxBrandMotion(
                    product = state.product,
                    size = GenMetrics.orbDiameter.dp
                )
                Column(
                    modifier = Modifier.weight(1f),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                    ) {
                        BasicText(
                            text = state.product.lowercaseName,
                            style = typography.pageTitle.copy(color = colors.textPrimary)
                        )
                        LuxBadge(text = luxBidiLtr("v${state.version}"))
                    }
                    BasicText(
                        text = luxString("aboutPrivacy"),
                        style = typography.caption.copy(color = colors.textSecondary)
                    )
                }
                LuxIconButton(
                    glyph = LuxIconGlyph.GITHUB,
                    contentDescription = luxString("aboutSourceCode"),
                    onClick = onOpenProjectHome
                )
            }
        }

        LuxListCard {
            LuxCardRow(
                title = luxString("aboutSourceCode"),
                trailing = {
                    LuxNumericText(
                        text = "v${state.version}",
                        style = typography.numericCaption.copy(color = colors.textSecondary)
                    )
                }
            )
            LuxCardRow(
                title = luxString("aboutLicense"),
                trailing = {
                    BasicText(
                        text = luxBidiLtr(state.license),
                        style = typography.caption.copy(color = colors.textSecondary)
                    )
                }
            )
            LuxCardRow(
                title = luxString("aboutCheckUpdates"),
                subtitle = if (state.upToDate) luxString("aboutUpToDate") else luxString("refresh"),
                showDivider = false,
                trailing = {
                    LuxButton(
                        text = luxString("aboutCheckUpdates"),
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.SECONDARY,
                        onClick = onCheckUpdates
                    )
                }
            )
        }
    }
}
