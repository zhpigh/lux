// SPDX-License-Identifier: MIT OR Apache-2.0
// Device 1 (macOS Desktop): LuxSidebarShell (156/72pt draggable, ew-resize, locked .sb-foot,
// frosted sidebar vibrancy, 100% opaque right canvas, RTL mirrored traffic lights & layout).

import LuxTokens
import SwiftUI

public struct LuxNavItem: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let iconKey: String
    public let badgeCount: Int?

    public init(id: String, title: String, iconKey: String, badgeCount: Int? = nil) {
        self.id = id
        self.title = title
        self.iconKey = iconKey
        self.badgeCount = badgeCount
    }
}

public typealias LuxSidebarNavItem = LuxNavItem

public struct LuxSidebarFooter: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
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
        let p = theme.palette
        let themeItems = LuxAppearanceMode.allCases.map {
            LuxSegmentedControl<LuxAppearanceMode>.Item(option: $0, iconKey: $0.iconKey)
        }

        VStack(alignment: isCollapsed ? .center : .leading, spacing: CGFloat(LuxMetrics.space1)) {
            footerRow(
                key: "feedback",
                title: locale.string("feedback"),
                iconKey: "feedback",
                iconRole: .feedback,
                isSelected: false,
                action: onFeedbackTap
            )

            footerRow(
                key: "settings",
                title: locale.string("settings"),
                iconKey: "settings",
                iconRole: .sidebar,
                isSelected: isSettingsSelected,
                action: onSettingsTap
            )

            if isCollapsed {
                Button {
                    appearanceMode = appearanceMode.nextCycleMode
                } label: {
                    LuxIcon(
                        appearanceMode.iconKey,
                        role: .collapsedTheme,
                        color: hoveredKey == "theme" ? p.textPrimary : p.textSecondary
                    )
                    .frame(width: 40, height: CGFloat(LuxMetrics.navItemHeight), alignment: .center)
                    .background(
                        RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.navItemRadius), style: .continuous)
                            .fill(hoveredKey == "theme" ? p.navHover.swiftUIColor : .clear)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .center)
                .onHover { hoveredKey = $0 ? "theme" : (hoveredKey == "theme" ? nil : hoveredKey) }
                .help(locale.string("switchTheme"))
                .accessibilityLabel(locale.string("switchTheme"))
            } else {
                LuxSegmentedControl(selection: $appearanceMode, items: themeItems, fullWidth: true)
                    .padding(.top, CGFloat(LuxMetrics.space1))
            }
        }
    }

    private func footerRow(
        key: String,
        title: String,
        iconKey: String,
        iconRole: LuxIcon.SizeRole,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        let p = theme.palette
        let isHovered = (hoveredKey == key)
        let bg = isSelected ? p.navActive : (isHovered ? p.navHover : p.transparent)
        let fg = (isSelected || isHovered) ? p.textPrimary : p.textSecondary
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.navItemRadius), style: .continuous)

        return Button(action: action) {
            HStack(spacing: CGFloat(LuxMetrics.space2 + 2)) {
                LuxIcon(iconKey, role: iconRole, color: fg)
                if !isCollapsed {
                    Text(title)
                        .font(LuxTypography.navItem.font())
                        .foregroundStyle(fg.swiftUIColor)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
            }
            .padding(.horizontal, isCollapsed ? 0 : CGFloat(LuxMetrics.navItemPaddingX))
            .frame(
                width: isCollapsed ? 40 : nil,
                height: CGFloat(LuxMetrics.navItemHeight),
                alignment: isCollapsed ? .center : .leading
            )
            .frame(maxWidth: .infinity, alignment: isCollapsed ? .center : .leading)
            .background(shape.fill(bg.swiftUIColor).frame(width: isCollapsed ? 40 : nil))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hoveredKey = $0 ? key : (hoveredKey == key ? nil : hoveredKey) }
        .help(title)
        .accessibilityLabel(title)
    }
}

