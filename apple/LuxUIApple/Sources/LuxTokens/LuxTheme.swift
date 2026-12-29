// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import SwiftUI
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

/// Three-state user appearance preference (`系统` / `浅色` / `深色`).
public enum LuxAppearanceMode: String, CaseIterable, Codable, Sendable, Identifiable {
    case system
    case light
    case dark

    public var id: String { rawValue }

    /// Standardized two-character Chinese label (strictly `系统`, never `跟随系统`).
    public var localizedLabel: String {
        switch self {
        case .system: return "系统"
        case .light: return "浅色"
        case .dark: return "深色"
        }
    }

    public var sfSymbolName: String {
        switch self {
        case .system: return "desktopcomputer"
        case .light: return "sun.max"
        case .dark: return "moon"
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

/// Concrete resolved light or dark theme bound across UI and Dock icon frames.
public enum LuxResolvedTheme: String, CaseIterable, Codable, Sendable {
    case light
    case dark

    public var isDark: Bool { self == .dark }
}

/// Accessibility contrast tier.
public enum LuxContrastMode: String, CaseIterable, Codable, Sendable {
    case standard
    case highContrast
}

/// Exact sRGB color token preventing P3/True Tone warm drift.
public struct LuxColorToken: Equatable, Hashable, Sendable {
    public let red: UInt8
    public let green: UInt8
    public let blue: UInt8
    public let alpha: Double

    public init(r: UInt8, g: UInt8, b: UInt8, a: Double = 1.0) {
        self.red = r
        self.green = g
        self.blue = b
        self.alpha = max(0.0, min(1.0, a))
    }

    public init(hex: UInt32, alpha: Double = 1.0) {
        self.red = UInt8((hex >> 16) & 0xFF)
        self.green = UInt8((hex >> 8) & 0xFF)
        self.blue = UInt8(hex & 0xFF)
        self.alpha = max(0.0, min(1.0, alpha))
    }

    public var redComponent: CGFloat { CGFloat(red) / 255.0 }
    public var greenComponent: CGFloat { CGFloat(green) / 255.0 }
    public var blueComponent: CGFloat { CGFloat(blue) / 255.0 }
    public var alphaComponent: CGFloat { CGFloat(alpha) }

    /// Uppercase `#RRGGBB` hex string for deterministic assertions.
    public var hexString: String {
        String(format: "#%02X%02X%02X", red, green, blue)
    }

    public var swiftUIColor: Color {
        Color(.sRGB, red: Double(red) / 255.0, green: Double(green) / 255.0, blue: Double(blue) / 255.0, opacity: alpha)
    }

    public var cgColor: CGColor {
        let space = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        return CGColor(
            colorSpace: space,
            components: [redComponent, greenComponent, blueComponent, alphaComponent]
        ) ?? CGColor(gray: redComponent, alpha: alphaComponent)
    }

    #if canImport(AppKit)
    public var nsColor: NSColor {
        NSColor(srgbRed: redComponent, green: greenComponent, blue: blueComponent, alpha: alphaComponent)
    }
    #elseif canImport(UIKit)
    public var uiColor: UIColor {
        UIColor(red: redComponent, green: greenComponent, blue: blueComponent, alpha: alphaComponent)
    }
    #endif
}

/// Semantic token palette 100% aligned with `jvs-global-visual-standard.md`
/// and `unified-component-metrics-ssot.md`.
public struct LuxPalette: Equatable, Sendable {
    public let resolvedTheme: LuxResolvedTheme
    public let contrastMode: LuxContrastMode

    // Surfaces
    public let bgCanvas: LuxColorToken
    public let bgMobileGroupedCanvas: LuxColorToken
    public let bgSidebar: LuxColorToken
    public let bgCard: LuxColorToken
    public let bgCard2: LuxColorToken
    public let bgExpand: LuxColorToken
    public let bgBtnHover: LuxColorToken
    public let bgTrack: LuxColorToken
    public let bgElevated: LuxColorToken
    public let bgPopMenu: LuxColorToken
    public let segThumb: LuxColorToken
    public let bgScrim: LuxColorToken

    // Typography
    public let textPrimary: LuxColorToken
    public let textSecondary: LuxColorToken
    public let textMuted: LuxColorToken
    public let textDisabled: LuxColorToken

    // Borders & Catchlights
    public let border: LuxColorToken
    public let borderStrong: LuxColorToken
    public let segBorder: LuxColorToken
    public let cardCatchlight: LuxColorToken
    public let cardShadow: LuxColorToken

    // Navigation
    public let navHover: LuxColorToken
    public let navActive: LuxColorToken

    // Resizer light band
    public let resizerHover: LuxColorToken
    public let resizerDrag: LuxColorToken

    // Switch
    public let switchOffTrack: LuxColorToken
    public let switchOffKnob: LuxColorToken
    public let switchOnTrack: LuxColorToken
    public let switchOnKnob: LuxColorToken

    // MARK: - macOS Chrome & Semantic Switch Tokens
    /// Semantic green ON switch track (`statusSuccess`: `#30D158` dark / `#248A3D` light).
    public static let semanticGreenOnTrack: LuxColorToken = LuxPalette.dark.statusSuccess
    /// Pure white ON knob always paired with the semantic green track in both appearances.
    public static let semanticGreenOnKnob = LuxColorToken(hex: 0xFFFFFF)
    /// Top inset clearing native macOS traffic lights in full-bleed content views.
    public static let macTrafficLightTopInset: CGFloat = LuxMetrics.macTrafficLightTopInset
    /// Semantic surface tint layered over `NSVisualEffectView(.sidebar)`.
    public static func macSidebarTint(for theme: LuxResolvedTheme) -> LuxColorToken {
        let base = LuxPalette.resolve(theme: theme).bgSidebar
        return LuxColorToken(r: base.red, g: base.green, b: base.blue, a: LuxMetrics.macSidebarTintOpacity)
    }

    #if os(macOS)
    public var macSidebarTintNSColor: NSColor {
        Self.macSidebarTint(for: resolvedTheme).nsColor
    }
    #endif

    // Strategy B Monochrome Primary CTA
    public let pillActive: LuxColorToken
    public let pillActiveText: LuxColorToken

    // Jewel Semantic Status Colors (restrained small area only)
    public let statusSuccess: LuxColorToken
    public let statusInfo: LuxColorToken
    public let statusWarning: LuxColorToken
    public let statusDanger: LuxColorToken

    public static func resolve(
        theme: LuxResolvedTheme,
        contrast: LuxContrastMode = .standard
    ) -> LuxPalette {
        switch (theme, contrast) {
        case (.dark, .standard): return .dark
        case (.light, .standard): return .light
        case (.dark, .highContrast): return .highContrastDark
        case (.light, .highContrast): return .highContrastLight
        }
    }

    /// Official JVS Dark standard palette (`#0A0A0A` ink-black canvas, zero gray fog).
    public static let dark = LuxPalette(
        resolvedTheme: .dark,
        contrastMode: .standard,
        bgCanvas: LuxColorToken(hex: 0x0A0A0A),
        bgMobileGroupedCanvas: LuxColorToken(hex: 0x0A0A0A),
        bgSidebar: LuxColorToken(hex: 0x111111),
        bgCard: LuxColorToken(hex: 0x161616),
        bgCard2: LuxColorToken(hex: 0x1F1F1F),
        bgExpand: LuxColorToken(hex: 0x0E0E0E),
        bgBtnHover: LuxColorToken(hex: 0x2A2A2A),
        bgTrack: LuxColorToken(hex: 0x0E0E0E),
        bgElevated: LuxColorToken(hex: 0x222224),
        bgPopMenu: LuxColorToken(hex: 0x222224),
        segThumb: LuxColorToken(hex: 0x2A2A2A),
        bgScrim: LuxColorToken(r: 0, g: 0, b: 0, a: 0.58),
        textPrimary: LuxColorToken(hex: 0xF5F5F5),
        textSecondary: LuxColorToken(hex: 0xB5B5B5),
        textMuted: LuxColorToken(hex: 0x888888),
        textDisabled: LuxColorToken(hex: 0x555555),
        border: LuxColorToken(r: 255, g: 255, b: 255, a: 0.11),
        borderStrong: LuxColorToken(r: 255, g: 255, b: 255, a: 0.17),
        segBorder: LuxColorToken(r: 255, g: 255, b: 255, a: 0.08),
        cardCatchlight: LuxColorToken(r: 255, g: 255, b: 255, a: 0.06),
        cardShadow: LuxColorToken(r: 0, g: 0, b: 0, a: 0.28),
        navHover: LuxColorToken(r: 255, g: 255, b: 255, a: 0.06),
        navActive: LuxColorToken(r: 255, g: 255, b: 255, a: 0.11),
        resizerHover: LuxColorToken(r: 128, g: 128, b: 128, a: 0.18),
        resizerDrag: LuxColorToken(r: 128, g: 128, b: 128, a: 0.28),
        switchOffTrack: LuxColorToken(r: 255, g: 255, b: 255, a: 0.22),
        switchOffKnob: LuxColorToken(hex: 0x9A9A9A),
        switchOnTrack: LuxColorToken(hex: 0xF5F5F5),
        switchOnKnob: LuxColorToken(hex: 0x0A0A0A),
        pillActive: LuxColorToken(hex: 0xF5F5F5),
        pillActiveText: LuxColorToken(hex: 0x0A0A0A),
        statusSuccess: LuxColorToken(hex: 0x30D158),
        statusInfo: LuxColorToken(hex: 0x64D2FF),
        statusWarning: LuxColorToken(hex: 0xFFD60A),
        statusDanger: LuxColorToken(hex: 0xFF453A)
    )

    /// Official JVS Light standard palette (`#FAFAFB` porcelain canvas, razor ink text).
    public static let light = LuxPalette(
        resolvedTheme: .light,
        contrastMode: .standard,
        bgCanvas: LuxColorToken(hex: 0xFAFAFB),
        bgMobileGroupedCanvas: LuxColorToken(hex: 0xF7F7F9),
        bgSidebar: LuxColorToken(hex: 0xF6F7F9),
        bgCard: LuxColorToken(hex: 0xFFFFFF),
        bgCard2: LuxColorToken(hex: 0xF4F5F8),
        bgExpand: LuxColorToken(hex: 0xF5F6F8),
        bgBtnHover: LuxColorToken(hex: 0xECEEF2),
        bgTrack: LuxColorToken(hex: 0xECEEF2),
        bgElevated: LuxColorToken(hex: 0xFFFFFF),
        bgPopMenu: LuxColorToken(hex: 0xFFFFFF),
        segThumb: LuxColorToken(hex: 0xFFFFFF),
        bgScrim: LuxColorToken(r: 15, g: 23, b: 42, a: 0.28),
        textPrimary: LuxColorToken(hex: 0x0F1115),
        textSecondary: LuxColorToken(hex: 0x454B54),
        textMuted: LuxColorToken(hex: 0x68707C),
        textDisabled: LuxColorToken(hex: 0xA0A8B4),
        border: LuxColorToken(r: 15, g: 23, b: 42, a: 0.095),
        borderStrong: LuxColorToken(r: 15, g: 23, b: 42, a: 0.145),
        segBorder: LuxColorToken(r: 15, g: 23, b: 42, a: 0.07),
        cardCatchlight: LuxColorToken(r: 255, g: 255, b: 255, a: 0.0),
        cardShadow: LuxColorToken(r: 15, g: 23, b: 42, a: 0.045),
        navHover: LuxColorToken(r: 15, g: 23, b: 42, a: 0.045),
        navActive: LuxColorToken(r: 15, g: 23, b: 42, a: 0.08),
        resizerHover: LuxColorToken(r: 128, g: 128, b: 128, a: 0.18),
        resizerDrag: LuxColorToken(r: 128, g: 128, b: 128, a: 0.28),
        switchOffTrack: LuxColorToken(r: 15, g: 23, b: 42, a: 0.18),
        switchOffKnob: LuxColorToken(hex: 0xFFFFFF),
        switchOnTrack: LuxColorToken(hex: 0x111318),
        switchOnKnob: LuxColorToken(hex: 0xFFFFFF),
        pillActive: LuxColorToken(hex: 0x111318),
        pillActiveText: LuxColorToken(hex: 0xFFFFFF),
        statusSuccess: LuxColorToken(hex: 0x248A3D),
        statusInfo: LuxColorToken(hex: 0x0071E3),
        statusWarning: LuxColorToken(hex: 0xB25000),
        statusDanger: LuxColorToken(hex: 0xD70015)
    )

    /// High-contrast Dark palette (increased borders & WCAG AAA text legibility).
    public static let highContrastDark = LuxPalette(
        resolvedTheme: .dark,
        contrastMode: .highContrast,
        bgCanvas: LuxColorToken(hex: 0x000000),
        bgMobileGroupedCanvas: LuxColorToken(hex: 0x000000),
        bgSidebar: LuxColorToken(hex: 0x0A0A0A),
        bgCard: LuxColorToken(hex: 0x121212),
        bgCard2: LuxColorToken(hex: 0x1C1C1C),
        bgExpand: LuxColorToken(hex: 0x080808),
        bgBtnHover: LuxColorToken(hex: 0x2E2E2E),
        bgTrack: LuxColorToken(hex: 0x080808),
        bgElevated: LuxColorToken(hex: 0x1C1C1E),
        bgPopMenu: LuxColorToken(hex: 0x1C1C1E),
        segThumb: LuxColorToken(hex: 0x363636),
        bgScrim: LuxColorToken(r: 0, g: 0, b: 0, a: 0.72),
        textPrimary: LuxColorToken(hex: 0xFFFFFF),
        textSecondary: LuxColorToken(hex: 0xE0E0E0),
        textMuted: LuxColorToken(hex: 0xB8B8B8),
        textDisabled: LuxColorToken(hex: 0x7A7A7A),
        border: LuxColorToken(r: 255, g: 255, b: 255, a: 0.36),
        borderStrong: LuxColorToken(r: 255, g: 255, b: 255, a: 0.56),
        segBorder: LuxColorToken(r: 255, g: 255, b: 255, a: 0.32),
        cardCatchlight: LuxColorToken(r: 255, g: 255, b: 255, a: 0.14),
        cardShadow: LuxColorToken(r: 0, g: 0, b: 0, a: 0.45),
        navHover: LuxColorToken(r: 255, g: 255, b: 255, a: 0.12),
        navActive: LuxColorToken(r: 255, g: 255, b: 255, a: 0.22),
        resizerHover: LuxColorToken(r: 180, g: 180, b: 180, a: 0.32),
        resizerDrag: LuxColorToken(r: 210, g: 210, b: 210, a: 0.48),
        switchOffTrack: LuxColorToken(r: 255, g: 255, b: 255, a: 0.38),
        switchOffKnob: LuxColorToken(hex: 0xC8C8C8),
        switchOnTrack: LuxColorToken(hex: 0xFFFFFF),
        switchOnKnob: LuxColorToken(hex: 0x000000),
        pillActive: LuxColorToken(hex: 0xFFFFFF),
        pillActiveText: LuxColorToken(hex: 0x000000),
        statusSuccess: LuxColorToken(hex: 0x38E065),
        statusInfo: LuxColorToken(hex: 0x7AD9FF),
        statusWarning: LuxColorToken(hex: 0xFFE033),
        statusDanger: LuxColorToken(hex: 0xFF5C52)
    )

    /// High-contrast Light palette (crisp ink borders & WCAG AAA legibility).
    public static let highContrastLight = LuxPalette(
        resolvedTheme: .light,
        contrastMode: .highContrast,
        bgCanvas: LuxColorToken(hex: 0xFFFFFF),
        bgMobileGroupedCanvas: LuxColorToken(hex: 0xF5F5F7),
        bgSidebar: LuxColorToken(hex: 0xF2F3F6),
        bgCard: LuxColorToken(hex: 0xFFFFFF),
        bgCard2: LuxColorToken(hex: 0xECEEF2),
        bgExpand: LuxColorToken(hex: 0xEFEFF4),
        bgBtnHover: LuxColorToken(hex: 0xE2E5EB),
        bgTrack: LuxColorToken(hex: 0xE4E7ED),
        bgElevated: LuxColorToken(hex: 0xFFFFFF),
        bgPopMenu: LuxColorToken(hex: 0xFFFFFF),
        segThumb: LuxColorToken(hex: 0xFFFFFF),
        bgScrim: LuxColorToken(r: 0, g: 0, b: 0, a: 0.42),
        textPrimary: LuxColorToken(hex: 0x000000),
        textSecondary: LuxColorToken(hex: 0x22262C),
        textMuted: LuxColorToken(hex: 0x454B54),
        textDisabled: LuxColorToken(hex: 0x6E7682),
        border: LuxColorToken(r: 15, g: 23, b: 42, a: 0.34),
        borderStrong: LuxColorToken(r: 15, g: 23, b: 42, a: 0.56),
        segBorder: LuxColorToken(r: 15, g: 23, b: 42, a: 0.30),
        cardCatchlight: LuxColorToken(r: 255, g: 255, b: 255, a: 0.0),
        cardShadow: LuxColorToken(r: 15, g: 23, b: 42, a: 0.12),
        navHover: LuxColorToken(r: 15, g: 23, b: 42, a: 0.09),
        navActive: LuxColorToken(r: 15, g: 23, b: 42, a: 0.16),
        resizerHover: LuxColorToken(r: 96, g: 96, b: 96, a: 0.30),
        resizerDrag: LuxColorToken(r: 64, g: 64, b: 64, a: 0.45),
        switchOffTrack: LuxColorToken(r: 15, g: 23, b: 42, a: 0.36),
        switchOffKnob: LuxColorToken(hex: 0xFFFFFF),
        switchOnTrack: LuxColorToken(hex: 0x000000),
        switchOnKnob: LuxColorToken(hex: 0xFFFFFF),
        pillActive: LuxColorToken(hex: 0x000000),
        pillActiveText: LuxColorToken(hex: 0xFFFFFF),
        statusSuccess: LuxColorToken(hex: 0x166A2C),
        statusInfo: LuxColorToken(hex: 0x0052A8),
        statusWarning: LuxColorToken(hex: 0x8C3D00),
        statusDanger: LuxColorToken(hex: 0xA80010)
    )
}
