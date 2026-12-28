// SPDX-License-Identifier: MIT OR Apache-2.0
// Data-driven configuration & state models for all 7 universal settings pages
// mounted across ori · emo · flx · mgo · sen · jvs · neo.

import Foundation

// MARK: - Settings Navigation Sections

public enum LuxSettingsSectionID: Hashable, Identifiable, Sendable {
    case general
    case productModule(id: String, title: String)
    case aiModels
    case mcpCli
    case permissions
    case opLog
    case advanced
    case about

    public var id: String {
        switch self {
        case .general: return "general"
        case .productModule(let id, _): return "module.\(id)"
        case .aiModels: return "ai"
        case .mcpCli: return "mcp"
        case .permissions: return "permissions"
        case .opLog: return "logs"
        case .advanced: return "advanced"
        case .about: return "about"
        }
    }

    public var title: String {
        switch self {
        case .general: return "通用"
        case .productModule(_, let title): return title
        case .aiModels: return "AI 与模型"
        case .mcpCli: return "MCP 与 CLI"
        case .permissions: return "系统权限"
        case .opLog: return "操作日志"
        case .advanced: return "高级"
        case .about: return "关于"
        }
    }

    public var iconKind: LuxSettingsIconKind {
        switch self {
        case .general: return .general
        case .productModule: return .custom
        case .aiModels: return .aiModels
        case .mcpCli: return .mcpCli
        case .permissions: return .permissions
        case .opLog: return .opLog
        case .advanced: return .advanced
        case .about: return .about
        }
    }
}

// MARK: - 1. General Settings (30 Languages + 3-State Appearance)

public struct LuxLanguageOption: Identifiable, Hashable, Codable, Sendable {
    public let code: String
    public let nativeName: String
    public let isRTL: Bool
    public var id: String { code }

    public init(code: String, nativeName: String, isRTL: Bool = false) {
        self.code = code
        self.nativeName = nativeName
        self.isRTL = isRTL
    }
}

public enum LuxLanguageCatalog {
    /// Exact 30-entry SSOT catalog aligned with `sovereign-i18n-core` & `FLX_LANG_OPTS`.
    public static let all: [LuxLanguageOption] = [
        .init(code: "system", nativeName: "系统"),
        .init(code: "zh-CN", nativeName: "简体中文"),
        .init(code: "zh-TW", nativeName: "繁體中文"),
        .init(code: "en", nativeName: "English"),
        .init(code: "ja", nativeName: "日本語"),
        .init(code: "ko", nativeName: "한국어"),
        .init(code: "fr", nativeName: "Français"),
        .init(code: "de", nativeName: "Deutsch"),
        .init(code: "es", nativeName: "Español"),
        .init(code: "pt", nativeName: "Português"),
        .init(code: "it", nativeName: "Italiano"),
        .init(code: "nl", nativeName: "Nederlands"),
        .init(code: "ru", nativeName: "Русский"),
        .init(code: "uk", nativeName: "Українська"),
        .init(code: "pl", nativeName: "Polski"),
        .init(code: "tr", nativeName: "Türkçe"),
        .init(code: "ar", nativeName: "العربية", isRTL: true),
        .init(code: "fa", nativeName: "فارسی", isRTL: true),
        .init(code: "he", nativeName: "עברית", isRTL: true),
        .init(code: "hi", nativeName: "हिन्दी"),
        .init(code: "th", nativeName: "ไทย"),
        .init(code: "vi", nativeName: "Tiếng Việt"),
        .init(code: "id", nativeName: "Bahasa Indonesia"),
        .init(code: "ms", nativeName: "Bahasa Melayu"),
        .init(code: "sv", nativeName: "Svenska"),
        .init(code: "da", nativeName: "Dansk"),
        .init(code: "nb", nativeName: "Norsk"),
        .init(code: "fi", nativeName: "Suomi"),
        .init(code: "cs", nativeName: "Čeština"),
        .init(code: "el", nativeName: "Ελληνικά")
    ]

