// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import dev.luxui.tokens.LuxMetrics as GenMetrics

@Immutable
data class LuxTableColumn(
    val id: String,
    val title: String,
    val weight: Float = 1f,
    val numeric: Boolean = false
)

@Immutable
data class LuxTableRow(
    val id: String,
    val cells: List<String>,
    val statusTone: LuxStatusTone? = null
)

/**
 * Crisp monochrome hairline data table with tabular numeric columns, RTL alignment,
 * and zero Material elevation wash.
 */
@Composable
fun LuxTable(
    columns: List<LuxTableColumn>,
    rows: List<LuxTableRow>,
    modifier: Modifier = Modifier,
    onRowClick: ((LuxTableRow) -> Unit)? = null
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val shape = RoundedCornerShape(GenMetrics.radiusMd.dp)

    Column(
        modifier = modifier
            .fillMaxWidth()
            .clip(shape)
            .background(colors.bgCard, shape)
            .border(LuxTheme.metrics.hairline, colors.border, shape)
    ) {
        // Table header
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .background(colors.bgCard2)
                .padding(horizontal = LuxTheme.metrics.s3, vertical = LuxTheme.metrics.s2),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
        ) {
            columns.forEach { col ->
                BasicText(
                    text = col.title,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    style = typography.micro.copy(
                        color = colors.textMuted,
                        textAlign = if (col.numeric) TextAlign.End else TextAlign.Start
                    ),
                    modifier = Modifier.weight(col.weight)
                )
            }
        }
        LuxDivider()

        rows.forEachIndexed { idx, row ->
            val clickMod = if (onRowClick != null) Modifier.clickable { onRowClick(row) } else Modifier
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .then(clickMod)
                    .padding(horizontal = LuxTheme.metrics.s3, vertical = LuxTheme.metrics.s2 + 2.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
            ) {
                columns.forEachIndexed { colIdx, col ->
                    val cellText = row.cells.getOrElse(colIdx) { "" }
                    if (colIdx == 0 && row.statusTone != null) {
                        Row(
                            modifier = Modifier.weight(col.weight),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                        ) {
                            LuxStatusDot(tone = row.statusTone)
                            BasicText(
                                text = cellText,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                                style = typography.bodyCompact.copy(color = colors.textPrimary)
                            )
                        }
                    } else if (col.numeric) {
                        LuxNumericText(
                            text = cellText,
                            style = typography.numericCaption.copy(
                                color = colors.textSecondary,
                                textAlign = TextAlign.End
                            ),
                            modifier = Modifier.weight(col.weight)
                        )
                    } else {
                        BasicText(
                            text = cellText,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            style = typography.bodyCompact.copy(
                                color = if (colIdx == 0) colors.textPrimary else colors.textSecondary
                            ),
                            modifier = Modifier.weight(col.weight)
                        )
                    }
                }
            }
            if (idx < rows.lastIndex) {
                LuxDivider(modifier = Modifier.padding(horizontal = LuxTheme.metrics.s3))
            }
        }
    }
}

@Immutable
data class LuxFilterOption(
    val id: String,
    val label: String,
    val count: Int? = null
)

/**
 * Horizontal monochrome FilterBar with 28.dp pill chips and optional leading search input.
 */
@Composable
fun LuxFilterBar(
    options: List<LuxFilterOption>,
    selectedId: String,
    onSelect: (String) -> Unit,
    modifier: Modifier = Modifier,
    searchQuery: String? = null,
    searchPlaceholder: String = "",
    onSearchChange: ((String) -> Unit)? = null
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val chipShape = RoundedCornerShape(GenMetrics.buttonSmRadius.dp)

    Column(
        modifier = modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
    ) {
        if (searchQuery != null && onSearchChange != null) {
            LuxTextInput(
                value = searchQuery,
                onValueChange = onSearchChange,
                placeholder = searchPlaceholder,
                compact = true,
                leadingIcon = LuxIconGlyph.SEARCH
            )
        }
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2),
            verticalAlignment = Alignment.CenterVertically
        ) {
            options.forEach { option ->
                val isSelected = option.id == selectedId
                val bg = if (isSelected) colors.pillActive else colors.bgCard2
                val fg = if (isSelected) colors.pillActiveText else colors.textSecondary
                Row(
                    modifier = Modifier
                        .height(GenMetrics.buttonSmHeight.dp)
                        .clip(chipShape)
                        .background(bg, chipShape)
                        .border(
                            width = LuxTheme.metrics.hairline,
                            color = if (isSelected) colors.transparent else colors.border,
                            shape = chipShape
                        )
                        .semantics {
                            role = Role.Tab
                            selected = isSelected
                        }
                        .clickable { onSelect(option.id) }
                        .padding(horizontal = GenMetrics.buttonSmPaddingX.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)
                ) {
                    BasicText(
                        text = option.label,
                        maxLines = 1,
                        style = typography.captionMedium.copy(color = fg)
                    )
                    if (option.count != null) {
                        Box(
                            modifier = Modifier
                                .clip(RoundedCornerShape(GenMetrics.radiusXs.dp))
                                .padding(horizontal = 2.dp)
                        ) {
                            BasicText(
                                text = option.count.toString(),
                                maxLines = 1,
                                style = typography.micro.copy(
                                    color = if (isSelected) colors.pillActiveText else colors.textMuted,
                                    fontFeatureSettings = LuxAndroidSpec.TABULAR_NUMS_FEATURE
                                )
                            )
                        }
                    }
                }
            }
        }
    }
}
