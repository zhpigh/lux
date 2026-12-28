// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.
// Single Source of Truth for LuxTheme.current, LuxMaterials, Typography, Spacing, Radii,
// and 120Hz ProMotion Motion Tokens. Designed for clean overwrite by `tokens/codegen.py`.

import SwiftUI

/// Surface material contract separating native OS vibrancy from strictly opaque layers.
public enum LuxSurfaceMaterial: String, Equatable, Sendable {
    /// macOS `NSVisualEffectView(.sidebar)` / iOS neutral subtle chrome.
    case nativeSidebarVibrancy
    /// Strictly 100% opaque solid surface (`opacity == 1.0`, zero backdrop blur bleed).
    case opaqueSolid

    public var allowsBackdropBlur: Bool { self == .nativeSidebarVibrancy }
    public var requiredOpacity: Double { 1.0 }
}

/// Complete material manifest governing every surface in the application.
public struct LuxMaterials: Equatable, Sendable {
    public let mainSidebar: LuxSurfaceMaterial
    public let settingsSidebar: LuxSurfaceMaterial
    public let mainCanvas: LuxSurfaceMaterial
    public let settingsCanvas: LuxSurfaceMaterial
    public let card: LuxSurfaceMaterial
    public let popMenu: LuxSurfaceMaterial
    public let modal: LuxSurfaceMaterial
    public let toast: LuxSurfaceMaterial
    public let textInput: LuxSurfaceMaterial

    public static let standard = LuxMaterials(
        mainSidebar: .nativeSidebarVibrancy,
        settingsSidebar: .nativeSidebarVibrancy,
        mainCanvas: .opaqueSolid,
        settingsCanvas: .opaqueSolid,
        card: .opaqueSolid,
        popMenu: .opaqueSolid,
        modal: .opaqueSolid,
        toast: .opaqueSolid,
        textInput: .opaqueSolid
    )
}

/// Shadow token specification.
public struct LuxShadowToken: Equatable, Sendable {
    public let color: LuxColorToken
    public let radius: CGFloat
    public let x: CGFloat
    public let y: CGFloat

    public init(color: LuxColorToken, radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0) {
        self.color = color
        self.radius = radius
        self.x = x
        self.y = y
    }
}

/// Top-edge specular catchlight token (precision hardware bevel in dark mode).
public struct LuxCatchlightToken: Equatable, Sendable {
    public let color: LuxColorToken
    public let thickness: CGFloat

    public init(color: LuxColorToken, thickness: CGFloat = 0.5) {
        self.color = color
        self.thickness = thickness
    }
}

/// Typography role specification with mandatory tabular-numeral support.
public struct LuxFontSpec: Equatable, Sendable {
    public let size: CGFloat
    public let weight: Font.Weight
    public let tracking: CGFloat
    public let tabularNumerals: Bool
    public let monospaced: Bool

    public init(
        size: CGFloat,
        weight: Font.Weight = .regular,
        tracking: CGFloat = 0,
        tabularNumerals: Bool = true,
        monospaced: Bool = false
    ) {
        self.size = size
        self.weight = weight
        self.tracking = tracking
        self.tabularNumerals = tabularNumerals
        self.monospaced = monospaced
    }

    public var font: Font {
        let base: Font = monospaced
            ? .system(size: size, weight: weight, design: .monospaced)
            : .system(size: size, weight: weight, design: .default)
        return tabularNumerals ? base.monospacedDigit() : base
    }
}

/// 6-tier typography scale (11pt strict floor).
public struct LuxTypographyScale: Equatable, Sendable {
    public let display: LuxFontSpec
    public let pageTitle: LuxFontSpec
    public let sectionTitle: LuxFontSpec
    public let body: LuxFontSpec
    public let bodyMedium: LuxFontSpec
    public let nav: LuxFontSpec
    public let buttonMD: LuxFontSpec
    public let controlSM: LuxFontSpec
    public let controlXS: LuxFontSpec
    public let caption: LuxFontSpec
    public let micro: LuxFontSpec
    public let mono: LuxFontSpec

    public static let standard = LuxTypographyScale(
        display: LuxFontSpec(size: LuxMetrics.fontDisplay, weight: .semibold, tracking: -0.7),
        pageTitle: LuxFontSpec(size: LuxMetrics.fontPageTitle, weight: .semibold, tracking: -0.36),
        sectionTitle: LuxFontSpec(size: LuxMetrics.fontSectionTitle, weight: .semibold, tracking: -0.16),
        body: LuxFontSpec(size: LuxMetrics.fontBody, weight: .regular),
        bodyMedium: LuxFontSpec(size: LuxMetrics.fontBody, weight: .medium),
        nav: LuxFontSpec(size: LuxMetrics.fontNav, weight: .medium),
        buttonMD: LuxFontSpec(size: LuxMetrics.fontButtonMD, weight: .medium),
        controlSM: LuxFontSpec(size: LuxMetrics.fontControlSM, weight: .medium),
        controlXS: LuxFontSpec(size: LuxMetrics.fontControlXS, weight: .medium),
        caption: LuxFontSpec(size: LuxMetrics.fontControlSM, weight: .regular),
        micro: LuxFontSpec(size: LuxMetrics.fontMicro, weight: .medium, tracking: 0.22),
        mono: LuxFontSpec(size: LuxMetrics.fontNav, weight: .regular, tabularNumerals: true, monospaced: true)
    )
}

