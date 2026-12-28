// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Page 4: System Permissions (`系统权限`) —
// macOS/iOS guided permission list (ungranted sorted to top, zero cold-start
// popups, single-line subtitle, aligned 78x28pt refresh button, JIT pre-prompt card).

import SwiftUI

public struct PermissionsSettingsView: View {
    @Environment(\.luxResolvedTheme) private var theme

    @Binding public var state: LuxPermissionsSettingsState
    public let onRefreshStatus: () -> Void
    public let onRequestAuthorization: (LuxSystemPermissionItem) -> Void

    public init(
        state: Binding<LuxPermissionsSettingsState>,
        onRefreshStatus: @escaping () -> Void,
        onRequestAuthorization: @escaping (LuxSystemPermissionItem) -> Void
    ) {
        self._state = state
        self.onRefreshStatus = onRefreshStatus
        self.onRequestAuthorization = onRequestAuthorization
    }

    public var body: some View {
        let palette = theme.palette
        let ordered = state.sortedItems

        LuxSettingsPageScaffold(
            title: "系统权限",
            subtitle: "仅在使用对应功能时引导开启，启动时不打扰。",
            headerAccessory: {
                LuxActionButton(
                    "刷新状态",
                    variant: .secondary,
                    size: .sm,
                    minWidth: LuxSuiteTokens.Metrics.permissionActionWidth,
                    action: onRefreshStatus
                )
            }
        ) {
            VStack(spacing: .zero) {
                ForEach(Array(ordered.enumerated()), id: \.element.id) { idx, item in
                    if idx > 0 {
                        LuxHairlineDivider()
                            .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
                    }
                    permissionRow(item: item, palette: palette)
                }
            }
            .luxCardSurface()
        }
    }

    private func permissionRow(item: LuxSystemPermissionItem, palette: LuxThemePalette) -> some View {
        HStack(spacing: LuxSuiteTokens.Spacing.md) {
            VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                    Text(item.title)
                        .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                        .foregroundStyle(palette.textPrimary.color)
                    if item.status == .grantedPendingRestart {
                        Text("重启生效")
                            .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .medium))
                            .foregroundStyle(palette.statusWarning.color)
                            .padding(.horizontal, LuxSuiteTokens.Spacing.xs)
                            .padding(.vertical, LuxSuiteTokens.Spacing.xxs)
                            .background(
                                palette.statusWarningSoft.color,
                                in: RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.xs, style: .continuous)
                            )
                    }
                }
                Text(item.purpose)
                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                    .foregroundStyle(palette.textSecondary.color)
            }

            Spacer(minLength: LuxSuiteTokens.Spacing.md)

            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                LuxStatusDot(tone: item.isGranted ? .success : .warning)

                if item.isGranted {
                    Text("已开启")
                        .font(.system(size: LuxSuiteTokens.Typography.caption))
                        .foregroundStyle(palette.textMuted.color)
                        .frame(width: LuxSuiteTokens.Metrics.permissionActionWidth, alignment: .center)
                } else {
                    LuxActionButton(
                        "去开启",
                        variant: .secondary,
                        size: .sm,
                        minWidth: LuxSuiteTokens.Metrics.permissionActionWidth
                    ) {
                        onRequestAuthorization(item)
                    }
                }
            }
        }
        .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
        .padding(.vertical, LuxSuiteTokens.Spacing.md)
        .frame(minHeight: LuxSuiteTokens.Metrics.rowMinHeight)
    }
}

/// Just-in-Time pre-prompt card shown only when a user explicitly triggers a feature requiring permission.
public struct LuxPermissionPrePromptCard: View {
    @Environment(\.luxResolvedTheme) private var theme

    public let item: LuxSystemPermissionItem
    public let onProceed: () -> Void
    public let onDefer: () -> Void

    public init(
        item: LuxSystemPermissionItem,
        onProceed: @escaping () -> Void,
        onDefer: @escaping () -> Void
    ) {
        self.item = item
        self.onProceed = onProceed
        self.onDefer = onDefer
    }

    public var body: some View {
        let palette = theme.palette
        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.md) {
            Text("需要开启「\(item.title)」")
                .font(.system(size: LuxSuiteTokens.Typography.sectionTitle, weight: .semibold))
                .foregroundStyle(palette.textPrimary.color)
            Text(item.purpose)
                .font(.system(size: LuxSuiteTokens.Typography.body))
                .foregroundStyle(palette.textSecondary.color)
            Text(item.privacyPromise)
                .font(.system(size: LuxSuiteTokens.Typography.caption))
                .foregroundStyle(palette.textMuted.color)
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                Spacer()
                LuxActionButton("暂不开启", variant: .secondary, size: .md, action: onDefer)
                LuxActionButton("前往开启", variant: .primary, size: .md, action: onProceed)
            }
        }
        .padding(LuxSuiteTokens.Spacing.xl)
        .luxOpaqueOverlay(cornerRadius: LuxSuiteTokens.Radius.lg)
    }
}
