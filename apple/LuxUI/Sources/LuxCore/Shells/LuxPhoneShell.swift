// SPDX-License-Identifier: MIT OR Apache-2.0
// Device 3 (iOS Phone): LuxPhoneShell + LuxMobileTabBar (locked 22x22pt SVG icons,
// 52pt bar height, 10.5pt label, zero #007AFF system blue, auto-hides on push/sheet/keyboard)
// + pure neutral iOS navigation bar/tab bar appearance adapter.

import LuxTokens
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

public struct LuxMobileTabItem: Identifiable, Equatable, Sendable {
    public let id: String
    public let label: String
    public let iconKey: String

    public init(id: String, label: String, iconKey: String) {
        self.id = id
        self.label = label
        self.iconKey = iconKey
    }
}

public struct LuxMobileTabBar: View {
    @Environment(\.luxTheme) private var theme

    public let items: [LuxMobileTabItem]
    public let selectedItemID: String
    public let onSelect: (String) -> Void

    public init(
        items: [LuxMobileTabItem],
        selectedItemID: String,
        onSelect: @escaping (String) -> Void
    ) {
        self.items = items
        self.selectedItemID = selectedItemID
        self.onSelect = onSelect
    }

    public var body: some View {
        let p = theme.palette
        let gap = CGFloat(LuxFormFactors.Phone.tabItemGap)
        let iconFrame = CGFloat(LuxFormFactors.Phone.tabIconFrame)
        let labelSize = CGFloat(LuxFormFactors.Phone.tabLabelSize)

        HStack(spacing: 0) {
            ForEach(items) { item in
                let isSelected = (item.id == selectedItemID)
                let tint = isSelected ? p.textPrimary : p.textMuted

                VStack(spacing: gap) {
                    LuxIcon(item.iconKey, role: .mobileTab, color: tint)
                        .frame(width: iconFrame, height: iconFrame)

                    Text(item.label)
                        .font(.system(size: labelSize, weight: isSelected ? .semibold : .medium))
                        .foregroundStyle(tint.swiftUIColor)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .onTapGesture { onSelect(item.id) }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(item.label)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, gap)
        .frame(height: CGFloat(LuxFormFactors.Phone.tabBarHeight))
        .background(p.bgSidebar.swiftUIColor)
        .overlay(alignment: .top) {
            LuxHairlineDivider(color: p.border)
        }
    }
}

@MainActor
public enum LuxIOSChromeAppearance {
    public static func neutralTint(for theme: LuxThemeEnv) -> LuxRgba {
        theme.palette.textPrimary
    }

    public static func neutralUnselectedTint(for theme: LuxThemeEnv) -> LuxRgba {
        theme.palette.textMuted
    }

    public static func neutralCanvasBackground(for theme: LuxThemeEnv, grouped: Bool = true) -> LuxRgba {
        grouped ? theme.palette.bgCanvasMobileGroup : theme.palette.bgCanvas
    }

    #if os(iOS)
    public static func apply(theme: LuxThemeEnv) {
        let p = theme.palette
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithDefaultBackground()
        navAppearance.backgroundColor = p.bgCanvas.uiColor
        navAppearance.shadowColor = p.border.uiColor
        navAppearance.titleTextAttributes = [.foregroundColor: p.textPrimary.uiColor]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: p.textPrimary.uiColor]

        let navProxy = UINavigationBar.appearance()
        navProxy.standardAppearance = navAppearance
        navProxy.scrollEdgeAppearance = navAppearance
        navProxy.compactAppearance = navAppearance
        navProxy.tintColor = p.textPrimary.uiColor

        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithDefaultBackground()
        tabAppearance.backgroundColor = p.bgSidebar.uiColor
        tabAppearance.shadowColor = p.border.uiColor

        let selectedColor = p.textPrimary.uiColor
        let unselectedColor = p.textMuted.uiColor
        let labelFont = UIFont.systemFont(
            ofSize: CGFloat(LuxFormFactors.Phone.tabLabelSize),
            weight: .medium
        )
        for itemAppearance in [
            tabAppearance.stackedLayoutAppearance,
            tabAppearance.inlineLayoutAppearance,
            tabAppearance.compactInlineLayoutAppearance,
        ] {
            itemAppearance.selected.iconColor = selectedColor
            itemAppearance.selected.titleTextAttributes = [.foregroundColor: selectedColor, .font: labelFont]
            itemAppearance.normal.iconColor = unselectedColor
            itemAppearance.normal.titleTextAttributes = [.foregroundColor: unselectedColor, .font: labelFont]
        }

        let tabProxy = UITabBar.appearance()
        tabProxy.standardAppearance = tabAppearance
        tabProxy.scrollEdgeAppearance = tabAppearance
        tabProxy.tintColor = selectedColor
        tabProxy.unselectedItemTintColor = unselectedColor
    }
    #endif
}

public struct LuxNeutralNavigationContainer<Content: View>: View {
    @Environment(\.luxTheme) private var theme
    private let isGroupedCanvas: Bool
    private let content: Content

