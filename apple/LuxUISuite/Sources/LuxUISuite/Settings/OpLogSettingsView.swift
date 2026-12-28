// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Page 5: Operation Log & Time Machine (`操作日志`) —
// Fixed header + filter/search bar, optically matched actor icons (`人 / AI / 异常`),
// tabular `HH:MM:SS · source` prefix, collapsible human before/after diff,
// single-item `撤销`, and Time Machine `恢复到此状态` with merged confirmation.

import SwiftUI

public struct OpLogSettingsView: View {
    @Environment(\.luxResolvedTheme) private var theme

    @Binding public var state: LuxOpLogSettingsState
    public let onExportLogs: () -> Void
    public let onClearLogs: () -> Void
    public let onRevertEntry: (LuxOpLogEntry) -> Void
    public let onRestoreTimeMachine: (LuxOpLogEntry) -> Void

    @State private var expandedEntryIDs: Set<String> = []
    @State private var pendingTimeMachineTarget: LuxOpLogEntry?
    @State private var showClearConfirmation = false

    public init(
        state: Binding<LuxOpLogSettingsState>,
        onExportLogs: @escaping () -> Void,
        onClearLogs: @escaping () -> Void,
        onRevertEntry: @escaping (LuxOpLogEntry) -> Void,
        onRestoreTimeMachine: @escaping (LuxOpLogEntry) -> Void
    ) {
        self._state = state
        self.onExportLogs = onExportLogs
        self.onClearLogs = onClearLogs
        self.onRevertEntry = onRevertEntry
        self.onRestoreTimeMachine = onRestoreTimeMachine
    }

    public var body: some View {
        let palette = theme.palette
        let visibleEntries = state.filteredEntries

        LuxSettingsPageScaffold(
            title: "操作日志",
            subtitle: "仅记录本软件的状态变更，隐私信息已自动隐藏。",
            headerAccessory: {
                HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                    LuxActionButton("导出日志", variant: .secondary, size: .sm, action: onExportLogs)
                    Menu("⋯") {
                        Button("清空日志…", role: .destructive) {
                            showClearConfirmation = true
                        }
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                }
            }
        ) {
            filterAndSearchBar(palette: palette)

            if visibleEntries.isEmpty {
                VStack(spacing: LuxSuiteTokens.Spacing.sm) {
                    Text("暂无符合条件的操作记录")
                        .font(.system(size: LuxSuiteTokens.Typography.body))
                        .foregroundStyle(palette.textSecondary.color)
                }
                .frame(maxWidth: .infinity)
                .padding(LuxSuiteTokens.Spacing.xxl)
                .luxCardSurface()
            } else {
                VStack(spacing: .zero) {
                    ForEach(Array(visibleEntries.enumerated()), id: \.element.id) { idx, entry in
                        if idx > 0 { LuxHairlineDivider() }
                        logRow(entry: entry, palette: palette)
                    }
                }
                .luxCardSurface()
            }
        }
        .alert("确认清空全部操作日志？", isPresented: $showClearConfirmation) {
            Button("取消", role: .cancel) {}
            Button("永久清空", role: .destructive, action: onClearLogs)
        } message: {
            Text("清空后将无法通过时间机器回退历史记录，此操作不可撤销。")
        }
        .alert(
            "确认恢复到此状态？",
            isPresented: Binding(
                get: { pendingTimeMachineTarget != nil },
                set: { if !$0 { pendingTimeMachineTarget = nil } }
            ),
            presenting: pendingTimeMachineTarget
        ) { target in
            Button("取消", role: .cancel) { pendingTimeMachineTarget = nil }
            Button("确认恢复") {
                onRestoreTimeMachine(target)
                pendingTimeMachineTarget = nil
            }
        } message: { target in
            let count = state.timeMachineRevertCount(to: target.id)
            Text("将按逆序还原此时间点之后的 \(count) 项变更，并恢复至「\(target.timestampText)」时刻的状态。")
        }
    }

    private func filterAndSearchBar(palette: LuxThemePalette) -> some View {
        let shape = RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.control, style: .continuous)

