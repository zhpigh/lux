// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxCore
import LuxTokens
import SwiftUI

#if os(macOS)
import AppKit

@main
struct LuxShowcaseMacApp: App {
    @StateObject private var themeController: LuxThemeController
    private let coordinator: LuxMacAppCoordinator

    init() {
        let controller = LuxThemeController()
        _themeController = StateObject(wrappedValue: controller)
        self.coordinator = LuxMacAppCoordinator(
            beast: .jvs,
            bundleIdentifier: "com.luxui.showcase.mac",
            themeController: controller
        )
        NSApplication.shared.delegate = self.coordinator
    }

    var body: some Scene {
        WindowGroup("LuxUIApple Showcase") {
            ShowcaseRootView(coordinator: coordinator)
                .luxThemeRoot(themeController)
                .frame(minWidth: 820, minHeight: 560)
        }
        .windowStyle(.hiddenTitleBar)
    }
}
#else
@main
struct LuxShowcaseMacFallbackApp: App {
    @StateObject private var themeController = LuxThemeController()

    var body: some Scene {
        WindowGroup {
            LuxNeutralNavigationContainer {
                Text("LuxShowcaseMac targets macOS 13+.")
                    .font(themeController.theme.typography.body.font)
                    .foregroundStyle(themeController.theme.palette.textPrimary.swiftUIColor)
            }
            .luxThemeRoot(themeController)
        }
    }
}
#endif
