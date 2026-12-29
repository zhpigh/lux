// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Page 2: AI & Models Settings (AI Assistant toggle, Auto-failover,
// Local Tools / Cloud Models tabs, QuotaRing accounts, 4-level Thinking Effort slider).

import LuxCore
import LuxTokens
import SwiftUI

public struct AiModelsSettingsView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale

    @Binding public var state: LuxAiModelsSettingsState
    @State private var activeTab: LuxAiTab = .cloudModels

    public init(state: Binding<LuxAiModelsSettingsState>) {
        self._state = state
    }

    public var body: some View {
        let p = theme.palette
        let tabItems = LuxAiTab.allCases.map {
            LuxSegmentedControl<LuxAiTab>.Item(option: $0, title: locale.string($0.stringKey))
        }
        let effortSteps = LuxThinkingEffort.allCases.map {
            LuxEffortStep(id: $0.rawValue, label: locale.string($0.stringKey))
        }

        LuxSettingsPageScaffold(
            title: locale.string("settingsAiModels"),
            subtitle: locale.string("settingsAiModelsSubtitle"),
            headerAccessory: {
                LuxSegmentedControl(selection: $activeTab, items: tabItems)
            }
        ) {
            LuxCard(padding: 0) {
                VStack(spacing: 0) {
                    toggleRow(
                        title: locale.string("aiAssistant"),
                        subtitle: locale.string("aiAssistantDesc"),
                        isOn: $state.aiAssistantEnabled
                    )
                    LuxHairlineDivider().padding(.horizontal, CGFloat(LuxMetrics.space4))
                    toggleRow(
                        title: locale.string("aiAutoFailover"),
                        subtitle: locale.string("aiAutoFailoverDesc"),
                        isOn: $state.autoFailover
                    )
                    LuxHairlineDivider().padding(.horizontal, CGFloat(LuxMetrics.space4))
                    VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space3)) {
                        HStack {
                            Text(locale.string("aiThinkingEffort"))
                                .font(LuxTypography.body.font())
                                .fontWeight(.medium)
                                .foregroundStyle(p.textPrimary.swiftUIColor)
                            Spacer()
                            LuxBadge(locale.string(state.thinkingEffort.stringKey))
                        }
                        LuxSlider(
                            selectedIndex: Binding(
                                get: { state.thinkingEffort.rawValue },
                                set: { state.thinkingEffort = LuxThinkingEffort(rawValue: $0) ?? .medium }
                            ),
                            steps: effortSteps
                        )
                    }
                    .padding(CGFloat(LuxMetrics.space4))
                }
            }

            let filtered = state.providers.filter { activeTab == .localTools ? $0.isLocal : !$0.isLocal }
            ForEach(filtered) { provider in
                providerCard(provider: provider, palette: p)
            }
        }
    }

    private func toggleRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        let p = theme.palette
        return HStack(spacing: CGFloat(LuxMetrics.space3)) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(LuxTypography.body.font())
                    .fontWeight(.medium)
                    .foregroundStyle(p.textPrimary.swiftUIColor)
                Text(subtitle)
                    .font(LuxTypography.caption.font())
                    .foregroundStyle(p.textSecondary.swiftUIColor)
            }
            Spacer()
            LuxSwitch(isOn: isOn, label: title)
        }
        .padding(.horizontal, CGFloat(LuxMetrics.space4))
        .padding(.vertical, CGFloat(LuxMetrics.space3))
    }

    private func providerCard(provider: LuxAiProvider, palette p: LuxPalette) -> some View {
        LuxCard {
            VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space3)) {
                HStack(spacing: CGFloat(LuxMetrics.space2)) {
                    LuxIcon(provider.iconKey, role: .sidebar, color: p.textPrimary)
                    Text(provider.name)
                        .font(LuxTypography.sectionTitle.font())
                        .foregroundStyle(p.textPrimary.swiftUIColor)
                    Spacer()
                    LuxStatusDot(tone: provider.isEnabled ? .success : .neutral)
                }

                ForEach(provider.accounts) { account in
                    LuxHairlineDivider()
                    HStack(spacing: CGFloat(LuxMetrics.space3)) {
                        if let bottleneck = account.bottleneckQuota {
                            LuxQuotaRing(
                                remainingPercent: bottleneck.remainingPercent,
                                isRateLimited: bottleneck.isRateLimited
                            )
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(account.displayName)
                                .font(LuxTypography.body.font())
                                .fontWeight(.medium)
                                .foregroundStyle(p.textPrimary.swiftUIColor)
                            Text(account.subtitle)
                                .font(LuxTypography.caption.font())
                                .foregroundStyle(p.textSecondary.swiftUIColor)
                        }
                        Spacer()
                        if let bottleneck = account.bottleneckQuota {
                            LuxBadge(
                                "\(locale.string(bottleneck.labelKey)) \(locale.bidiIsolateLtr("\(bottleneck.remainingPercent)%"))",
                                tone: bottleneck.isRateLimited ? .danger : (bottleneck.remainingPercent <= 25 ? .warning : .neutral)
                            )
                        }
                    }
                }
            }
        }
    }
}