    public static func option(for code: String) -> LuxLanguageOption {
        all.first(where: { $0.code == code }) ?? all[0]
    }
}

public struct LuxGeneralSettingsState: Equatable, Codable, Sendable {
    public var launchAtLogin: Bool
    public var silentMenuBarLaunch: Bool
    public var appearance: LuxAppearanceMode
    public var languageCode: String

    public init(
        launchAtLogin: Bool = false,
        silentMenuBarLaunch: Bool = true,
        appearance: LuxAppearanceMode = .system,
        languageCode: String = "system"
    ) {
        self.launchAtLogin = launchAtLogin
        self.silentMenuBarLaunch = silentMenuBarLaunch
        self.appearance = appearance
        self.languageCode = languageCode
    }
}

// MARK: - 2. AI & Models Settings

public enum LuxAiTab: String, CaseIterable, Hashable, Sendable {
    case localTools
    case cloudModels

    public var title: String {
        self == .localTools ? "本机工具" : "云端模型"
    }
}

public enum LuxThinkingDepth: Int, CaseIterable, Identifiable, Codable, Sendable {
    case low = 0
    case medium = 1
    case high = 2
    case xhigh = 3

    public var id: Int { rawValue }

    public var title: String {
        switch self {
        case .low: return "低"
        case .medium: return "中"
        case .high: return "高"
        case .xhigh: return "极高"
        }
    }
}

public enum LuxModelCapability: String, CaseIterable, Identifiable, Codable, Sendable {
    case text
    case reasoning
    case vision
    case audio
    case video
    case imageGen

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .text: return "文本"
        case .reasoning: return "推理"
        case .vision: return "视觉"
        case .audio: return "语音"
        case .video: return "视频"
        case .imageGen: return "生图"
        }
    }

    public var symbolName: String {
        switch self {
        case .text: return "textformat"
        case .reasoning: return "brain"
        case .vision: return "eye"
        case .audio: return "mic"
        case .video: return "video"
        case .imageGen: return "photo"
        }
    }
}

public enum LuxQuotaSeverity: Equatable, Sendable {
    case healthy
    case warning
    case critical

    public static func evaluate(remainingPercent: Int, isRateLimited: Bool = false) -> LuxQuotaSeverity {
        if isRateLimited || remainingPercent <= LuxSuiteTokens.Quota.dangerThresholdPercent {
            return .critical
        }
        if remainingPercent <= LuxSuiteTokens.Quota.warningThresholdPercent {
            return .warning
        }
        return .healthy
    }
}

public struct LuxQuotaDimension: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let label: String
    public let remainingPercent: Int
    public let resetDescription: String
    public let isRateLimited: Bool

    public init(
        id: String,
        label: String,
        remainingPercent: Int,
        resetDescription: String,
        isRateLimited: Bool = false
    ) {
        self.id = id
        self.label = label
        self.remainingPercent = max(0, min(100, remainingPercent))
        self.resetDescription = resetDescription
        self.isRateLimited = isRateLimited
    }

    public var severity: LuxQuotaSeverity {
        LuxQuotaSeverity.evaluate(remainingPercent: remainingPercent, isRateLimited: isRateLimited)
    }
}

public struct LuxAiModelDescriptor: Identifiable, Equatable, Hashable, Codable, Sendable {
    public let id: String
    public let displayName: String
    public let contextWindow: String
    public let capabilities: [LuxModelCapability]

    public init(
        id: String,
        displayName: String,
        contextWindow: String,
        capabilities: [LuxModelCapability]
    ) {
        self.id = id
        self.displayName = displayName
        self.contextWindow = contextWindow
        self.capabilities = capabilities
    }

    public var supportsReasoning: Bool {
        capabilities.contains(.reasoning)
    }
}

