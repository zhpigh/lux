// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.shell

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxBrandMotion
import com.lux.ui.components.LuxBrandProduct
import com.lux.ui.components.LuxIcon
import com.lux.ui.components.LuxIconButton
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxIconSegmentedControl
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxAppearanceMode
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxFormFactors
import dev.luxui.tokens.LuxMetrics as GenMetrics

/**
 * Android Tablet / Unfolded Foldable Shell (>= 600.dp):
 * - Defaults to 72.dp left icon Rail (.ipad-rail) with locked bottom order:
 *   Feedback -> Settings -> Centered Theme Cycle Button (17.5.dp).
 * - Optional expand to 156.dp (118..240.dp draggable with <96.dp snap & RTL inversion).
 */
@Composable
internal fun LuxTabletShell(
    product: LuxBrandProduct,
    navItems: List<LuxNavItem>,
    selectedNavId: String,
    onSelectNav: (String) -> Unit,
    appearanceMode: LuxAppearanceMode,
    onAppearanceChange: (LuxAppearanceMode) -> Unit,
    onOpenFeedback: () -> Unit,
    onOpenSettings: () -> Unit,
    defaultCollapsed: Boolean = true,
    content: @Composable () -> Unit
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val density = LocalDensity.current
    val isRtl = LocalLayoutDirection.current == LayoutDirection.Rtl

    var sidebarWidthDp by remember { mutableFloatStateOf(GenMetrics.sidebarDefaultWidth) }
    var collapsed by remember(defaultCollapsed) { mutableStateOf(defaultCollapsed) }
    var draggingResizer by remember { mutableStateOf(false) }

    val effectiveWidth = if (collapsed) LuxFormFactors.Tablet.railWidth.dp else sidebarWidthDp.dp

    Row(
        modifier = Modifier
            .fillMaxSize()
            .background(colors.bgSidebar)
            .statusBarsPadding()
            .navigationBarsPadding()
    ) {
        // Left Rail (72.dp default) / Expandable Sidebar (156.dp)
        Column(
            modifier = Modifier
                .width(effectiveWidth)
                .fillMaxHeight()
                .background(colors.bgSidebar)
                .padding(
                    horizontal = if (collapsed) LuxTheme.metrics.s2 else LuxTheme.metrics.s3,
                    vertical = LuxTheme.metrics.s3
                )
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(GenMetrics.navItemHeight.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = if (collapsed) Arrangement.Center else Arrangement.SpaceBetween
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                ) {
                    LuxBrandMotion(
                        product = product,
                        size = GenMetrics.orbMarkSize.dp
                    )
                    if (!collapsed) {
                        BasicText(
                            text = product.lowercaseName,
                            maxLines = 1,
                            style = typography.sectionTitle.copy(color = colors.textPrimary)
                        )
                    }
                }
                if (!collapsed) {
                    LuxIconButton(
                        glyph = LuxIconGlyph.SIDEBAR_TOGGLE,
                        contentDescription = luxString("collapseSidebar"),
                        outlined = false,
                        onClick = { collapsed = true }
                    )
                }
            }

            if (collapsed) {
                Box(
                    modifier = Modifier.fillMaxWidth().padding(top = LuxTheme.metrics.s1),
                    contentAlignment = Alignment.Center
                ) {
                    LuxIconButton(
                        glyph = LuxIconGlyph.SIDEBAR_TOGGLE,
                        contentDescription = luxString("expandSidebar"),
                        outlined = false,
                        onClick = {
                            collapsed = false
                            sidebarWidthDp = sidebarWidthDp.coerceAtLeast(GenMetrics.sidebarMinWidth)
                        }
                    )
                }
            }

            Spacer(modifier = Modifier.height(LuxTheme.metrics.s3))

            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1)
            ) {
                navItems.forEach { item ->
                    LuxSidebarNavRow(
                        label = item.label,
                        icon = item.icon,
                        selected = item.id == selectedNavId,
                        collapsed = collapsed,
                        onClick = { onSelectNav(item.id) }
                    )
                }
            }

            // Locked .ipad-rail / .sb-foot order: Feedback -> Settings -> Theme Control
            Column(
                modifier = Modifier.fillMaxWidth(),
                verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                LuxSidebarNavRow(
                    label = luxString("feedback"),
                    icon = LuxIconGlyph.FEEDBACK,
                    selected = false,
                    collapsed = collapsed,
                    iconSizeDp = GenMetrics.feedbackIconSize,
                    onClick = onOpenFeedback
                )
                LuxSidebarNavRow(
                    label = luxString("settings"),
                    icon = LuxIconGlyph.SETTINGS,
                    selected = selectedNavId == "settings",
                    collapsed = collapsed,
                    onClick = onOpenSettings
                )
                Spacer(modifier = Modifier.height(LuxTheme.metrics.s1))
                if (!collapsed) {
                    LuxIconSegmentedControl(
                        glyphs = listOf(
                            LuxIconGlyph.THEME_SYSTEM,
                            LuxIconGlyph.THEME_LIGHT,
                            LuxIconGlyph.THEME_DARK
                        ),
                        contentDescriptions = listOf(
                            luxString("themeSystem"),
                            luxString("themeLight"),
                            luxString("themeDark")
                        ),
                        selectedIndex = appearanceMode.ordinal,
                        onSelect = { idx -> onAppearanceChange(LuxAppearanceMode.entries[idx]) }
                    )
                } else {
                    val themeGlyph = when (appearanceMode) {
                        LuxAppearanceMode.SYSTEM -> LuxIconGlyph.THEME_SYSTEM
                        LuxAppearanceMode.LIGHT -> LuxIconGlyph.THEME_LIGHT
                        LuxAppearanceMode.DARK -> LuxIconGlyph.THEME_DARK
                    }
                    Box(
                        modifier = Modifier.fillMaxWidth(),
                        contentAlignment = Alignment.Center
                    ) {
                        Box(
                            modifier = Modifier
                                .size(GenMetrics.navItemHeight.dp)
                                .clip(RoundedCornerShape(GenMetrics.navItemRadius.dp))
                                .semantics { role = Role.Button }
                                .clickable { onAppearanceChange(appearanceMode.next()) },
                            contentAlignment = Alignment.Center
                        ) {
                            LuxIcon(
                                glyph = themeGlyph,
                                size = GenMetrics.collapsedThemeIconSize.dp,
                                tint = colors.textSecondary,
                                contentDescription = luxString("switchTheme")
                            )
                        }
                    }
                }
            }
        }

        LuxSidebarResizer(
            active = draggingResizer,
            onDragStart = { draggingResizer = true },
            onDragEnd = { draggingResizer = false },
            onDoubleTap = {
                val reset = LuxShellMath.resetMainSidebar()
                sidebarWidthDp = reset.widthDp
                collapsed = reset.collapsed
            },
            onDragDeltaPx = { deltaPx ->
                val deltaDp = with(density) { deltaPx.toDp().value }
                val res = LuxShellMath.applyMainSidebarDrag(
                    currentWidthDp = sidebarWidthDp,
                    currentlyCollapsed = collapsed,
                    dragDeltaDp = deltaDp,
                    isRtl = isRtl
                )
                sidebarWidthDp = res.widthDp
                collapsed = res.collapsed
            }
        )

        Box(
            modifier = Modifier
                .weight(1f)
                .fillMaxHeight()
                .background(colors.bgCanvas)
        ) {
            content()
        }
    }
}

