// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.showcase

import android.content.Intent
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
import com.lux.ui.components.LuxAdaptiveModal
import com.lux.ui.components.LuxBrandProduct
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxIconGlyph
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
import com.lux.ui.shell.LuxDeviceFormFactor
import com.lux.ui.shell.LuxNavItem
import com.lux.ui.shell.LuxSettingsShell
import com.lux.ui.shell.LuxShell
import com.lux.ui.theme.LuxAppearanceMode
import com.lux.ui.theme.LuxSystemBarsEffect
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.applyLuxSystemBars
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxStringTier

data class ShowcaseLaunchConfig(
    val appearanceMode: LuxAppearanceMode = LuxAppearanceMode.DARK,
    val localeCode: String = "zh-Hans",
    val initialNav: String = "components",
    val initialSettingsSection: LuxSettingsSection = LuxSettingsSection.GENERAL,
    val hideNavigationBar: Boolean = false,
    val nonce: Long = 0L
) {
    companion object {
        fun fromIntent(intent: Intent?): ShowcaseLaunchConfig {
            val state = intent?.getStringExtra("proof_state")?.lowercase()
            val hideNav = intent?.getBooleanExtra("immersive_nav", false) == true
            val n = System.nanoTime()
            return when (state) {
                "dark-zh" -> ShowcaseLaunchConfig(LuxAppearanceMode.DARK, "zh-Hans", "components", hideNavigationBar = hideNav, nonce = n)
                "light-zh" -> ShowcaseLaunchConfig(LuxAppearanceMode.LIGHT, "zh-Hans", "components", hideNavigationBar = hideNav, nonce = n)
                "dark-en" -> ShowcaseLaunchConfig(LuxAppearanceMode.DARK, "en", "components", hideNavigationBar = hideNav, nonce = n)
                "light-en" -> ShowcaseLaunchConfig(LuxAppearanceMode.LIGHT, "en", "components", hideNavigationBar = hideNav, nonce = n)
                "dark-ar-rtl" -> ShowcaseLaunchConfig(LuxAppearanceMode.DARK, "ar", "components", hideNavigationBar = hideNav, nonce = n)
                "settings-dark" -> ShowcaseLaunchConfig(
                    LuxAppearanceMode.DARK,
                    intent.getStringExtra("locale") ?: "zh-Hans",
                    "settings",
                    LuxSettingsSection.GENERAL,
                    hideNavigationBar = hideNav,
                    nonce = n
                )
                else -> ShowcaseLaunchConfig(
                    appearanceMode = when (intent?.getStringExtra("theme")?.lowercase()) {
                        "light" -> LuxAppearanceMode.LIGHT
                        "system" -> LuxAppearanceMode.SYSTEM
                        else -> LuxAppearanceMode.DARK
                    },
                    localeCode = intent?.getStringExtra("locale") ?: "zh-Hans",
                    initialNav = intent?.getStringExtra("nav") ?: "components",
                    hideNavigationBar = hideNav,
                    nonce = n
                )
            }
        }
    }
}

/**
 * Interactive native Android Jetpack Compose Showcase for lux-ui v2.0.
 * Zero MaterialTheme purple wash; supports 6 Gate-6 states via Intent extras.
 */
class LuxShowcaseActivity : ComponentActivity() {

    private var launchConfig by mutableStateOf(ShowcaseLaunchConfig())

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        launchConfig = ShowcaseLaunchConfig.fromIntent(intent)
        applyMonochromeBars(isDark = launchConfig.appearanceMode != LuxAppearanceMode.LIGHT)
        setContent {
            LuxShowcaseApp(
                launchConfig = launchConfig,
                onResolvedDarkChanged = ::applyMonochromeBars
            )
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        launchConfig = ShowcaseLaunchConfig.fromIntent(intent)
    }

    private fun applyMonochromeBars(isDark: Boolean) {
        val style = if (isDark) {
            SystemBarStyle.dark(Color.TRANSPARENT)
        } else {
            SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT)
        }
        enableEdgeToEdge(statusBarStyle = style, navigationBarStyle = style)
        applyLuxSystemBars(window, isDark, hideNavigationBar = launchConfig.hideNavigationBar)
    }
}