public struct LuxAiAccount: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public var displayName: String
    public var subtitle: String
    public var isEnabled: Bool
    public var quotas: [LuxQuotaDimension]
    public var models: [LuxAiModelDescriptor]

    public init(
        id: String,
        displayName: String,
        subtitle: String,
        isEnabled: Bool = true,
        quotas: [LuxQuotaDimension] = [],
        models: [LuxAiModelDescriptor] = []
    ) {
        self.id = id
        self.displayName = displayName
        self.subtitle = subtitle
        self.isEnabled = isEnabled
        self.quotas = quotas
        self.models = models
    }

    /// Tightest quota dimension (bottleneck) drives outer circular quota ring.
    public var bottleneckQuota: LuxQuotaDimension? {
        quotas.min { lhs, rhs in
            if lhs.isRateLimited != rhs.isRateLimited {
                return lhs.isRateLimited
            }
            return lhs.remainingPercent < rhs.remainingPercent
        }
    }
}

public enum LuxCloudProtocol: String, CaseIterable, Identifiable, Codable, Sendable {
    case openAIChat = "OpenAI Chat Completions (/v1/chat/completions)"
    case openAIResponses = "OpenAI Responses (/v1/responses)"
    case anthropicMessages = "Anthropic Messages (/v1/messages)"
    case googleGemini = "Google Gemini 原生"

    public var id: String { rawValue }
}

public struct LuxAiProvider: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let name: String
    public let isLocal: Bool
    public var isInstalledOrConfigured: Bool
    public var isEnabled: Bool
    public var installCommand: String?
    public var officialURL: String?
    public var accounts: [LuxAiAccount]

    public init(
        id: String,
        name: String,
        isLocal: Bool,
        isInstalledOrConfigured: Bool,
        isEnabled: Bool = true,
        installCommand: String? = nil,
        officialURL: String? = nil,
        accounts: [LuxAiAccount] = []
    ) {
        self.id = id
        self.name = name
        self.isLocal = isLocal
        self.isInstalledOrConfigured = isInstalledOrConfigured
        self.isEnabled = isEnabled
        self.installCommand = installCommand
        self.officialURL = officialURL
        self.accounts = accounts
    }

    public var activeAccount: LuxAiAccount? {
        accounts.first(where: \.isEnabled)
    }

    public mutating func reorderAccounts(from source: IndexSet, to destination: Int) {
        let items = source.map { accounts[$0] }
        for index in source.sorted(by: >) {
            accounts.remove(at: index)
        }
        let adjusted = destination - source.filter { $0 < destination }.count
        accounts.insert(contentsOf: items, at: max(0, min(adjusted, accounts.count)))
    }
}

public struct LuxAiModelsSettingsState: Equatable, Codable, Sendable {
    public var aiAssistantEnabled: Bool
    public var autoSwitchOnQuotaExhausted: Bool
    public var selectedProviderID: String
    public var selectedModelID: String
    public var thinkingDepth: LuxThinkingDepth
    public var providers: [LuxAiProvider]

    public init(
        aiAssistantEnabled: Bool = true,
        autoSwitchOnQuotaExhausted: Bool = true,
        selectedProviderID: String = "",
        selectedModelID: String = "",
        thinkingDepth: LuxThinkingDepth = .medium,
        providers: [LuxAiProvider] = []
    ) {
        self.aiAssistantEnabled = aiAssistantEnabled
        self.autoSwitchOnQuotaExhausted = autoSwitchOnQuotaExhausted
        self.selectedProviderID = selectedProviderID
        self.selectedModelID = selectedModelID
        self.thinkingDepth = thinkingDepth
        self.providers = providers
    }

    public var pickerEligibleProviders: [LuxAiProvider] {
        providers.filter { $0.isInstalledOrConfigured && $0.isEnabled && $0.activeAccount != nil }
    }

    public var selectedProvider: LuxAiProvider? {
        providers.first(where: { $0.id == selectedProviderID }) ?? pickerEligibleProviders.first
    }

    public var selectedModel: LuxAiModelDescriptor? {
        guard let provider = selectedProvider else { return nil }
        let models = provider.activeAccount?.models ?? []
        return models.first(where: { $0.id == selectedModelID }) ?? models.first
    }
}