    public init(isGroupedCanvas: Bool = true, @ViewBuilder content: () -> Content) {
        self.isGroupedCanvas = isGroupedCanvas
        self.content = content()
    }

    public var body: some View {
        NavigationStack {
            content
                .background(
                    LuxIOSChromeAppearance
                        .neutralCanvasBackground(for: theme, grouped: isGroupedCanvas)
                        .swiftUIColor
                        .ignoresSafeArea()
                )
        }
        .tint(LuxIOSChromeAppearance.neutralTint(for: theme).swiftUIColor)
        #if os(iOS)
        .onAppear { LuxIOSChromeAppearance.apply(theme: theme) }
        .onChange(of: theme.resolvedTheme) { _ in LuxIOSChromeAppearance.apply(theme: theme) }
        #endif
    }
}

public struct LuxPhoneTabBarHiddenPreference: PreferenceKey {
    public static var defaultValue = false
    public static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

public extension View {
    @ViewBuilder
    func luxSecondaryPageChrome() -> some View {
        #if os(iOS)
        self
            .toolbar(.hidden, for: .tabBar)
            .preference(key: LuxPhoneTabBarHiddenPreference.self, value: true)
        #else
        self
            .preference(key: LuxPhoneTabBarHiddenPreference.self, value: true)
        #endif
    }
}

public struct LuxPhoneShell<Content: View>: View {
    @Environment(\.luxTheme) private var theme
    @StateObject private var keyboard = LuxKeyboardObserver()
    @State private var isSecondaryPage = false

    public let items: [LuxMobileTabItem]
    @Binding public var selectedItemID: String
    public let hideBottomBar: Bool
    public let content: (LuxMobileTabItem) -> Content

    public init(
        items: [LuxMobileTabItem],
        selectedItemID: Binding<String>,
        hideBottomBar: Bool = false,
        @ViewBuilder content: @escaping (LuxMobileTabItem) -> Content
    ) {
        self.items = items
        self._selectedItemID = selectedItemID
        self.hideBottomBar = hideBottomBar
        self.content = content
    }

    public var shouldShowBottomBar: Bool {
        !hideBottomBar && !isSecondaryPage && keyboard.keyboardHeight <= 0 && !items.isEmpty
    }

    public var body: some View {
        VStack(spacing: 0) {
            ZStack {
                theme.palette.bgCanvas.swiftUIColor.ignoresSafeArea()
                if let selected = items.first(where: { $0.id == selectedItemID }) {
                    content(selected)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if shouldShowBottomBar {
                LuxMobileTabBar(items: items, selectedItemID: selectedItemID) {
                    selectedItemID = $0
                }
            }
        }
        .background(theme.palette.bgCanvas.swiftUIColor)
        .onPreferenceChange(LuxPhoneTabBarHiddenPreference.self) { isSecondaryPage = $0 }
    }
}