        return HStack(spacing: LuxSuiteTokens.Spacing.md) {
            LuxSegmentedControl(
                selection: $state.activeFilter,
                items: LuxOpLogFilter.allCases.map { LuxSegmentedItem(value: $0, title: $0.title) }
            )

            Spacer(minLength: LuxSuiteTokens.Spacing.sm)

            HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                    .foregroundStyle(palette.textMuted.color)
                TextField("搜索操作记录…", text: $state.searchQuery)
                    .textFieldStyle(.plain)
                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                    .foregroundStyle(palette.textPrimary.color)
            }
            .padding(.horizontal, LuxSuiteTokens.Spacing.sm)
            .frame(width: LuxSuiteTokens.Metrics.settingsSidebarDefault, height: LuxSuiteTokens.Metrics.controlSM)
            .background(palette.bgCardSecondary.color, in: shape)
            .overlay(shape.strokeBorder(palette.border.color, lineWidth: LuxSuiteTokens.Border.hairlineRetina))
        }
    }

    private func logRow(entry: LuxOpLogEntry, palette: LuxThemePalette) -> some View {
        let isExpanded = expandedEntryIDs.contains(entry.id)

        return VStack(alignment: .leading, spacing: .zero) {
            HStack(spacing: LuxSuiteTokens.Spacing.md) {
                actorBadge(entry: entry, palette: palette)

                VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                    Text(entry.summary)
                        .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                        .foregroundStyle(palette.textPrimary.color)
                        .lineLimit(1)
                    HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                        Text("\(entry.timestampText) · \(entry.source)")
                            .font(.system(size: LuxSuiteTokens.Typography.micro))
                            .foregroundStyle(palette.textMuted.color)
                            .luxTabularDigits()
                        if entry.isError {
                            LuxStatusDot(tone: .danger)
                        }
                    }
                }

                Spacer(minLength: LuxSuiteTokens.Spacing.sm)

                if entry.isReverted {
                    Text("已撤销")
                        .font(.system(size: LuxSuiteTokens.Typography.micro))
                        .foregroundStyle(palette.textMuted.color)
                } else if entry.isReversible {
                    LuxActionButton("撤销", variant: .secondary, size: .xs) {
                        onRevertEntry(entry)
                    }
                }

                Button {
                    if isExpanded { expandedEntryIDs.remove(entry.id) }
                    else { expandedEntryIDs.insert(entry.id) }
                } label: {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: LuxSuiteTokens.Typography.micro))
                        .foregroundStyle(palette.textMuted.color)
                        .frame(width: LuxSuiteTokens.Metrics.controlXS, height: LuxSuiteTokens.Metrics.controlXS)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
            .frame(minHeight: LuxSuiteTokens.Metrics.logRowHeight)

            if isExpanded {
                VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.sm) {
                    HStack(spacing: LuxSuiteTokens.Spacing.md) {
                        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                            Text("修改前：\(entry.beforeValue)")
                                .foregroundStyle(palette.textMuted.color)
                            Text("修改后：\(entry.afterValue)")
                                .foregroundStyle(palette.textPrimary.color)
                        }
                        .font(.system(size: LuxSuiteTokens.Typography.caption))
                        Spacer()
                        LuxActionButton("恢复到此状态", variant: .secondary, size: .xs) {
                            pendingTimeMachineTarget = entry
                        }
                    }
                }
                .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
                .padding(.bottom, LuxSuiteTokens.Spacing.md)
            }
        }
    }

    private func actorBadge(entry: LuxOpLogEntry, palette: LuxThemePalette) -> some View {
        let shape = RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.compact, style: .continuous)
        let bg: Color = entry.actor == .ai ? palette.bgCardHover.color : palette.resizerIdle.color
        let border: Color = entry.actor == .human ? palette.borderStrong.color : palette.resizerIdle.color

        return HStack(spacing: LuxSuiteTokens.Spacing.xxs) {
            if entry.actor == .ai {
                Image(systemName: "sparkles")
                    .font(.system(size: LuxSuiteTokens.Typography.micro))
            }
            Text(entry.actor.badgeTitle)
                .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .medium))
        }
        .foregroundStyle(entry.actor == .system ? palette.textMuted.color : palette.textPrimary.color)
        .frame(minWidth: LuxSuiteTokens.Metrics.badgeMinWidth, minHeight: LuxSuiteTokens.Metrics.controlXS)
        .background(bg, in: shape)
        .overlay(shape.strokeBorder(border, lineWidth: LuxSuiteTokens.Border.hairlineRetina))
    }
}