@Composable
internal fun LuxSidebarNavRow(
    label: String,
    icon: LuxIconGlyph,
    selected: Boolean,
    collapsed: Boolean,
    onClick: () -> Unit,
    iconSizeDp: Float = GenMetrics.sidebarIconSize
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val shape = RoundedCornerShape(GenMetrics.navItemRadius.dp)
    val bg = if (selected) colors.navActive else colors.transparent
    val fg = if (selected) colors.textPrimary else colors.textSecondary

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .height(GenMetrics.navItemHeight.dp)
            .clip(shape)
            .background(bg, shape)
            .semantics {
                role = Role.Button
                this.selected = selected
            }
            .clickable(onClick = onClick)
            .padding(horizontal = if (collapsed) 0.dp else GenMetrics.navItemPaddingX.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = if (collapsed) Arrangement.Center else Arrangement.spacedBy(LuxTheme.metrics.s2)
    ) {
        LuxIcon(
            glyph = icon,
            size = iconSizeDp.dp,
            tint = fg,
            contentDescription = if (collapsed) label else null
        )
        if (!collapsed) {
            BasicText(
                text = label,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                style = typography.bodyCompact.copy(color = fg)
            )
        }
    }
}

@Composable
internal fun LuxSidebarResizer(
    active: Boolean,
    onDragStart: () -> Unit,
    onDragEnd: () -> Unit,
    onDoubleTap: () -> Unit,
    onDragDeltaPx: (Float) -> Unit
) {
    val colors = LuxTheme.colors
    Box(
        modifier = Modifier
            .width(GenMetrics.resizerHitWidth.dp)
            .fillMaxHeight()
            .pointerInput(Unit) {
                detectTapGestures(onDoubleTap = { onDoubleTap() })
            }
            .pointerInput(Unit) {
                detectHorizontalDragGestures(
                    onDragStart = { onDragStart() },
                    onDragEnd = { onDragEnd() },
                    onDragCancel = { onDragEnd() },
                    onHorizontalDrag = { _, dragAmount -> onDragDeltaPx(dragAmount) }
                )
            },
        contentAlignment = Alignment.Center
    ) {
        Box(
            modifier = Modifier
                .width(if (active) LuxAndroidSpec.RESIZER_VISUAL_DP.dp else LuxTheme.metrics.hairline)
                .fillMaxHeight()
                .background(if (active) colors.resizerActive else colors.border)
        )
    }
}
