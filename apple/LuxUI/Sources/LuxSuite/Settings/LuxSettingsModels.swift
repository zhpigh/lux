// SPDX-License-Identifier: MIT OR Apache-2.0
// Localized data-driven models for Settings Navigation, General, and AI & Models.

import Foundation
import LuxTokens

public enum LuxSettingsSectionID: Hashable, Identifiable, Sendable {
    case general
    case productModule(id: String, titleKey: String, iconKey: String)
    case aiModels
    case mcpCli
    case permissions
    case opLog
    case advanced
    case about

    public var id: String {
        switch self {
        case .general: return "general"
        case .productModule(let id, _, _): return "module.\(id)"
        case .aiModels: return "ai"
        case .mcpCli: return "mcp"
        case .permissions: return "permissions"
        case .opLog: return "logs"
        case .advanced: return "advanced"
        case .about: return "about"
        }
    }

    public var titleKey: String {
        switch self {
        case .general: return "settingsGeneral"
        case .productModule(_, let titleKey, _): return titleKey
        case .aiModels: return "settingsAiModels"
        case .mcpCli: return "settingsMcpCli"
        case .permissions: return "settingsPermissions"
        case .opLog: return "settingsOpLog"
        case .advanced: return "settingsAdvanced"
        case .about: return "settingsAbout"
        }
    }

    public var iconKey: String {
        switch self {
        case .general: return "settingsGeneral"
        case .productModule(_, _, let iconKey): return iconKey
        case .aiModels: return "settingsAi"
        case .mcpCli: return "settingsMcp"
        case .permissions: return "shield"
        case .opLog: return "settingsLogs"
        case .advanced: return "settingsAdvanced"
        case .about: return "settingsAbout"
        }
    }

    public func localizedTitle(_ locale: LuxLocaleEnv, tier: LuxStringTier = .default) -> String {
        locale.string(titleKey, tier: tier)
    }

    public static let universalSeven: [LuxSettingsSectionID] = [
        .general, .aiModels, .mcpCli, .permissions, .opLog, .advanced, .about,
    ]
}

// MARK: - 1. General Settings

public struct LuxGeneralSettingsState: Equatable, Codable, Sendable {
    public var launchAtLogin: Bool
    public var silentLaunchToTray: Bool
    public var appearance: LuxAppearanceMode
    public var languageCode: String

    public init(
        launchAtLogin: Bool = false,
        silentLaunchToTray: Bool = true,
        appearance: LuxAppearanceMode = .system,
        languageCode: String = "system"
    ) {
        self.launchAtLogin = launchAtLogin
        self.silentLaunchToTray = silentLaunchToTray
        self.appearance = appearance
        self.languageCode = LuxLocaleCatalog.normalize(languageCode)
    }
}

// MARK: - 2. AI & Models Settings

public enum LuxAiTab: String, CaseIterable, Identifiable, Hashable, Sendable {
    case localTools
    case cloudModels

    public var id: String { rawValue }
    public var stringKey: String { self == .localTools ? "aiLocalTools" : "aiCloudModels" }
}

public enum LuxThinkingEffort: Int, CaseIterable, Identifiable, Codable, Sendable {
    case low = 0
    case medium = 1
    case high = 2
    case xhigh = 3

    public var id: Int { rawValue }

    public var stringKey: String {
        switch self {
        case .low: return "aiThinkingLow"
        case .medium: return "aiThinkingMedium"
        case .high: return "aiThinkingHigh"
        case .xhigh: return "aiThinkingXhigh"
        }
    }
}

public struct LuxQuotaDimension: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let labelKey: String
    public let remainingPercent: Int
    public let resetText: String
    public let isRateLimited: Bool

    public init(
        id: String,
        labelKey: String,
        remainingPercent: Int,
        resetText: String,
        isRateLimited: Bool = false
    ) {
        self.id = id
        self.labelKey = labelKey
        self.remainingPercent = max(0, min(100, remainingPercent))
        self.resetText = resetText
        self.isRateLimited = isRateLimited
    }
}

public struct LuxAiAccount: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let displayName: String
    public let subtitle: String
    public var isEnabled: Bool
    public let quotas: [LuxQuotaDimension]

    public init(
        id: String,
        displayName: String,
        subtitle: String,
        isEnabled: Bool = true,
        quotas: [LuxQuotaDimension] = []
    ) {
        self.id = id
        self.displayName = displayName
        self.subtitle = subtitle
        self.isEnabled = isEnabled
        self.quotas = quotas
    }

    public var bottleneckQuota: LuxQuotaDimension? {
        quotas.min { lhs, rhs in
            if lhs.isRateLimited != rhs.isRateLimited { return lhs.isRateLimited }
            return lhs.remainingPercent < rhs.remainingPercent
        }
    }
}

public struct LuxAiProvider: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let name: String
    public let iconKey: String
    public let isLocal: Bool
    public var isEnabled: Bool
    public var accounts: [LuxAiAccount]

    public init(
        id: String,
        name: String,
        iconKey: String = "aiSpark",
        isLocal: Bool,
        isEnabled: Bool = true,
        accounts: [LuxAiAccount] = []
    ) {
        self.id = id
        self.name = name
        self.iconKey = iconKey
        self.isLocal = isLocal
        self.isEnabled = isEnabled
        self.accounts = accounts
    }
}

public struct LuxAiModelsSettingsState: Equatable, Codable, Sendable {
    public var aiAssistantEnabled: Bool
    public var autoFailover: Bool
    public var thinkingEffort: LuxThinkingEffort
    public var providers: [LuxAiProvider]

    public init(
        aiAssistantEnabled: Bool = true,
        autoFailover: Bool = true,
        thinkingEffort: LuxThinkingEffort = .high,
        providers: [LuxAiProvider] = []
    ) {
        self.aiAssistantEnabled = aiAssistantEnabled
        self.autoFailover = autoFailover
        self.thinkingEffort = thinkingEffort
        self.providers = providers
    }
}
