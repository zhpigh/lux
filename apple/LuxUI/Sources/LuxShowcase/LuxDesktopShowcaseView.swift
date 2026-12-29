// SPDX-License-Identifier: MIT OR Apache-2.0
// Shared Showcase Sample Data & Reusable Device Showcase Views (macOS Desktop, iPadOS Tablet, iOS Phone).
// 100% localized via LuxStrings, 100% SVG icons via LuxIcon, zero hardcoded CJK.

import LuxCore
import LuxSuite
import LuxTokens
import SwiftUI

public enum LuxShowcaseFixtures {
    public static func navItems(locale: LuxLocaleEnv, tier: LuxStringTier = .compact) -> [LuxNavItem] {
        [
            LuxNavItem(id: "home", title: locale.string("settingsGeneral", tier: tier), iconKey: "home"),
            LuxNavItem(id: "ai", title: locale.string("settingsAiModels", tier: tier), iconKey: "aiSpark"),
            LuxNavItem(id: "mesh", title: locale.string("settingsMcpCli", tier: tier), iconKey: "mesh"),
            LuxNavItem(id: "logs", title: locale.string("settingsOpLog", tier: tier), iconKey: "history"),
        ]
    }

    public static func phoneTabs(locale: LuxLocaleEnv) -> [LuxMobileTabItem] {
        [
            LuxMobileTabItem(id: "home", label: locale.string("settingsGeneral", tier: .compact), iconKey: "home"),
            LuxMobileTabItem(id: "ai", label: locale.string("settingsAiModels", tier: .compact), iconKey: "aiSpark"),
            LuxMobileTabItem(id: "mesh", label: locale.string("settingsMcpCli", tier: .compact), iconKey: "mesh"),
            LuxMobileTabItem(id: "settings", label: locale.string("settings", tier: .compact), iconKey: "settings"),
        ]
    }

    public static func generalState(themeMode: LuxAppearanceMode, localeCode: String) -> LuxGeneralSettingsState {
        LuxGeneralSettingsState(
            launchAtLogin: true,
            silentLaunchToTray: true,
            appearance: themeMode,
            languageCode: localeCode
        )
    }

    public static func aiState() -> LuxAiModelsSettingsState {
        LuxAiModelsSettingsState(
            aiAssistantEnabled: true,
            autoFailover: true,
            thinkingEffort: .high,
            providers: [
                LuxAiProvider(
                    id: "anthropic",
                    name: "Anthropic",
                    iconKey: "thirdParty.claude",
                    isLocal: false,
                    isEnabled: true,
                    accounts: [
                        LuxAiAccount(
                            id: "acc-1",
                            displayName: "Primary Studio",
                            subtitle: "claude-opus-4 · 200K",
                            isEnabled: true,
                            quotas: [
                                LuxQuotaDimension(id: "5h", labelKey: "quotaFiveHour", remainingPercent: 84, resetText: "2h 15m"),
                                LuxQuotaDimension(id: "wk", labelKey: "quotaWeekly", remainingPercent: 88, resetText: "4d"),
                            ]
                        )
                    ]
                ),
                LuxAiProvider(
                    id: "openai",
                    name: "OpenAI",
                    iconKey: "thirdParty.openai",
                    isLocal: false,
                    isEnabled: true,
                    accounts: [
                        LuxAiAccount(
                            id: "acc-2",
                            displayName: "Backup Pool",
                            subtitle: "gpt-5 · 128K",
                            isEnabled: true,
                            quotas: [
                                LuxQuotaDimension(id: "5h", labelKey: "quotaFiveHour", remainingPercent: 22, resetText: "45m"),
                            ]
                        )
                    ]
                ),
            ]
        )
    }

    public static func islandState() -> LuxDynamicIslandContentState {
        LuxDynamicIslandContentState(
            phase: .controlling,
            targetAppName: "jvs · Studio",
            humanActionSummary: "Syncing workspace · 14.6 MB/s",
            currentStep: 3,
            totalSteps: 5,
            elapsedSeconds: 42
        )
    }
}

