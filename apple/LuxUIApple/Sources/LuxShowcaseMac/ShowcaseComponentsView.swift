// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxCore
import LuxTokens
import SwiftUI

#if os(macOS)
private enum ShowcaseFilterTab: String, CaseIterable, Identifiable {
    case nodes = "节点"
    case rules = "规则"
    case logs = "记录"
    var id: String { rawValue }
}

struct ShowcaseComponentsView: View {
    @Environment(\.luxTheme) private var theme
    @EnvironmentObject private var themeController: LuxThemeController

    let selectedTab: String
    @Binding var isRTL: Bool
    @Binding var isSidebarCollapsed: Bool
    let sidebarWidth: CGFloat
    let onOpenModal: () -> Void
    let onShowToast: (String) -> Void
    let onReplayDock: () -> Void

    @State private var filterTab: ShowcaseFilterTab = .nodes
    @State private var searchText = ""
    @State private var primarySwitch = true
    @State private var secondarySwitch = false
    @State private var compactSwitch = false
    @State private var showPopMenu = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing.lg) {
                headerToolbar

                if selectedTab == "beasts" {
                    beastsShowcaseSection
                } else if selectedTab == "tokens" {
                    tokensAuditSection
                } else {
                    controlsShowcaseSection
                    overlaysAndInputsSection
                    beastsShowcaseSection
                }
            }
            .padding(theme.spacing.xxl)
        }
    }

    private var headerToolbar: some View {
        HStack(spacing: theme.spacing.sm) {
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                Text("LuxUIApple 纯原生核心")
                    .font(theme.typography.pageTitle.font)
                    .foregroundStyle(theme.palette.textPrimary.swiftUIColor)
                Text("侧栏 \(isSidebarCollapsed ? Int(theme.components.sidebar.collapsedWidth) : Int(sidebarWidth))pt · 外观 \(themeController.appearanceMode.localizedLabel) · 0 WebView")
                    .font(theme.typography.caption.font)
                    .foregroundStyle(theme.palette.textSecondary.swiftUIColor)
            }

            Spacer()

            LuxSegmentedControl(
                selection: $filterTab,
                items: ShowcaseFilterTab.allCases.map { .init(option: $0, title: $0.rawValue) }
            )

            LuxIconButton(systemImage: "plus", accessibilityLabel: "新建项目") {
                onShowToast("同排 28pt 严格等高工具栏按钮")
            }

            LuxButton(isSidebarCollapsed ? "展开侧栏" : "收起侧栏", size: .sm, variant: .secondary) {
                withAnimation(theme.motion.snappySpring) {
                    isSidebarCollapsed.toggle()
                }
            }
        }
    }

    private var controlsShowcaseSection: some View {
        LuxCard {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                HStack {
                    Text("按钮阶梯（24 / 28 / 32pt）与开关（36×20 / 28×16）")
                        .font(theme.typography.sectionTitle.font)
                        .foregroundStyle(theme.palette.textPrimary.swiftUIColor)
                    Spacer()
                    HStack(spacing: theme.spacing.sm) {
                        LuxStatusDot(.success)
                        LuxStatusDot(.info)
                        LuxStatusDot(.warning)
                        LuxStatusDot(.danger)
                    }
                }

                HStack(spacing: theme.spacing.sm) {
                    LuxButton("行内 24pt", size: .xs, variant: .secondary) {
                        onShowToast("点击了 24pt 紧凑按钮")
                    }
                    LuxButton("工具栏 28pt", size: .sm, variant: .secondary) {
                        onShowToast("点击了 28pt 工具栏按钮")
                    }
                    LuxButton("主操作 32pt", size: .md, variant: .primary) {
                        onOpenModal()
                    }
                    LuxButton("危险操作", size: .md, variant: .danger) {
                        onShowToast("高危语义按钮示例")
                    }
                }

                LuxHairlineDivider(color: theme.palette.border.swiftUIColor, contrast: theme.palette.contrastMode)

                HStack(spacing: theme.spacing.xl) {
                    HStack(spacing: theme.spacing.sm) {
                        LuxSwitch(isOn: $primarySwitch, size: .standard, label: "标准开启")
                        Text("标准 ON").font(theme.typography.caption.font).foregroundStyle(theme.palette.textSecondary.swiftUIColor)
                    }
                    HStack(spacing: theme.spacing.sm) {
                        LuxSwitch(isOn: $secondarySwitch, size: .standard, label: "标准关闭")
                        Text("深色 OFF #9A9A9A").font(theme.typography.caption.font).foregroundStyle(theme.palette.textSecondary.swiftUIColor)
                    }
                    HStack(spacing: theme.spacing.sm) {
                        LuxSwitch(isOn: $compactSwitch, size: .compact, label: "紧凑开关")
                        Text("紧凑 28×16").font(theme.typography.caption.font).foregroundStyle(theme.palette.textSecondary.swiftUIColor)
                    }
                    Spacer()
                    HStack(spacing: theme.spacing.sm) {
                        LuxSwitch(isOn: $isRTL, size: .compact, label: "RTL")
                        Text("RTL").font(theme.typography.caption.font).foregroundStyle(theme.palette.textSecondary.swiftUIColor)
                    }
                }
            }
        }
    }

    private var overlaysAndInputsSection: some View {
        LuxCard {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                Text("输入框与 100% 实底尖角浮层（PopMenu / Modal / Toast）")
                    .font(theme.typography.sectionTitle.font)
                    .foregroundStyle(theme.palette.textPrimary.swiftUIColor)

                HStack(spacing: theme.spacing.sm) {
                    LuxTextInput(text: $searchText, placeholder: "搜索节点或输入关键字…", systemImage: "magnifyingglass")
                    LuxButton("尖角菜单", systemImage: "chevron.down", size: .md, variant: .secondary) {
                        withAnimation(theme.motion.fastEaseOut) {
                            showPopMenu.toggle()
                        }
                    }
                    LuxButton("触发 Toast", size: .md, variant: .secondary) {
                        onShowToast("已同步 resolvedAppTheme 到 Dock 图标")
                    }
                }

                if showPopMenu {
                    LuxPopMenu(
                        items: [
                            LuxPopMenuItem(title: "跟随系统外观", systemImage: "desktopcomputer", isSelected: themeController.appearanceMode == .system) {
                                themeController.appearanceMode = .system
                            },
                            LuxPopMenuItem(title: "切换浅色瓷白", systemImage: "sun.max", isSelected: themeController.appearanceMode == .light) {
                                themeController.appearanceMode = .light
                            },
                            LuxPopMenuItem(title: "切换深色墨黑", systemImage: "moon", isSelected: themeController.appearanceMode == .dark) {
                                themeController.appearanceMode = .dark
                            },
                            LuxPopMenuItem(title: "重播 Dock 白泽动效", systemImage: "sparkles") {
                                onReplayDock()
                            },
                        ],
                        caretAlignment: .leading,
                        onDismiss: { showPopMenu = false }
                    )
                }
            }
        }
    }

    private var beastsShowcaseSection: some View {
        LuxCard {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                HStack {
                    Text("7 大灵兽官方矢量与 380ms 点击微动效（点击任意图标触发）")
                        .font(theme.typography.sectionTitle.font)
                        .foregroundStyle(theme.palette.textPrimary.swiftUIColor)
                    Spacer()
                    LuxButton("测试 Dock 动效", size: .xs, variant: .secondary, action: onReplayDock)
                }

                HStack(spacing: theme.spacing.lg) {
                    ForEach(LuxBeastKind.allCases) { kind in
                        VStack(spacing: theme.spacing.xs) {
                            LuxBeastMarkView(beast: kind, size: 32, interactive: true)
                            Text(kind.rawValue)
                                .font(theme.typography.micro.font)
                                .foregroundStyle(theme.palette.textMuted.swiftUIColor)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private var tokensAuditSection: some View {
        LuxCard {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                Text("当前生效 Token 快照（LuxTheme.current）")
                    .font(theme.typography.sectionTitle.font)
                    .foregroundStyle(theme.palette.textPrimary.swiftUIColor)
                tokenLine("bgCanvas", theme.palette.bgCanvas.hexString)
                tokenLine("bgCard", theme.palette.bgCard.hexString)
                tokenLine("bgPopMenu", theme.palette.bgPopMenu.hexString)
                tokenLine("textPrimary / Secondary / Muted", "\(theme.palette.textPrimary.hexString) / \(theme.palette.textSecondary.hexString) / \(theme.palette.textMuted.hexString)")
                tokenLine("switchOffKnob", theme.palette.switchOffKnob.hexString)
            }
        }
    }

    private func tokenLine(_ name: String, _ value: String) -> some View {
        HStack {
            Text(name).font(theme.typography.mono.font).foregroundStyle(theme.palette.textSecondary.swiftUIColor)
            Spacer()
            Text(value).font(theme.typography.mono.font).foregroundStyle(theme.palette.textPrimary.swiftUIColor)
        }
    }
}
#endif
