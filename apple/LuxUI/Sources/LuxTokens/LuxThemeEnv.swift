// SPDX-License-Identifier: MIT OR Apache-2.0
// Axis 1: LuxThemeEnv — Multi-theme (5 palettes x 3 surface profiles), contrast,
// reduced-motion, and Retina hairline resolution backed strictly by LuxTokens.

import CoreGraphics
import Foundation
import SwiftUI
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

public enum LuxAppearanceMode: String, CaseIterable, Identifiable, Codable, Sendable {
    case system
    case light
    case dark

    public var id: String { rawValue }

    public var iconKey: String {
        switch self {
        case .system: return "themeSystem"
        case .light: return "themeLight"
        case .dark: return "themeDark"
        }
    }

    public var stringKey: String {
        switch self {
        case .system: return "themeSystem"
        case .light: return "themeLight"
        case .dark: return "themeDark"
        }
    }

    public var nextCycleMode: LuxAppearanceMode {
        switch self {
        case .system: return .light
        case .light: return .dark
        case .dark: return .system
        }
    }
}

public enum LuxContrastMode: String, CaseIterable, Codable, Sendable {
    case standard
    case high
}

public enum LuxSurfaceProfile: String, CaseIterable, Codable, Sendable {
    case standard
    case oledBlack
    case livingRoomDark
}

public enum LuxSemanticTone: String, CaseIterable, Codable, Sendable {
    case neutral
    case success
    case info
    case warning
    case danger
}

public struct LuxThemeEnv: Equatable, Sendable {
    public let themeMode: LuxAppearanceMode
    public let systemIsDark: Bool
    public let contrastMode: LuxContrastMode
    public let reducedMotion: Bool
    public let surfaceProfile: LuxSurfaceProfile

    public init(
        themeMode: LuxAppearanceMode = .dark,
        systemIsDark: Bool = true,
        contrastMode: LuxContrastMode = .standard,
        reducedMotion: Bool = false,
        surfaceProfile: LuxSurfaceProfile = .standard
    ) {
        self.themeMode = themeMode
        self.systemIsDark = systemIsDark
        self.contrastMode = contrastMode
        self.reducedMotion = reducedMotion
        self.surfaceProfile = surfaceProfile
    }

    public var isDark: Bool {
        switch themeMode {
        case .dark: return true
        case .light: return false
        case .system: return systemIsDark
        }
    }

    public var resolvedTheme: LuxTheme {
        if surfaceProfile == .oledBlack {
            return .oledWatch
        }
        switch (isDark, contrastMode) {
        case (true, .standard): return .dark
        case (false, .standard): return .light
        case (true, .high): return .darkHighContrast
        case (false, .high): return .lightHighContrast
        }
    }

    public var palette: LuxPalette {
        LuxTokens.palette(for: resolvedTheme)
    }

    public func style(for component: LuxComponent) -> LuxComponentStyle {
        LuxTokens.style(for: component, theme: resolvedTheme)
    }

    public var colorScheme: ColorScheme {
        isDark ? .dark : .light
    }

    public var snappySpring: Animation {
        if reducedMotion {
            return .linear(duration: Double(LuxMotion.reducedMs) / 1000.0)
        }
        return .spring(
            response: LuxMotion.spring120Hz.appleResponse,
            dampingFraction: LuxMotion.spring120Hz.appleDampingFraction
        )
    }

    public var fastAnimation: Animation {
        let ms = reducedMotion ? LuxMotion.reducedMs : LuxMotion.fastMs
        let c = LuxMotion.easeOut
        return .timingCurve(c.x1, c.y1, c.x2, c.y2, duration: Double(ms) / 1000.0)
    }

    public var normalAnimation: Animation {
        let ms = reducedMotion ? LuxMotion.reducedMs : LuxMotion.normalMs
        let c = LuxMotion.easeOut
        return .timingCurve(c.x1, c.y1, c.x2, c.y2, duration: Double(ms) / 1000.0)
    }
}

public extension LuxRgba {
    var cgColor: CGColor {
        CGColor(
            colorSpace: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
            components: [CGFloat(r) / 255.0, CGFloat(g) / 255.0, CGFloat(b) / 255.0, CGFloat(a)]
        ) ?? CGColor(gray: 0, alpha: 1)
    }

    func withAlpha(_ alpha: Double) -> LuxRgba {
        let clamped = max(0.0, min(1.0, alpha))
        let aByte = UInt32((clamped * 255.0).rounded())
        let nextArgb = (aByte << 24) | (UInt32(r) << 16) | (UInt32(g) << 8) | UInt32(b)
        return LuxRgba(r: r, g: g, b: b, a: clamped, argb: nextArgb)
    }

