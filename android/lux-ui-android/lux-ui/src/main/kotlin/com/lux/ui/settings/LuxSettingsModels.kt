// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.settings

import com.lux.ui.components.LuxBrandProduct
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.theme.LuxAppearanceMode

/** The 7 universal settings sections aligned with SSOT. */
enum class LuxSettingsSection(val label: String, val icon: LuxIconGlyph) {
    GENERAL("通用", LuxIconGlyph.GENERAL),
    AI_MODELS("AI 与模型", LuxIconGlyph.AI_SPARKLE),
    MCP_CLI("MCP 与 CLI", LuxIconGlyph.MCP_CLI),
    PERMISSIONS("系统权限", LuxIconGlyph.PERMISSIONS),
    OP_LOG("操作日志", LuxIconGlyph.OP_LOG),
    ADVANCED("高级", LuxIconGlyph.ADVANCED),
    ABOUT("关于", LuxIconGlyph.ABOUT)
}

data class LuxLanguageOption(val code: String, val nativeName: String)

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
    val isLocalTool: Boolean,
    val usedFraction: Float,
    val quotaLabel: String,
    val enabled: Boolean = true,
    val models: List<String> = emptyList()
)

data class LuxAiModelsState(
    val aiAssistantEnabled: Boolean = true,
    val selectedModelId: String = "local-codex",
    val activeTab: Int = 0, // 0 = 本机工具, 1 = 云端模型
    val autoFallbackOnQuota: Boolean = true,
    val accounts: List<LuxModelAccount> = defaultLuxModelAccounts()
)

enum class LuxGlobalPermissionLevel(val label: String, val summary: String) {
    DENY("完全禁止", "拒绝外部工具读写"),
    READ_ONLY("只读权限", "仅允许查看状态与列表"),
    ASK("请求批准", "修改前先向你确认（默认）"),
    FULL("完全访问", "自动执行全部操作")
}

data class LuxToolAccessRow(
    val id: String,
    val name: String,
    val scope: String,
    val policy: String // "跟随全局" or explicit level
)

data class LuxMcpCliState(
    val activeTab: Int = 0, // 0 = MCP, 1 = CLI, 2 = 权限
    val stdioEnabled: Boolean = true,
    val httpEnabled: Boolean = false,
    val cliGroups: Map<String, Boolean> = mapOf(
        "查询状态与配置" to true,
        "日常切换与执行" to true,
        "高危系统操作" to false
    ),
    val globalPermission: LuxGlobalPermissionLevel = LuxGlobalPermissionLevel.ASK,
    val accessRows: List<LuxToolAccessRow> = listOf(
        LuxToolAccessRow("a1", "状态读取", "只读", "跟随全局"),
        LuxToolAccessRow("a2", "日常配置", "读写", "跟随全局"),
        LuxToolAccessRow("a3", "隐私与导出", "敏感", "请求批准")
    )
)

data class LuxPermissionItem(
    val id: String,
    val title: String,
    val purpose: String,
    val granted: Boolean
)

enum class LuxOpActor(val label: String) {
    HUMAN("人"),
    AI("AI"),
    SYSTEM("系统"),
    ERROR("异常")
}

data class LuxOpLogEntry(
    val id: String,
    val timestamp: String,
    val source: String,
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
    val version: String = "1.0.0",
    val license: String = "MIT / Apache-2.0",
    val privacyStatement: String = "本地优先 · 不存储任何用户内容",
    val updateStatus: String = "已是最新版本"
)

/** Pure-Kotlin settings reducers and query helpers (unit-tested on JVM). */
object LuxSettingsLogic {

    val supportedLanguages: List<LuxLanguageOption> = listOf(
        LuxLanguageOption("system", "系统"),
        LuxLanguageOption("zh-CN", "简体中文"),
        LuxLanguageOption("zh-TW", "繁體中文"),
        LuxLanguageOption("en", "English"),
        LuxLanguageOption("ja", "日本語"),
        LuxLanguageOption("ko", "한국어"),
        LuxLanguageOption("fr", "Français"),
        LuxLanguageOption("de", "Deutsch"),
        LuxLanguageOption("es", "Español"),
        LuxLanguageOption("pt", "Português"),
        LuxLanguageOption("ru", "Русский"),
        LuxLanguageOption("ar", "العربية")
    )

    fun languageLabel(code: String): String =
        supportedLanguages.firstOrNull { it.code == code }?.nativeName ?: "系统"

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
                entry.source.lowercase().contains(trimmed) ||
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
        name = "本机代码助手",
        provider = "本机工具",
        isLocalTool = true,
        usedFraction = 0.24f,
        quotaLabel = "24% 本周额度",
        models = listOf("默认均衡", "深度思考")
    ),
    LuxModelAccount(
        id = "cloud-primary",
        name = "云端主力账号",
        provider = "OpenAI 兼容",
        isLocalTool = false,
        usedFraction = 0.84f,
        quotaLabel = "84% 本月额度",
        models = listOf("主力对话", "快速摘要")
    )
)

fun defaultLuxPermissions(): List<LuxPermissionItem> = listOf(
    LuxPermissionItem("notifications", "通知与实况更新", "用于显示后台进度胶囊与一键接管提醒", granted = true),
    LuxPermissionItem("vpn", "网络代理通道", "用于建立安全分流连接与实时速率显示", granted = false),
    LuxPermissionItem("camera", "相机扫码", "用于扫描配对二维码与设备绑定", granted = false),
    LuxPermissionItem("overlay", "悬浮窗显示", "用于在屏幕边角轻浮展示助手胶囊", granted = false)
)

fun defaultLuxOpLogs(): List<LuxOpLogEntry> = listOf(
    LuxOpLogEntry(
        id = "op-1",
        timestamp = "14:32:08",
        source = "设置",
        actor = LuxOpActor.HUMAN,
        summary = "将外观切换为「深色」",
        beforeValue = "系统",
        afterValue = "深色"
    ),
    LuxOpLogEntry(
        id = "op-2",
        timestamp = "14:20:15",
        source = "AI 助手",
        actor = LuxOpActor.AI,
        summary = "开启「额度不足自动切换」",
        beforeValue = "关闭",
        afterValue = "开启"
    ),
    LuxOpLogEntry(
        id = "op-3",
        timestamp = "13:55:02",
        source = "网络",
        actor = LuxOpActor.ERROR,
        summary = "连接超时，已保持原有配置",
        beforeValue = "智能分流",
        afterValue = "智能分流",
        reversible = false
    )
)
