// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.settings

import com.lux.ui.components.LuxBrandProduct
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.theme.LuxAppearanceMode
import dev.luxui.tokens.LuxLocaleCatalog
import dev.luxui.tokens.LuxLocaleInfo
import dev.luxui.tokens.LuxStrings

/** The 7 universal settings sections aligned with SSOT & LuxStrings keys. */
enum class LuxSettingsSection(
    val titleKey: String,
    val subtitleKey: String,
    val icon: LuxIconGlyph
) {
    GENERAL("settingsGeneral", "settingsGeneralSubtitle", LuxIconGlyph.GENERAL),
    AI_MODELS("settingsAiModels", "settingsAiModelsSubtitle", LuxIconGlyph.AI_SPARKLE),
    MCP_CLI("settingsMcpCli", "settingsMcpCliSubtitle", LuxIconGlyph.MCP_CLI),
    PERMISSIONS("settingsPermissions", "settingsPermissionsSubtitle", LuxIconGlyph.PERMISSIONS),
    OP_LOG("settingsOpLog", "settingsOpLogSubtitle", LuxIconGlyph.OP_LOG),
    ADVANCED("settingsAdvanced", "settingsAdvancedSubtitle", LuxIconGlyph.ADVANCED),
    ABOUT("settingsAbout", "settingsAboutSubtitle", LuxIconGlyph.ABOUT);

    fun localizedLabel(locale: String): String = LuxStrings.get(locale, titleKey)
}

data class LuxGeneralSettingsState(
    val launchAtBoot: Boolean = true,
    val silentBackgroundStart: Boolean = true,
    val appearanceMode: LuxAppearanceMode = LuxAppearanceMode.SYSTEM,
    val languageCode: String = "system"
)

data class LuxModelAccount(
    val id: String,
    val name: String,
    val provider: String,
    val providerIconKey: String,
    val isLocalTool: Boolean,
    val usedFraction: Float,
    val quotaKey: String,
    val enabled: Boolean = true,
    val models: List<String> = emptyList()
)

data class LuxAiModelsState(
    val aiAssistantEnabled: Boolean = true,
    val selectedModelId: String = "local-codex",
    val activeTab: Int = 0, // 0 = Local Tools, 1 = Cloud Models
    val thinkingEffortLevel: Int = 2, // 0..3 -> Low/Medium/High/Maximum
    val autoFallbackOnQuota: Boolean = true,
    val accounts: List<LuxModelAccount> = defaultLuxModelAccounts()
)

enum class LuxGlobalPermissionLevel(val titleKey: String, val descKey: String) {
    DENY("permDenyAll", "permDenyAllDesc"),
    READ_ONLY("permReadOnly", "permReadOnlyDesc"),
    ASK("permAskApproval", "permAskApprovalDesc"),
    FULL("permFullAccess", "permFullAccessDesc")
}

data class LuxToolAccessRow(
    val id: String,
    val name: String,
    val scopeKey: String,
    val policyKey: String
)

data class LuxMcpCliState(
    val activeTab: Int = 0, // 0 = MCP, 1 = CLI, 2 = Permissions
    val stdioEnabled: Boolean = true,
    val httpEnabled: Boolean = false,
    val cliGroups: Map<String, Boolean> = mapOf(
        "permReadOnly" to true,
        "permAskApproval" to true,
        "opLogHighRisk" to false
    ),
    val globalPermission: LuxGlobalPermissionLevel = LuxGlobalPermissionLevel.ASK,
    val accessRows: List<LuxToolAccessRow> = listOf(
        LuxToolAccessRow("a1", "lux status", "permReadOnly", "permFollowGlobal"),
        LuxToolAccessRow("a2", "lux config", "permAskApproval", "permFollowGlobal"),
        LuxToolAccessRow("a3", "lux export", "opLogHighRisk", "permAskApproval")
    )
)

data class LuxPermissionItem(
    val id: String,
    val title: String,
    val purpose: String,
    val granted: Boolean
)

enum class LuxOpActor(val labelKey: String) {
    HUMAN("opLogHuman"),
    AI("opLogAi"),
    SYSTEM("themeSystem"),
    ERROR("opLogFailed")
}

data class LuxOpLogEntry(
    val id: String,
    val timestamp: String,
    val sourceKey: String,
    val actor: LuxOpActor,
    val summary: String,
    val beforeValue: String,
    val afterValue: String,
    val reversible: Boolean = true,
    val undone: Boolean = false
)

data class LuxAdvancedSettingsState(
    val hardwareAcceleration: Boolean = true,
    val diagnosticLogEnabled: Boolean = false,
    val localSocketPort: String = "17890"
)

