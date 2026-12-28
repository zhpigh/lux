// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.showcase

import android.graphics.Color
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import com.lux.ui.components.LuxBrandProduct
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxModal
import com.lux.ui.components.LuxTextInput
import com.lux.ui.components.LuxToast
import com.lux.ui.settings.AboutSettingsScreen
import com.lux.ui.settings.AdvancedSettingsScreen
import com.lux.ui.settings.AiModelsSettingsScreen
import com.lux.ui.settings.GeneralSettingsScreen
import com.lux.ui.settings.LuxAboutState
import com.lux.ui.settings.LuxAdvancedSettingsState
import com.lux.ui.settings.LuxAiModelsState
import com.lux.ui.settings.LuxGeneralSettingsState
import com.lux.ui.settings.LuxMcpCliState
import com.lux.ui.settings.LuxSettingsSection
import com.lux.ui.settings.McpCliSettingsScreen
import com.lux.ui.settings.OpLogSettingsScreen
import com.lux.ui.settings.PermissionsSettingsScreen
import com.lux.ui.settings.defaultLuxOpLogs
import com.lux.ui.settings.defaultLuxPermissions
import com.lux.ui.shell.LuxNavItem
import com.lux.ui.shell.LuxSettingsShell
import com.lux.ui.shell.LuxShell
import com.lux.ui.theme.LuxAppearanceMode
import com.lux.ui.theme.LuxTheme

/**
 * Interactive native Android Jetpack Compose Showcase for lux-ui-android.
 * Zero MaterialTheme purple wash; edge-to-edge monochrome system bars.
 */
class LuxShowcaseActivity : ComponentActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        applyMonochromeBars(isDark = true)
        setContent {
            LuxShowcaseApp(onResolvedDarkChanged = ::applyMonochromeBars)
        }
    }

    private fun applyMonochromeBars(isDark: Boolean) {
        val style = if (isDark) {
            SystemBarStyle.dark(Color.TRANSPARENT)
        } else {
            SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT)
        }
        enableEdgeToEdge(statusBarStyle = style, navigationBarStyle = style)
    }
}

