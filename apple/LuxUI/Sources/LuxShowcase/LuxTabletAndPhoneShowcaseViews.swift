// SPDX-License-Identifier: MIT OR Apache-2.0
// Dedicated iPadOS Tablet Showcase (72pt Rail + Master-Detail SplitView + Anchored Popover)
// and iOS Phone Showcase (22pt SVG Bottom Tab Bar + Dynamic Island + Fixed Inset Grouped Settings).

import LuxCore
import LuxSuite
import LuxTokens
import SwiftUI

public struct LuxTabletShowcaseView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale

    @State private var selectedNav: String = "ai"
    @State private var appearance: LuxAppearanceMode
    @State private var selectedRow: String = "flx"
    @State private var masterPowerOn: Bool = true
    @State private var monoToggleOn: Bool = true
    @State private var effortIndex: Int = 2
    @State private var query: String = ""
    @State private var settingsSelection: LuxSettingsSectionID = .aiModels
    @State private var generalState: LuxGeneralSettingsState
    @State private var aiState: LuxAiModelsSettingsState = LuxShowcaseFixtures.aiState()

    private let showSettings: Bool

    public init(
        appearance: LuxAppearanceMode = .dark,
        localeCode: String = "zh-Hans",
        showSettings: Bool = false
    ) {
        self._appearance = State(initialValue: appearance)
        self._generalState = State(initialValue: LuxShowcaseFixtures.generalState(themeMode: appearance, localeCode: localeCode))
        self.showSettings = showSettings
    }

    public var body: some View {
        if showSettings {
            LuxSettingsShellView(
                selection: $settingsSelection,
                onBack: {}
            ) { section in
                switch section {
                case .general:
                    GeneralSettingsView(state: $generalState)
                case .aiModels:
                    AiModelsSettingsView(state: $aiState)
                default:
                    AboutSettingsView(state: LuxAboutSettingsState())
                }
            }
        } else {
            LuxTabletShell(
                spirit: .jvs,
                items: LuxShowcaseFixtures.navItems(locale: locale),
                selectedItemID: $selectedNav,
                appearanceMode: $appearance,
                isSettingsSelected: false,
                masterWidth: 310
            ) {
                tabletMasterPane
            } detail: {
                tabletDetailPane
            }
        }
    }

    private var tabletMasterPane: some View {
        let p = theme.palette
        let rows: [(id: String, title: String, sub: String, flag: String, channel: String, tone: LuxSemanticTone)] = [
            ("ori", "ori · Mesh", locale.bidiIsolateLtr("10.0.0.1 · 12ms"), "flag.JP", "thirdParty.github", .success),
            ("flx", "flx · Gateway", locale.bidiIsolateLtr("14.6 MB/s"), "flag.SG", "thirdParty.claude", .success),
            ("emo", "emo · Inbox", locale.bidiIsolateLtr("3 unread"), "flag.US", "thirdParty.feishu", .info),
            ("jvs", "jvs · Companion", locale.bidiIsolateLtr("84% quota"), "flag.GB", "thirdParty.openai", .warning),
        ]

        return VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space3)) {
            HStack {
                Text("iPadOS · lux-ui")
                    .font(LuxTypography.sectionTitle.font())
                    .foregroundStyle(p.textPrimary.swiftUIColor)
                Spacer()
                LuxBadge(locale.string("tvConnected"), tone: .success)
            }

            LuxSearchField(query: $query)

            VStack(spacing: CGFloat(LuxMetrics.space2)) {
                ForEach(rows, id: \.id) { row in
                    let isSelected = (row.id == selectedRow)
                    let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusMd), style: .continuous)
                    HStack(spacing: CGFloat(LuxMetrics.space3)) {
                        LuxAvatar(initials: row.id, size: 36, channelIconKey: row.channel, statusTone: row.tone)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(row.title)
                                .font(LuxTypography.body.font())
                                .fontWeight(.medium)
                                .foregroundStyle(p.textPrimary.swiftUIColor)
                            Text(row.sub)
                                .font(LuxTypography.caption.font())
                                .foregroundStyle(p.textSecondary.swiftUIColor)
                                .luxTabularDigits()
                        }
                        Spacer()
                        LuxIcon(row.flag, role: .flag)
                    }
                    .padding(CGFloat(LuxMetrics.space3))
                    .background(shape.fill((isSelected ? p.navActive : p.bgCard).swiftUIColor))
                    .overlay(shape.strokeBorder(p.border.swiftUIColor, lineWidth: 0.5))
                }
            }
            Spacer()
        }
        .padding(CGFloat(LuxMetrics.space4))
    }

    private var tabletDetailPane: some View {
        let p = theme.palette
        let effortSteps = LuxThinkingEffort.allCases.map { LuxEffortStep(id: $0.rawValue, label: locale.string($0.stringKey)) }
        let nodes = [
            LuxTopologyNode(id: "mac", title: "Mac Studio", normalizedX: 0.22, normalizedY: 0.50, tone: .success),
            LuxTopologyNode(id: "ipad", title: "iPad Pro", normalizedX: 0.52, normalizedY: 0.28, tone: .info),
            LuxTopologyNode(id: "edge", title: "Tokyo Edge", normalizedX: 0.80, normalizedY: 0.62, tone: .success),
        ]
        let edges = [
            LuxTopologyEdge(id: "e1", fromNodeID: "mac", toNodeID: "ipad", style: .directSolid),
            LuxTopologyEdge(id: "e2", fromNodeID: "ipad", toNodeID: "edge", style: .relayDashed),
        ]

        return ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space4)) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("flx · Gateway")
                            .font(LuxTypography.pageTitle.font())
                            .foregroundStyle(p.textPrimary.swiftUIColor)
                        Text(locale.string("settingsAiModelsSubtitle"))
                            .font(LuxTypography.caption.font())
                            .foregroundStyle(p.textSecondary.swiftUIColor)
                    }
                    Spacer()
                    LuxSwitch(isOn: $masterPowerOn, tone: .semanticGreen)
                    LuxButton(locale.string("refresh"), iconKey: "refresh", variant: .secondary, size: .sm) {}
                }

                HStack(alignment: .top, spacing: CGFloat(LuxMetrics.space4)) {
                    LuxCard {
                        VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space3)) {
                            HStack {
                                Text(locale.string("aiThinkingEffort"))
                                    .font(LuxTypography.sectionTitle.font())
                                    .foregroundStyle(p.textPrimary.swiftUIColor)
                                Spacer()
                                LuxSwitch(isOn: $monoToggleOn, tone: .monochrome)
                            }
                            LuxSlider(selectedIndex: $effortIndex, steps: effortSteps)
                            LuxHairlineDivider()
                            LuxTopologyCanvasSlot(nodes: nodes, edges: edges)
                                .frame(height: 150)
                        }
                    }

                    VStack(spacing: CGFloat(LuxMetrics.space4)) {
                        LuxCard {
                            VStack(spacing: CGFloat(LuxMetrics.space2)) {
                                LuxQrCode(payload: "lux://pair/ipad-m5", size: 120, caption: locale.string("tvScanToPair"))
                            }
                            .frame(maxWidth: .infinity)
                        }

                        // Opaque anchored popover visual proof
                        LuxPopMenu(
                            items: [
                                LuxMenuAction(title: locale.string("refresh"), iconKey: "refresh", isSelected: true) {},
                                LuxMenuAction(title: locale.string("copy"), iconKey: "copy") {},
                                LuxMenuAction(title: locale.string("reset"), iconKey: "trash", isDestructive: true) {},
                            ],
                            caretAlignment: .trailing
                        )
                    }
                    .frame(width: 220)
                }
            }
            .padding(CGFloat(LuxMetrics.space5))
        }
    }
}

