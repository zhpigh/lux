// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.showcase

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxAdaptiveMenu
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCard
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxFilterBar
import com.lux.ui.components.LuxFilterOption
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxMarkdownView
import com.lux.ui.components.LuxMenuItem
import com.lux.ui.components.LuxQrCode
import com.lux.ui.components.LuxStatusTone
import com.lux.ui.components.LuxTable
import com.lux.ui.components.LuxTableColumn
import com.lux.ui.components.LuxTableRow
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxIconCatalog

/** Detail widgets pane used in Phone scroll and Tablet Master-Detail right pane. */
@Composable
internal fun LuxShowcaseDetailWidgets(
    filterId: String,
    onFilterChange: (String) -> Unit,
    inputText: String,
    onInputChange: (String) -> Unit,
    menuOpen: Boolean,
    onMenuOpenChange: (Boolean) -> Unit,
    onOpenSheet: () -> Unit,
    onOpenModal: () -> Unit,
    onShowToast: (String) -> Unit
) {
    LuxCard(modifier = Modifier.fillMaxWidth()) {
        Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)) {
            LuxFilterBar(
                options = listOf(
                    LuxFilterOption("all", luxString("opLogAll"), 12),
                    LuxFilterOption("human", luxString("opLogHuman"), 7),
                    LuxFilterOption("ai", luxString("opLogAi"), 5),
                    LuxFilterOption("risk", luxString("opLogHighRisk"), 1)
                ),
                selectedId = filterId,
                onSelect = onFilterChange,
                searchQuery = inputText,
                searchPlaceholder = luxString("search"),
                onSearchChange = onInputChange
            )

            LuxTable(
                columns = listOf(
                    LuxTableColumn("node", luxString("settingsGeneral"), weight = 1.6f),
                    LuxTableColumn("rate", luxString("quotaRemaining"), weight = 1f, numeric = true),
                    LuxTableColumn("lat", luxString("quotaRateLimit"), weight = 0.9f, numeric = true)
                ),
                rows = listOf(
                    LuxTableRow("r1", listOf("Tokyo · JP-01", "14.8 MB/s", "28 ms"), LuxStatusTone.SUCCESS),
                    LuxTableRow("r2", listOf("Singapore · SG-02", "9.2 MB/s", "41 ms"), LuxStatusTone.INFO),
                    LuxTableRow("r3", listOf("Frankfurt · DE-04", "6.4 MB/s", "118 ms"), LuxStatusTone.WARNING)
                )
            )
        }
    }

    LuxCard(modifier = Modifier.fillMaxWidth()) {
        Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2),
                verticalAlignment = Alignment.CenterVertically
            ) {
                LuxButton(
                    text = luxString("confirm"),
                    size = LuxButtonSize.MD,
                    variant = LuxButtonVariant.PRIMARY,
                    onClick = onOpenModal
                )
                LuxButton(
                    text = luxString("more"),
                    size = LuxButtonSize.SM,
                    variant = LuxButtonVariant.SECONDARY,
                    onClick = onOpenSheet
                )
                Box {
                    LuxButton(
                        text = luxString("settings"),
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.SECONDARY,
                        leadingIcon = LuxIconGlyph.MORE,
                        onClick = { onMenuOpenChange(true) }
                    )
                    LuxAdaptiveMenu(
                        expanded = menuOpen,
                        title = luxString("more"),
                        items = listOf(
                            LuxMenuItem("m1", luxString("permReadOnly"), selected = true, icon = LuxIconGlyph.SHIELD_VPN),
                            LuxMenuItem("m2", luxString("permAskApproval"), icon = LuxIconGlyph.SLIDERS),
                            LuxMenuItem("m3", luxString("delete"), destructive = true, icon = LuxIconGlyph.TRASH)
                        ),
                        onDismiss = { onMenuOpenChange(false) },
                        onSelect = { onShowToast(it.label) }
                    )
                }
            }

            LuxDivider()

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s4),
                verticalAlignment = Alignment.CenterVertically
            ) {
                LuxQrCode(
                    payload = "lux://pair/jvs/v2.0/android",
                    size = 104.dp
                )
                Column(
                    modifier = Modifier.weight(1f),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                ) {
                    BasicText(
                        text = luxString("tvScanToPair"),
                        style = LuxTheme.typography.captionMedium.copy(color = LuxTheme.colors.textPrimary)
                    )
                    LuxMarkdownView(
                        markdown = """
                            ### lux-ui v2.0
                            - **${LuxIconCatalog.TOTAL_COUNT}** SVG icons & `30` locales
                            - **0.5dp** hairline · `0` Material3
                        """.trimIndent()
                    )
                }
            }
        }
    }
}
