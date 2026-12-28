// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Page 3: MCP & CLI (`MCP 与 CLI`) —
// Fixed header + 3-Tab `.seg` (`MCP | CLI | 权限`):
// - MCP: independent stdio (default ON) & HTTP (default OFF) + one-click client configs
// - CLI: PATH status + default-collapsed capability groups with aligned `.sm` switches
// - Permissions: delegates to McpPermissionsTabView (4-col radio cards + resource table).

import SwiftUI

public struct McpCliSettingsView: View {
    @Environment(\.luxResolvedTheme) private var theme

    @Binding public var state: LuxMcpCliSettingsState
    public let onOpenResourceLog: ((String) -> Void)?
    public let onConfigureClient: ((LuxMcpClientTarget) -> Void)?
    public let onCopyCommand: ((String) -> Void)?

    @State private var activeTab: LuxMcpCliTab = .mcp
    @State private var expandedCliGroupIDs: Set<String> = []

    public init(
        state: Binding<LuxMcpCliSettingsState>,
        onOpenResourceLog: ((String) -> Void)? = nil,
        onConfigureClient: ((LuxMcpClientTarget) -> Void)? = nil,
        onCopyCommand: ((String) -> Void)? = nil
    ) {
        self._state = state
        self.onOpenResourceLog = onOpenResourceLog
        self.onConfigureClient = onConfigureClient
        self.onCopyCommand = onCopyCommand
    }

    public var body: some View {
        let palette = theme.palette

        LuxSettingsPageScaffold(
            title: "MCP 与 CLI",
            subtitle: "管理外部助手接入协议、命令行能力与全局访问权限。",
            headerAccessory: {
                LuxSegmentedControl(
                    selection: $activeTab,
                    items: LuxMcpCliTab.allCases.map { LuxSegmentedItem(value: $0, title: $0.title) }
                )
            }
        ) {
            switch activeTab {
            case .mcp:
                mcpTabView(palette: palette)
            case .cli:
                cliTabView(palette: palette)
            case .permissions:
                McpPermissionsTabView(state: $state, onOpenResourceLog: onOpenResourceLog)
            }
        }
    }

