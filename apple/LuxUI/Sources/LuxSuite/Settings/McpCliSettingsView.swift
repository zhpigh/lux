// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Page 3: MCP & CLI Settings (3-Tab: MCP / CLI / Permissions + 4-level AI permission cards).

import LuxCore
import LuxTokens
import SwiftUI

public struct McpCliSettingsView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.displayScale) private var displayScale

    @Binding public var state: LuxMcpCliSettingsState
    @State private var activeTab: LuxMcpCliTab = .mcp

    public init(state: Binding<LuxMcpCliSettingsState>) {
        self._state = state
    }

    public var body: some View {
        let tabItems = LuxMcpCliTab.allCases.map {
            LuxSegmentedControl<LuxMcpCliTab>.Item(option: $0, title: locale.string($0.stringKey))
        }

        LuxSettingsPageScaffold(
            title: locale.string("settingsMcpCli"),
            subtitle: locale.string("settingsMcpCliSubtitle"),
            headerAccessory: {
                LuxSegmentedControl(selection: $activeTab, items: tabItems)
            }
        ) {
            switch activeTab {
            case .mcp:
                mcpTab
            case .cli:
                cliTab
            case .permissions:
                permissionsTab
            }
        }
    }

    private var mcpTab: some View {
        let p = theme.palette
        return VStack(spacing: CGFloat(LuxMetrics.space4)) {
            LuxCard(padding: 0) {
                VStack(spacing: 0) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("STDIO")
                                .font(LuxTypography.body.font())
                                .fontWeight(.medium)
                                .foregroundStyle(p.textPrimary.swiftUIColor)
                            Text(locale.bidiIsolateLtr("stdio://local"))
                                .font(LuxTypography.caption.font())
                                .foregroundStyle(p.textSecondary.swiftUIColor)
                        }
                        Spacer()
                        LuxSwitch(isOn: $state.stdioEnabled, label: "STDIO")
                    }
                    .padding(CGFloat(LuxMetrics.space4))

                    LuxHairlineDivider().padding(.horizontal, CGFloat(LuxMetrics.space4))

                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("HTTP")
                                .font(LuxTypography.body.font())
                                .fontWeight(.medium)
                                .foregroundStyle(p.textPrimary.swiftUIColor)
                            Text(locale.bidiIsolateLtr("127.0.0.1:\(state.httpPort)"))
                                .font(LuxTypography.caption.font())
                                .foregroundStyle(p.textSecondary.swiftUIColor)
                                .luxTabularDigits()
                        }
                        Spacer()
                        LuxSwitch(isOn: $state.httpEnabled, label: "HTTP")
                    }
                    .padding(CGFloat(LuxMetrics.space4))
                }
            }

            if !state.clients.isEmpty {
                LuxCard {
                    VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space3)) {
                        ForEach(state.clients) { client in
                            HStack(spacing: CGFloat(LuxMetrics.space2)) {
                                LuxIcon(client.iconKey, role: .inline, color: p.textSecondary)
                                Text(client.name)
                                    .font(LuxTypography.body.font())
                                    .foregroundStyle(p.textPrimary.swiftUIColor)
                                Spacer()
                                LuxBadge(
                                    locale.string(client.isConfigured ? "permGranted" : "permNotGranted"),
                                    tone: client.isConfigured ? .success : .neutral
                                )
                            }
                        }
                    }
                }
            }
        }
    }

    private var cliTab: some View {
        let p = theme.palette
        return LuxCard {
            HStack(spacing: CGFloat(LuxMetrics.space3)) {
                LuxIcon("terminal", role: .sidebar, color: p.textPrimary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(locale.bidiIsolateLtr(state.cliBinaryName))
                        .font(LuxTypography.body.font())
                        .fontWeight(.semibold)
                        .foregroundStyle(p.textPrimary.swiftUIColor)
                    Text(locale.bidiIsolateLtr("/usr/local/bin/\(state.cliBinaryName)"))
                        .font(LuxTypography.caption.font())
                        .foregroundStyle(p.textSecondary.swiftUIColor)
                }
                Spacer()
                LuxBadge(
                    locale.string(state.cliPathLinked ? "tvConnected" : "tvDisconnected"),
                    tone: state.cliPathLinked ? .success : .neutral
                )
            }
        }
    }

    private var permissionsTab: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)

        return VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space3)) {
            ForEach(LuxPermissionLevel.allCases) { level in
                let isSelected = (state.globalPermission == level)
                let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusMd), style: .continuous)
                Button {
                    state.globalPermission = level
                } label: {
                    HStack(spacing: CGFloat(LuxMetrics.space3)) {
                        LuxStatusDot(tone: level == .fullAccess ? .warning : (isSelected ? .success : .neutral))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(locale.string(level.titleKey))
                                .font(LuxTypography.body.font())
                                .fontWeight(.medium)
                                .foregroundStyle(p.textPrimary.swiftUIColor)
                            Text(locale.string(level.descKey))
                                .font(LuxTypography.caption.font())
                                .foregroundStyle(p.textSecondary.swiftUIColor)
                        }
                        Spacer()
                        if isSelected {
                            LuxIcon("check", role: .inline, color: p.textPrimary)
                        }
                    }
                    .padding(CGFloat(LuxMetrics.space4))
                    .background(shape.fill((isSelected ? p.bgCardSecondary : p.bgCard).swiftUIColor))
                    .overlay(shape.strokeBorder((isSelected ? p.borderStrong : p.border).swiftUIColor, lineWidth: hairline))
                    .contentShape(shape)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
