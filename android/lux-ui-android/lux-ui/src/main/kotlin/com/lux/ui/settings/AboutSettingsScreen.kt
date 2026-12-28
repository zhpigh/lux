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
import com.lux.ui.tokens.LuxTokens

/**
 * Universal Settings 7/7: About (关于).
 * Interactive 380ms BrandMotion mark, strict lowercase brand name, version,
 * MIT/Apache-2.0 license, plain privacy statement, monochrome GitHub icon, and update check.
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
        title = "关于",
        subtitle = "版本信息、开源许可与隐私承诺。",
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
                    size = LuxTokens.Icons.BRAND_LARGE_DP.dp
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
                        LuxBadge(text = "v${state.version}")
                    }
                    BasicText(
                        text = state.privacyStatement,
                        style = typography.caption.copy(color = colors.textSecondary)
                    )
                }
                LuxIconButton(
                    glyph = LuxIconGlyph.GITHUB,
                    contentDescription = "项目主页",
                    onClick = onOpenProjectHome
                )
            }
        }

        LuxListCard {
            LuxCardRow(
                title = "版本号",
                trailing = {
                    LuxNumericText(
                        text = "v${state.version}",
                        style = typography.numericCaption.copy(color = colors.textSecondary)
                    )
                }
            )
            LuxCardRow(
                title = "开源许可",
                trailing = {
                    BasicText(
                        text = state.license,
                        style = typography.caption.copy(color = colors.textSecondary)
                    )
                }
            )
            LuxCardRow(
                title = "更新状态",
                subtitle = state.updateStatus,
                showDivider = false,
                trailing = {
                    LuxButton(
                        text = "检查更新",
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.SECONDARY,
                        onClick = onCheckUpdates
                    )
                }
            )
        }
    }
}