/// 120Hz ProMotion spring & restrained cubic-bezier motion token set.
public struct LuxMotionTokens: Equatable, Sendable {
    public let instant: Double
    public let fast: Double
    public let normal: Double
    public let slow: Double
    public let page: Double
    public let springResponse: Double
    public let springDamping: Double
    public let switchSpringResponse: Double
    public let switchSpringDamping: Double
    public let pressScale: CGFloat
    public let popoverOffsetY: CGFloat
    public let popoverScale: CGFloat
    public let beastClickDuration: Double
    public let beastClickThrottle: Double
    public let dockFPS: Double
    public let dockFrames: Int

    public var snappySpring: Animation {
        .spring(response: springResponse, dampingFraction: springDamping)
    }

    public var switchSpring: Animation {
        .spring(response: switchSpringResponse, dampingFraction: switchSpringDamping)
    }

    public var fastEaseOut: Animation {
        .timingCurve(0.2, 0.8, 0.2, 1.0, duration: fast)
    }

    public var normalEaseOut: Animation {
        .timingCurve(0.2, 0.8, 0.2, 1.0, duration: normal)
    }

    public static let standard = LuxMotionTokens(
        instant: LuxMetrics.motionInstant,
        fast: LuxMetrics.motionFast,
        normal: LuxMetrics.motionNormal,
        slow: LuxMetrics.motionSlow,
        page: LuxMetrics.motionPage,
        springResponse: 0.24,
        springDamping: 0.88,
        switchSpringResponse: 0.22,
        switchSpringDamping: 0.86,
        pressScale: 0.985,
        popoverOffsetY: 4,
        popoverScale: 0.97,
        beastClickDuration: LuxMetrics.beastClickDefaultDuration,
        beastClickThrottle: LuxMetrics.beastClickThrottleInterval,
        dockFPS: LuxMetrics.dockAnimationFPS,
        dockFrames: LuxMetrics.dockAnimationFrameCount
    )
}

/// Spacing rhythm tokens (4pt / 8pt grid).
public struct LuxSpacingTokens: Equatable, Sendable {
    public let xxs: CGFloat = 2
    public let xs: CGFloat = LuxMetrics.space1
    public let sm: CGFloat = LuxMetrics.space2
    public let md: CGFloat = LuxMetrics.space3
    public let lg: CGFloat = LuxMetrics.space4
    public let xl: CGFloat = LuxMetrics.space5
    public let xxl: CGFloat = LuxMetrics.space6
    public let xxxl: CGFloat = LuxMetrics.space8
    public static let standard = LuxSpacingTokens()
}

/// Concentric corner-radius tokens.
public struct LuxRadiiTokens: Equatable, Sendable {
    public let xs: CGFloat = LuxMetrics.buttonXSCornerRadius
    public let sm: CGFloat = LuxMetrics.buttonSMCornerRadius
    public let thumb: CGFloat = LuxMetrics.segmentedThumbCornerRadius
    public let md: CGFloat = LuxMetrics.cardCornerRadius
    public let lg: CGFloat = LuxMetrics.modalCornerRadius
    public let toast: CGFloat = LuxMetrics.toastCornerRadius
    public let pill: CGFloat = 9999
    public static let standard = LuxRadiiTokens()
}

/// Top-level unified theme object exposing `LuxTheme.current.components.*`.
public struct LuxTheme: Equatable, Sendable {
    public let palette: LuxPalette
    public let materials: LuxMaterials
    public let typography: LuxTypographyScale
    public let motion: LuxMotionTokens
    public let spacing: LuxSpacingTokens
    public let radii: LuxRadiiTokens
    public let components: LuxComponentTokens

    public init(
        resolvedTheme: LuxResolvedTheme,
        contrast: LuxContrastMode = .standard
    ) {
        let resolvedPalette = LuxPalette.resolve(theme: resolvedTheme, contrast: contrast)
        self.palette = resolvedPalette
        self.materials = .standard
        self.typography = .standard
        self.motion = .standard
        self.spacing = .standard
        self.radii = .standard
        self.components = LuxComponentTokens.build(
            palette: resolvedPalette,
            materials: .standard,
            typography: .standard
        )
    }

    public static let dark = LuxTheme(resolvedTheme: .dark, contrast: .standard)
    public static let light = LuxTheme(resolvedTheme: .light, contrast: .standard)
    public static let highContrastDark = LuxTheme(resolvedTheme: .dark, contrast: .highContrast)
    public static let highContrastLight = LuxTheme(resolvedTheme: .light, contrast: .highContrast)

    public static func resolve(
        theme: LuxResolvedTheme,
        contrast: LuxContrastMode = .standard
    ) -> LuxTheme {
        switch (theme, contrast) {
        case (.dark, .standard): return .dark
        case (.light, .standard): return .light
        case (.dark, .highContrast): return .highContrastDark
        case (.light, .highContrast): return .highContrastLight
        }
    }

    /// Global current active theme synchronized by `LuxThemeController` (`LuxTheme.current.components.*`).
    @MainActor public static var current: LuxTheme = .dark
}
