// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import Combine
import LuxTokens
import SwiftUI
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

/// Single source of truth controlling appearance mode (`系统`/`浅色`/`深色`), contrast tier,
/// and synchronous `resolvedAppTheme` propagation across SwiftUI, AppKit/UIKit, and macOS Dock.
@MainActor
public final class LuxThemeController: ObservableObject {
    public nonisolated static let defaultStorageKey = "lux.ui.appearanceMode"

    @Published public var appearanceMode: LuxAppearanceMode {
        didSet {
            guard oldValue != appearanceMode else { return }
            persistAppearanceMode()
            syncThemeAndNativeChrome()
        }
    }

    @Published public var contrastMode: LuxContrastMode {
        didSet {
            guard oldValue != contrastMode else { return }
            syncThemeAndNativeChrome()
        }
    }

    @Published public private(set) var systemTheme: LuxResolvedTheme
    @Published public private(set) var resolvedAppTheme: LuxResolvedTheme
    @Published public private(set) var theme: LuxTheme

    /// Callback invoked synchronously whenever `resolvedAppTheme` changes (e.g. Dock icon sync).
    public var onResolvedThemeChange: ((LuxResolvedTheme) -> Void)?

    private let userDefaults: UserDefaults
    private let storageKey: String
    #if canImport(AppKit)
    private var distributedObserver: NSObjectProtocol?
    private var appearanceObservation: NSKeyValueObservation?
    #endif

    public init(
        userDefaults: UserDefaults = .standard,
        storageKey: String = LuxThemeController.defaultStorageKey,
        initialMode: LuxAppearanceMode? = nil,
        initialSystemTheme: LuxResolvedTheme? = nil,
        contrastMode: LuxContrastMode = .standard
    ) {
        self.userDefaults = userDefaults
        self.storageKey = storageKey
        let persistedMode = userDefaults.string(forKey: storageKey).flatMap(LuxAppearanceMode.init(rawValue:))
        let mode = initialMode ?? persistedMode ?? .system
        let detectedSystem = initialSystemTheme ?? Self.detectSystemTheme()
        let resolved = Self.resolve(mode: mode, systemTheme: detectedSystem)

        self.appearanceMode = mode
        self.contrastMode = contrastMode
        self.systemTheme = detectedSystem
        self.resolvedAppTheme = resolved
        self.theme = LuxTheme.resolve(theme: resolved, contrast: contrastMode)
        LuxTheme.current = self.theme

        observeSystemAppearanceChanges()
        applyNativeAppAppearance()
    }

    deinit {
        #if canImport(AppKit)
        if let observer = distributedObserver {
            DistributedNotificationCenter.default().removeObserver(observer)
        }
        appearanceObservation?.invalidate()
        #endif
    }

    public static func resolve(
        mode: LuxAppearanceMode,
        systemTheme: LuxResolvedTheme
    ) -> LuxResolvedTheme {
        switch mode {
        case .system: return systemTheme
        case .light: return .light
        case .dark: return .dark
        }
    }

    /// Cycles appearance mode in locked order: `系统 -> 浅色 -> 深色 -> 系统`.
    public func cycleAppearanceMode() {
        appearanceMode = appearanceMode.nextCycleMode
    }

    /// Updates the observed OS theme (used by OS observers and unit tests).
    public func updateSystemTheme(_ newSystemTheme: LuxResolvedTheme) {
        guard systemTheme != newSystemTheme else { return }
        systemTheme = newSystemTheme
        syncThemeAndNativeChrome()
    }

    public static func detectSystemTheme() -> LuxResolvedTheme {
        #if canImport(AppKit)
        if let style = UserDefaults.standard.string(forKey: "AppleInterfaceStyle"),
           style.caseInsensitiveCompare("Dark") == .orderedSame {
            return .dark
        }
        if let app = NSApp,
           app.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua {
            return .dark
        }
        return .light
        #elseif canImport(UIKit)
        return UITraitCollection.current.userInterfaceStyle == .dark ? .dark : .light
        #else
        return .dark
        #endif
    }

    private func persistAppearanceMode() {
        userDefaults.set(appearanceMode.rawValue, forKey: storageKey)
    }

    private func syncThemeAndNativeChrome() {
        let nextResolved = Self.resolve(mode: appearanceMode, systemTheme: systemTheme)
        let themeChanged = (nextResolved != resolvedAppTheme)
        resolvedAppTheme = nextResolved
        let nextTheme = LuxTheme.resolve(theme: nextResolved, contrast: contrastMode)
        theme = nextTheme
        LuxTheme.current = nextTheme
        applyNativeAppAppearance()
        if themeChanged {
            onResolvedThemeChange?(nextResolved)
        }
    }

    private func applyNativeAppAppearance() {
        #if canImport(AppKit)
        guard let app = NSApp else { return }
        switch appearanceMode {
        case .system:
            app.appearance = nil
        case .light:
            app.appearance = NSAppearance(named: .aqua)
        case .dark:
            app.appearance = NSAppearance(named: .darkAqua)
        }
        #endif
    }

    private func observeSystemAppearanceChanges() {
        #if canImport(AppKit)
        distributedObserver = DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name("AppleInterfaceThemeChangedNotification"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.updateSystemTheme(Self.detectSystemTheme())
            }
        }
        if let app = NSApp {
            appearanceObservation = app.observe(\.effectiveAppearance, options: [.new]) { [weak self] _, _ in
                Task { @MainActor [weak self] in
                    guard let self, self.appearanceMode == .system else { return }
                    self.updateSystemTheme(Self.detectSystemTheme())
                }
            }
        }
        #endif
    }
}

// MARK: - SwiftUI Environment Integration

private struct LuxThemeEnvironmentKey: EnvironmentKey {
    static let defaultValue: LuxTheme = .dark
}

public extension EnvironmentValues {
    var luxTheme: LuxTheme {
        get { self[LuxThemeEnvironmentKey.self] }
        set { self[LuxThemeEnvironmentKey.self] = newValue }
    }

    var luxPalette: LuxPalette {
        luxTheme.palette
    }
}

/// Root view modifier binding `LuxThemeController` into SwiftUI environment & preferred color scheme.
public struct LuxThemeRootModifier: ViewModifier {
    @ObservedObject private var controller: LuxThemeController
    @Environment(\.colorScheme) private var systemColorScheme

    public init(controller: LuxThemeController) {
        self.controller = controller
    }

    public func body(content: Content) -> some View {
        content
            .environment(\.luxTheme, controller.theme)
            .environmentObject(controller)
            .preferredColorScheme(preferredScheme)
            .tint(controller.theme.palette.textPrimary.swiftUIColor)
            .onChange(of: systemColorScheme) { newScheme in
                if controller.appearanceMode == .system {
                    controller.updateSystemTheme(newScheme == .dark ? .dark : .light)
                }
            }
    }

    private var preferredScheme: ColorScheme? {
        switch controller.appearanceMode {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

public extension View {
    func luxThemeRoot(_ controller: LuxThemeController) -> some View {
        modifier(LuxThemeRootModifier(controller: controller))
    }
}