    static func parseHex(_ hex: String) -> LuxRgba? {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("#") { cleaned.removeFirst() }
        guard cleaned.count == 6 || cleaned.count == 8, let value = UInt32(cleaned, radix: 16) else {
            return nil
        }
        if cleaned.count == 6 {
            let r = UInt8((value >> 16) & 0xFF)
            let g = UInt8((value >> 8) & 0xFF)
            let b = UInt8(value & 0xFF)
            return LuxRgba(r: r, g: g, b: b, a: 1.0, argb: 0xFF000000 | value)
        } else {
            let r = UInt8((value >> 24) & 0xFF)
            let g = UInt8((value >> 16) & 0xFF)
            let b = UInt8((value >> 8) & 0xFF)
            let a = UInt8(value & 0xFF)
            let argb = (UInt32(a) << 24) | (UInt32(r) << 16) | (UInt32(g) << 8) | UInt32(b)
            return LuxRgba(r: r, g: g, b: b, a: Double(a) / 255.0, argb: argb)
        }
    }
}

public extension LuxTextStyle {
    var swiftUIWeight: Font.Weight {
        switch weight {
        case ..<450: return .regular
        case 450..<550: return .medium
        case 550..<650: return .semibold
        default: return .bold
        }
    }

    func font(scale: Double = 1.0) -> Font {
        .system(size: CGFloat(size * scale), weight: swiftUIWeight)
    }
}

public enum LuxHairline {
    public static func strokeWidth(
        displayScale: CGFloat,
        contrast: LuxContrastMode = .standard,
        surfaceProfile: LuxSurfaceProfile = .standard
    ) -> CGFloat {
        if contrast == .high {
            return CGFloat(LuxMetrics.hcBorderWidth)
        }
        if surfaceProfile == .livingRoomDark {
            return CGFloat(LuxMetrics.hairline1x)
        }
        return displayScale >= 2.0 ? CGFloat(LuxMetrics.hairline2x) : CGFloat(LuxMetrics.hairline1x)
    }

    public static func macSidebarTintAlpha() -> Double { 0.82 }
    public static let macTrafficLightTopInset: CGFloat = 38.0
}

@MainActor
public final class LuxThemeController: ObservableObject {
    @Published public var themeMode: LuxAppearanceMode {
        didSet { publishChange() }
    }
    @Published public var systemIsDark: Bool {
        didSet { publishChange() }
    }
    @Published public var contrastMode: LuxContrastMode {
        didSet { publishChange() }
    }
    @Published public var reducedMotion: Bool {
        didSet { publishChange() }
    }
    @Published public var surfaceProfile: LuxSurfaceProfile {
        didSet { publishChange() }
    }

    public var onResolvedThemeChange: ((LuxTheme) -> Void)?

    public init(
        themeMode: LuxAppearanceMode = .system,
        systemIsDark: Bool = true,
        contrastMode: LuxContrastMode = .standard,
        reducedMotion: Bool = false,
        surfaceProfile: LuxSurfaceProfile = .standard
    ) {
        self.themeMode = themeMode
        self.systemIsDark = systemIsDark
        self.contrastMode = contrastMode
        self.reducedMotion = reducedMotion
        self.surfaceProfile = surfaceProfile
    }

    public var env: LuxThemeEnv {
        LuxThemeEnv(
            themeMode: themeMode,
            systemIsDark: systemIsDark,
            contrastMode: contrastMode,
            reducedMotion: reducedMotion,
            surfaceProfile: surfaceProfile
        )
    }

    public func syncSystemColorScheme(_ scheme: ColorScheme) {
        let dark = (scheme == .dark)
        if systemIsDark != dark {
            systemIsDark = dark
        }
    }

    public func cycleAppearance() {
        themeMode = themeMode.nextCycleMode
    }

    private func publishChange() {
        onResolvedThemeChange?(env.resolvedTheme)
    }
}

private struct LuxThemeEnvKey: EnvironmentKey {
    static let defaultValue = LuxThemeEnv()
}

public extension EnvironmentValues {
    var luxTheme: LuxThemeEnv {
        get { self[LuxThemeEnvKey.self] }
        set { self[LuxThemeEnvKey.self] = newValue }
    }
}

public extension View {
    func luxThemeEnvironment(_ env: LuxThemeEnv) -> some View {
        self
            .environment(\.luxTheme, env)
            .preferredColorScheme(env.colorScheme)
    }
}