public struct LuxPhoneShowcaseView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale

    @State private var selectedTab: String = "home"
    @State private var masterPowerOn: Bool = true
    @State private var monoToggleOn: Bool = true
    @State private var settingsSelection: LuxSettingsSectionID = .general
    @State private var generalState: LuxGeneralSettingsState
    @State private var aiState: LuxAiModelsSettingsState = LuxShowcaseFixtures.aiState()

    private let showSettings: Bool

    public init(
        appearance: LuxAppearanceMode = .dark,
        localeCode: String = "zh-Hans",
        showSettings: Bool = false
    ) {
        self._generalState = State(initialValue: LuxShowcaseFixtures.generalState(themeMode: appearance, localeCode: localeCode))
        self.showSettings = showSettings
    }

    public var body: some View {
        if showSettings {
            LuxPhoneSettingsListView(
                sections: LuxSettingsSectionID.universalSeven,
                selection: $settingsSelection,
                onBack: {},
                onFeedbackTap: {}
            ) { section in
                switch section {
                case .general:
                    GeneralSettingsView(state: $generalState)
                case .aiModels:
                    AiModelsSettingsView(state: $aiState)
                default:
                    AboutSettingsView(state: LuxAboutSettingsState())
                }
            }
        } else {
            LuxPhoneShell(
                items: LuxShowcaseFixtures.phoneTabs(locale: locale),
                selectedItemID: $selectedTab
            ) { _ in
                phoneHomeContent
            }
        }
    }

    private var phoneHomeContent: some View {
        let p = theme.palette
        let islandState = LuxShowcaseFixtures.islandState()

        return ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space4)) {
                HStack {
                    Spacer()
                    LuxDynamicIslandCompactView(state: islandState, spirit: .jvs)
                        .frame(width: 200)
                    Spacer()
                }
                .padding(.top, CGFloat(LuxMetrics.space2))

                HStack {
                    Text("lux-ui")
                        .font(.system(size: CGFloat(LuxFormFactors.Phone.largeTitleSize), weight: .bold))
                        .foregroundStyle(p.textPrimary.swiftUIColor)
                    Spacer()
                    LuxQuotaRing(remainingPercent: 84, diameter: 34)
                }

                LuxDynamicIslandExpandedView(state: islandState, spirit: .jvs)

                LuxCard {
                    VStack(spacing: CGFloat(LuxMetrics.space3)) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(locale.string("aiAssistant"))
                                    .font(LuxTypography.body.font())
                                    .fontWeight(.semibold)
                                    .foregroundStyle(p.textPrimary.swiftUIColor)
                                Text(locale.bidiIsolateLtr("14.6 MB/s · Tokyo"))
                                    .font(LuxTypography.caption.font())
                                    .foregroundStyle(p.textSecondary.swiftUIColor)
                            }
                            Spacer()
                            LuxSwitch(isOn: $masterPowerOn, tone: .semanticGreen)
                        }
                        LuxHairlineDivider()
                        HStack {
                            Text(locale.string("aiAutoFailover"))
                                .font(LuxTypography.body.font())
                                .foregroundStyle(p.textSecondary.swiftUIColor)
                            Spacer()
                            LuxSwitch(isOn: $monoToggleOn, tone: .monochrome)
                        }
                    }
                }

                LuxListCard(rows: [
                    LuxListCardRow(id: "jp", title: "Tokyo · Direct", iconKey: "flag.JP", trailingText: locale.bidiIsolateLtr("18 ms")),
                    LuxListCardRow(id: "sg", title: "Singapore · Edge", iconKey: "flag.SG", trailingText: locale.bidiIsolateLtr("32 ms")),
                    LuxListCardRow(id: "us", title: "San Jose · Relay", iconKey: "flag.US", trailingText: locale.bidiIsolateLtr("118 ms")),
                ])
            }
            .padding(.horizontal, CGFloat(LuxMetrics.space4))
            .padding(.bottom, CGFloat(LuxMetrics.space5))
        }
    }
}
