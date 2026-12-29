// SPDX-License-Identifier: MIT OR Apache-2.0
// Localized data-driven models for MCP & CLI, System Permissions, Operation Log, and About.

import Foundation
import LuxTokens

// MARK: - 3. MCP & CLI Settings

public enum LuxMcpCliTab: String, CaseIterable, Identifiable, Hashable, Sendable {
    case mcp
    case cli
    case permissions

    public var id: String { rawValue }
    public var stringKey: String {
        switch self {
        case .mcp: return "tabMcp"
        case .cli: return "tabCli"
        case .permissions: return "tabPermissions"
        }
    }
}

public enum LuxPermissionLevel: String, CaseIterable, Identifiable, Codable, Sendable {
    case denyAll = "deny_all"
    case readOnly = "read_only"
    case askApproval = "ask_approval"
    case fullAccess = "full_access"

    public var id: String { rawValue }

    public var titleKey: String {
        switch self {
        case .denyAll: return "permDenyAll"
        case .readOnly: return "permReadOnly"
        case .askApproval: return "permAskApproval"
        case .fullAccess: return "permFullAccess"
        }
    }

    public var descKey: String {
        switch self {
        case .denyAll: return "permDenyAllDesc"
        case .readOnly: return "permReadOnlyDesc"
        case .askApproval: return "permAskApprovalDesc"
        case .fullAccess: return "permFullAccessDesc"
        }
    }
}

public enum LuxResourcePermissionOverride: String, CaseIterable, Identifiable, Codable, Sendable {
    case followGlobal = "follow_global"
    case denyAll = "deny_all"
    case readOnly = "read_only"
    case askApproval = "ask_approval"
    case fullAccess = "full_access"

    public var id: String { rawValue }

    public var titleKey: String {
        switch self {
        case .followGlobal: return "permFollowGlobal"
        case .denyAll: return "permDenyAll"
        case .readOnly: return "permReadOnly"
        case .askApproval: return "permAskApproval"
        case .fullAccess: return "permFullAccess"
        }
    }

    public func effectiveLevel(global: LuxPermissionLevel) -> LuxPermissionLevel {
        switch self {
        case .followGlobal: return global
        case .denyAll: return .denyAll
        case .readOnly: return .readOnly
        case .askApproval: return .askApproval
        case .fullAccess: return .fullAccess
        }
    }
}

public struct LuxMcpClientTarget: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let name: String
    public let iconKey: String
    public var isConfigured: Bool

    public init(id: String, name: String, iconKey: String = "terminal", isConfigured: Bool = false) {
        self.id = id
        self.name = name
        self.iconKey = iconKey
        self.isConfigured = isConfigured
    }
}

public struct LuxResourceAccessEntry: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let name: String
    public var override: LuxResourcePermissionOverride

    public init(id: String, name: String, override: LuxResourcePermissionOverride = .followGlobal) {
        self.id = id
        self.name = name
        self.override = override
    }
}

public struct LuxMcpCliSettingsState: Equatable, Codable, Sendable {
    public var stdioEnabled: Bool
    public var httpEnabled: Bool
    public var httpPort: Int
    public var cliPathLinked: Bool
    public var cliBinaryName: String
    public var clients: [LuxMcpClientTarget]
    public var globalPermission: LuxPermissionLevel
    public var resources: [LuxResourceAccessEntry]

    public init(
        stdioEnabled: Bool = true,
        httpEnabled: Bool = false,
        httpPort: Int = 39281,
        cliPathLinked: Bool = true,
        cliBinaryName: String = "jvs",
        clients: [LuxMcpClientTarget] = [],
        globalPermission: LuxPermissionLevel = .askApproval,
        resources: [LuxResourceAccessEntry] = []
    ) {
        self.stdioEnabled = stdioEnabled
        self.httpEnabled = httpEnabled
        self.httpPort = httpPort
        self.cliPathLinked = cliPathLinked
        self.cliBinaryName = cliBinaryName
        self.clients = clients
        self.globalPermission = globalPermission
        self.resources = resources
    }
}

