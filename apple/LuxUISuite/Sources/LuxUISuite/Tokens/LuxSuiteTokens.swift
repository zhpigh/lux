// SPDX-License-Identifier: MIT OR Apache-2.0
// Layer 0 Single Source of Truth — Color Palettes aligned 100% with
// tokens/lux-tokens.json and jvs-global-visual-standard.md.

import SwiftUI

/// Immutable RGBA sRGB color descriptor with zero platform leakage.
public struct LuxRGBA: Equatable, Hashable, Sendable, Codable {
    public let r: Double
    public let g: Double
    public let b: Double
    public let a: Double

    public init(r: Double, g: Double, b: Double, a: Double = 1.0) {
        self.r = r
        self.g = g
        self.b = b
        self.a = a
    }

    public init(hex: UInt32, alpha: Double = 1.0) {
        self.r = Double((hex >> 16) & 0xFF) / 255.0
        self.g = Double((hex >> 8) & 0xFF) / 255.0
        self.b = Double(hex & 0xFF) / 255.0
        self.a = alpha
    }

    public var color: Color {
        Color(.sRGB, red: r, green: g, blue: b, opacity: a)
    }

    public var cgColor: CGColor {
        CGColor(srgbRed: r, green: g, blue: b, alpha: a)
    }
}

/// Complete semantic color palette matching `tokens/lux-tokens.json`.
public struct LuxThemePalette: Equatable, Sendable {
    // Surfaces
    public let bgCanvas: LuxRGBA
    public let bgCanvasGroupedMobile: LuxRGBA
    public let bgSidebar: LuxRGBA
    public let bgCard: LuxRGBA
    public let bgCardSecondary: LuxRGBA
    public let bgCardHover: LuxRGBA
    public let bgTrack: LuxRGBA
    public let bgElevated: LuxRGBA
    public let segThumb: LuxRGBA
    public let navHover: LuxRGBA
    public let navActive: LuxRGBA
    public let scrim: LuxRGBA
    public let resizerIdle: LuxRGBA
    public let resizerHover: LuxRGBA
    public let resizerDragging: LuxRGBA

    // Typography
    public let textPrimary: LuxRGBA
    public let textSecondary: LuxRGBA
    public let textMuted: LuxRGBA
    public let textDisabled: LuxRGBA

    // Hairline borders & top catchlight
    public let border: LuxRGBA
    public let borderStrong: LuxRGBA
    public let segBorder: LuxRGBA
    public let cardCatchlight: LuxRGBA
    public let thumbCatchlight: LuxRGBA
    public let cardShadow: LuxRGBA

    // Strategy B Monochrome CTA & Switches
    public let pillActive: LuxRGBA
    public let pillActiveText: LuxRGBA
    public let switchOffTrack: LuxRGBA
    public let switchOffKnob: LuxRGBA
    public let switchOnTrack: LuxRGBA
    public let switchOnKnob: LuxRGBA

    // Jewel Semantic Accents (restrained small-area use only)
    public let statusSuccess: LuxRGBA
    public let statusSuccessSoft: LuxRGBA
    public let statusInfo: LuxRGBA
    public let statusInfoSoft: LuxRGBA
    public let statusWarning: LuxRGBA
    public let statusWarningSoft: LuxRGBA
    public let statusDanger: LuxRGBA
    public let statusDangerSoft: LuxRGBA

    // Orb & Dynamic Island tokens
    public let orbSurface: LuxRGBA
    public let orbBorder: LuxRGBA
    public let orbBorderHover: LuxRGBA
    public let orbRipple: LuxRGBA
    public let orbShadow: LuxRGBA
    public let islandOledBlack: LuxRGBA
    public let islandBadgeSurface: LuxRGBA
    public let islandTextPrimary: LuxRGBA
    public let islandTextSecondary: LuxRGBA
    public let islandTextMuted: LuxRGBA
    public let islandDangerSurface: LuxRGBA
}

/// Canonical Layer 0 token registry — the ONLY file permitted to define color literals.
public enum LuxSuiteTokens {

    // MARK: - Palettes (JVS Leica High-Sharpness SSOT)

