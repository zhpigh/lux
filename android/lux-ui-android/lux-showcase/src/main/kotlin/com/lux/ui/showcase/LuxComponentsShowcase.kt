// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.showcase

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxAvatar
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxBadgeTone
import com.lux.ui.components.LuxBottomSheet
import com.lux.ui.components.LuxBrandMotion
import com.lux.ui.components.LuxBrandProduct
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCard
import com.lux.ui.components.LuxCardRow
import com.lux.ui.components.LuxConfirmModal
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxIcon
import com.lux.ui.components.LuxIconButton
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxKeycap
import com.lux.ui.components.LuxListCard
import com.lux.ui.components.LuxNumericText
import com.lux.ui.components.LuxProgressBar
import com.lux.ui.components.LuxSegmentedControl
import com.lux.ui.components.LuxStatusDot
import com.lux.ui.components.LuxStatusTone
import com.lux.ui.components.LuxSwitch
import com.lux.ui.components.LuxTextInput
import com.lux.ui.components.LuxThinkingEffortSlider
import com.lux.ui.shell.LuxMasterDetailSplitView
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxBidiLtr
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxIconCatalog
import dev.luxui.tokens.LuxMetrics as GenMetrics
import dev.luxui.tokens.LuxSwitchTone

/**
 * Interactive v2 gallery demonstrating all 22 shared adaptive Compose components,
 * generated SSOT SVG vector icons, dual-semantic switches, and Tablet Master-Detail SplitView (>= 900.dp).
 */
