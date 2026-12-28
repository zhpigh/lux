// SPDX-License-Identifier: MIT OR Apache-2.0
// Theme resolution, SwiftUI environment injection, Retina hairline helper,
// card catchlight modifier, and 100%-opaque overlay guarantee.

import SwiftUI

/// Three-state user appearance preference (`系统` default / `浅色` / `深色`).
public enum LuxAppearanceMode: String, CaseIterable, Identifiable, Codable, Sendable {
    case system
    case light
    case dark

    public var id: String { rawValue }

    /// Standard two-character Chinese label per sovereign.prefs.v1.
    public var displayTitle: String {
        switch self {
        case .system: return "系统"
        case .light: return "浅色"
        case .dark: return "深色"
        }
    }

    public func resolve(systemColorScheme: ColorScheme) -> LuxResolvedTheme {
        switch self {
        case .system:
            return systemColorScheme == .dark ? .dark : .light
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}

/// Concrete resolved theme driving palette and Dock/in-app icon rendering.
public enum LuxResolvedTheme: String, Equatable, Hashable, Codable, Sendable {
    case light
    case dark

    public var palette: LuxThemePalette {
        switch self {
        case .dark: return LuxSuiteTokens.dark
        case .light: return LuxSuiteTokens.light
        }
    }

    public var colorScheme: ColorScheme {
        self == .dark ? .dark : .light
    }
}

// MARK: - SwiftUI Environment Keys

private struct LuxResolvedThemeKey: EnvironmentKey {
    static let defaultValue: LuxResolvedTheme = .dark
}

public extension EnvironmentValues {
    var luxResolvedTheme: LuxResolvedTheme {
        get { self[LuxResolvedThemeKey.self] }
        set { self[LuxResolvedThemeKey.self] = newValue }
    }

    var luxPalette: LuxThemePalette {
        luxResolvedTheme.palette
    }
}

// MARK: - Retina Hairline Helper

public enum LuxHairline {
    public static func width(for displayScale: CGFloat) -> CGFloat {
        displayScale >= 2.0 ? LuxSuiteTokens.Border.hairlineRetina : LuxSuiteTokens.Border.hairlineStandard
    }
}

// MARK: - Surface View Modifiers

/// Static card surface with 0.5pt hairline border and dark-mode top inner catchlight.
public struct LuxCardSurfaceModifier: ViewModifier {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.displayScale) private var displayScale
    let cornerRadius: CGFloat
    let fillSecondary: Bool

    public init(
        cornerRadius: CGFloat = LuxSuiteTokens.Radius.md,
        fillSecondary: Bool = false
    ) {
        self.cornerRadius = cornerRadius
        self.fillSecondary = fillSecondary
    }

    public func body(content: Content) -> some View {
        let palette = theme.palette
        let hairline = LuxHairline.width(for: displayScale)
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let bg = fillSecondary ? palette.bgCardSecondary.color : palette.bgCard.color

        content
            .background(bg, in: shape)
            .overlay(
                shape.strokeBorder(palette.border.color, lineWidth: hairline)
            )
            .overlay(alignment: .top) {
                if theme == .dark {
                    Rectangle()
                        .fill(palette.cardCatchlight.color)
                        .frame(height: LuxSuiteTokens.Border.hairlineRetina)
                        .padding(.horizontal, cornerRadius)
                        .allowsHitTesting(false)
                }
            }
            .shadow(
                color: theme == .light ? palette.cardShadow.color : palette.resizerIdle.color,
                radius: LuxSuiteTokens.Spacing.xxs,
                x: .zero,
                y: LuxSuiteTokens.Border.hairlineStandard
            )
    }
}

/// 100%-opaque elevated surface for popovers, dropdown menus, and modals (zero ancestor opacity poisoning).
public struct LuxOpaqueOverlayModifier: ViewModifier {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.displayScale) private var displayScale
    let cornerRadius: CGFloat

    public init(cornerRadius: CGFloat = LuxSuiteTokens.Radius.md) {
        self.cornerRadius = cornerRadius
    }

    public func body(content: Content) -> some View {
        let palette = theme.palette
        let hairline = LuxHairline.width(for: displayScale)
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        content
            .background(palette.bgElevated.color, in: shape)
            .overlay(
                shape.strokeBorder(palette.borderStrong.color, lineWidth: hairline)
            )
            .shadow(
                color: palette.cardShadow.color,
                radius: LuxSuiteTokens.Spacing.lg,
                x: .zero,
                y: LuxSuiteTokens.Spacing.sm
            )
    }
}

public extension View {
    func luxTheme(_ theme: LuxResolvedTheme) -> some View {
        environment(\.luxResolvedTheme, theme)
            .preferredColorScheme(theme.colorScheme)
    }

    func luxCardSurface(
        cornerRadius: CGFloat = LuxSuiteTokens.Radius.md,
        fillSecondary: Bool = false
    ) -> some View {
        modifier(LuxCardSurfaceModifier(cornerRadius: cornerRadius, fillSecondary: fillSecondary))
    }

    func luxOpaqueOverlay(cornerRadius: CGFloat = LuxSuiteTokens.Radius.md) -> some View {
        modifier(LuxOpaqueOverlayModifier(cornerRadius: cornerRadius))
    }

    func luxTabularDigits() -> some View {
        monospacedDigit()
    }
}

// MARK: - Native Frosted Sidebar Material (macOS NSVisualEffectView / iOS fallback)

#if os(macOS)
import AppKit

public struct LuxNativeSidebarBackdrop: NSViewRepresentable {
    public let theme: LuxResolvedTheme

    public init(theme: LuxResolvedTheme) {
        self.theme = theme
    }

    public func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .sidebar
        view.blendingMode = .behindWindow
        view.state = .followsWindowActiveState
        applyAppearance(to: view)
        return view
    }

    public func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        applyAppearance(to: nsView)
    }

    private func applyAppearance(to view: NSVisualEffectView) {
        let name: NSAppearance.Name = theme == .dark ? .darkAqua : .aqua
        view.appearance = NSAppearance(named: name)
    }
}
#else
public struct LuxNativeSidebarBackdrop: View {
    public let theme: LuxResolvedTheme

    public init(theme: LuxResolvedTheme) {
        self.theme = theme
    }

    public var body: some View {
        theme.palette.bgSidebar.color
    }
}
#endif
