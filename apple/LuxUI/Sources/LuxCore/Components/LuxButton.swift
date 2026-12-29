// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 2: LuxButton & LuxIconButton (xs/sm/md x primary/secondary/ghost/danger).

import LuxTokens
import SwiftUI

public struct LuxButton: View {
    public enum Variant: Sendable {
        case primary
        case secondary
        case ghost
        case danger
    }

    public enum Size: Sendable {
        case xs
        case sm
        case md
    }

    @Environment(\.luxTheme) private var theme
    @Environment(\.luxDevice) private var device
    @Environment(\.displayScale) private var displayScale
    @Environment(\.isEnabled) private var isEnabled

    private let title: String
    private let iconKey: String?
    private let variant: Variant
    private let size: Size
    private let fullWidth: Bool
    private let action: () -> Void

    @State private var isHovered = false
    @State private var isPressed = false

    public init(
        _ title: String,
        iconKey: String? = nil,
        variant: Variant = .secondary,
        size: Size = .md,
        fullWidth: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.iconKey = iconKey
        self.variant = variant
        self.size = size
        self.fullWidth = fullWidth
        self.action = action
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(
            displayScale: displayScale,
            contrast: theme.contrastMode,
            surfaceProfile: theme.surfaceProfile
        )
        let metrics = resolvedMetrics()
        let colors = resolvedColors(palette: p)
        let shape = RoundedRectangle(cornerRadius: metrics.radius, style: .continuous)

        Button(action: action) {
            HStack(spacing: CGFloat(LuxMetrics.space1 + 2)) {
                if let iconKey {
                    LuxIcon(iconKey, role: size == .xs ? .small : .inline, color: colors.fg)
                }
                Text(title)
                    .font(metrics.textStyle.font(scale: device.spec.fontScale))
                    .foregroundStyle(colors.fg.swiftUIColor)
                    .lineLimit(1)
            }
            .padding(.horizontal, metrics.paddingX)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .frame(height: metrics.height)
            .background(shape.fill(colors.bg.swiftUIColor))
            .overlay(
                shape.strokeBorder(colors.border.swiftUIColor, lineWidth: colors.border.a > 0 ? hairline : 0)
            )
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .opacity(isEnabled ? 1.0 : theme.style(for: .buttonPrimary).disabledOpacity)
        .onHover { isHovered = $0 }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }

    private func resolvedMetrics() -> (height: CGFloat, radius: CGFloat, paddingX: CGFloat, textStyle: LuxTextStyle) {
        let touchBoost: CGFloat = device.formFactor == .phone ? 4.0 : 0.0
        switch size {
        case .xs:
            return (CGFloat(LuxMetrics.buttonXsHeight) + touchBoost, CGFloat(LuxMetrics.buttonXsRadius), CGFloat(LuxMetrics.buttonXsPaddingX), LuxTypography.buttonXs)
        case .sm:
            return (CGFloat(LuxMetrics.buttonSmHeight) + touchBoost, CGFloat(LuxMetrics.buttonSmRadius), CGFloat(LuxMetrics.buttonSmPaddingX), LuxTypography.caption)
        case .md:
            return (CGFloat(LuxMetrics.buttonMdHeight) + touchBoost, CGFloat(LuxMetrics.buttonMdRadius), CGFloat(LuxMetrics.buttonMdPaddingX), LuxTypography.buttonMd)
        }
    }

    private func resolvedColors(palette p: LuxPalette) -> (bg: LuxRgba, fg: LuxRgba, border: LuxRgba) {
        switch variant {
        case .primary:
            let s = theme.style(for: .buttonPrimary)
            let bg = isPressed ? s.activeBg : (isHovered ? s.hoverBg : s.bg)
            return (bg, s.fg, p.transparent)
        case .secondary:
            let s = theme.style(for: .buttonSecondary)
            let bg = isPressed ? s.activeBg : (isHovered ? s.hoverBg : s.bg)
            return (bg, s.fg, s.border)
        case .ghost:
            let s = theme.style(for: .buttonGhost)
            let bg = isPressed ? s.activeBg : (isHovered ? s.hoverBg : s.bg)
            let fg = (isHovered || isPressed) ? p.textPrimary : s.fg
            return (bg, fg, p.transparent)
        case .danger:
            let bg = isPressed ? p.statusDanger.withAlpha(0.28) : (isHovered ? p.statusDanger.withAlpha(0.22) : p.statusDangerSoft)
            return (bg, p.statusDanger, p.statusDanger.withAlpha(0.35))
        }
    }
}

public struct LuxIconButton: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale
    @Environment(\.isEnabled) private var isEnabled

    private let iconKey: String
    private let role: LuxIcon.SizeRole
    private let size: CGFloat
    private let bordered: Bool
    private let accessibilityLabelText: String
    private let action: () -> Void

    @State private var isHovered = false

    public init(
        iconKey: String,
        role: LuxIcon.SizeRole = .toolbar,
        size: CGFloat = CGFloat(LuxMetrics.buttonSmHeight),
        bordered: Bool = false,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) {
        self.iconKey = iconKey
        self.role = role
        self.size = size
        self.bordered = bordered
        self.accessibilityLabelText = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.buttonSmRadius), style: .continuous)
        let bg = bordered ? (isHovered ? p.btnSecondaryHover : p.btnSecondaryBg) : (isHovered ? p.navHover : p.transparent)

        Button(action: action) {
            LuxIcon(iconKey, role: role, color: isHovered ? p.textPrimary : p.textSecondary)
                .frame(width: size, height: size)
                .background(shape.fill(bg.swiftUIColor))
                .overlay(shape.strokeBorder(bordered ? p.border.swiftUIColor : .clear, lineWidth: hairline))
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .opacity(isEnabled ? 1.0 : theme.style(for: .buttonGhost).disabledOpacity)
        .onHover { isHovered = $0 }
        .accessibilityLabel(accessibilityLabelText)
    }
}
