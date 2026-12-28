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
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxBadgeTone
import com.lux.ui.components.LuxBottomSheet
import com.lux.ui.components.LuxBrandMotion
import com.lux.ui.components.LuxBrandProduct
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxCard
import com.lux.ui.components.LuxConfirmModal
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxIconButton
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxKeycap
import com.lux.ui.components.LuxMenuItem
import com.lux.ui.components.LuxNumericText
import com.lux.ui.components.LuxPopMenu
import com.lux.ui.components.LuxProgressBar
import com.lux.ui.components.LuxSegmentedControl
import com.lux.ui.components.LuxStatusDot
import com.lux.ui.components.LuxStatusTone
import com.lux.ui.components.LuxSwitch
import com.lux.ui.components.LuxTextInput
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/** Interactive gallery demonstrating all 14 core lux-ui Compose components. */
@Composable
fun LuxComponentsShowcase(
    onShowToast: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    var segIdx by remember { mutableIntStateOf(0) }
    var switchStd by remember { mutableStateOf(false) }
    var switchCompact by remember { mutableStateOf(true) }
    var inputText by remember { mutableStateOf("") }
    var menuOpen by remember { mutableStateOf(false) }
    var modalOpen by remember { mutableStateOf(false) }
    var sheetOpen by remember { mutableStateOf(false) }

    Column(
        modifier = modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(LuxTheme.metrics.s4),
        verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s4)
    ) {
        BasicText(
            text = "核心原生组件 (14)",
            style = typography.pageTitle.copy(color = colors.textPrimary)
        )

        // 1. Brand Motion (380ms click)
        LuxCard(modifier = Modifier.fillMaxWidth()) {
            BasicText(
                text = "品牌点击微动效 (380ms · 点击图标触发)",
                style = typography.captionMedium.copy(color = colors.textSecondary)
            )
            Row(
                modifier = Modifier.fillMaxWidth().padding(top = LuxTheme.metrics.s2),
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
                        LuxBrandMotion(product = prod, size = LuxTokens.Heights.BUTTON_MD_DP.dp)
                        BasicText(
                            text = prod.lowercaseName,
                            style = typography.micro.copy(color = colors.textMuted)
                        )
                    }
                }
            }
        }

        // 2. Segmented Control + Toolbar Buttons (strictly 28.dp parity)
        LuxCard(modifier = Modifier.fillMaxWidth()) {
            Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)) {
                BasicText(
                    text = "分段控制器与工具栏等高 (28.dp)",
                    style = typography.captionMedium.copy(color = colors.textSecondary)
                )
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                ) {
                    LuxSegmentedControl(
                        options = listOf("节点", "规则", "日志"),
                        selectedIndex = segIdx,
                        onSelect = { segIdx = it }
                    )
                    LuxIconButton(
                        glyph = LuxIconGlyph.PLUS,
                        contentDescription = "新增",
                        onClick = { onShowToast("已添加新项目") }
                    )
                    LuxButton(
                        text = "刷新",
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.SECONDARY,
                        onClick = { onShowToast("已刷新列表") }
                    )
                }

                LuxDivider()

                Row(
                    horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    LuxButton(
                        text = "主操作 32",
                        size = LuxButtonSize.MD,
                        variant = LuxButtonVariant.PRIMARY,
                        onClick = { modalOpen = true }
                    )
                    LuxButton(
                        text = "次操作 28",
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.SECONDARY,
                        onClick = { sheetOpen = true }
                    )
                    LuxButton(
                        text = "行内 24",
                        size = LuxButtonSize.XS,
                        variant = LuxButtonVariant.SECONDARY,
                        onClick = { onShowToast("行内操作已执行") }
                    )
                }
            }
        }

        // 3. Switches, Status Dots, Progress, Badges & Keycaps
        LuxCard(modifier = Modifier.fillMaxWidth()) {
            Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Row(
                        horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        LuxSwitch(checked = switchStd, onCheckedChange = { switchStd = it })
                        LuxSwitch(
                            checked = switchCompact,
                            compact = true,
                            onCheckedChange = { switchCompact = it }
                        )
                    }
                    Row(
                        horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        LuxStatusDot(tone = LuxStatusTone.SUCCESS)
                        LuxStatusDot(tone = LuxStatusTone.INFO)
                        LuxStatusDot(tone = LuxStatusTone.WARNING, pulsing = true)
                        LuxStatusDot(tone = LuxStatusTone.DANGER)
                    }
                }

                LuxProgressBar(progress = 0.64f)

                Row(
                    horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    LuxBadge(text = "剩 28 分钟", leadingIcon = LuxIconGlyph.CLOCK)
                    LuxBadge(text = "已连接", tone = LuxBadgeTone.SUCCESS_SOFT)
                    LuxKeycap(label = "⌘K")
                    LuxNumericText(text = "28 ms · 373 可用")
                }
            }
        }

        // 4. Calm TextInput & 100% Opaque PopMenu
        LuxCard(modifier = Modifier.fillMaxWidth()) {
            Column(verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)) {
                LuxTextInput(
                    value = inputText,
                    onValueChange = { inputText = it },
                    placeholder = "搜索设置或输入指令…",
                    leadingIcon = LuxIconGlyph.SEARCH
                )
                Box {
                    LuxButton(
                        text = "打开实底弹出菜单",
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.SECONDARY,
                        onClick = { menuOpen = true }
                    )
                    LuxPopMenu(
                        expanded = menuOpen,
                        items = listOf(
                            LuxMenuItem("m1", "智能分流", selected = true, icon = LuxIconGlyph.SHIELD_VPN),
                            LuxMenuItem("m2", "全局代理", icon = LuxIconGlyph.SLOTS),
                            LuxMenuItem("m3", "清空缓存", destructive = true, icon = LuxIconGlyph.ALERT)
                        ),
                        onDismiss = { menuOpen = false },
                        onSelect = { onShowToast("已选择：${it.label}") }
                    )
                }
            }
        }
    }

    LuxConfirmModal(
        visible = modalOpen,
        title = "确认应用此更改？",
        description = "修改将即时生效，并可在操作日志中一键撤销。",
        confirmLabel = "确认修改",
        onDismiss = { modalOpen = false },
        onConfirm = { onShowToast("修改已生效") }
    )

    LuxBottomSheet(
        visible = sheetOpen,
        title = "原生底部面板",
        subtitle = "100% 实底浮层，支持下拉关闭",
        onDismiss = { sheetOpen = false }
    ) {
        BasicText(
            text = "手机端打开底部面板时自动隐藏底部导航栏，保持纯净层级。",
            style = typography.bodyCompact.copy(color = colors.textSecondary)
        )
    }
}
