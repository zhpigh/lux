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
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.ime
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.tappableElement
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.lux.ui.components.LuxBrandMotion
import com.lux.ui.components.LuxBrandProduct
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxIcon
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.theme.LuxAppearanceMode
import com.lux.ui.theme.LuxTheme
import dev.luxui.tokens.LuxFormFactors
import dev.luxui.tokens.LuxMetrics as GenMetrics

@Immutable
data class LuxNavItem(
    val id: String,
    val label: String,
    val icon: LuxIconGlyph
)

/**
 * Adaptive native Android Shell (v2 4D Form-Factor Differentiation):
 * - Phone (< 600.dp): native Large Title header + locked 52.dp bottom TabBar with 22.dp icons,
 *   10.5.sp labels, 3.dp item gap, and automatic hide on push/sheet/IME soft keyboard.
 * - Tablet / Unfolded Foldable (>= 600.dp): default 72.dp icon Rail (expandable to 156.dp)
 *   + draggable resizer + SSOT footer (Feedback -> Settings -> Theme Control).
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
    subtitle: String? = null,
    showPhoneHeader: Boolean = true,
    hidePhoneBottomBar: Boolean = false,
    hideTabletRail: Boolean = false,
    tabletDefaultCollapsed: Boolean = true,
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
                subtitle = subtitle,
                showHeader = showPhoneHeader,
                navItems = navItems,
                selectedNavId = selectedNavId,
                onSelectNav = onSelectNav,
                hideBottomBar = hidePhoneBottomBar,
                topBarActions = topBarActions,
                content = { content(formFactor) }
            )
        } else if (hideTabletRail) {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(colors.bgCanvas)
            ) {
                content(formFactor)
            }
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
                defaultCollapsed = tabletDefaultCollapsed,
                content = { content(formFactor) }
            )
        }
    }
}

@Composable
private fun LuxPhoneShell(
    product: LuxBrandProduct,
    title: String,
    subtitle: String?,
    showHeader: Boolean,
    navItems: List<LuxNavItem>,
    selectedNavId: String,
    onSelectNav: (String) -> Unit,
    hideBottomBar: Boolean,
    topBarActions: @Composable () -> Unit,
    content: @Composable () -> Unit
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val density = LocalDensity.current
    val imeVisible = WindowInsets.ime.getBottom(density) > 0

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(colors.bgCanvas)
    ) {
        if (showHeader) {
            // Native mobile Large Title header (28.sp Display title + clean top utility row)
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(colors.bgCanvas)
                    .statusBarsPadding()
                    .padding(
                        start = LuxTheme.metrics.s4,
                        end = LuxTheme.metrics.s4,
                        top = LuxTheme.metrics.s2,
                        bottom = LuxTheme.metrics.s3
                    ),
                verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                    ) {
                        LuxBrandMotion(
                            product = product,
                            size = GenMetrics.orbMarkSize.dp
                        )
                        BasicText(
                            text = product.lowercaseName,
                            maxLines = 1,
                            style = typography.captionMedium.copy(color = colors.textSecondary)
                        )
                    }
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                    ) {
                        topBarActions()
                    }
                }
                Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                    BasicText(
                        text = title,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        style = typography.display.copy(
                            fontSize = LuxFormFactors.Phone.largeTitleSize.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = colors.textPrimary
                        )
                    )
                    if (!subtitle.isNullOrEmpty()) {
                        BasicText(
                            text = subtitle,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            style = typography.caption.copy(color = colors.textMuted)
                        )
                    }
                }
            }
            LuxDivider()
        }

        Box(
            modifier = Modifier
                .weight(1f)
                .fillMaxWidth()
                .background(colors.bgCanvas)
        ) {
            content()
        }

        // SSOT Phone Bottom Tab Bar: 52.dp inner tab row strictly ABOVE outer system nav bar inset.
        // Guards 3-button nav bars (tappableElement > 0 -> >= 48.dp) while preserving compact gestural inset.
        if (!hideBottomBar && !imeVisible && navItems.isNotEmpty()) {
            val navBottomPx = WindowInsets.navigationBars.getBottom(density)
            val tappableBottomPx = WindowInsets.tappableElement.getBottom(density)
            val bottomInsetDp = with(density) {
                val raw = maxOf(navBottomPx, tappableBottomPx).toDp()
                if (navBottomPx > 0 || tappableBottomPx > 0) maxOf(raw, GenMetrics.orbDiameter.dp) else raw
            }
            LuxDivider()
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(if (colors.isDark) colors.bgSidebar else colors.bgCard)
                    .padding(bottom = bottomInsetDp)
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(LuxFormFactors.Phone.tabBarHeight.dp)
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
                                size = LuxFormFactors.Phone.tabIconOptical.dp,
                                tint = fg
                            )
                            Spacer(modifier = Modifier.height(LuxFormFactors.Phone.tabItemGap.dp))
                            BasicText(
                                text = item.label,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                                style = typography.micro.copy(
                                    fontSize = LuxFormFactors.Phone.tabLabelSize.sp,
                                    lineHeight = (LuxFormFactors.Phone.tabLabelSize * 1.25f).sp,
                                    color = fg
                                )
                            )
                        }
                    }
                }
            }
        }
    }
}
