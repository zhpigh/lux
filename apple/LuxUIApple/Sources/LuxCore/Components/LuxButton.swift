// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

/// Lux native button supporting exact `24pt` (`.xs`), `28pt` (`.sm`), and `32pt` (`.md`) tiers.
public struct LuxButton: View {
    public enum Size: Sendable {
        case xs
        case sm
        case md
    }

    public enum Variant: Sendable {
        case primary
        case secondary
        case ghost
        case danger
    }

    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale
    @Environment(\.isEnabled) private var isEnabled

    private let title: String
    private let systemImage: String?
    private let size: Size
    private let variant: Variant
    private let fullWidth: Bool
    private let action: () -> Void

    @State private var isHovering = false

    public init(
        _ title: String,
        systemImage: String? = nil,
        size: Size = .md,
        variant: Variant = .secondary,
        fullWidth: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.size = size
        self.variant = variant
        self.fullWidth = fullWidth
        self.action = action
    }

    public var body: some View {
        let btn = theme.components.button
        let height = resolvedHeight(btn)
        let radius = resolvedRadius(btn)
        let hPad = resolvedHorizontalPadding(btn)
        let fontSpec = resolvedFont()
        let hairline = LuxHairline.strokeWidth(forScale: displayScale, contrast: theme.palette.contrastMode)
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)

        Button(action: action) {
            HStack(spacing: btn.contentGap) {
                if let systemImage {
                    LuxIcon(systemImage, role: .small, color: foregroundToken(btn))
                }
                Text(title)
                    .font(fontSpec.font)
                    .lineLimit(1)
                    .foregroundStyle(foregroundToken(btn).swiftUIColor)
            }
            .padding(.horizontal, hPad)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .frame(height: height)
            .background(shape.fill(backgroundColor(btn)))
            .overlay {
                if variant == .secondary {
                    shape.strokeBorder(btn.secondaryBorder.swiftUIColor, lineWidth: hairline)
                }
            }
            .contentShape(shape)
        }
        .buttonStyle(LuxPressableButtonStyle(pressScale: theme.motion.pressScale))
        .opacity(isEnabled ? 1.0 : btn.disabledOpacity)
        .onHover { hovering in
            withAnimation(theme.motion.fastEaseOut) {
                isHovering = hovering
            }
        }
    }

    private func resolvedHeight(_ btn: LuxComponentTokens.Button) -> CGFloat {
        switch size {
        case .xs: return btn.xsHeight
        case .sm: return btn.smHeight
        case .md: return btn.mdHeight
        }
    }

    private func resolvedRadius(_ btn: LuxComponentTokens.Button) -> CGFloat {
        switch size {
        case .xs: return btn.xsRadius
        case .sm: return btn.smRadius
        case .md: return btn.mdRadius
        }
    }

    private func resolvedHorizontalPadding(_ btn: LuxComponentTokens.Button) -> CGFloat {
        switch size {
        case .xs: return btn.xsHorizontalPadding
        case .sm: return btn.smHorizontalPadding
        case .md: return btn.mdHorizontalPadding
        }
    }

    private func resolvedFont() -> LuxFontSpec {
        switch size {
        case .xs: return theme.typography.controlXS
        case .sm: return theme.typography.controlSM
        case .md: return theme.typography.buttonMD
        }
    }

    private func foregroundToken(_ btn: LuxComponentTokens.Button) -> LuxColorToken {
        switch variant {
        case .primary: return btn.primaryText
        case .secondary: return btn.secondaryText
        case .ghost: return isHovering ? theme.palette.textPrimary : btn.ghostText
        case .danger: return btn.dangerText
        }
    }

    private func backgroundColor(_ btn: LuxComponentTokens.Button) -> Color {
        switch variant {
        case .primary:
            return btn.primaryBackground.swiftUIColor.opacity(isHovering ? btn.primaryHoverOpacity : 1.0)
        case .secondary:
            return (isHovering ? btn.secondaryHover : btn.secondaryBackground).swiftUIColor
        case .ghost:
            return isHovering ? btn.ghostHover.swiftUIColor : .clear
        case .danger:
            return btn.dangerBackground.swiftUIColor.opacity(isHovering ? 1.0 : btn.dangerIdleOpacity)
        }
    }
}

/// Square `28x28pt` toolbar-aligned icon button (strictly equal height to `LuxSegmentedControl`).
public struct LuxIconButton: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let systemImage: String
    private let bordered: Bool
    private let accessibilityLabel: String
    private let action: () -> Void
    @State private var isHovering = false

    public init(
        systemImage: String,
        bordered: Bool = true,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.bordered = bordered
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        let btn = theme.components.button
        let hairline = LuxHairline.strokeWidth(forScale: displayScale, contrast: theme.palette.contrastMode)
        let shape = RoundedRectangle(cornerRadius: btn.smRadius, style: .continuous)

        Button(action: action) {
            LuxIcon(
                systemImage,
                role: .inline,
                color: isHovering ? theme.palette.textPrimary : theme.palette.textSecondary
            )
            .frame(width: btn.iconButtonSize, height: btn.iconButtonSize)
            .background(
                shape.fill(
                    bordered
                        ? (isHovering ? btn.secondaryHover : btn.secondaryBackground).swiftUIColor
                        : (isHovering ? btn.ghostHover.swiftUIColor : .clear)
                )
            )
            .overlay {
                if bordered {
                    shape.strokeBorder(btn.secondaryBorder.swiftUIColor, lineWidth: hairline)
                }
            }
            .contentShape(shape)
        }
        .buttonStyle(LuxPressableButtonStyle(pressScale: theme.motion.pressScale))
        .onHover { hovering in
            withAnimation(theme.motion.fastEaseOut) {
                isHovering = hovering
            }
        }
        .accessibilityLabel(accessibilityLabel)
    }
}

private struct LuxPressableButtonStyle: ButtonStyle {
    let pressScale: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressScale : 1.0)
            .animation(.easeOut(duration: LuxMetrics.motionInstant), value: configuration.isPressed)
    }
}
