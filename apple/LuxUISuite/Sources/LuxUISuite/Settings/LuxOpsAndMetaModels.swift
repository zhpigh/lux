// SPDX-License-Identifier: MIT OR Apache-2.0
// Settings state models for Permissions, Operation Log (Time Machine), Advanced, and About.

import Foundation

// MARK: - 4. System Permissions Settings

public enum LuxSystemPermissionStatus: String, Codable, Sendable {
    case notDetermined
    case denied
    case granted
    case grantedPendingRestart
}

public struct LuxSystemPermissionItem: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let title: String
    public let purpose: String
    public let privacyPromise: String
    public var status: LuxSystemPermissionStatus
    public let settingsDeepLink: String

    public init(
        id: String,
        title: String,
        purpose: String,
        privacyPromise: String,
        status: LuxSystemPermissionStatus,
        settingsDeepLink: String
    ) {
        self.id = id
        self.title = title
        self.purpose = purpose
        self.privacyPromise = privacyPromise
        self.status = status
        self.settingsDeepLink = settingsDeepLink
    }

    public var isGranted: Bool {
        status == .granted || status == .grantedPendingRestart
    }
}

public struct LuxPermissionsSettingsState: Equatable, Codable, Sendable {
    public var items: [LuxSystemPermissionItem]

    public init(items: [LuxSystemPermissionItem] = []) {
        self.items = items
    }

    /// Ungranted permissions are always sorted to the top for immediate remediation.
    public var sortedItems: [LuxSystemPermissionItem] {
        items.sorted { lhs, rhs in
            if lhs.isGranted != rhs.isGranted {
                return !lhs.isGranted
            }
            return false
        }
    }
}

// MARK: - 5. Operation Log & Time Machine Settings

public enum LuxOpLogActor: String, CaseIterable, Codable, Sendable {
    case human
    case ai
    case system

    public var badgeTitle: String {
        switch self {
        case .human: return "人"
        case .ai: return "AI"
        case .system: return "系统"
        }
    }
}

public enum LuxOpLogFilter: String, CaseIterable, Hashable, Codable, Sendable {
    case all
    case human
    case ai
    case error

    public var title: String {
        switch self {
        case .all: return "全部"
        case .human: return "人"
        case .ai: return "AI"
        case .error: return "异常"
        }
    }
}

public struct LuxOpLogEntry: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let timestampText: String
    public let source: String
    public let actor: LuxOpLogActor
    public let summary: String
    public let beforeValue: String
    public let afterValue: String
    public let isError: Bool
    public let isReversible: Bool
    public var isReverted: Bool
    public let resourceID: String?

    public init(
        id: String,
        timestampText: String,
        source: String,
        actor: LuxOpLogActor,
        summary: String,
        beforeValue: String,
        afterValue: String,
        isError: Bool = false,
        isReversible: Bool = true,
        isReverted: Bool = false,
        resourceID: String? = nil
    ) {
        self.id = id
        self.timestampText = timestampText
        self.source = source
        self.actor = actor
        self.summary = summary
        self.beforeValue = beforeValue
        self.afterValue = afterValue
        self.isError = isError
        self.isReversible = isReversible
        self.isReverted = isReverted
        self.resourceID = resourceID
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
            let matchesFilter: Bool
            switch activeFilter {
            case .all: matchesFilter = true
            case .human: matchesFilter = entry.actor == .human
            case .ai: matchesFilter = entry.actor == .ai
            case .error: matchesFilter = entry.isError
            }
            guard matchesFilter else { return false }
            let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if q.isEmpty { return true }
            return entry.summary.lowercased().contains(q)
                || entry.source.lowercased().contains(q)
                || entry.beforeValue.lowercased().contains(q)
                || entry.afterValue.lowercased().contains(q)
                || (entry.resourceID?.lowercased().contains(q) ?? false)
        }
    }

    /// Number of reversible changes occurring strictly after the target entry (newest-first ordering).
    public func timeMachineRevertCount(to entryID: String) -> Int {
        guard let index = entries.firstIndex(where: { $0.id == entryID }) else { return 0 }
        return entries[..<index].filter { $0.isReversible && !$0.isReverted }.count
    }
}

// MARK: - 6. Advanced & 7. About Settings

public struct LuxAdvancedOption: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public var isEnabled: Bool

    public init(id: String, title: String, subtitle: String, isEnabled: Bool) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.isEnabled = isEnabled
    }
}

public struct LuxAdvancedSettingsState: Equatable, Codable, Sendable {
    public var options: [LuxAdvancedOption]

    public init(options: [LuxAdvancedOption] = []) {
        self.options = options
    }
}

public struct LuxAboutSettingsState: Equatable, Codable, Sendable {
    /// Strictly lowercase product brand name (`ori`, `emo`, `flx`, `mgo`, `sen`, `jvs`, `neo`).
    public let brandName: String
    public let version: String
    public let buildNumber: String
    public let license: String
    public let privacyStatement: String
    public let githubURL: String
    public var updateStatusText: String?

    public init(
        brandName: String,
        version: String,
        buildNumber: String = "",
        license: String = "MIT / Apache-2.0",
        privacyStatement: String = "数据仅保存在你的设备中，不存储任何用户内容。",
        githubURL: String,
        updateStatusText: String? = nil
    ) {
        self.brandName = brandName.lowercased()
        self.version = version
        self.buildNumber = buildNumber
        self.license = license
        self.privacyStatement = privacyStatement
        self.githubURL = githubURL
        self.updateStatusText = updateStatusText
    }
}
