// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxCore
import LuxTokens
import SwiftUI

#if os(macOS)
struct ShowcaseRootView: View {
    @EnvironmentObject private var themeController: LuxThemeController
    @Environment(\.luxTheme) private var theme

    let coordinator: LuxMacAppCoordinator

    @State private var selectedNavID = "components"
    @State private var showSettings = false
    @State private var selectedSettingsID = "general"
    @State private var sidebarWidth: CGFloat = LuxMetrics.sidebarExpandedWidth
    @State private var isSidebarCollapsed = false
    @State private var settingsWidth: CGFloat = LuxMetrics.settingsSidebarDefaultWidth
    @State private var isRTL = false

    @State private var showModal = false
    @State private var toastMessage: String?

    private let mainNavItems: [LuxSidebarNavItem] = [
        LuxSidebarNavItem(id: "components", title: "基础组件", systemImage: "square.grid.2x2"),
        LuxSidebarNavItem(id: "beasts", title: "灵兽动效", systemImage: "sparkles"),
        LuxSidebarNavItem(id: "tokens", title: "光学标尺", systemImage: "slider.horizontal.3"),
    ]

    private let settingsNavItems: [LuxSidebarNavItem] = [
        LuxSidebarNavItem(id: "general", title: "通用外观", systemImage: "paintbrush"),
        LuxSidebarNavItem(id: "layout", title: "布局镜像", systemImage: "rectangle.split.2x1"),
        LuxSidebarNavItem(id: "about", title: "关于框架", systemImage: "info.circle"),
    ]

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if showSettings {
                LuxSettingsSplitView(
                    items: settingsNavItems,
                    selectedItemID: $selectedSettingsID,
                    settingsWidth: $settingsWidth,
                    onBack: { showSettings = false }
                ) {
                    settingsDetailPane
                }
            } else {
                LuxSidebarShell(
                    beast: .jvs,
                    brandTitle: "LuxUI",
                    items: mainNavItems,
                    selectedItemID: $selectedNavID,
                    appearanceMode: $themeController.appearanceMode,
                    sidebarWidth: $sidebarWidth,
                    isCollapsed: $isSidebarCollapsed,
                    isSettingsSelected: showSettings,
                    onFeedbackTap: {
                        toastMessage = "已打开反馈面板 · 纯原生零 WebView"
                    },
                    onSettingsTap: {
                        showSettings = true
                    }
                ) {
                    ShowcaseComponentsView(
                        selectedTab: selectedNavID,
                        isRTL: $isRTL,
                        isSidebarCollapsed: $isSidebarCollapsed,
                        sidebarWidth: sidebarWidth,
                        onOpenModal: { showModal = true },
                        onShowToast: { msg in toastMessage = msg },
                        onReplayDock: { coordinator.playDockReopenAnimation() }
                    )
                }
            }

            if let toastMessage {
                LuxToast(
                    message: toastMessage,
                    status: .success,
                    onDismiss: { self.toastMessage = nil }
                )
                .padding(theme.spacing.lg)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            LuxModal(
                isPresented: $showModal,
                title: "纯原生 100% 实底弹窗",
                subtitle: "遵循 LuxMaterials.modal (.opaqueSolid) 规范，无模糊透字。"
            ) {
                Text("主画布严格保持 #0A0A0A / #FAFAFB，弹窗实底保持 #222224 / #FFFFFF 并带 0.5pt 发丝线与顶光微高光。")
                    .font(theme.typography.body.font)
                    .foregroundStyle(theme.palette.textSecondary.swiftUIColor)
            } footer: {
                LuxButton("取消", size: .md, variant: .secondary) {
                    showModal = false
                }
                LuxButton("确认执行", size: .md, variant: .primary) {
                    showModal = false
                    toastMessage = "操作已确认"
                }
            }
        }
        .environment(\.layoutDirection, isRTL ? .rightToLeft : .leftToRight)
    }

    private var settingsDetailPane: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing.lg) {
                Text("设置 · 可拖拽侧栏（\(Int(settingsWidth))pt）")
                    .font(theme.typography.pageTitle.font)
                    .foregroundStyle(theme.palette.textPrimary.swiftUIColor)

                LuxCard {
                    VStack(alignment: .leading, spacing: theme.spacing.md) {
                        HStack {
                            Text("外观模式")
                                .font(theme.typography.bodyMedium.font)
                                .foregroundStyle(theme.palette.textPrimary.swiftUIColor)
                            Spacer()
                            LuxSegmentedControl(
                                selection: $themeController.appearanceMode,
                                items: LuxAppearanceMode.allCases.map {
                                    .init(option: $0, title: $0.localizedLabel)
                                }
                            )
                        }

                        LuxHairlineDivider(color: theme.palette.border.swiftUIColor, contrast: theme.palette.contrastMode)

                        HStack {
                            Text("高对比度模式")
                                .font(theme.typography.bodyMedium.font)
                                .foregroundStyle(theme.palette.textPrimary.swiftUIColor)
                            Spacer()
                            LuxSwitch(
                                isOn: Binding(
                                    get: { themeController.contrastMode == .highContrast },
                                    set: { themeController.contrastMode = $0 ? .highContrast : .standard }
                                ),
                                label: "高对比度模式"
                            )
                        }

                        LuxHairlineDivider(color: theme.palette.border.swiftUIColor, contrast: theme.palette.contrastMode)

                        HStack {
                            Text("RTL 镜像预览")
                                .font(theme.typography.bodyMedium.font)
                                .foregroundStyle(theme.palette.textPrimary.swiftUIColor)
                            Spacer()
                            LuxSwitch(isOn: $isRTL, label: "RTL 镜像预览")
                        }
                    }
                }
            }
            .padding(theme.spacing.xxl)
        }
    }
}
#endif
