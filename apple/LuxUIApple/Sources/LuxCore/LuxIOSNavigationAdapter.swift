// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Pure neutral iOS/iPadOS chrome adapter removing `#007AFF` system blue from `UINavigationBar`
/// and `UITabBar` while preserving native vibrancy & Retina 0.5pt hairline edges.
@MainActor
public enum LuxIOSChromeAppearance {
    /// Returns the pure neutral tint color used on iOS/iPadOS navigation and tab controls.
    public static func neutralTint(for theme: LuxTheme) -> LuxColorToken {
        theme.palette.textPrimary
    }

    public static func neutralUnselectedTint(for theme: LuxTheme) -> LuxColorToken {
        theme.palette.textMuted
    }

    public static func neutralCanvasBackground(for theme: LuxTheme, grouped: Bool = true) -> LuxColorToken {
        grouped ? theme.components.sidebar.mobileGroupedCanvas : theme.components.sidebar.canvasBackground
    }

    #if os(iOS)
    /// Applies pure neutral appearance globally to `UINavigationBar` and `UITabBar` (zero system blue).
    public static func apply(theme: LuxTheme) {
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithDefaultBackground()
        navAppearance.backgroundColor = theme.palette.bgCanvas.uiColor
        navAppearance.shadowColor = theme.palette.border.uiColor
        navAppearance.titleTextAttributes = [.foregroundColor: theme.palette.textPrimary.uiColor]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: theme.palette.textPrimary.uiColor]

        let navProxy = UINavigationBar.appearance()
        navProxy.standardAppearance = navAppearance
        navProxy.scrollEdgeAppearance = navAppearance
        navProxy.compactAppearance = navAppearance
        navProxy.tintColor = neutralTint(for: theme).uiColor

        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithDefaultBackground()
        tabAppearance.backgroundColor = theme.palette.bgSidebar.uiColor
        tabAppearance.shadowColor = theme.palette.border.uiColor

        let selectedColor = neutralTint(for: theme).uiColor
        let unselectedColor = neutralUnselectedTint(for: theme).uiColor
        let tabLabelFont = UIFont.systemFont(ofSize: LuxMetrics.mobileTabLabelFontSize, weight: .medium)
        for itemAppearance in [
            tabAppearance.stackedLayoutAppearance,
            tabAppearance.inlineLayoutAppearance,
            tabAppearance.compactInlineLayoutAppearance,
        ] {
            itemAppearance.selected.iconColor = selectedColor
            itemAppearance.selected.titleTextAttributes = [
                .foregroundColor: selectedColor,
                .font: tabLabelFont,
            ]
            itemAppearance.normal.iconColor = unselectedColor
            itemAppearance.normal.titleTextAttributes = [
                .foregroundColor: unselectedColor,
                .font: tabLabelFont,
            ]
        }

        let tabProxy = UITabBar.appearance()
        tabProxy.standardAppearance = tabAppearance
        tabProxy.scrollEdgeAppearance = tabAppearance
        tabProxy.tintColor = selectedColor
        tabProxy.unselectedItemTintColor = unselectedColor
    }

    public static func tabIconSymbolConfiguration() -> UIImage.SymbolConfiguration {
        UIImage.SymbolConfiguration(
            pointSize: LuxMetrics.mobileTabSymbolFontSize,
            weight: .regular,
            scale: .medium
        )
    }
    #endif
}

/// Cross-platform `NavigationStack` wrapper configured with pure neutral Lux styling
/// (zero system blue `#007AFF` on iOS/iPadOS, automatic tab-bar hiding on secondary views).
public struct LuxNeutralNavigationContainer<Content: View>: View {
    @Environment(\.luxTheme) private var theme
    private let hidesTabBarOnSecondary: Bool
    private let isGroupedCanvas: Bool
    private let content: Content

    public init(
        isGroupedCanvas: Bool = true,
        hidesTabBarOnSecondary: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.isGroupedCanvas = isGroupedCanvas
        self.hidesTabBarOnSecondary = hidesTabBarOnSecondary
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
        .onAppear {
            LuxIOSChromeAppearance.apply(theme: theme)
        }
        .onChange(of: theme.palette.resolvedTheme) { _ in
            LuxIOSChromeAppearance.apply(theme: theme)
        }
        #endif
    }
}

public extension View {
    /// Automatically hides bottom `UITabBar` when pushing secondary views or presenting sheets on iOS.
    @ViewBuilder
    func luxSecondaryPageChrome() -> some View {
        #if os(iOS)
        self
            .toolbar(.hidden, for: .tabBar)
            .preference(key: LuxPhoneTabBarHiddenPreference.self, value: true)
        #else
        self
        #endif
    }
}

struct LuxPhoneTabBarHiddenPreference: PreferenceKey {
    static var defaultValue = false

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}
