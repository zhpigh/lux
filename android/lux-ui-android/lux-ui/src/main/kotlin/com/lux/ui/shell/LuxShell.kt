// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.shell

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxBrandMotion
import com.lux.ui.components.LuxBrandProduct
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxIcon
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.theme.LuxAppearanceMode
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

@Immutable
data class LuxNavItem(
    val id: String,
    val label: String,
    val icon: LuxIconGlyph
)

/**
 * Adaptive native Android Shell:
 * - Phone (< 600.dp): clean native top bar + pure neutral bottom TabBar (auto-hides on modal/secondary routes)
 * - Tablet / Large Foldable (>= 600.dp): collapsible 156.dp/72.dp sidebar + draggable resizer +
 *   SSOT footer (Feedback -> Settings -> [System|Light|Dark] or centered 17.dp collapsed cycle button).
 */
@Composable
fun LuxShell(
    product: LuxBrandProduct,
    navItems: List<LuxNavItem>,
    selectedNavId: String,
    onSelectNav: (String) -> Unit,
    appearanceMode: LuxAppearanceMode,
    onAppearanceChange: (LuxAppearanceMode) -> Unit,
    onOpenFeedback: () -> Unit,
    onOpenSettings: () -> Unit,
    modifier: Modifier = Modifier,
    title: String = product.lowercaseName,
    hidePhoneBottomBar: Boolean = false,
    topBarActions: @Composable () -> Unit = {},
    content: @Composable (LuxDeviceFormFactor) -> Unit
) {
    val colors = LuxTheme.colors

    BoxWithConstraints(
        modifier = modifier
            .fillMaxSize()
            .background(colors.bgCanvas)
    ) {
        val formFactor = LuxShellMath.formFactorForWidth(maxWidth.value)
        if (formFactor == LuxDeviceFormFactor.PHONE) {
            LuxPhoneShell(
                product = product,
                title = title,
                navItems = navItems,
                selectedNavId = selectedNavId,
                onSelectNav = onSelectNav,
                hideBottomBar = hidePhoneBottomBar,
                topBarActions = topBarActions,
                content = { content(formFactor) }
            )
        } else {
            LuxTabletShell(
                product = product,
                navItems = navItems,
                selectedNavId = selectedNavId,
                onSelectNav = onSelectNav,
                appearanceMode = appearanceMode,
                onAppearanceChange = onAppearanceChange,
                onOpenFeedback = onOpenFeedback,
                onOpenSettings = onOpenSettings,
                content = { content(formFactor) }
            )
        }
    }
}

@Composable
private fun LuxPhoneShell(
    product: LuxBrandProduct,
    title: String,
    navItems: List<LuxNavItem>,
    selectedNavId: String,
    onSelectNav: (String) -> Unit,
    hideBottomBar: Boolean,
    topBarActions: @Composable () -> Unit,
    content: @Composable () -> Unit
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(colors.bgCanvas)
    ) {
        // Native-style frameless top bar
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .background(colors.bgCanvas)
                .statusBarsPadding()
                .height(LuxTokens.Heights.TOP_BAR_DP.dp)
                .padding(horizontal = LuxTheme.metrics.s4),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
        ) {
            LuxBrandMotion(
                product = product,
                size = LuxTokens.Icons.ORB_MARK_DP.dp
            )
            BasicText(
                text = title,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                style = typography.sectionTitle.copy(color = colors.textPrimary),
                modifier = Modifier.weight(1f)
            )
            topBarActions()
        }
        LuxDivider()

        Box(
            modifier = Modifier
                .weight(1f)
                .fillMaxWidth()
                .background(colors.bgCanvas)
        ) {
            content()
        }

        if (!hideBottomBar && navItems.isNotEmpty()) {
            LuxDivider()
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(if (colors.isDark) colors.bgSidebar else colors.bgCard)
                    .navigationBarsPadding()
                    .height(LuxTokens.Heights.TAB_BAR_DP.dp)
                    .padding(horizontal = LuxTheme.metrics.s2),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceAround
            ) {
                navItems.forEach { item ->
                    val isSelected = item.id == selectedNavId
                    val fg = if (isSelected) colors.textPrimary else colors.textMuted
                    Column(
                        modifier = Modifier
                            .weight(1f)
                            .fillMaxHeight()
                            .semantics {
                                role = Role.Tab
                                selected = isSelected
                            }
                            .clickable { onSelectNav(item.id) },
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.Center
                    ) {
                        LuxIcon(
                            glyph = item.icon,
                            size = LuxTokens.Icons.NAV_DP.dp,
                            tint = fg
                        )
                        Spacer(modifier = Modifier.height(LuxTokens.Spacing.XXS_DP.dp))
                        BasicText(
                            text = item.label,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            style = typography.micro.copy(color = fg)
                        )
                    }
                }
            }
        }
    }
}
