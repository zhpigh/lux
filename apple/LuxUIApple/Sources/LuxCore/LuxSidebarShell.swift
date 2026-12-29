// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

/// Sidebar navigation entry model.
public struct LuxSidebarNavItem: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let systemImage: String

    public init(id: String, title: String, systemImage: String) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
    }
}

/// Locked `.sb-foot` footer strictly enforcing SSOT order:
/// - Expanded: `反馈 (square.and.pencil)` -> `设置 (gearshape)` -> `[🖥 | ☀ | ☾]` (`28pt` segmented)
/// - Collapsed (`72pt`): `反馈` -> `设置` -> single centered `17pt` frameless theme-cycle button (NEVER disappears).
public struct LuxSidebarFooter: View {
    @Environment(\.luxTheme) private var theme
    @Binding private var appearanceMode: LuxAppearanceMode
    private let isCollapsed: Bool
    private let isSettingsSelected: Bool
    private let onFeedbackTap: () -> Void
    private let onSettingsTap: () -> Void

    @State private var hoveredKey: String?

    public init(
        appearanceMode: Binding<LuxAppearanceMode>,
        isCollapsed: Bool,
        isSettingsSelected: Bool = false,
        onFeedbackTap: @escaping () -> Void,
        onSettingsTap: @escaping () -> Void
    ) {
        self._appearanceMode = appearanceMode
        self.isCollapsed = isCollapsed
        self.isSettingsSelected = isSettingsSelected
        self.onFeedbackTap = onFeedbackTap
        self.onSettingsTap = onSettingsTap
    }

