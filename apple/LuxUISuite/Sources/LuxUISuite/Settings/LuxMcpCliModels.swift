// SPDX-License-Identifier: MIT OR Apache-2.0
// Settings state models for MCP & CLI (3-Tab + 4-Level Permissions).

import Foundation

public enum LuxMcpCliTab: String, CaseIterable, Hashable, Sendable {
    case mcp
    case cli
    case permissions

    public var title: String {
        switch self {
        case .mcp: return "MCP"
        case .cli: return "CLI"
        case .permissions: return "权限"
        }
    }
}

/// Canonical 4-level permission hierarchy (sovereign-brain-ui.md §4).
public enum LuxPermissionLevel: String, CaseIterable, Identifiable, Codable, Sendable {
    case denyAll = "deny_all"
    case readOnly = "read_only"
    case askApproval = "ask_approval"
    case fullAccess = "full_access"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .denyAll: return "完全禁止"
        case .readOnly: return "只读权限"
        case .askApproval: return "请求批准"
        case .fullAccess: return "完全访问"
        }
    }

    public var shortDescription: String {
        switch self {
        case .denyAll: return "AI 完全不可见，不可读取也不可操作"
        case .readOnly: return "仅查询状态、诊断与脱敏日志，禁止修改"
        case .askApproval: return "常规读取放行，修改与写入前需你批准"
        case .fullAccess: return "全部已开启能力直接生效，可随时撤销"
        }
    }

    public var detailDescription: String {
        switch self {
        case .denyAll: return "AI 完全不可见，既不能读取也不能执行任何操作。"
        case .readOnly: return "仅允许 AI 读取状态、查询、诊断与导出脱敏日志，禁止任何修改或执行操作。"
        case .askApproval: return "常规读取放行，AI 执行任何修改、控制或写入操作前需经你批准。"
        case .fullAccess: return "允许 AI 自主调用全部已开启能力（10 秒防自锁回滚等高危底线始终生效）。"
        }
    }

    public var requiresWarningAccent: Bool {
        self == .fullAccess
    }
}

/// 5-option resource permission override (followGlobal + 4 levels).
public enum LuxResourcePermissionOverride: String, CaseIterable, Identifiable, Codable, Sendable {
    case followGlobal = "follow_global"
    case denyAll = "deny_all"
    case readOnly = "read_only"
    case askApproval = "ask_approval"
    case fullAccess = "full_access"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .followGlobal: return "跟随全局"
        case .denyAll: return LuxPermissionLevel.denyAll.title
        case .readOnly: return LuxPermissionLevel.readOnly.title
        case .askApproval: return LuxPermissionLevel.askApproval.title
        case .fullAccess: return LuxPermissionLevel.fullAccess.title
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
    public var isConfigured: Bool
    public let configSnippet: String

    public init(id: String, name: String, isConfigured: Bool = false, configSnippet: String) {
        self.id = id
        self.name = name
        self.isConfigured = isConfigured
        self.configSnippet = configSnippet
    }
}

public struct LuxCliCommandItem: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let toolName: String
    public let riskBadge: String?
    public let invocation: String
    public let summary: String
    public var isEnabled: Bool

    public init(
        id: String,
        toolName: String,
        riskBadge: String? = nil,
        invocation: String,
        summary: String,
        isEnabled: Bool = true
    ) {
        self.id = id
        self.toolName = toolName
        self.riskBadge = riskBadge
        self.invocation = invocation
        self.summary = summary
        self.isEnabled = isEnabled
    }
}

public struct LuxCliCommandGroup: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let title: String
    public var isEnabled: Bool
    public var commands: [LuxCliCommandItem]

    public init(id: String, title: String, isEnabled: Bool = true, commands: [LuxCliCommandItem]) {
        self.id = id
        self.title = title
        self.isEnabled = isEnabled
        self.commands = commands
    }
}

public struct LuxResourceAccessEntry: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let name: String
    public let subtitle: String
    public var override: LuxResourcePermissionOverride

    public init(
        id: String,
        name: String,
        subtitle: String,
        override: LuxResourcePermissionOverride = .followGlobal
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.override = override
    }
}

public struct LuxMcpCliSettingsState: Equatable, Codable, Sendable {
    public var stdioEnabled: Bool
    public var httpEnabled: Bool
    public var httpPort: Int
    public var clients: [LuxMcpClientTarget]
    public var cliPathLinked: Bool
    public var cliBinaryName: String
    public var cliGroups: [LuxCliCommandGroup]
    public var globalPermission: LuxPermissionLevel
    public var resources: [LuxResourceAccessEntry]

    public init(
        stdioEnabled: Bool = true,
        httpEnabled: Bool = false,
        httpPort: Int = 39281,
        clients: [LuxMcpClientTarget] = [],
        cliPathLinked: Bool = true,
        cliBinaryName: String = "jvs",
        cliGroups: [LuxCliCommandGroup] = [],
        globalPermission: LuxPermissionLevel = .askApproval,
        resources: [LuxResourceAccessEntry] = []
    ) {
        self.stdioEnabled = stdioEnabled
        self.httpEnabled = httpEnabled
        self.httpPort = httpPort
        self.clients = clients
        self.cliPathLinked = cliPathLinked
        self.cliBinaryName = cliBinaryName
        self.cliGroups = cliGroups
        self.globalPermission = globalPermission
        self.resources = resources
    }
}