    public static let dark = LuxThemePalette(
        bgCanvas: LuxRGBA(hex: 0x0A0A0A),
        bgCanvasGroupedMobile: LuxRGBA(hex: 0x0A0A0A),
        bgSidebar: LuxRGBA(hex: 0x111111),
        bgCard: LuxRGBA(hex: 0x161616),
        bgCardSecondary: LuxRGBA(hex: 0x1F1F1F),
        bgCardHover: LuxRGBA(hex: 0x2A2A2A),
        bgTrack: LuxRGBA(hex: 0x0E0E0E),
        bgElevated: LuxRGBA(hex: 0x222224),
        segThumb: LuxRGBA(hex: 0x2A2A2A),
        navHover: LuxRGBA(hex: 0xFFFFFF, alpha: 0.06),
        navActive: LuxRGBA(hex: 0xFFFFFF, alpha: 0.11),
        scrim: LuxRGBA(hex: 0x000000, alpha: 0.58),
        resizerIdle: LuxRGBA(hex: 0x808080, alpha: 0.0),
        resizerHover: LuxRGBA(hex: 0x808080, alpha: 0.18),
        resizerDragging: LuxRGBA(hex: 0x808080, alpha: 0.28),
        textPrimary: LuxRGBA(hex: 0xF5F5F5),
        textSecondary: LuxRGBA(hex: 0xB5B5B5),
        textMuted: LuxRGBA(hex: 0x888888),
        textDisabled: LuxRGBA(hex: 0x555555),
        border: LuxRGBA(hex: 0xFFFFFF, alpha: 0.11),
        borderStrong: LuxRGBA(hex: 0xFFFFFF, alpha: 0.17),
        segBorder: LuxRGBA(hex: 0xFFFFFF, alpha: 0.08),
        cardCatchlight: LuxRGBA(hex: 0xFFFFFF, alpha: 0.06),
        thumbCatchlight: LuxRGBA(hex: 0xFFFFFF, alpha: 0.10),
        cardShadow: LuxRGBA(hex: 0x000000, alpha: 0.28),
        pillActive: LuxRGBA(hex: 0xF5F5F5),
        pillActiveText: LuxRGBA(hex: 0x0A0A0A),
        switchOffTrack: LuxRGBA(hex: 0xFFFFFF, alpha: 0.22),
        switchOffKnob: LuxRGBA(hex: 0x9A9A9A),
        switchOnTrack: LuxRGBA(hex: 0xF5F5F5),
        switchOnKnob: LuxRGBA(hex: 0x0A0A0A),
        statusSuccess: LuxRGBA(hex: 0x30D158),
        statusSuccessSoft: LuxRGBA(hex: 0x30D158, alpha: 0.14),
        statusInfo: LuxRGBA(hex: 0x64D2FF),
        statusInfoSoft: LuxRGBA(hex: 0x64D2FF, alpha: 0.14),
        statusWarning: LuxRGBA(hex: 0xFFD60A),
        statusWarningSoft: LuxRGBA(hex: 0xFFD60A, alpha: 0.15),
        statusDanger: LuxRGBA(hex: 0xFF453A),
        statusDangerSoft: LuxRGBA(hex: 0xFF453A, alpha: 0.16),
        orbSurface: LuxRGBA(hex: 0x141416),
        orbBorder: LuxRGBA(hex: 0xFFFFFF, alpha: 0.14),
        orbBorderHover: LuxRGBA(hex: 0xFFFFFF, alpha: 0.26),
        orbRipple: LuxRGBA(hex: 0xF5F5F5, alpha: 0.32),
        orbShadow: LuxRGBA(hex: 0x000000, alpha: 0.42),
        islandOledBlack: LuxRGBA(hex: 0x000000),
        islandBadgeSurface: LuxRGBA(hex: 0x1C1C1E),
        islandTextPrimary: LuxRGBA(hex: 0xFFFFFF),
        islandTextSecondary: LuxRGBA(hex: 0xFFFFFF, alpha: 0.68),
        islandTextMuted: LuxRGBA(hex: 0xFFFFFF, alpha: 0.45),
        islandDangerSurface: LuxRGBA(hex: 0xFF453A, alpha: 0.20)
    )