public struct LuxSidebarShell<MainContent: View>: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale

    private let spirit: LuxSpiritKind
    private let brandTitle: String
    private let items: [LuxNavItem]
    @Binding private var selectedItemID: String
    @Binding private var appearanceMode: LuxAppearanceMode
    @Binding private var sidebarWidth: CGFloat
    @Binding private var isCollapsed: Bool
    private let isSettingsSelected: Bool
    private let showTrafficLightInset: Bool
    private let onFeedbackTap: () -> Void
    private let onSettingsTap: () -> Void
    private let mainContent: MainContent

    @State private var dragStartWidth: CGFloat?
    @State private var dragStartCollapsed: Bool = false
    @State private var hoveredNavID: String?

    public init(
        spirit: LuxSpiritKind = .jvs,
        brandTitle: String,
        items: [LuxNavItem],
        selectedItemID: Binding<String>,
        appearanceMode: Binding<LuxAppearanceMode>,
        sidebarWidth: Binding<CGFloat>,
        isCollapsed: Binding<Bool>,
        isSettingsSelected: Bool = false,
        showTrafficLightInset: Bool = true,
        onFeedbackTap: @escaping () -> Void = {},
        onSettingsTap: @escaping () -> Void = {},
        @ViewBuilder mainContent: () -> MainContent
    ) {
        self.spirit = spirit
        self.brandTitle = brandTitle
        self.items = items
        self._selectedItemID = selectedItemID
        self._appearanceMode = appearanceMode
        self._sidebarWidth = sidebarWidth
        self._isCollapsed = isCollapsed
        self.isSettingsSelected = isSettingsSelected
        self.showTrafficLightInset = showTrafficLightInset
        self.onFeedbackTap = onFeedbackTap
        self.onSettingsTap = onSettingsTap
        self.mainContent = mainContent()
    }

    public var body: some View {
        let p = theme.palette
        let effectiveWidth = isCollapsed ? CGFloat(LuxMetrics.sidebarCollapsedWidth) : sidebarWidth

        HStack(spacing: 0) {
            ZStack {
                LuxSidebarVisualEffectView(enableWindowDrag: true)
                    .ignoresSafeArea(.container, edges: .top)

                VStack(alignment: isCollapsed ? .center : .leading, spacing: CGFloat(LuxMetrics.space2)) {
                    brandHeader(palette: p)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: isCollapsed ? .center : .leading, spacing: CGFloat(LuxMetrics.space1)) {
                            ForEach(items) { item in
                                navRow(item: item, palette: p)
                            }
                        }
                    }

                    Spacer(minLength: CGFloat(LuxMetrics.space2))

                    LuxSidebarFooter(
                        appearanceMode: $appearanceMode,
                        isCollapsed: isCollapsed,
                        isSettingsSelected: isSettingsSelected,
                        onFeedbackTap: onFeedbackTap,
                        onSettingsTap: onSettingsTap
                    )
                }
                .padding(.horizontal, CGFloat(LuxMetrics.space2))
                .padding(.top, (showTrafficLightInset ? LuxHairline.macTrafficLightTopInset : 0) + CGFloat(LuxMetrics.space2))
                .padding(.bottom, CGFloat(LuxMetrics.space3))
            }
            .frame(width: effectiveWidth)

            ZStack(alignment: .leading) {
                p.bgCanvas.swiftUIColor
                    .opacity(LuxMaterials.minOpaqueOpacity)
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
                            startWidth: dragStartWidth ?? CGFloat(LuxMetrics.sidebarDefaultWidth),
                            startCollapsed: dragStartCollapsed,
                            translationX: translationX,
                            isRTL: isRTL
                        )
                        isCollapsed = result.isCollapsed
                        if !result.isCollapsed {
                            sidebarWidth = result.width
                        }
                    },
                    onDragEnded: { dragStartWidth = nil },
                    onDoubleClickReset: {
                        withAnimation(theme.snappySpring) {
                            isCollapsed = false
                            sidebarWidth = CGFloat(LuxMetrics.sidebarDefaultWidth)
                        }
                    }
                )
                .offset(x: CGFloat(LuxMetrics.resizerVisualOffset))
            }
        }
        .luxFullBleedWindowChrome(isRTL: locale.isRTL)
    }

    private func brandHeader(palette p: LuxPalette) -> some View {
        HStack(spacing: CGFloat(LuxMetrics.space2)) {
            LuxSpiritMarkView(spirit: spirit, size: 22, interactive: true)
            if !isCollapsed {
                Text(brandTitle)
                    .font(LuxTypography.body.font())
                    .fontWeight(.semibold)
                    .foregroundStyle(p.textPrimary.swiftUIColor)
                    .lineLimit(1)
                Spacer(minLength: 0)
                LuxIconButton(
                    iconKey: "sidebarCollapse",
                    role: .sidebar,
                    size: CGFloat(LuxMetrics.buttonSmHeight),
                    accessibilityLabel: locale.string("collapseSidebar")
                ) {
                    withAnimation(theme.snappySpring) {
                        isCollapsed = true
                    }
                }
            }
        }
        .padding(.horizontal, isCollapsed ? 0 : CGFloat(LuxMetrics.space1))
        .frame(height: CGFloat(LuxMetrics.navItemHeight))
        .frame(maxWidth: .infinity, alignment: isCollapsed ? .center : .leading)
        .onTapGesture(count: 2) {
            if isCollapsed {
                withAnimation(theme.snappySpring) {
                    isCollapsed = false
                    sidebarWidth = CGFloat(LuxMetrics.sidebarDefaultWidth)
                }
            }
        }
    }

    private func navRow(item: LuxNavItem, palette p: LuxPalette) -> some View {
        let isSelected = (!isSettingsSelected && selectedItemID == item.id)
        let isHovered = (hoveredNavID == item.id)
        let bg = isSelected ? p.navActive : (isHovered ? p.navHover : p.transparent)
        let fg = (isSelected || isHovered) ? p.textPrimary : p.textSecondary
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.navItemRadius), style: .continuous)

        return Button {
            selectedItemID = item.id
        } label: {
            HStack(spacing: CGFloat(LuxMetrics.space2 + 2)) {
                LuxIcon(item.iconKey, role: .sidebar, color: fg)
                if !isCollapsed {
                    Text(item.title)
                        .font(LuxTypography.navItem.font())
                        .foregroundStyle(fg.swiftUIColor)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    if let badge = item.badgeCount, badge > 0 {
                        LuxBadge(locale.bidiIsolateLtr("\(badge)"), tone: .neutral)
                    }
                }
            }
            .padding(.horizontal, isCollapsed ? 0 : CGFloat(LuxMetrics.navItemPaddingX))
            .frame(
                width: isCollapsed ? 40 : nil,
                height: CGFloat(LuxMetrics.navItemHeight),
                alignment: isCollapsed ? .center : .leading
            )
            .frame(maxWidth: .infinity, alignment: isCollapsed ? .center : .leading)
            .background(shape.fill(bg.swiftUIColor).frame(width: isCollapsed ? 40 : nil))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hoveredNavID = $0 ? item.id : (hoveredNavID == item.id ? nil : hoveredNavID) }
        .help(item.title)
    }
}