    public var body: some View {
        let sb = theme.components.sidebar
        let themeItems = LuxAppearanceMode.allCases.map {
            LuxSegmentedControl<LuxAppearanceMode>.Item(option: $0, systemImage: $0.sfSymbolName)
        }

        VStack(alignment: isCollapsed ? .center : .leading, spacing: sb.footerSpacing) {
            footerRow(
                key: "feedback",
                title: "反馈",
                systemImage: "square.and.pencil",
                isSelected: false,
                action: onFeedbackTap
            )

            footerRow(
                key: "settings",
                title: "设置",
                systemImage: "gearshape",
                isSelected: isSettingsSelected,
                action: onSettingsTap
            )

            // Dual-mode always-present theme slot: collapsed theme button NEVER disappears on drag/toggle.
            ZStack {
                if isCollapsed {
                    Button {
                        appearanceMode = appearanceMode.nextCycleMode
                    } label: {
                        LuxIcon(
                            appearanceMode.sfSymbolName,
                            role: .collapsedTheme,
                            color: hoveredKey == "theme" ? sb.navTextActive : sb.navTextInactive
                        )
                        .frame(width: sb.collapsedThemeButtonSize, height: sb.collapsedThemeButtonSize, alignment: .center)
                        .background(
                            RoundedRectangle(cornerRadius: sb.navItemCornerRadius, style: .continuous)
                                .fill(hoveredKey == "theme" ? sb.navHover.swiftUIColor : .clear)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .onHover { hovering in
                        hoveredKey = hovering ? "theme" : (hoveredKey == "theme" ? nil : hoveredKey)
                    }
                    .help("切换外观：\(appearanceMode.localizedLabel)")
                    .accessibilityLabel("切换外观")
                    .accessibilityValue(appearanceMode.localizedLabel)
                } else {
                    LuxSegmentedControl(
                        selection: $appearanceMode,
                        items: themeItems,
                        fullWidth: true
                    )
                    .padding(.top, theme.spacing.xs)
                }
            }
        }
    }

    private func footerRow(
        key: String,
        title: String,
        systemImage: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        let sb = theme.components.sidebar
        let isHovered = (hoveredKey == key)
        let bg: Color = isSelected
            ? sb.navActive.swiftUIColor
            : (isHovered ? sb.navHover.swiftUIColor : .clear)
        let fg = (isSelected || isHovered) ? sb.navTextActive : sb.navTextInactive
        let rowShape = RoundedRectangle(cornerRadius: sb.navItemCornerRadius, style: .continuous)

        return Button(action: action) {
            HStack(spacing: sb.navItemGap) {
                LuxIcon(systemImage, role: .sidebar, color: fg)
                if !isCollapsed {
                    Text(title)
                        .font(theme.typography.nav.font)
                        .foregroundStyle(fg.swiftUIColor)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
            }
            .padding(.horizontal, isCollapsed ? 0 : sb.navItemHorizontalPadding)
            .frame(
                width: isCollapsed ? sb.collapsedThemeButtonSize : nil,
                height: sb.navItemHeight,
                alignment: isCollapsed ? .center : .leading
            )
            .frame(maxWidth: isCollapsed ? .infinity : .infinity, alignment: isCollapsed ? .center : .leading)
            .background(
                rowShape
                    .fill(bg)
                    .frame(width: isCollapsed ? sb.collapsedThemeButtonSize : nil)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            hoveredKey = hovering ? key : (hoveredKey == key ? nil : hoveredKey)
        }
        .help(title)
        .accessibilityLabel(title)
    }
}

/// Complete Lux desktop split shell:
/// - Left `NSVisualEffectView(.sidebar)` vibrancy + whole-sidebar window drag
/// - Main sidebar (`156pt` expanded / `72pt` collapsed, `118-240pt` draggable, `< 96pt` snap-collapse, double-click reset, RTL mirrored)
/// - Locked `.sb-foot` footer (`反馈 -> 设置 -> [🖥|☀|☾]` / `17pt` centered collapsed button)
/// - Right 100% opaque `#0A0A0A` / `#FAFAFB` main canvas (zero wallpaper tint bleed).
public struct LuxSidebarShell<MainContent: View>: View {
    @Environment(\.luxTheme) private var theme

    private let beast: LuxBeastKind
    private let brandTitle: String
    private let items: [LuxSidebarNavItem]
    @Binding private var selectedItemID: String
    @Binding private var appearanceMode: LuxAppearanceMode
    @Binding private var sidebarWidth: CGFloat
    @Binding private var isCollapsed: Bool
    private let isSettingsSelected: Bool
    private let onFeedbackTap: () -> Void
    private let onSettingsTap: () -> Void
    private let mainContent: MainContent

    @State private var dragStartWidth: CGFloat?
    @State private var dragStartCollapsed: Bool = false
    @State private var hoveredNavID: String?

    public init(
        beast: LuxBeastKind = .jvs,
        brandTitle: String,
        items: [LuxSidebarNavItem],
        selectedItemID: Binding<String>,
        appearanceMode: Binding<LuxAppearanceMode>,
        sidebarWidth: Binding<CGFloat>,
        isCollapsed: Binding<Bool>,
        isSettingsSelected: Bool = false,
        onFeedbackTap: @escaping () -> Void,
        onSettingsTap: @escaping () -> Void,
        @ViewBuilder mainContent: () -> MainContent
    ) {
        self.beast = beast
        self.brandTitle = brandTitle
        self.items = items
        self._selectedItemID = selectedItemID
        self._appearanceMode = appearanceMode
        self._sidebarWidth = sidebarWidth
        self._isCollapsed = isCollapsed
        self.isSettingsSelected = isSettingsSelected
        self.onFeedbackTap = onFeedbackTap
        self.onSettingsTap = onSettingsTap
        self.mainContent = mainContent()
    }

    public var body: some View {
        let sb = theme.components.sidebar
        let effectiveWidth = isCollapsed ? sb.collapsedWidth : sidebarWidth

        HStack(spacing: 0) {
            ZStack {
                LuxSidebarVisualEffectView(enableWindowDrag: true)
                    .ignoresSafeArea(.container, edges: .top)

                VStack(alignment: isCollapsed ? .center : .leading, spacing: theme.spacing.sm) {
                    brandHeader(sb: sb)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: isCollapsed ? .center : .leading, spacing: sb.footerSpacing) {
                            ForEach(items) { item in
                                navRow(item: item, sb: sb)
                            }
                        }
                    }

                    Spacer(minLength: theme.spacing.sm)

                    LuxSidebarFooter(
                        appearanceMode: $appearanceMode,
                        isCollapsed: isCollapsed,
                        isSettingsSelected: isSettingsSelected,
                        onFeedbackTap: onFeedbackTap,
                        onSettingsTap: onSettingsTap
                    )
                }
                .padding(.horizontal, sb.contentHorizontalPadding)
                .padding(.top, LuxPalette.macTrafficLightTopInset + sb.headerTopPadding)
                .padding(.bottom, theme.spacing.md)
            }
            .frame(width: effectiveWidth)

            ZStack(alignment: .leading) {
                // Right main canvas strictly 100% opaque solid (#0A0A0A / #FAFAFB)
                sb.canvasBackground.swiftUIColor
                    .opacity(sb.canvasMaterial.requiredOpacity)
                    .ignoresSafeArea()

                mainContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .overlay(alignment: .leading) {
                LuxSidebarResizer(
                    onDragChanged: { translationX, isRTL in
                        if dragStartWidth == nil {
                            dragStartWidth = sidebarWidth
                            dragStartCollapsed = isCollapsed
                        }
                        let result = LuxSidebarResizeLogic.computeMainDrag(
                            startWidth: dragStartWidth ?? sb.expandedWidth,
                            startCollapsed: dragStartCollapsed,
                            translationX: translationX,
                            isRTL: isRTL,
                            tokens: sb
                        )
                        isCollapsed = result.isCollapsed
                        if !result.isCollapsed {
                            sidebarWidth = result.width
                        }
                    },
                    onDragEnded: {
                        dragStartWidth = nil
                    },
                    onDoubleClickReset: {
                        withAnimation(theme.motion.snappySpring) {
                            isCollapsed = false
                            sidebarWidth = sb.expandedWidth
                        }
                    }
                )
                .offset(x: -sb.resizerHitWidth * 0.5)
            }
        }
        .luxFullBleedWindowChrome()
    }

    private func brandHeader(sb: LuxComponentTokens.Sidebar) -> some View {
        HStack(spacing: sb.navItemGap) {
            LuxBeastMarkView(beast: beast, size: sb.brandMarkSize, interactive: true)
            if !isCollapsed {
                Text(brandTitle)
                    .font(theme.typography.bodyMedium.font)
                    .foregroundStyle(sb.navTextActive.swiftUIColor)
                    .lineLimit(1)
                Spacer(minLength: 0)
                LuxIconButton(
                    systemImage: "sidebar.leading",
                    bordered: false,
                    accessibilityLabel: "收起侧栏"
                ) {
                    withAnimation(theme.motion.snappySpring) {
                        isCollapsed = true
                    }
                }
            }
        }
        .padding(.horizontal, isCollapsed ? 0 : theme.spacing.xs)
        .frame(height: sb.navItemHeight)
        .frame(maxWidth: .infinity, alignment: isCollapsed ? .center : .leading)
        .onTapGesture(count: 2) {
            if isCollapsed {
                withAnimation(theme.motion.snappySpring) {
                    isCollapsed = false
                    sidebarWidth = sb.expandedWidth
                }
            }
        }
    }

    private func navRow(item: LuxSidebarNavItem, sb: LuxComponentTokens.Sidebar) -> some View {
        let isSelected = (!isSettingsSelected && selectedItemID == item.id)
        let isHovered = (hoveredNavID == item.id)
        let bg: Color = isSelected
            ? sb.navActive.swiftUIColor
            : (isHovered ? sb.navHover.swiftUIColor : .clear)
        let fg = (isSelected || isHovered) ? sb.navTextActive : sb.navTextInactive
        let shape = RoundedRectangle(cornerRadius: sb.navItemCornerRadius, style: .continuous)

        return Button {
            selectedItemID = item.id
        } label: {
            HStack(spacing: sb.navItemGap) {
                LuxIcon(item.systemImage, role: .sidebar, color: fg)
                if !isCollapsed {
                    Text(item.title)
                        .font(theme.typography.nav.font)
                        .foregroundStyle(fg.swiftUIColor)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
            }
            .padding(.horizontal, isCollapsed ? 0 : sb.navItemHorizontalPadding)
            .frame(
                width: isCollapsed ? sb.collapsedThemeButtonSize : nil,
                height: sb.navItemHeight,
                alignment: isCollapsed ? .center : .leading
            )
            .frame(maxWidth: .infinity, alignment: isCollapsed ? .center : .leading)
            .background(
                shape
                    .fill(bg)
                    .frame(width: isCollapsed ? sb.collapsedThemeButtonSize : nil)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            hoveredNavID = hovering ? item.id : (hoveredNavID == item.id ? nil : hoveredNavID)
        }
        .help(item.title)
    }
}