@Composable
fun LuxComponentsShowcase(
    isTablet: Boolean,
    onShowToast: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val locale = LuxTheme.locale
    var segIdx by remember { mutableIntStateOf(0) }
    var filterId by remember { mutableStateOf("all") }
    var thinkingEffort by remember { mutableIntStateOf(2) }
    var switchMono by remember { mutableStateOf(true) }
    var switchGreen by remember { mutableStateOf(true) }
    var switchOff by remember { mutableStateOf(false) }
    var inputText by remember { mutableStateOf("") }
    var menuOpen by remember { mutableStateOf(false) }
    var modalOpen by remember { mutableStateOf(false) }
    var sheetOpen by remember { mutableStateOf(false) }

    val masterPane: @Composable () -> Unit = {
        val gap = if (isTablet) LuxTheme.metrics.s4 else LuxTheme.metrics.s3
        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = LuxTheme.metrics.s4, vertical = gap),
            verticalArrangement = Arrangement.spacedBy(gap)
        ) {
            LuxCard(modifier = Modifier.fillMaxWidth()) {
                Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        BasicText(
                            text = luxString("appearance"),
                            style = LuxTheme.typography.captionMedium.copy(color = LuxTheme.colors.textSecondary)
                        )
                        LuxBadge(text = luxBidiLtr("v2.0 · ${LuxIconCatalog.TOTAL_COUNT} SVG"))
                    }
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        listOf(
                            LuxBrandProduct.JVS,
                            LuxBrandProduct.ORI,
                            LuxBrandProduct.EMO,
                            LuxBrandProduct.FLX,
                            LuxBrandProduct.MGO,
                            LuxBrandProduct.SEN,
                            LuxBrandProduct.NEO
                        ).forEach { prod ->
                            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                LuxBrandMotion(product = prod, size = GenMetrics.buttonMdHeight.dp)
                                BasicText(
                                    text = prod.lowercaseName,
                                    style = LuxTheme.typography.micro.copy(color = LuxTheme.colors.textMuted)
                                )
                            }
                        }
                    }
                }
            }

            LuxListCard {
                LuxCardRow(
                    title = luxString("aiAssistant"),
                    subtitle = luxString("aiAssistantDesc"),
                    leading = { LuxStatusDot(tone = LuxStatusTone.SUCCESS) },
                    trailing = {
                        LuxSwitch(
                            checked = switchGreen,
                            tone = LuxSwitchTone.SEMANTIC_GREEN,
                            onCheckedChange = { switchGreen = it }
                        )
                    }
                )
                LuxCardRow(
                    title = luxString("aiAutoFailover"),
                    subtitle = luxString("aiAutoFailoverDesc"),
                    trailing = {
                        LuxSwitch(
                            checked = switchMono,
                            tone = LuxSwitchTone.MONOCHROME,
                            onCheckedChange = { switchMono = it }
                        )
                    }
                )
                LuxCardRow(
                    title = luxString("launchAtLogin"),
                    subtitle = luxString("launchAtLoginDesc"),
                    showDivider = false,
                    trailing = {
                        LuxSwitch(
                            checked = switchOff,
                            tone = LuxSwitchTone.MONOCHROME,
                            compact = true,
                            onCheckedChange = { switchOff = it }
                        )
                    }
                )
            }

            LuxCard(modifier = Modifier.fillMaxWidth()) {
                Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)) {
                    BasicText(
                        text = luxString("aiThinkingEffort"),
                        style = LuxTheme.typography.captionMedium.copy(color = LuxTheme.colors.textSecondary)
                    )
                    LuxThinkingEffortSlider(
                        levelIndex = thinkingEffort,
                        onLevelChange = { thinkingEffort = it }
                    )
                    LuxDivider()
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                    ) {
                        LuxSegmentedControl(
                            options = listOf(
                                luxString("tabMcp"),
                                luxString("tabCli"),
                                luxString("tabPermissions")
                            ),
                            selectedIndex = segIdx,
                            onSelect = { segIdx = it },
                            modifier = Modifier.weight(1f)
                        )
                        LuxIconButton(
                            glyph = LuxIconGlyph.PLUS,
                            contentDescription = luxString("apply"),
                            onClick = { modalOpen = true }
                        )
                        LuxButton(
                            text = luxString("refresh"),
                            size = LuxButtonSize.SM,
                            variant = LuxButtonVariant.SECONDARY,
                            onClick = { onShowToast(locale.str("done")) }
                        )
                    }
                }
            }

            LuxCard(modifier = Modifier.fillMaxWidth()) {
                Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        listOf("flag.CN", "flag.JP", "flag.SG", "flag.US", "flag.GB", "flag.DE", "flag.AE").forEach { flagKey ->
                            LuxIcon(name = flagKey, size = 16.dp)
                        }
                    }
                    LuxDivider()
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        listOf(
                            "thirdParty.openai",
                            "thirdParty.claude",
                            "thirdParty.gemini",
                            "thirdParty.deepseek",
                            "thirdParty.github",
                            "thirdParty.telegram",
                            "thirdParty.slack"
                        ).forEach { brandKey ->
                            LuxIcon(
                                name = brandKey,
                                size = 18.dp,
                                tint = LuxTheme.colors.textSecondary
                            )
                        }
                    }
                    LuxDivider()
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1 + 2.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            LuxAvatar(initials = "LY", size = 32.dp, channelIconName = "thirdParty.feishu")
                            LuxAvatar(initials = "AI", size = 32.dp, statusTone = LuxStatusTone.SUCCESS)
                            LuxBadge(text = luxString("tvConnected"), tone = LuxBadgeTone.SUCCESS_SOFT)
                        }
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1 + 2.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            LuxKeycap(label = "Ctrl+K")
                            LuxNumericText(text = "28 ms · 14.6 MB/s")
                        }
                    }
                }
            }

            if (!isTablet) {
                LuxShowcaseDetailWidgets(
                    filterId = filterId,
                    onFilterChange = { filterId = it },
                    inputText = inputText,
                    onInputChange = { inputText = it },
                    menuOpen = menuOpen,
                    onMenuOpenChange = { menuOpen = it },
                    onOpenSheet = { sheetOpen = true },
                    onOpenModal = { modalOpen = true },
                    onShowToast = onShowToast
                )
            }
        }
    }

    if (isTablet) {
        LuxMasterDetailSplitView(
            modifier = modifier,
            master = masterPane,
            detail = {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .verticalScroll(rememberScrollState())
                        .padding(LuxTheme.metrics.s4),
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s4)
                ) {
                    LuxShowcaseDetailWidgets(
                        filterId = filterId,
                        onFilterChange = { filterId = it },
                        inputText = inputText,
                        onInputChange = { inputText = it },
                        menuOpen = menuOpen,
                        onMenuOpenChange = { menuOpen = it },
                        onOpenSheet = { sheetOpen = true },
                        onOpenModal = { modalOpen = true },
                        onShowToast = onShowToast
                    )
                }
            }
        )
    } else {
        Box(modifier = modifier.fillMaxSize()) {
            masterPane()
        }
    }

    LuxConfirmModal(
        visible = modalOpen,
        title = luxString("confirm"),
        description = luxString("advResetDefaultsDesc"),
        confirmLabel = luxString("apply"),
        onDismiss = { modalOpen = false },
        onConfirm = { onShowToast(locale.str("done")) }
    )

    LuxBottomSheet(
        visible = sheetOpen,
        title = luxString("more"),
        subtitle = luxString("aboutPrivacy"),
        onDismiss = { sheetOpen = false }
    ) {
        LuxTextInput(
            value = inputText,
            onValueChange = { inputText = it },
            placeholder = luxString("search"),
            leadingIcon = LuxIconGlyph.SEARCH
        )
        LuxProgressBar(progress = 0.72f)
    }
}
