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
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.verticalScroll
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
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.lux.ui.components.LuxCardRow
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxIcon
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxListCard
import com.lux.ui.settings.LuxSettingsSection
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxFormFactors
import dev.luxui.tokens.LuxMetrics as GenMetrics

/**
 * Adaptive Settings Container (v2 Phone vs Tablet Differentiation):
 * - Phone (<600.dp): `< Back` ABOVE Large Title "Settings" (28.sp) + 52.dp Inset Grouped 7-page card
 *   + independent bottom Feedback card -> native Push detail screen.
 * - Tablet/Foldable (>=600.dp): 184.dp draggable settings sidebar (156..260.dp, double-tap reset,
 *   zero footer clutter) + full-bleed opaque right settings canvas.
 */
@Composable
fun LuxSettingsShell(
    activeSection: LuxSettingsSection,
    onSelectSection: (LuxSettingsSection) -> Unit,
    onBackToApp: (() -> Unit)? = null,
    onOpenFeedback: (() -> Unit)? = null,
    initialPhoneInDetail: Boolean = false,
    onPhoneDetailStateChange: ((Boolean) -> Unit)? = null,
    modifier: Modifier = Modifier,
    sectionContent: @Composable (LuxSettingsSection) -> Unit
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val density = LocalDensity.current
    val isRtl = LocalLayoutDirection.current == LayoutDirection.Rtl

    var sidebarWidthDp by remember { mutableFloatStateOf(GenMetrics.settingsSidebarDefaultWidth) }
    var dragging by remember { mutableStateOf(false) }
    var phoneInDetail by remember(initialPhoneInDetail) { mutableStateOf(initialPhoneInDetail) }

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
                        .statusBarsPadding()
                        .verticalScroll(rememberScrollState())
                        .padding(LuxTheme.metrics.s4),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)
                ) {
                    // < Back strictly ABOVE Large Title "Settings" (aligned with iOS root screen)
                    if (onBackToApp != null) {
                        LuxSettingsBackRow(label = luxString("back"), onClick = onBackToApp)
                    }
                    BasicText(
                        text = luxString("settings"),
                        style = typography.display.copy(
                            fontSize = LuxFormFactors.Phone.largeTitleSize.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = colors.textPrimary
                        )
                    )
                    // 52.dp Inset Grouped 7-page card
                    LuxListCard {
                        LuxSettingsSection.entries.forEachIndexed { idx, section ->
                            LuxCardRow(
                                title = luxString(section.titleKey),
                                subtitle = luxString(section.subtitleKey),
                                minHeight = LuxFormFactors.Phone.insetGroupedRowMinHeight.dp,
                                showDivider = idx < LuxSettingsSection.entries.lastIndex,
                                onClick = {
                                    onSelectSection(section)
                                    phoneInDetail = true
                                    onPhoneDetailStateChange?.invoke(true)
                                },
                                leading = {
                                    LuxIcon(
                                        glyph = section.icon,
                                        size = GenMetrics.settingsIconSize.dp,
                                        tint = colors.textSecondary
                                    )
                                },
                                trailing = {
                                    LuxIcon(
                                        glyph = LuxIconGlyph.CHEVRON_RIGHT,
                                        size = (GenMetrics.toolbarIconSize - 2f).dp,
                                        tint = colors.textMuted
                                    )
                                }
                            )
                        }
                    }

                    // Independent bottom Feedback card (aligned with iOS settings root)
                    if (onOpenFeedback != null) {
                        LuxListCard {
                            LuxCardRow(
                                title = luxString("feedback"),
                                minHeight = LuxFormFactors.Phone.insetGroupedRowMinHeight.dp,
                                showDivider = false,
                                onClick = onOpenFeedback,
                                leading = {
                                    LuxIcon(
                                        glyph = LuxIconGlyph.FEEDBACK,
                                        size = GenMetrics.feedbackIconSize.dp,
                                        tint = colors.textSecondary
                                    )
                                },
                                trailing = {
                                    LuxIcon(
                                        glyph = LuxIconGlyph.CHEVRON_RIGHT,
                                        size = (GenMetrics.toolbarIconSize - 2f).dp,
                                        tint = colors.textMuted
                                    )
                                }
                            )
                        }
                    }
                }
            } else {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .background(colors.bgCanvas)
                        .statusBarsPadding()
                ) {
                    LuxSettingsBackRow(
                        label = luxString("settings"),
                        onClick = {
                            phoneInDetail = false
                            onPhoneDetailStateChange?.invoke(false)
                        },
                        modifier = Modifier.padding(
                            horizontal = LuxTheme.metrics.s4,
                            vertical = LuxTheme.metrics.s2
                        )
                    )
                    LuxDivider()
                    Box(modifier = Modifier.weight(1f).fillMaxWidth()) {
                        sectionContent(activeSection)
                    }
                }
            }
        } else {
            Row(
                modifier = Modifier
                    .fillMaxSize()
                    .background(colors.bgSidebar)
                    .statusBarsPadding()
                    .navigationBarsPadding()
            ) {
                // Draggable settings sidebar (184.dp default, 156..260.dp, zero footer clutter)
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
                            label = luxString("back"),
                            onClick = onBackToApp,
                            modifier = Modifier.padding(bottom = LuxTheme.metrics.s2)
                        )
                    }
                    LuxSettingsSection.entries.forEach { section ->
                        LuxSidebarNavRow(
                            label = luxString(section.titleKey),
                            icon = section.icon,
                            selected = section == activeSection,
                            collapsed = false,
                            iconSizeDp = GenMetrics.settingsIconSize,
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
                            .widthIn(max = GenMetrics.contentMaxWidth.dp)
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
            .height(GenMetrics.buttonMdHeight.dp)
            .clickable(onClick = onClick),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)
    ) {
        LuxIcon(
            glyph = LuxIconGlyph.BACK,
            size = GenMetrics.backIconSize.dp,
            tint = colors.textSecondary
        )
        BasicText(
            text = label,
            style = LuxTheme.typography.bodyCompact.copy(color = colors.textSecondary)
        )
    }
}

/** Shared settings page scaffold with fixed non-scrolling header and independently scrollable body. */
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
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = LuxTheme.metrics.s5, vertical = LuxTheme.metrics.s4),
            verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Column(
                    modifier = Modifier.weight(1f),
                    verticalArrangement = Arrangement.spacedBy(2.dp)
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
