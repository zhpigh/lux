// SPDX-License-Identifier: MIT OR Apache-2.0
// Permissions Tab for MCP & CLI: 4-column equal-width radio cards (NO .seg),
// 10s anti-lockout banner, collapsible 4-column matrix, and 4-column resource access table.

import SwiftUI

struct McpPermissionsTabView: View {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    @Binding var state: LuxMcpCliSettingsState
    let onOpenResourceLog: ((String) -> Void)?

    @State private var showPermissionMatrix = false
    @State private var pendingRevertFromLevel: LuxPermissionLevel?
    @State private var antiLockoutRemainingSeconds: Int = 0

    var body: some View {
        let palette = theme.palette
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: LuxSuiteTokens.Spacing.sm),
            count: LuxPermissionLevel.allCases.count
        )

        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.lg) {
            VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.md) {
                Text("全局默认权限")
                    .font(.system(size: LuxSuiteTokens.Typography.body, weight: .semibold))
                    .foregroundStyle(palette.textPrimary.color)

                LazyVGrid(columns: columns, spacing: LuxSuiteTokens.Spacing.sm) {
                    ForEach(LuxPermissionLevel.allCases) { level in
                        permissionLevelCard(level: level, palette: palette)
                    }
                }

                Text(state.globalPermission.detailDescription)
                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                    .foregroundStyle(palette.textSecondary.color)

                if antiLockoutRemainingSeconds > 0, let previous = pendingRevertFromLevel {
                    antiLockoutBanner(previous: previous, palette: palette)
                }

                Button { showPermissionMatrix.toggle() } label: {
                    Text(showPermissionMatrix ? "▾ 权限说明" : "▸ 权限说明")
                        .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .medium))
                        .foregroundStyle(palette.textMuted.color)
                }
                .buttonStyle(.plain)

                if showPermissionMatrix {
                    permissionMatrixTable(palette: palette)
                }
            }
            .padding(LuxSuiteTokens.Spacing.lg)
            .luxCardSurface()

            resourceAccessTable(palette: palette)
        }
    }

    private func permissionLevelCard(level: LuxPermissionLevel, palette: LuxThemePalette) -> some View {
        let isSelected = state.globalPermission == level
        let hairline = LuxHairline.width(for: displayScale)
        let shape = RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.sm, style: .continuous)

        return Button { selectGlobalPermission(level) } label: {
            VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xs) {
                HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                    Circle()
                        .strokeBorder(
                            isSelected ? palette.textPrimary.color : palette.borderStrong.color,
                            lineWidth: LuxSuiteTokens.Border.hairlineStandard
                        )
                        .background(
                            Circle()
                                .fill(isSelected ? palette.textPrimary.color : palette.resizerIdle.color)
                                .padding(LuxSuiteTokens.Spacing.xxs)
                        )
                        .frame(width: LuxSuiteTokens.Spacing.md, height: LuxSuiteTokens.Spacing.md)

                    Text(level.title)
                        .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .semibold))
                        .foregroundStyle(
                            level.requiresWarningAccent && isSelected
                                ? palette.statusWarning.color
                                : palette.textPrimary.color
                        )
                        .lineLimit(1)
                }
                Text(level.shortDescription)
                    .font(.system(size: LuxSuiteTokens.Typography.micro))
                    .foregroundStyle(palette.textMuted.color)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(LuxSuiteTokens.Spacing.md)
            .background(
                isSelected ? palette.navActive.color : palette.bgCardSecondary.color,
                in: shape
            )
            .overlay(
                shape.strokeBorder(
                    isSelected ? palette.borderStrong.color : palette.border.color,
                    lineWidth: hairline
                )
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func antiLockoutBanner(previous: LuxPermissionLevel, palette: LuxThemePalette) -> some View {
        HStack(spacing: LuxSuiteTokens.Spacing.md) {
            LuxStatusDot(tone: .warning)
            Text("权限已更新，\(antiLockoutRemainingSeconds) 秒内未确认将自动恢复为「\(previous.title)」")
                .font(.system(size: LuxSuiteTokens.Typography.caption))
                .foregroundStyle(palette.textPrimary.color)
                .luxTabularDigits()
            Spacer()
            LuxActionButton("立即恢复", variant: .secondary, size: .xs) {
                state.globalPermission = previous
                antiLockoutRemainingSeconds = 0
                pendingRevertFromLevel = nil
            }
            LuxActionButton("保留", variant: .primary, size: .xs) {
                antiLockoutRemainingSeconds = 0
                pendingRevertFromLevel = nil
            }
        }
        .padding(LuxSuiteTokens.Spacing.md)
        .luxCardSurface(cornerRadius: LuxSuiteTokens.Radius.sm, fillSecondary: true)
    }

    private func permissionMatrixTable(palette: LuxThemePalette) -> some View {
        let rows: [(String, [String])] = [
            ("查看状态与诊断", ["✗", "✓", "✓", "✓"]),
            ("修改配置与控制", ["✗", "✗", "需批准", "✓"]),
            ("高危不可逆操作", ["✗", "✗", "强确认", "强确认"])
        ]
        return VStack(spacing: LuxSuiteTokens.Spacing.xs) {
            HStack {
                Text("能力维度").frame(maxWidth: .infinity, alignment: .leading)
                ForEach(["禁止", "只读", "批准", "完全"], id: \.self) { col in
                    Text(col).frame(width: LuxSuiteTokens.Metrics.quotaLabelWidth)
                }
            }
            .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .medium))
            .foregroundStyle(palette.textMuted.color)

            LuxHairlineDivider()

            ForEach(rows, id: \.0) { row in
                HStack {
                    Text(row.0)
                        .foregroundStyle(palette.textSecondary.color)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    ForEach(Array(row.1.enumerated()), id: \.offset) { _, cell in
                        Text(cell)
                            .foregroundStyle(palette.textPrimary.color)
                            .frame(width: LuxSuiteTokens.Metrics.quotaLabelWidth)
                    }
                }
                .font(.system(size: LuxSuiteTokens.Typography.micro))
            }
        }
        .padding(LuxSuiteTokens.Spacing.md)
        .luxCardSurface(cornerRadius: LuxSuiteTokens.Radius.sm, fillSecondary: true)
    }

    private func resourceAccessTable(palette: LuxThemePalette) -> some View {
        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.sm) {
            Text("资源访问控制")
                .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .medium))
                .foregroundStyle(palette.textSecondary.color)

            VStack(spacing: .zero) {
                ForEach(state.resources.indices, id: \.self) { idx in
                    let item = state.resources[idx]
                    let effective = item.override.effectiveLevel(global: state.globalPermission)
                    if idx > 0 { LuxHairlineDivider() }

                    HStack(spacing: LuxSuiteTokens.Spacing.md) {
                        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                            Text(item.name)
                                .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                                .foregroundStyle(palette.textPrimary.color)
                            Text(item.subtitle)
                                .font(.system(size: LuxSuiteTokens.Typography.micro))
                                .foregroundStyle(palette.textMuted.color)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Button { onOpenResourceLog?(item.id) } label: {
                            Image(systemName: "clock.arrow.circlepath")
                                .font(.system(size: LuxSuiteTokens.Icon.capability))
                                .foregroundStyle(palette.textMuted.color)
                                .frame(width: LuxSuiteTokens.Metrics.controlSM, height: LuxSuiteTokens.Metrics.controlSM)
                        }
                        .buttonStyle(.plain)
                        .help("查看该资源的操作日志")

                        Picker("", selection: $state.resources[idx].override) {
                            ForEach(LuxResourcePermissionOverride.allCases) { opt in
                                Text(opt.title).tag(opt)
                            }
                        }
                        .labelsHidden()
                        .frame(width: LuxSuiteTokens.Metrics.mainSidebarMin)

                        Text(effective.title)
                            .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .medium))
                            .foregroundStyle(effective == .fullAccess ? palette.statusWarning.color : palette.textSecondary.color)
                            .frame(width: LuxSuiteTokens.Metrics.permissionActionWidth, alignment: .trailing)
                    }
                    .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
                    .padding(.vertical, LuxSuiteTokens.Spacing.md)
                }
            }
            .luxCardSurface()

            Text("单项资源设置优先于全局默认权限。")
                .font(.system(size: LuxSuiteTokens.Typography.micro))
                .foregroundStyle(palette.textMuted.color)
        }
    }

    private func selectGlobalPermission(_ next: LuxPermissionLevel) {
        guard next != state.globalPermission else { return }
        let prev = state.globalPermission
        state.globalPermission = next
        pendingRevertFromLevel = prev
        antiLockoutRemainingSeconds = LuxSuiteTokens.Motion.antiLockoutSeconds
    }
}
