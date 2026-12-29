// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Page 4 (System Permissions) & Page 5 (Operation Log / Time Machine).
// 100% localized via LuxStrings, zero hardcoded CJK.

import LuxCore
import LuxTokens
import SwiftUI

public struct PermissionsSettingsView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale

    @Binding public var state: LuxPermissionsSettingsState
    public let onOpenSystemSettings: ((LuxSystemPermissionItem) -> Void)?

    public init(
        state: Binding<LuxPermissionsSettingsState>,
        onOpenSystemSettings: ((LuxSystemPermissionItem) -> Void)? = nil
    ) {
        self._state = state
        self.onOpenSystemSettings = onOpenSystemSettings
    }

    public var body: some View {
        let p = theme.palette
        let items = state.sortedItems

        LuxSettingsPageScaffold(
            title: locale.string("settingsPermissions"),
            subtitle: locale.string("settingsPermissionsSubtitle")
        ) {
            LuxCard(padding: 0) {
                VStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                        HStack(spacing: CGFloat(LuxMetrics.space3)) {
                            LuxIcon(item.iconKey, role: .sidebar, color: p.textSecondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.title)
                                    .font(LuxTypography.body.font())
                                    .fontWeight(.medium)
                                    .foregroundStyle(p.textPrimary.swiftUIColor)
                                Text(locale.string(item.isGranted ? "permGranted" : "permNotGranted"))
                                    .font(LuxTypography.caption.font())
                                    .foregroundStyle((item.isGranted ? p.statusSuccess : p.statusWarning).swiftUIColor)
                            }
                            Spacer()
                            if item.isGranted {
                                LuxBadge(locale.string("permGranted"), tone: .success, iconKey: "check")
                            } else {
                                LuxButton(
                                    locale.string("permOpenSystemSettings"),
                                    iconKey: "externalLink",
                                    variant: .secondary,
                                    size: .sm
                                ) {
                                    onOpenSystemSettings?(item)
                                }
                            }
                        }
                        .padding(.horizontal, CGFloat(LuxMetrics.space4))
                        .padding(.vertical, CGFloat(LuxMetrics.space3))

                        if idx < items.count - 1 {
                            LuxHairlineDivider().padding(.horizontal, CGFloat(LuxMetrics.space4))
                        }
                    }
                }
            }
        }
    }
}

public struct OpLogSettingsView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale

    @Binding public var state: LuxOpLogSettingsState
    public let onRestore: ((LuxOpLogEntry) -> Void)?
    public let onExport: (() -> Void)?
    public let onClear: (() -> Void)?

    public init(
        state: Binding<LuxOpLogSettingsState>,
        onRestore: ((LuxOpLogEntry) -> Void)? = nil,
        onExport: (() -> Void)? = nil,
        onClear: (() -> Void)? = nil
    ) {
        self._state = state
        self.onRestore = onRestore
        self.onExport = onExport
        self.onClear = onClear
    }

    public var body: some View {
        let p = theme.palette
        let chips = LuxOpLogFilter.allCases.map { f in
            LuxFilterChip(id: f.rawValue, label: locale.string(f.stringKey))
        }
        let selectedChipID = Binding<String>(
            get: { state.activeFilter.rawValue },
            set: { state.activeFilter = LuxOpLogFilter(rawValue: $0) ?? .all }
        )

        LuxSettingsPageScaffold(
            title: locale.string("settingsOpLog"),
            subtitle: locale.string("settingsOpLogSubtitle"),
            headerAccessory: {
                HStack(spacing: CGFloat(LuxMetrics.space2)) {
                    LuxButton(locale.string("opLogExport"), iconKey: "export", variant: .secondary, size: .sm) {
                        onExport?()
                    }
                    LuxButton(locale.string("opLogClear"), iconKey: "trash", variant: .ghost, size: .sm) {
                        onClear?()
                    }
                }
            }
        ) {
            LuxSearchField(query: $state.searchQuery)
            LuxFilterBar(chips: chips, selectedID: selectedChipID)

            LuxCard(padding: 0) {
                VStack(spacing: 0) {
                    let rows = state.filteredEntries
                    ForEach(Array(rows.enumerated()), id: \.element.id) { idx, entry in
                        HStack(spacing: CGFloat(LuxMetrics.space3)) {
                            LuxBadge(
                                locale.string(entry.actor == .ai ? "opLogAi" : "opLogHuman"),
                                tone: entry.isFailed ? .danger : (entry.isHighRisk ? .warning : .neutral)
                            )
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.summary)
                                    .font(LuxTypography.body.font())
                                    .foregroundStyle(p.textPrimary.swiftUIColor)
                                    .lineLimit(1)
                                Text(locale.bidiIsolateLtr(entry.timestamp))
                                    .font(LuxTypography.micro.font())
                                    .foregroundStyle(p.textMuted.swiftUIColor)
                                    .luxTabularDigits()
                            }
                            Spacer()
                            if entry.isReversible {
                                LuxButton(locale.string("opLogRestorePoint"), iconKey: "undo", variant: .ghost, size: .xs) {
                                    onRestore?(entry)
                                }
                            }
                        }
                        .padding(.horizontal, CGFloat(LuxMetrics.space4))
                        .padding(.vertical, CGFloat(LuxMetrics.space3))

                        if idx < rows.count - 1 {
                            LuxHairlineDivider().padding(.horizontal, CGFloat(LuxMetrics.space4))
                        }
                    }
                }
            }
        }
    }
}