public struct LuxDesktopShowcaseView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale

    @State private var selectedNav: String = "home"
    @State private var appearance: LuxAppearanceMode
    @State private var sidebarWidth: CGFloat = CGFloat(LuxMetrics.sidebarDefaultWidth)
    @State private var isCollapsed: Bool = false
    @State private var masterPowerOn: Bool = true
    @State private var monoToggleOn: Bool = true
    @State private var effortIndex: Int = 2
    @State private var selectedFilter: String = "all"
    @State private var settingsSelection: LuxSettingsSectionID = .general
    @State private var generalState: LuxGeneralSettingsState
    @State private var aiState: LuxAiModelsSettingsState = LuxShowcaseFixtures.aiState()
    @StateObject private var orbModel = LuxFloatingOrbModel(phase: .working, workingStatusText: "jvs · 84%")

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
        ZStack(alignment: .topLeading) {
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
                LuxSidebarShell(
                    spirit: .jvs,
                    brandTitle: "lux-ui",
                    items: LuxShowcaseFixtures.navItems(locale: locale),
                    selectedItemID: $selectedNav,
                    appearanceMode: $appearance,
                    sidebarWidth: $sidebarWidth,
                    isCollapsed: $isCollapsed,
                    isSettingsSelected: false,
                    showTrafficLightInset: true
                ) {
                    desktopCanvas
                }
            }

            // Visual indicator of macOS traffic lights (auto-mirrors to top-right in RTL!)
            HStack(spacing: 8) {
                Circle().fill(theme.palette.statusDanger.swiftUIColor).frame(width: 11, height: 11)
                Circle().fill(theme.palette.statusWarning.swiftUIColor).frame(width: 11, height: 11)
                Circle().fill(theme.palette.statusSuccess.swiftUIColor).frame(width: 11, height: 11)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
        }
    }

    private var desktopCanvas: some View {
        let p = theme.palette
        let effortSteps = LuxThinkingEffort.allCases.map { LuxEffortStep(id: $0.rawValue, label: locale.string($0.stringKey)) }
        let filters = [
            LuxFilterChip(id: "all", label: locale.string("opLogAll"), count: 12),
            LuxFilterChip(id: "ai", label: locale.string("opLogAi"), iconKey: "aiSpark", count: 7),
            LuxFilterChip(id: "human", label: locale.string("opLogHuman"), iconKey: "user", count: 5),
        ]

        return ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space4)) {
                HStack(alignment: .center, spacing: CGFloat(LuxMetrics.space3)) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("lux-ui v2.0")
                            .font(LuxTypography.pageTitle.font())
                            .foregroundStyle(p.textPrimary.swiftUIColor)
                        Text(locale.string("settingsAiModelsSubtitle"))
                            .font(LuxTypography.caption.font())
                            .foregroundStyle(p.textSecondary.swiftUIColor)
                    }
                    Spacer()
                    LuxKeycap("⌘K")
                    LuxBadge(locale.bidiIsolateLtr("14.6 MB/s"), tone: .success, iconKey: "bolt")
                    LuxButton(locale.string("apply"), iconKey: "check", variant: .primary, size: .sm) {}
                }

                LuxFilterBar(chips: filters, selectedID: $selectedFilter)

                HStack(alignment: .top, spacing: CGFloat(LuxMetrics.space4)) {
                    LuxCard {
                        VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space3)) {
                            HStack {
                                Text(locale.string("aiAssistant"))
                                    .font(LuxTypography.sectionTitle.font())
                                    .foregroundStyle(p.textPrimary.swiftUIColor)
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
                            LuxHairlineDivider()
                            Text(locale.string("aiThinkingEffort"))
                                .font(LuxTypography.caption.font())
                                .foregroundStyle(p.textSecondary.swiftUIColor)
                            LuxSlider(selectedIndex: $effortIndex, steps: effortSteps)
                        }
                    }

                    LuxCard {
                        VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space3)) {
                            HStack {
                                Text(locale.string("quotaRemaining"))
                                    .font(LuxTypography.sectionTitle.font())
                                    .foregroundStyle(p.textPrimary.swiftUIColor)
                                Spacer()
                                LuxQuotaRing(remainingPercent: 84, diameter: 34)
                            }
                            LuxProgressBar(progress: 0.84, tone: .success, height: 4)
                            LuxSparklineView(
                                series: LuxSparklineSeries(samples: [12, 18, 15, 26, 22, 31, 29, 38]),
                                tone: .info
                            )
                            .frame(height: 44)
                            HStack(spacing: CGFloat(LuxMetrics.space1 + 2)) {
                                ForEach(["flag.CN", "flag.US", "flag.JP", "flag.GB", "flag.DE", "flag.AE"], id: \.self) { flag in
                                    LuxIcon(flag, role: .custom(14))
                                }
                                Spacer(minLength: CGFloat(LuxMetrics.space1))
                                LuxFloatingOrbView(model: orbModel, spirit: .jvs)
                            }
                        }
                    }
                }

                LuxTable(
                    columns: [
                        LuxTableColumn(id: "brand", title: locale.string("aiLocalTools")),
                        LuxTableColumn(id: "endpoint", title: locale.string("tvConnected")),
                        LuxTableColumn(id: "rate", title: locale.string("quotaRemaining"), alignment: .trailing),
                    ],
                    rows: [
                        LuxTableRow(id: "1", cells: ["ori", locale.bidiIsolateLtr("10.0.0.1:443"), locale.bidiIsolateLtr("98%")]),
                        LuxTableRow(id: "2", cells: ["flx", locale.bidiIsolateLtr("127.0.0.1:7890"), locale.bidiIsolateLtr("84%")]),
                        LuxTableRow(id: "3", cells: ["jvs", locale.bidiIsolateLtr("127.0.0.1:39281"), locale.bidiIsolateLtr("62%")]),
                    ],
                    selectedRowID: "2"
                )

                HStack(spacing: CGFloat(LuxMetrics.space4)) {
                    ForEach(LuxSpiritKind.allCases) { spirit in
                        VStack(spacing: 4) {
                            LuxSpiritMarkView(spirit: spirit, size: 22, interactive: false)
                            Text(spirit.brandCode)
                                .font(LuxTypography.micro.font())
                                .foregroundStyle(p.textMuted.swiftUIColor)
                        }
                    }
                    Spacer()
                    ForEach(["thirdParty.claude", "thirdParty.openai", "thirdParty.gemini", "thirdParty.github"], id: \.self) { tp in
                        LuxIcon(tp, role: .sidebar, color: p.textSecondary)
                    }
                }
            }
            .padding(CGFloat(LuxMetrics.space6))
            .frame(maxWidth: CGFloat(LuxMetrics.contentMaxWidth), alignment: .leading)
        }
    }
}