data class LuxAboutState(
    val product: LuxBrandProduct = LuxBrandProduct.JVS,
    val version: String = "2.0.0",
    val license: String = "MIT / Apache-2.0",
    val upToDate: Boolean = true
)

/** Pure-Kotlin settings reducers and query helpers backed by generated [LuxLocaleCatalog]. */
object LuxSettingsLogic {

    val supportedLanguages: List<LuxLocaleInfo> = LuxLocaleCatalog.all

    fun languageLabel(code: String, currentLocale: String = "en"): String {
        val norm = LuxLocaleCatalog.normalize(code)
        if (norm == "system") return LuxStrings.get(currentLocale, "languageSystem")
        return supportedLanguages.firstOrNull { it.code == norm }?.nativeName
            ?: LuxStrings.get(currentLocale, "languageSystem")
    }

    /** Pins ungranted permissions at the top per SSOT. */
    fun sortedPermissions(items: List<LuxPermissionItem>): List<LuxPermissionItem> =
        items.sortedBy { it.granted }

    fun filterOpLogs(
        entries: List<LuxOpLogEntry>,
        actorFilter: LuxOpActor?,
        query: String
    ): List<LuxOpLogEntry> {
        val trimmed = query.trim().lowercase()
        return entries.filter { entry ->
            val matchesActor = actorFilter == null || entry.actor == actorFilter
            val matchesQuery = trimmed.isEmpty() ||
                entry.summary.lowercase().contains(trimmed) ||
                entry.sourceKey.lowercase().contains(trimmed) ||
                entry.beforeValue.lowercase().contains(trimmed) ||
                entry.afterValue.lowercase().contains(trimmed)
            matchesActor && matchesQuery
        }
    }

    /** Counts reversible entries occurring after [targetEntryId] for Time Machine preview. */
    fun timeMachineRevertCount(entries: List<LuxOpLogEntry>, targetEntryId: String): Int {
        val index = entries.indexOfFirst { it.id == targetEntryId }
        if (index <= 0) return 0
        return entries.subList(0, index).count { it.reversible && !it.undone }
    }
}

fun defaultLuxModelAccounts(): List<LuxModelAccount> = listOf(
    LuxModelAccount(
        id = "local-codex",
        name = "Claude Code / Local",
        provider = "Anthropic",
        providerIconKey = "thirdParty.claude",
        isLocalTool = true,
        usedFraction = 0.24f,
        quotaKey = "quotaWeekly",
        models = listOf("Sonnet 4", "Opus 4")
    ),
    LuxModelAccount(
        id = "cloud-primary",
        name = "OpenAI Primary",
        provider = "OpenAI",
        providerIconKey = "thirdParty.openai",
        isLocalTool = false,
        usedFraction = 0.84f,
        quotaKey = "quotaMonthlyBudget",
        models = listOf("GPT-5", "o3-mini")
    ),
    LuxModelAccount(
        id = "cloud-gemini",
        name = "Gemini Pro",
        provider = "Google",
        providerIconKey = "thirdParty.gemini",
        isLocalTool = false,
        usedFraction = 0.36f,
        quotaKey = "quotaFiveHour",
        models = listOf("Gemini 2.5 Pro", "Flash")
    )
)

fun defaultLuxPermissions(): List<LuxPermissionItem> = listOf(
    LuxPermissionItem("notifications", "Live Notifications", "Progress capsule and takeover alerts", granted = true),
    LuxPermissionItem("vpn", "VPN Tunnel", "Encrypted routing and throughput monitor", granted = false),
    LuxPermissionItem("camera", "Camera QR", "Pair devices via QR scan", granted = false),
    LuxPermissionItem("overlay", "Floating Overlay", "Edge assistant orb across workspaces", granted = false)
)

fun defaultLuxOpLogs(): List<LuxOpLogEntry> = listOf(
    LuxOpLogEntry(
        id = "op-1",
        timestamp = "14:32:08",
        sourceKey = "settings",
        actor = LuxOpActor.HUMAN,
        summary = "appearance -> dark",
        beforeValue = "system",
        afterValue = "dark"
    ),
    LuxOpLogEntry(
        id = "op-2",
        timestamp = "14:20:15",
        sourceKey = "aiAssistant",
        actor = LuxOpActor.AI,
        summary = "aiAutoFailover -> on",
        beforeValue = "off",
        afterValue = "on"
    ),
    LuxOpLogEntry(
        id = "op-3",
        timestamp = "13:55:02",
        sourceKey = "settingsMcpCli",
        actor = LuxOpActor.ERROR,
        summary = "http 127.0.0.1:17890 timeout",
        beforeValue = "smart",
        afterValue = "smart",
        reversible = false
    )
)
