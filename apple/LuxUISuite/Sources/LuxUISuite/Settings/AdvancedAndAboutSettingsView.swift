// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Pages 6 & 7: Advanced (`高级`) & About (`关于`).

import SwiftUI

// MARK: - 6. Advanced Settings

public struct AdvancedSettingsView: View {
    @Environment(\.luxResolvedTheme) private var theme

    @Binding public var state: LuxAdvancedSettingsState
    public let onResetDefaults: () -> Void

    @State private var showResetConfirm = false

    public init(
        state: Binding<LuxAdvancedSettingsState>,
        onResetDefaults: @escaping () -> Void
    ) {
        self._state = state
        self.onResetDefaults = onResetDefaults
    }

    public var body: some View {
        let palette = theme.palette

        LuxSettingsPageScaffold(
            title: "高级",
            subtitle: "日常使用保持默认即可。"
        ) {
            if !state.options.isEmpty {
                VStack(spacing: .zero) {
                    ForEach(state.options.indices, id: \.self) { idx in
                        if idx > 0 {
                            LuxHairlineDivider()
                                .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
                        }
                        HStack(spacing: LuxSuiteTokens.Spacing.md) {
                            VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                                Text(state.options[idx].title)
                                    .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                                    .foregroundStyle(palette.textPrimary.color)
                                Text(state.options[idx].subtitle)
                                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                                    .foregroundStyle(palette.textSecondary.color)
                            }
                            Spacer()
                            LuxToggleSwitch(
                                isOn: $state.options[idx].isEnabled,
                                accessibilityLabel: state.options[idx].title
                            )
                        }
                        .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
                        .padding(.vertical, LuxSuiteTokens.Spacing.md)
                    }
                }
                .luxCardSurface()
            }

            HStack(spacing: LuxSuiteTokens.Spacing.md) {
                VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                    Text("恢复默认设置")
                        .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                        .foregroundStyle(palette.textPrimary.color)
                    Text("仅还原偏好设置，保留你的核心数据与历史记录")
                        .font(.system(size: LuxSuiteTokens.Typography.caption))
                        .foregroundStyle(palette.textSecondary.color)
                }
                Spacer()
                LuxActionButton("恢复默认设置", variant: .secondary, size: .md) {
                    showResetConfirm = true
                }
            }
            .padding(LuxSuiteTokens.Spacing.lg)
            .luxCardSurface()
        }
        .alert("确认恢复全部默认设置？", isPresented: $showResetConfirm) {
            Button("取消", role: .cancel) {}
            Button("确认恢复", action: onResetDefaults)
        } message: {
            Text("仅还原当前软件的偏好配置，你的业务数据不会被删除。")
        }
    }
}

// MARK: - 7. About Settings

public struct AboutSettingsView: View {
    @Environment(\.luxResolvedTheme) private var theme

    public let state: LuxAboutSettingsState
    public let onOpenGitHub: () -> Void
    public let onCheckUpdates: () -> Void

    public init(
        state: LuxAboutSettingsState,
        onOpenGitHub: @escaping () -> Void,
        onCheckUpdates: @escaping () -> Void
    ) {
        self.state = state
        self.onOpenGitHub = onOpenGitHub
        self.onCheckUpdates = onCheckUpdates
    }

    public var body: some View {
        let palette = theme.palette

        LuxSettingsPageScaffold(
            title: "关于",
            subtitle: "版本信息、开源许可与隐私承诺。"
        ) {
            VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.lg) {
                HStack(spacing: LuxSuiteTokens.Spacing.lg) {
                    LuxBaizeMarkView(
                        size: LuxSuiteTokens.Orb.diameter,
                        tint: palette.textPrimary.color
                    )
                    VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xs) {
                        Text(state.brandName)
                            .font(.system(size: LuxSuiteTokens.Typography.pageTitle, weight: .semibold))
                            .foregroundStyle(palette.textPrimary.color)
                        Text(versionLine)
                            .font(.system(size: LuxSuiteTokens.Typography.caption))
                            .foregroundStyle(palette.textSecondary.color)
                            .luxTabularDigits()
                    }
                    Spacer()
                    LuxActionButton("检查更新", variant: .secondary, size: .sm, action: onCheckUpdates)
                }

                LuxHairlineDivider()

                VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.sm) {
                    infoRow(label: "开源许可", value: state.license, palette: palette)
                    infoRow(label: "隐私承诺", value: state.privacyStatement, palette: palette)
                    if let updateStatus = state.updateStatusText {
                        infoRow(label: "更新状态", value: updateStatus, palette: palette)
                    }
                }

                LuxHairlineDivider()

                HStack {
                    Button(action: onOpenGitHub) {
                        HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                            Image(systemName: "chevron.left.forwardslash.chevron.right")
                                .font(.system(size: LuxSuiteTokens.Icon.capability))
                            Text("GitHub")
                                .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .medium))
                        }
                        .foregroundStyle(palette.textSecondary.color)
                    }
                    .buttonStyle(.plain)
                    .help(state.githubURL)
                    Spacer()
                }
            }
            .padding(LuxSuiteTokens.Spacing.xl)
            .luxCardSurface()
        }
    }

    private var versionLine: String {
        if state.buildNumber.isEmpty {
            return "v\(state.version)"
        }
        return "v\(state.version) (\(state.buildNumber))"
    }

    private func infoRow(label: String, value: String, palette: LuxThemePalette) -> some View {
        HStack(alignment: .top, spacing: LuxSuiteTokens.Spacing.md) {
            Text(label)
                .font(.system(size: LuxSuiteTokens.Typography.caption))
                .foregroundStyle(palette.textMuted.color)
                .frame(width: LuxSuiteTokens.Metrics.permissionActionWidth, alignment: .leading)
            Text(value)
                .font(.system(size: LuxSuiteTokens.Typography.caption))
                .foregroundStyle(palette.textPrimary.color)
            Spacer(minLength: .zero)
        }
    }
}
