// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Page 2: AI & Models (`AI 与模型`) —
// Two-stage layout: top single-row AI Assistant card with unified model picker,
// bottom Local Tools / Cloud Models 2-Tab with auto-failover switch, multi-account
// drag reorder, honest 3-tier quota bars, and 6 capability glyphs.

import SwiftUI

public struct AiModelsSettingsView: View {
    @Environment(\.luxResolvedTheme) private var theme

    @Binding public var state: LuxAiModelsSettingsState
    public let onRedetectLocalTools: (() -> Void)?
    public let onRefreshModels: (() -> Void)?

    @State private var activeTab: LuxAiTab = .localTools
    @State private var expandedProviderIDs: Set<String> = []
    @State private var expandedModelListAccountIDs: Set<String> = []
    @State private var showUninstalledLocal = false
    @State private var showUnconfiguredCloud = false
    @State private var showAddCloudSheet = false

    public init(
        state: Binding<LuxAiModelsSettingsState>,
        onRedetectLocalTools: (() -> Void)? = nil,
        onRefreshModels: (() -> Void)? = nil
    ) {
        self._state = state
        self.onRedetectLocalTools = onRedetectLocalTools
        self.onRefreshModels = onRefreshModels
    }

    public var body: some View {
        let palette = theme.palette

        LuxSettingsPageScaffold(
            title: "AI 与模型",
            subtitle: "管理对话助手、本机已安装工具与云端模型账号。"
        ) {
            topAssistantCard(palette: palette)

            HStack(spacing: LuxSuiteTokens.Spacing.md) {
                LuxSegmentedControl(
                    selection: $activeTab,
                    items: LuxAiTab.allCases.map { LuxSegmentedItem(value: $0, title: $0.title) }
                )

                Spacer(minLength: LuxSuiteTokens.Spacing.sm)

                HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                    Text("额度不足自动切换")
                        .font(.system(size: LuxSuiteTokens.Typography.caption))
                        .foregroundStyle(palette.textSecondary.color)
                        .help("同一供应商下使用同一模型时，当前账号触达限额将按排序自动切换下一个可用账号；多个账号可展开拖拽调序。")
                    LuxToggleSwitch(
                        isOn: $state.autoSwitchOnQuotaExhausted,
                        size: .sm,
                        accessibilityLabel: "额度不足自动切换"
                    )
                }

                if activeTab == .cloudModels {
                    LuxActionButton("+ 添加模型", variant: .secondary, size: .sm) {
                        showAddCloudSheet = true
                    }
                }
            }

            if activeTab == .localTools {
                localToolsSection(palette: palette)
            } else {
                cloudModelsSection(palette: palette)
            }
        }
        .sheet(isPresented: $showAddCloudSheet) {
            LuxAddCloudVendorSheet { name, _, _, _, modelID in
                appendCloudAccount(vendorName: name, modelID: modelID)
            }
        }
    }

    private func topAssistantCard(palette: LuxThemePalette) -> some View {
        HStack(spacing: LuxSuiteTokens.Spacing.md) {
            VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                    Text("AI 助手")
                        .font(.system(size: LuxSuiteTokens.Typography.body, weight: .semibold))
                        .foregroundStyle(palette.textPrimary.color)
                    LuxToggleSwitch(
                        isOn: $state.aiAssistantEnabled,
                        size: .sm,
                        accessibilityLabel: "AI 助手"
                    )
                    Text(state.aiAssistantEnabled ? "已启用" : "未启用")
                        .font(.system(size: LuxSuiteTokens.Typography.micro))
                        .foregroundStyle(palette.textMuted.color)
                }
                Text("在命令面板与日常场景中提供自然语言协助")
                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                    .foregroundStyle(palette.textSecondary.color)
                    .lineLimit(1)
            }

            Spacer(minLength: LuxSuiteTokens.Spacing.md)

            if state.aiAssistantEnabled {
                LuxUnifiedModelPickerTrigger(state: $state, onRefresh: onRefreshModels)
            }
        }
        .padding(LuxSuiteTokens.Spacing.lg)
        .luxCardSurface()
    }

    private func localToolsSection(palette: LuxThemePalette) -> some View {
        let installed = state.providers.filter { $0.isLocal && $0.isInstalledOrConfigured }
        let uninstalled = state.providers.filter { $0.isLocal && !$0.isInstalledOrConfigured }

        return VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.md) {
            ForEach(installed) { provider in
                providerCard(provider, palette: palette)
            }

            if !uninstalled.isEmpty {
                VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.sm) {
                    HStack {
                        Button { showUninstalledLocal.toggle() } label: {
                            HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                                Text(showUninstalledLocal ? "▾" : "▸")
                                Text("未安装的本机工具")
                            }
                            .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .medium))
                            .foregroundStyle(palette.textSecondary.color)
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        if let onRedetectLocalTools {
                            LuxActionButton("重新检测", variant: .secondary, size: .xs, action: onRedetectLocalTools)
                        }
                    }

                    if showUninstalledLocal {
                        VStack(spacing: .zero) {
                            ForEach(Array(uninstalled.enumerated()), id: \.element.id) { idx, tool in
                                if idx > 0 { LuxHairlineDivider() }
                                VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xs) {
                                    Text(tool.name)
                                        .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                                        .foregroundStyle(palette.textPrimary.color)
                                    if let cmd = tool.installCommand {
                                        Text(cmd)
                                            .font(.system(size: LuxSuiteTokens.Typography.caption, design: .monospaced))
                                            .foregroundStyle(palette.textSecondary.color)
                                    }
                                }
                                .padding(LuxSuiteTokens.Spacing.md)
                            }
                        }
                        .luxCardSurface()
                    }
                }
            }
        }
    }

    private func cloudModelsSection(palette: LuxThemePalette) -> some View {
        let configured = state.providers.filter { !$0.isLocal && $0.isInstalledOrConfigured }
        let unconfigured = state.providers.filter { !$0.isLocal && !$0.isInstalledOrConfigured }

        return VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.md) {
            if configured.isEmpty {
                ForEach(unconfigured) { provider in
                    unconfiguredCloudRow(provider, palette: palette)
                }
            } else {
                ForEach(configured) { provider in
                    providerCard(provider, palette: palette)
                }
                if !unconfigured.isEmpty {
                    Button { showUnconfiguredCloud.toggle() } label: {
                        HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                            Text(showUnconfiguredCloud ? "▾" : "▸")
                            Text("未配置的云端模型")
                        }
                        .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .medium))
                        .foregroundStyle(palette.textSecondary.color)
                    }
                    .buttonStyle(.plain)

                    if showUnconfiguredCloud {
                        ForEach(unconfigured) { provider in
                            unconfiguredCloudRow(provider, palette: palette)
                        }
                    }
                }
            }
        }
    }

    private func unconfiguredCloudRow(_ provider: LuxAiProvider, palette: LuxThemePalette) -> some View {
        HStack {
            Image(systemName: "globe")
                .frame(width: LuxSuiteTokens.Icon.brandVendor, height: LuxSuiteTokens.Icon.brandVendor)
                .foregroundStyle(palette.textSecondary.color)
            Text(provider.name)
                .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                .foregroundStyle(palette.textPrimary.color)
            Spacer()
            LuxActionButton("配置", variant: .secondary, size: .xs) {
                showAddCloudSheet = true
            }
        }
        .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
        .padding(.vertical, LuxSuiteTokens.Spacing.md)
        .luxCardSurface()
    }

    private func providerCard(_ provider: LuxAiProvider, palette: LuxThemePalette) -> some View {
        let isExpanded = expandedProviderIDs.contains(provider.id)
        let activeCount = provider.accounts.count
        let bottleneck = provider.activeAccount?.bottleneckQuota

        return VStack(alignment: .leading, spacing: .zero) {
            HStack(spacing: LuxSuiteTokens.Spacing.md) {
                Image(systemName: provider.isLocal ? "terminal" : "globe")
                    .frame(width: LuxSuiteTokens.Icon.brandVendor, height: LuxSuiteTokens.Icon.brandVendor)
                    .foregroundStyle(palette.textPrimary.color)

                VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                    Text(provider.name)
                        .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                        .foregroundStyle(palette.textPrimary.color)
                    Text(providerStatusLine(activeCount: activeCount, bottleneck: bottleneck))
                        .font(.system(size: LuxSuiteTokens.Typography.caption))
                        .foregroundStyle(palette.textSecondary.color)
                        .luxTabularDigits()
                }

                Spacer()

                LuxToggleSwitch(
                    isOn: Binding(
                        get: { provider.isEnabled },
                        set: { enabled in updateProvider(provider.id) { $0.isEnabled = enabled } }
                    ),
                    size: .sm,
                    accessibilityLabel: provider.name
                )

                Button {
                    if isExpanded { expandedProviderIDs.remove(provider.id) }
                    else { expandedProviderIDs.insert(provider.id) }
                } label: {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: LuxSuiteTokens.Typography.caption))
                        .foregroundStyle(palette.textMuted.color)
                        .frame(width: LuxSuiteTokens.Metrics.controlSM, height: LuxSuiteTokens.Metrics.controlSM)
                }
                .buttonStyle(.plain)
            }
            .padding(LuxSuiteTokens.Spacing.lg)

            if isExpanded {
                LuxHairlineDivider()
                VStack(spacing: LuxSuiteTokens.Spacing.sm) {
                    ForEach(Array(provider.accounts.enumerated()), id: \.element.id) { idx, account in
                        AiAccountRowView(
                            provider: provider,
                            account: account,
                            rank: idx + 1,
                            expandedModelListAccountIDs: $expandedModelListAccountIDs,
                            onMoveUp: {
                                updateProvider(provider.id) {
                                    $0.reorderAccounts(from: IndexSet(integer: idx), to: max(0, idx - 1))
                                }
                            },
                            onToggleEnabled: {
                                updateProvider(provider.id) { p in
                                    if let aIdx = p.accounts.firstIndex(where: { $0.id == account.id }) {
                                        p.accounts[aIdx].isEnabled.toggle()
                                    }
                                }
                            },
                            onDelete: {
                                updateProvider(provider.id) { p in
                                    p.accounts.removeAll(where: { $0.id == account.id })
                                }
                            }
                        )
                    }
                }
                .padding(LuxSuiteTokens.Spacing.md)
            }
        }
        .luxCardSurface()
    }

    private func providerStatusLine(activeCount: Int, bottleneck: LuxQuotaDimension?) -> String {
        if let bottleneck {
            return "已就绪 · \(activeCount) 账号 · \(bottleneck.label) 剩 \(bottleneck.remainingPercent)%"
        }
        return "已就绪 · \(activeCount) 账号"
    }

    private func updateProvider(_ id: String, mutate: (inout LuxAiProvider) -> Void) {
        if let idx = state.providers.firstIndex(where: { $0.id == id }) {
            mutate(&state.providers[idx])
        }
    }

    private func appendCloudAccount(vendorName: String, modelID: String) {
        let modelName = modelID.isEmpty ? "默认模型" : modelID
        let newAccount = LuxAiAccount(
            id: UUID().uuidString,
            displayName: "\(vendorName) 账号",
            subtitle: "API Key",
            models: [LuxAiModelDescriptor(id: modelName, displayName: modelName, contextWindow: "128K", capabilities: [.text])]
        )
        if let idx = state.providers.firstIndex(where: { !$0.isLocal && $0.name == vendorName }) {
            state.providers[idx].isInstalledOrConfigured = true
            state.providers[idx].accounts.insert(newAccount, at: 0)
        } else {
            let created = LuxAiProvider(
                id: UUID().uuidString,
                name: vendorName,
                isLocal: false,
                isInstalledOrConfigured: true,
                accounts: [newAccount]
            )
            state.providers.insert(created, at: 0)
        }
    }
}