@Composable
fun LuxShowcaseApp(
    launchConfig: ShowcaseLaunchConfig = ShowcaseLaunchConfig(),
    onResolvedDarkChanged: (Boolean) -> Unit = {}
) {
    var generalState by remember(launchConfig) {
        mutableStateOf(
            LuxGeneralSettingsState(
                appearanceMode = launchConfig.appearanceMode,
                languageCode = launchConfig.localeCode
            )
        )
    }
    var aiState by remember { mutableStateOf(LuxAiModelsState()) }
    var mcpState by remember { mutableStateOf(LuxMcpCliState()) }
    var permissions by remember { mutableStateOf(defaultLuxPermissions()) }
    var opLogs by remember { mutableStateOf(defaultLuxOpLogs()) }
    var advancedState by remember { mutableStateOf(LuxAdvancedSettingsState()) }
    var aboutState by remember { mutableStateOf(LuxAboutState()) }

    var activeNav by remember(launchConfig) { mutableStateOf(launchConfig.initialNav) }
    var activeSettingsSection by remember(launchConfig) {
        mutableStateOf(launchConfig.initialSettingsSection)
    }
    var phoneSettingsInDetail by remember(launchConfig) { mutableStateOf(false) }
    var feedbackOpen by remember { mutableStateOf(false) }
    var feedbackDraft by remember { mutableStateOf("") }
    var toastMessage by remember { mutableStateOf<String?>(null) }

    LuxTheme(
        appearanceMode = generalState.appearanceMode,
        localeCode = generalState.languageCode
    ) {
        val isDark = LuxTheme.colors.isDark
        val isPhone = LuxTheme.device.isPhone
        val locale = LuxTheme.locale
        LuxSystemBarsEffect(isDark = isDark, hideNavigationBar = launchConfig.hideNavigationBar)
        LaunchedEffect(isDark) { onResolvedDarkChanged(isDark) }

        val tabTier = if (isPhone) LuxStringTier.COMPACT else LuxStringTier.DEFAULT
        val navItems = listOf(
            LuxNavItem("components", luxString("settingsGeneral", tabTier), LuxIconGlyph.HOME),
            LuxNavItem("slots", luxString("settingsAiModels", tabTier), LuxIconGlyph.SLOTS),
            LuxNavItem("settings", luxString("settings", tabTier), LuxIconGlyph.SETTINGS)
        )

        val currentTitle = when (activeNav) {
            "components" -> luxString("settingsGeneral")
            "slots" -> luxString("settingsAiModels")
            else -> luxString("settings")
        }
        val currentSubtitle = when (activeNav) {
            "components" -> luxString("settingsGeneralSubtitle")
            "slots" -> luxString("settingsAiModelsSubtitle")
            else -> null
        }

        val hidePhoneNav = feedbackOpen || (activeNav == "settings" && phoneSettingsInDetail)
        val showPhoneHeader = activeNav != "settings"

        Box(modifier = Modifier.fillMaxSize()) {
            LuxShell(
                product = LuxBrandProduct.JVS,
                navItems = navItems,
                selectedNavId = activeNav,
                onSelectNav = {
                    activeNav = it
                    if (it != "settings") phoneSettingsInDetail = false
                },
                appearanceMode = generalState.appearanceMode,
                onAppearanceChange = { mode ->
                    generalState = generalState.copy(appearanceMode = mode)
                },
                onOpenFeedback = { feedbackOpen = true },
                onOpenSettings = { activeNav = "settings" },
                title = currentTitle,
                subtitle = currentSubtitle,
                showPhoneHeader = showPhoneHeader,
                hidePhoneBottomBar = hidePhoneNav,
                hideTabletRail = activeNav == "settings",
                tabletDefaultCollapsed = true,
                topBarActions = {
                    LuxButton(
                        text = LuxTheme.locale.localeNativeName(generalState.languageCode),
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.SECONDARY,
                        leadingIcon = LuxIconGlyph.TRANSLATE,
                        onClick = {
                            val next = when (generalState.languageCode) {
                                "zh-Hans" -> "en"
                                "en" -> "ar"
                                else -> "zh-Hans"
                            }
                            generalState = generalState.copy(languageCode = next)
                        }
                    )
                    LuxButton(
                        text = when (generalState.appearanceMode) {
                            LuxAppearanceMode.SYSTEM -> luxString("themeSystem")
                            LuxAppearanceMode.LIGHT -> luxString("themeLight")
                            LuxAppearanceMode.DARK -> luxString("themeDark")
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
            ) { formFactor ->
                when (activeNav) {
                    "components" -> LuxComponentsShowcase(
                        isTablet = formFactor == LuxDeviceFormFactor.TABLET_FOLDABLE,
                        onShowToast = { toastMessage = it }
                    )
                    "slots" -> LuxSlotsShowcase(
                        onShowToast = { toastMessage = it }
                    )
                    else -> LuxSettingsShell(
                        activeSection = activeSettingsSection,
                        onSelectSection = { activeSettingsSection = it },
                        onBackToApp = {
                            phoneSettingsInDetail = false
                            activeNav = "components"
                        },
                        onOpenFeedback = { feedbackOpen = true },
                        initialPhoneInDetail = phoneSettingsInDetail,
                        onPhoneDetailStateChange = { phoneSettingsInDetail = it }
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
                                onRefresh = { toastMessage = locale.str("done") },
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
                                    toastMessage = locale.str("undo")
                                },
                                onRestoreToEntry = {
                                    toastMessage = locale.str("done")
                                },
                                onExportLogs = { toastMessage = locale.str("opLogExport") },
                                onClearLogs = {
                                    opLogs = emptyList()
                                    toastMessage = locale.str("opLogClear")
                                }
                            )
                            LuxSettingsSection.ADVANCED -> AdvancedSettingsScreen(
                                state = advancedState,
                                onStateChange = { advancedState = it },
                                onResetDefaults = {
                                    generalState = LuxGeneralSettingsState()
                                    advancedState = LuxAdvancedSettingsState()
                                    toastMessage = locale.str("reset")
                                }
                            )
                            LuxSettingsSection.ABOUT -> AboutSettingsScreen(
                                state = aboutState,
                                onCheckUpdates = {
                                    aboutState = aboutState.copy(upToDate = true)
                                    toastMessage = locale.str("aboutUpToDate")
                                },
                                onOpenProjectHome = { toastMessage = locale.str("aboutSourceCode") }
                            )
                        }
                    }
                }
            }

            // Adaptive feedback modal (Phone: BottomSheet with IME docking; Tablet: 540.dp Form Sheet)
            LuxAdaptiveModal(
                visible = feedbackOpen,
                title = luxString("feedback"),
                subtitle = luxString("aboutPrivacy"),
                onDismiss = { feedbackOpen = false },
                footer = {
                    LuxButton(
                        text = luxString("cancel"),
                        size = LuxButtonSize.MD,
                        variant = LuxButtonVariant.SECONDARY,
                        onClick = { feedbackOpen = false }
                    )
                    LuxButton(
                        text = luxString("confirm"),
                        size = LuxButtonSize.MD,
                        variant = LuxButtonVariant.PRIMARY,
                        enabled = feedbackDraft.isNotBlank(),
                        onClick = {
                            feedbackDraft = ""
                            feedbackOpen = false
                            toastMessage = locale.str("done")
                        }
                    )
                }
            ) {
                LuxTextInput(
                    value = feedbackDraft,
                    onValueChange = { feedbackDraft = it },
                    placeholder = luxString("feedback"),
                    singleLine = false
                )
            }

            LuxToast(
                message = toastMessage.orEmpty(),
                visible = toastMessage != null,
                actionLabel = luxString("undo"),
                onAction = {},
                onDismiss = { toastMessage = null },
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .padding(LuxTheme.metrics.s4)
            )
        }
    }
}
