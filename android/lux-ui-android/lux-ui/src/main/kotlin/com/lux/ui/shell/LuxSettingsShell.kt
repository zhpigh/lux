// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.shell

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxCardRow
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxIcon
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxListCard
import com.lux.ui.settings.LuxSettingsSection
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/**
 * Adaptive Settings Container:
 * - Tablet/Foldable: draggable settings sidebar (default 184.dp, range 156-260.dp, double-tap reset,
 *   minimal footer with NO duplicate feedback/settings/theme strip) + full-bleed opaque main canvas.
 * - Phone: native grouped section list -> detail push screen with Apple-clean borderless back arrow.
 */
@Composable
fun LuxSettingsShell(
    activeSection: LuxSettingsSection,
    onSelectSection: (LuxSettingsSection) -> Unit,
    onBackToApp: (() -> Unit)? = null,
    modifier: Modifier = Modifier,
    sectionContent: @Composable (LuxSettingsSection) -> Unit
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val density = LocalDensity.current
    val isRtl = LocalLayoutDirection.current == LayoutDirection.Rtl

    var sidebarWidthDp by remember { mutableFloatStateOf(LuxTokens.Sidebar.SETTINGS_DEFAULT_DP) }
    var dragging by remember { mutableStateOf(false) }
    var phoneInDetail by remember { mutableStateOf(false) }

    BoxWithConstraints(
        modifier = modifier
            .fillMaxSize()
            .background(colors.bgCanvas)
    ) {
        val isPhone = LuxShellMath.formFactorForWidth(maxWidth.value) == LuxDeviceFormFactor.PHONE
        if (isPhone) {
            if (!phoneInDetail) {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .background(colors.bgCanvasGrouped)
                        .verticalScroll(rememberScrollState())
                        .padding(LuxTheme.metrics.s4),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)
                ) {
                    if (onBackToApp != null) {
                        LuxSettingsBackRow(label = "返回", onClick = onBackToApp)
                    }
                    BasicText(
                        text = "设置",
                        style = typography.pageTitle.copy(color = colors.textPrimary)
                    )
                    LuxListCard {
                        LuxSettingsSection.entries.forEachIndexed { idx, section ->
                            LuxCardRow(
                                title = section.label,
                                showDivider = idx < LuxSettingsSection.entries.lastIndex,
                                onClick = {
                                    onSelectSection(section)
                                    phoneInDetail = true
                                },
                                leading = {
                                    LuxIcon(
                                        glyph = section.icon,
                                        size = LuxTokens.Icons.SETTINGS_DP.dp,
                                        tint = colors.textSecondary,
                                        fillMaskColor = colors.bgCard
                                    )
                                },
                                trailing = {
                                    LuxIcon(
                                        glyph = LuxIconGlyph.CHEVRON_RIGHT,
                                        size = LuxTokens.Icons.COMPACT_DP.dp,
                                        tint = colors.textMuted
                                    )
                                }
                            )
                        }
                    }
                }
            } else {
                Column(modifier = Modifier.fillMaxSize().background(colors.bgCanvas)) {
                    LuxSettingsBackRow(
                        label = "设置",
                        onClick = { phoneInDetail = false },
                        modifier = Modifier.padding(horizontal = LuxTheme.metrics.s4, vertical = LuxTheme.metrics.s2)
                    )
                    LuxDivider()
                    Box(modifier = Modifier.weight(1f).fillMaxWidth()) {
                        sectionContent(activeSection)
                    }
                }
            }
        } else {
            Row(modifier = Modifier.fillMaxSize()) {
                // Draggable settings sidebar (184.dp default, 156-260.dp, zero footer clutter)
                Column(
                    modifier = Modifier
                        .width(sidebarWidthDp.dp)
                        .fillMaxHeight()
                        .background(colors.bgSidebar)
                        .padding(LuxTheme.metrics.s3),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)
                ) {
                    if (onBackToApp != null) {
                        LuxSettingsBackRow(
                            label = "返回",
                            onClick = onBackToApp,
                            modifier = Modifier.padding(bottom = LuxTheme.metrics.s2)
                        )
                    }
                    LuxSettingsSection.entries.forEach { section ->
                        LuxSidebarNavRow(
                            label = section.label,
                            icon = section.icon,
                            selected = section == activeSection,
                            collapsed = false,
                            iconSizeDp = LuxTokens.Icons.SETTINGS_DP,
                            onClick = { onSelectSection(section) }
                        )
                    }
                }

                LuxSidebarResizer(
                    active = dragging,
                    onDragStart = { dragging = true },
                    onDragEnd = { dragging = false },
                    onDoubleTap = { sidebarWidthDp = LuxShellMath.resetSettingsSidebar() },
                    onDragDeltaPx = { deltaPx ->
                        val deltaDp = with(density) { deltaPx.toDp().value }
                        sidebarWidthDp = LuxShellMath.applySettingsSidebarDrag(
                            currentWidthDp = sidebarWidthDp,
                            dragDeltaDp = deltaDp,
                            isRtl = isRtl
                        )
                    }
                )

                // Full-bleed right settings main canvas (#0A0A0A / #FAFAFB)
                Box(
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxHeight()
                        .background(colors.bgCanvas),
                    contentAlignment = Alignment.TopCenter
                ) {
                    Box(
                        modifier = Modifier
                            .widthIn(max = LuxTokens.Sidebar.MAX_CONTENT_WIDTH_DP.dp)
                            .fillMaxSize()
                    ) {
                        sectionContent(activeSection)
                    }
                }
            }
        }
    }
}

@Composable
private fun LuxSettingsBackRow(
    label: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    Row(
        modifier = modifier
            .height(LuxTokens.Heights.BUTTON_MD_DP.dp)
            .clickable(onClick = onClick),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)
    ) {
        LuxIcon(
            glyph = LuxIconGlyph.BACK,
            size = LuxTokens.Icons.BACK_DP.dp,
            tint = colors.textSecondary
        )
        BasicText(
            text = label,
            style = LuxTheme.typography.bodyCompact.copy(color = colors.textSecondary)
        )
    }
}

/**
 * Shared settings page scaffold with fixed non-scrolling header and independently scrollable body.
 */
@Composable
fun LuxSettingsPageScaffold(
    title: String,
    subtitle: String,
    modifier: Modifier = Modifier,
    headerAction: (@Composable () -> Unit)? = null,
    headerExtra: (@Composable () -> Unit)? = null,
    body: @Composable () -> Unit
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography

    Column(
        modifier = modifier
            .fillMaxSize()
            .background(colors.bgCanvas)
    ) {
        // Fixed header (does not scroll with body)
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(
                    horizontal = LuxTheme.metrics.s5,
                    vertical = LuxTheme.metrics.s4
                ),
            verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Column(
                    modifier = Modifier.weight(1f),
                    verticalArrangement = Arrangement.spacedBy(LuxTokens.Spacing.XXS_DP.dp)
                ) {
                    BasicText(
                        text = title,
                        style = typography.pageTitle.copy(color = colors.textPrimary)
                    )
                    BasicText(
                        text = subtitle,
                        style = typography.caption.copy(color = colors.textSecondary)
                    )
                }
                if (headerAction != null) {
                    headerAction()
                }
            }
            if (headerExtra != null) {
                headerExtra()
            }
        }

        LuxDivider()

        // Independently scrolling settings body
        Column(
            modifier = Modifier
                .weight(1f)
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(LuxTheme.metrics.s5),
            verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s4)
        ) {
            body()
        }
    }
}
