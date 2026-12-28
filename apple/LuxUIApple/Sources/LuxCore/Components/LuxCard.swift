// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

/// Static opaque card surface with physical hairline border (`0.5pt` on 2x Retina)
/// and dark-mode top-edge specular catchlight (`inset 0 0.5pt`).
public struct LuxCard<Content: View>: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let useSecondarySurface: Bool
    private let customPadding: CGFloat?
    private let content: Content

    public init(
        secondary: Bool = false,
        padding: CGFloat? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.useSecondarySurface = secondary
        self.customPadding = padding
        self.content = content()
    }

    public var body: some View {
        let card = theme.components.card
        let hairline = LuxHairline.strokeWidth(forScale: displayScale, contrast: theme.palette.contrastMode)
        let bgToken = useSecondarySurface ? card.secondaryBackground : card.background
        let shape = RoundedRectangle(cornerRadius: card.cornerRadius, style: .continuous)

        content
            .padding(customPadding ?? card.padding)
            .background(
                shape
                    .fill(bgToken.swiftUIColor)
                    .opacity(card.material.requiredOpacity)
            )
            .overlay(alignment: .top) {
                if card.catchlight.color.alpha > 0 {
                    Rectangle()
                        .fill(card.catchlight.color.swiftUIColor)
                        .frame(height: min(hairline, card.catchlight.thickness))
                        .padding(.horizontal, card.cornerRadius)
                }
            }
            .overlay(
                shape.strokeBorder(card.border.swiftUIColor, lineWidth: hairline)
            )
            .clipShape(shape)
            .shadow(
                color: card.shadow.radius > 0 ? card.shadow.color.swiftUIColor : .clear,
                radius: card.shadow.radius,
                x: card.shadow.x,
                y: card.shadow.y
            )
    }
}