    public static let light = LuxThemePalette(
        bgCanvas: LuxRGBA(hex: 0xFAFAFB),
        bgCanvasGroupedMobile: LuxRGBA(hex: 0xF7F7F9),
        bgSidebar: LuxRGBA(hex: 0xF6F7F9),
        bgCard: LuxRGBA(hex: 0xFFFFFF),
        bgCardSecondary: LuxRGBA(hex: 0xF4F5F8),
        bgCardHover: LuxRGBA(hex: 0xECEEF2),
        bgTrack: LuxRGBA(hex: 0xECEEF2),
        bgElevated: LuxRGBA(hex: 0xFFFFFF),
        segThumb: LuxRGBA(hex: 0xFFFFFF),
        navHover: LuxRGBA(hex: 0x0F172A, alpha: 0.045),
        navActive: LuxRGBA(hex: 0x0F172A, alpha: 0.08),
        scrim: LuxRGBA(hex: 0x0F172A, alpha: 0.28),
        resizerIdle: LuxRGBA(hex: 0x808080, alpha: 0.0),
        resizerHover: LuxRGBA(hex: 0x808080, alpha: 0.18),
        resizerDragging: LuxRGBA(hex: 0x808080, alpha: 0.28),
        textPrimary: LuxRGBA(hex: 0x0F1115),
        textSecondary: LuxRGBA(hex: 0x454B54),
        textMuted: LuxRGBA(hex: 0x68707C),
        textDisabled: LuxRGBA(hex: 0xA0A8B4),
        border: LuxRGBA(hex: 0x0F172A, alpha: 0.095),
        borderStrong: LuxRGBA(hex: 0x0F172A, alpha: 0.145),
        segBorder: LuxRGBA(hex: 0x0F172A, alpha: 0.07),
        cardCatchlight: LuxRGBA(hex: 0xFFFFFF, alpha: 0.0),
        thumbCatchlight: LuxRGBA(hex: 0xFFFFFF, alpha: 0.0),
        cardShadow: LuxRGBA(hex: 0x0F172A, alpha: 0.045),
        pillActive: LuxRGBA(hex: 0x111318),
        pillActiveText: LuxRGBA(hex: 0xFFFFFF),
        switchOffTrack: LuxRGBA(hex: 0x0F172A, alpha: 0.18),
        switchOffKnob: LuxRGBA(hex: 0xFFFFFF),
        switchOnTrack: LuxRGBA(hex: 0x111318),
        switchOnKnob: LuxRGBA(hex: 0xFFFFFF),
        statusSuccess: LuxRGBA(hex: 0x248A3D),
        statusSuccessSoft: LuxRGBA(hex: 0x248A3D, alpha: 0.10),
        statusInfo: LuxRGBA(hex: 0x0071E3),
        statusInfoSoft: LuxRGBA(hex: 0x0071E3, alpha: 0.10),
        statusWarning: LuxRGBA(hex: 0xB25000),
        statusWarningSoft: LuxRGBA(hex: 0xB25000, alpha: 0.12),
        statusDanger: LuxRGBA(hex: 0xD70015),
        statusDangerSoft: LuxRGBA(hex: 0xD70015, alpha: 0.10),
        orbSurface: LuxRGBA(hex: 0xFFFFFF),
        orbBorder: LuxRGBA(hex: 0x0F172A, alpha: 0.10),
        orbBorderHover: LuxRGBA(hex: 0x0F172A, alpha: 0.18),
        orbRipple: LuxRGBA(hex: 0x0F1115, alpha: 0.22),
        orbShadow: LuxRGBA(hex: 0x0F172A, alpha: 0.14),
        islandOledBlack: LuxRGBA(hex: 0x000000),
        islandBadgeSurface: LuxRGBA(hex: 0x1C1C1E),
        islandTextPrimary: LuxRGBA(hex: 0xFFFFFF),
        islandTextSecondary: LuxRGBA(hex: 0xFFFFFF, alpha: 0.68),
        islandTextMuted: LuxRGBA(hex: 0xFFFFFF, alpha: 0.45),
        islandDangerSurface: LuxRGBA(hex: 0xFF453A, alpha: 0.20)
    )
}