// MARK: - 4. System Permissions

public struct LuxSystemPermissionItem: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let title: String
    public let iconKey: String
    public var isGranted: Bool

    public init(id: String, title: String, iconKey: String = "shield", isGranted: Bool) {
        self.id = id
        self.title = title
        self.iconKey = iconKey
        self.isGranted = isGranted
    }
}

public struct LuxPermissionsSettingsState: Equatable, Codable, Sendable {
    public var items: [LuxSystemPermissionItem]

    public init(items: [LuxSystemPermissionItem] = []) {
        self.items = items
    }

    public var sortedItems: [LuxSystemPermissionItem] {
        items.sorted { lhs, rhs in
            if lhs.isGranted != rhs.isGranted { return !lhs.isGranted }
            return false
        }
    }
}

// MARK: - 5. Operation Log

public enum LuxOpLogActor: String, CaseIterable, Codable, Sendable {
    case human
    case ai
}

public enum LuxOpLogFilter: String, CaseIterable, Identifiable, Hashable, Codable, Sendable {
    case all
    case human
    case ai
    case highRisk
    case failed

    public var id: String { rawValue }
    public var stringKey: String {
        switch self {
        case .all: return "opLogAll"
        case .human: return "opLogHuman"
        case .ai: return "opLogAi"
        case .highRisk: return "opLogHighRisk"
        case .failed: return "opLogFailed"
        }
    }
}

public struct LuxOpLogEntry: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let timestamp: String
    public let actor: LuxOpLogActor
    public let summary: String
    public let isHighRisk: Bool
    public let isFailed: Bool
    public let isReversible: Bool

    public init(
        id: String,
        timestamp: String,
        actor: LuxOpLogActor,
        summary: String,
        isHighRisk: Bool = false,
        isFailed: Bool = false,
        isReversible: Bool = true
    ) {
        self.id = id
        self.timestamp = timestamp
        self.actor = actor
        self.summary = summary
        self.isHighRisk = isHighRisk
        self.isFailed = isFailed
        self.isReversible = isReversible
    }
}

public struct LuxOpLogSettingsState: Equatable, Codable, Sendable {
    public var entries: [LuxOpLogEntry]
    public var activeFilter: LuxOpLogFilter
    public var searchQuery: String

    public init(
        entries: [LuxOpLogEntry] = [],
        activeFilter: LuxOpLogFilter = .all,
        searchQuery: String = ""
    ) {
        self.entries = entries
        self.activeFilter = activeFilter
        self.searchQuery = searchQuery
    }

    public var filteredEntries: [LuxOpLogEntry] {
        entries.filter { entry in
            let matchFilter: Bool = switch activeFilter {
            case .all: true
            case .human: entry.actor == .human
            case .ai: entry.actor == .ai
            case .highRisk: entry.isHighRisk
            case .failed: entry.isFailed
            }
            guard matchFilter else { return false }
            let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return q.isEmpty || entry.summary.lowercased().contains(q)
        }
    }
}

// MARK: - 7. About Settings

public struct LuxAboutSettingsState: Equatable, Codable, Sendable {
    public let spirit: LuxSpiritKind
    public let version: String
    public let buildNumber: String
    public let license: String
    public let sourceURL: String
    public var isUpToDate: Bool

    public init(
        spirit: LuxSpiritKind = .jvs,
        version: String = "2.0.0",
        buildNumber: String = "200",
        license: String = "MIT / Apache-2.0",
        sourceURL: String = "https://github.com/lux-ui/lux-ui",
        isUpToDate: Bool = true
    ) {
        self.spirit = spirit
        self.version = version
        self.buildNumber = buildNumber
        self.license = license
        self.sourceURL = sourceURL
        self.isUpToDate = isUpToDate
    }
}