    private func mcpTabView(palette: LuxThemePalette) -> some View {
        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.lg) {
            VStack(spacing: .zero) {
                HStack(spacing: LuxSuiteTokens.Spacing.md) {
                    VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                        Text("本地 stdio")
                            .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                            .foregroundStyle(palette.textPrimary.color)
                        Text("通过本地进程通信，不监听端口（推荐）")
                            .font(.system(size: LuxSuiteTokens.Typography.caption))
                            .foregroundStyle(palette.textSecondary.color)
                    }
                    Spacer()
                    LuxToggleSwitch(isOn: $state.stdioEnabled, size: .sm, accessibilityLabel: "本地 stdio")
                }
                .padding(LuxSuiteTokens.Spacing.lg)

                LuxHairlineDivider()
                    .padding(.horizontal, LuxSuiteTokens.Spacing.lg)

                HStack(spacing: LuxSuiteTokens.Spacing.md) {
                    VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                        Text("HTTP 服务")
                            .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                            .foregroundStyle(palette.textPrimary.color)
                        Text("本地端口 127.0.0.1:\(state.httpPort) · 按需开启")
                            .font(.system(size: LuxSuiteTokens.Typography.caption))
                            .foregroundStyle(palette.textSecondary.color)
                            .luxTabularDigits()
                    }
                    Spacer()
                    LuxToggleSwitch(isOn: $state.httpEnabled, size: .sm, accessibilityLabel: "HTTP 服务")
                }
                .padding(LuxSuiteTokens.Spacing.lg)
            }
            .luxCardSurface()

            if !state.clients.isEmpty {
                VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.sm) {
                    Text("一键接入客户端")
                        .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .medium))
                        .foregroundStyle(palette.textSecondary.color)

                    VStack(spacing: .zero) {
                        ForEach(Array(state.clients.enumerated()), id: \.element.id) { idx, client in
                            if idx > 0 { LuxHairlineDivider() }
                            HStack(spacing: LuxSuiteTokens.Spacing.md) {
                                Text(client.name)
                                    .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                                    .foregroundStyle(palette.textPrimary.color)
                                Spacer()
                                if client.isConfigured {
                                    Text("已接入")
                                        .font(.system(size: LuxSuiteTokens.Typography.caption))
                                        .foregroundStyle(palette.textMuted.color)
                                } else {
                                    LuxActionButton("一键配置", variant: .secondary, size: .xs) {
                                        onConfigureClient?(client)
                                    }
                                }
                            }
                            .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
                            .padding(.vertical, LuxSuiteTokens.Spacing.md)
                        }
                    }
                    .luxCardSurface()
                }
            }
        }
    }

    private func cliTabView(palette: LuxThemePalette) -> some View {
        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.lg) {
            HStack(spacing: LuxSuiteTokens.Spacing.md) {
                VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                    Text("命令行 PATH 链接")
                        .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                        .foregroundStyle(palette.textPrimary.color)
                    Text(state.cliPathLinked ? "已在终端可用：\(state.cliBinaryName)" : "尚未链接到系统 PATH")
                        .font(.system(size: LuxSuiteTokens.Typography.caption))
                        .foregroundStyle(palette.textSecondary.color)
                }
                Spacer()
                LuxStatusDot(tone: state.cliPathLinked ? .success : .neutral)
                Text(state.cliPathLinked ? "已就绪" : "未链接")
                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                    .foregroundStyle(palette.textSecondary.color)
            }
            .padding(LuxSuiteTokens.Spacing.lg)
            .luxCardSurface()

            ForEach(state.cliGroups.indices, id: \.self) { groupIndex in
                cliGroupCard(groupIndex: groupIndex, palette: palette)
            }
        }
    }

    private func cliGroupCard(groupIndex: Int, palette: LuxThemePalette) -> some View {
        let group = state.cliGroups[groupIndex]
        let isExpanded = expandedCliGroupIDs.contains(group.id)

        return VStack(spacing: .zero) {
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                Button {
                    if isExpanded { expandedCliGroupIDs.remove(group.id) }
                    else { expandedCliGroupIDs.insert(group.id) }
                } label: {
                    HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                        Text(isExpanded ? "▾" : "▸")
                            .foregroundStyle(palette.textMuted.color)
                        Text(group.title)
                            .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                            .foregroundStyle(palette.textPrimary.color)
                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                LuxToggleSwitch(
                    isOn: $state.cliGroups[groupIndex].isEnabled,
                    size: .sm,
                    accessibilityLabel: group.title
                )
            }
            .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
            .padding(.vertical, LuxSuiteTokens.Spacing.md)

            if isExpanded {
                ForEach(state.cliGroups[groupIndex].commands.indices, id: \.self) { cmdIdx in
                    let cmd = state.cliGroups[groupIndex].commands[cmdIdx]
                    LuxHairlineDivider()
                    HStack(alignment: .center, spacing: LuxSuiteTokens.Spacing.md) {
                        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xs) {
                            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                                Text(cmd.toolName)
                                    .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                                    .foregroundStyle(palette.textPrimary.color)
                                if let risk = cmd.riskBadge {
                                    Text(risk)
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
                            HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                                Text(cmd.invocation)
                                    .font(.system(size: LuxSuiteTokens.Typography.caption, design: .monospaced))
                                    .foregroundStyle(palette.textSecondary.color)
                                Button { onCopyCommand?(cmd.invocation) } label: {
                                    Image(systemName: "doc.on.doc")
                                        .font(.system(size: LuxSuiteTokens.Typography.micro))
                                        .foregroundStyle(palette.textMuted.color)
                                }
                                .buttonStyle(.plain)
                            }
                            Text(cmd.summary)
                                .font(.system(size: LuxSuiteTokens.Typography.caption))
                                .foregroundStyle(palette.textMuted.color)
                        }
                        Spacer()
                        LuxToggleSwitch(
                            isOn: $state.cliGroups[groupIndex].commands[cmdIdx].isEnabled,
                            size: .sm,
                            accessibilityLabel: cmd.toolName
                        )
                    }
                    .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
                    .padding(.vertical, LuxSuiteTokens.Spacing.md)
                }
            }
        }
        .luxCardSurface()
    }
}
