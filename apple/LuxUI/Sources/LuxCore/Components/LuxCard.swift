// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 3: LuxCard, LuxHairlineDivider, and Opaque Overlay / Card modifiers.

import LuxTokens
import SwiftUI

public struct LuxCard<Content: View>: View {
    public enum Level: Sendable {
        case primary
        case secondary
    }

    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let level: Level
    private let padding: CGFloat
    private let cornerRadius: CGFloat
    private let content: Content

    public init(
        level: Level = .primary,
        padding: CGFloat = CGFloat(LuxMetrics.space4),
        cornerRadius: CGFloat = CGFloat(LuxMetrics.radiusMd),
        @ViewBuilder content: () -> Content
    ) {
        self.level = level
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(
            displayScale: displayScale,
            contrast: theme.contrastMode,
            surfaceProfile: theme.surfaceProfile
        )
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let bg = (level == .primary) ? p.bgCard : p.bgCardSecondary

        content
            .padding(padding)
            .background(shape.fill(bg.swiftUIColor))
            .overlay(alignment: .top) {
                if p.cardCatchlight.a > 0 && level == .primary {
                    Rectangle()
                        .fill(p.cardCatchlight.swiftUIColor)
                        .frame(height: min(hairline, CGFloat(LuxShadows.xs.darkInsetCatchlightPx)))
                        .padding(.horizontal, cornerRadius)
                }
            }
            .overlay(shape.strokeBorder(p.border.swiftUIColor, lineWidth: hairline))
            .clipShape(shape)
    }
}

public struct LuxHairlineDivider: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let axis: Axis
    private let customColor: LuxRgba?

    public init(axis: Axis = .horizontal, color: LuxRgba? = nil) {
        self.axis = axis
        self.customColor = color
    }

    public var body: some View {
        let thickness = LuxHairline.strokeWidth(
            displayScale: displayScale,
            contrast: theme.contrastMode,
            surfaceProfile: theme.surfaceProfile
        )
        let fillColor = (customColor ?? theme.palette.border).swiftUIColor
        if axis == .horizontal {
            Rectangle().fill(fillColor).frame(height: thickness)
        } else {
            Rectangle().fill(fillColor).frame(width: thickness)
        }
    }
}

private struct LuxOpaqueOverlayModifier: ViewModifier {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(shape.fill(p.bgElevated.swiftUIColor).opacity(LuxMaterials.minOpaqueOpacity))
            .overlay(shape.strokeBorder(p.borderStrong.swiftUIColor, lineWidth: hairline))
            .clipShape(shape)
            .shadow(
                color: p.shadowAmbient.swiftUIColor,
                radius: CGFloat(LuxShadows.md.blur * 0.5),
                x: 0,
                y: CGFloat(LuxShadows.md.offsetY * 0.5)
            )
    }
}

public extension View {
    func luxOpaqueOverlay(cornerRadius: CGFloat = CGFloat(LuxMetrics.radiusMd)) -> some View {
        modifier(LuxOpaqueOverlayModifier(cornerRadius: cornerRadius))
    }

    func luxTabularDigits() -> some View {
        monospacedDigit()
    }
}