@Composable
fun LuxShowcaseApp(
    onResolvedDarkChanged: (Boolean) -> Unit = {}
) {
    var generalState by remember { mutableStateOf(LuxGeneralSettingsState()) }
    var aiState by remember { mutableStateOf(LuxAiModelsState()) }
    var mcpState by remember { mutableStateOf(LuxMcpCliState()) }
    var permissions by remember { mutableStateOf(defaultLuxPermissions()) }
    var opLogs by remember { mutableStateOf(defaultLuxOpLogs()) }
    var advancedState by remember { mutableStateOf(LuxAdvancedSettingsState()) }
    var aboutState by remember { mutableStateOf(LuxAboutState()) }

    var activeNav by remember { mutableStateOf("components") }
    var activeSettingsSection by remember { mutableStateOf(LuxSettingsSection.GENERAL) }
    var feedbackOpen by remember { mutableStateOf(false) }
    var feedbackDraft by remember { mutableStateOf("") }
    var toastMessage by remember { mutableStateOf<String?>(null) }

    val navItems = remember {
        listOf(
            LuxNavItem("components", "组件", LuxIconGlyph.HOME),
            LuxNavItem("slots", "业务槽", LuxIconGlyph.SLOTS),
            LuxNavItem("settings", "设置", LuxIconGlyph.SETTINGS)
        )
    }

    LuxTheme(appearanceMode = generalState.appearanceMode) {
        val isDark = LuxTheme.colors.isDark
        LaunchedEffect(isDark) { onResolvedDarkChanged(isDark) }

        Box(modifier = Modifier.fillMaxSize()) {
            LuxShell(
                product = LuxBrandProduct.JVS,
                navItems = navItems,
                selectedNavId = activeNav,
                onSelectNav = { activeNav = it },
                appearanceMode = generalState.appearanceMode,
                onAppearanceChange = { mode ->
                    generalState = generalState.copy(appearanceMode = mode)
                },
                onOpenFeedback = { feedbackOpen = true },
                onOpenSettings = { activeNav = "settings" },
                hidePhoneBottomBar = feedbackOpen,
                topBarActions = {
                    LuxButton(
                        text = when (generalState.appearanceMode) {
                            LuxAppearanceMode.SYSTEM -> "系统"
                            LuxAppearanceMode.LIGHT -> "浅色"
                            LuxAppearanceMode.DARK -> "深色"
                        },
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.SECONDARY,
                        onClick = {
                            generalState = generalState.copy(
                                appearanceMode = generalState.appearanceMode.next()
                            )
                        }
                    )
                }
            ) {
                when (activeNav) {
                    "components" -> LuxComponentsShowcase(
                        onShowToast = { toastMessage = it }
                    )
                    "slots" -> LuxSlotsShowcase(
                        onShowToast = { toastMessage = it }
                    )
                    else -> LuxSettingsShell(
                        activeSection = activeSettingsSection,
                        onSelectSection = { activeSettingsSection = it },
                        onBackToApp = { activeNav = "components" }
                    ) { section ->
                        when (section) {
                            LuxSettingsSection.GENERAL -> GeneralSettingsScreen(
                                state = generalState,
                                onStateChange = { generalState = it }
                            )
                            LuxSettingsSection.AI_MODELS -> AiModelsSettingsScreen(
                                state = aiState,
                                onStateChange = { aiState = it }
                            )
                            LuxSettingsSection.MCP_CLI -> McpCliSettingsScreen(
                                state = mcpState,
                                onStateChange = { mcpState = it },
                                onJumpToOpLog = { activeSettingsSection = LuxSettingsSection.OP_LOG }
                            )
                            LuxSettingsSection.PERMISSIONS -> PermissionsSettingsScreen(
                                permissions = permissions,
                                onRefresh = { toastMessage = "已刷新系统权限状态" },
                                onRequestPermission = { target ->
                                    permissions = permissions.map {
                                        if (it.id == target.id) it.copy(granted = true) else it
                                    }
                                }
                            )
                            LuxSettingsSection.OP_LOG -> OpLogSettingsScreen(
                                entries = opLogs,
                                onUndoEntry = { target ->
                                    opLogs = opLogs.map {
                                        if (it.id == target.id) it.copy(undone = true) else it
                                    }
                                    toastMessage = "已撤销：${target.summary}"
                                },
                                onRestoreToEntry = { target ->
                                    toastMessage = "已恢复至 ${target.timestamp} 状态"
                                },
                                onExportLogs = { toastMessage = "已导出脱敏操作日志" },
                                onClearLogs = {
                                    opLogs = emptyList()
                                    toastMessage = "已清空操作日志"
                                }
                            )
                            LuxSettingsSection.ADVANCED -> AdvancedSettingsScreen(
                                state = advancedState,
                                onStateChange = { advancedState = it },
                                onResetDefaults = {
                                    generalState = LuxGeneralSettingsState()
                                    advancedState = LuxAdvancedSettingsState()
                                    toastMessage = "已恢复全部默认设置"
                                }
                            )
                            LuxSettingsSection.ABOUT -> AboutSettingsScreen(
                                state = aboutState,
                                onCheckUpdates = {
                                    aboutState = aboutState.copy(updateStatus = "刚刚检查 · 已是最新")
                                },
                                onOpenProjectHome = { toastMessage = "正在打开开源项目主页" }
                            )
                        }
                    }
                }
            }

            // 1-step feedback modal
            LuxModal(
                visible = feedbackOpen,
                title = "问题与建议",
                subtitle = "用一句话描述你的问题或想法，自动附带脱敏诊断信息。",
                onDismiss = { feedbackOpen = false },
                footer = {
                    LuxButton(
                        text = "取消",
                        size = LuxButtonSize.MD,
                        variant = LuxButtonVariant.SECONDARY,
                        onClick = { feedbackOpen = false }
                    )
                    LuxButton(
                        text = "发送反馈",
                        size = LuxButtonSize.MD,
                        variant = LuxButtonVariant.PRIMARY,
                        enabled = feedbackDraft.isNotBlank(),
                        onClick = {
                            feedbackDraft = ""
                            feedbackOpen = false
                            toastMessage = "已收到你的反馈"
                        }
                    )
                }
            ) {
                LuxTextInput(
                    value = feedbackDraft,
                    onValueChange = { feedbackDraft = it },
                    placeholder = "写下遇到的问题或改进建议…",
                    singleLine = false
                )
            }

            LuxToast(
                message = toastMessage.orEmpty(),
                visible = toastMessage != null,
                actionLabel = "撤销",
                onAction = {},
                onDismiss = { toastMessage = null },
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .padding(LuxTheme.metrics.s4)
            )
        }
    }
}
