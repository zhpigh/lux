// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

/// Restrained 6pt-7pt jewel semantic status dot (the primary chromatic accent on `#0A0A0A` canvas).
public struct LuxStatusDot: View {
    public enum Status: Sendable {
        case success
        case info
        case warning
        case danger
        case neutral
    }

    @Environment(\.luxTheme) private var theme
    private let status: Status
    private let large: Bool

    public init(_ status: Status, large: Bool = false) {
        self.status = status
        self.large = large
    }

    public var body: some View {
        let dot = theme.components.statusDot
        let diameter = large ? dot.largeSize : dot.defaultSize
        Circle()
            .fill(colorToken(dot).swiftUIColor)
            .frame(width: diameter, height: diameter)
    }

    private func colorToken(_ dot: LuxComponentTokens.StatusDot) -> LuxColorToken {
        switch status {
        case .success: return dot.success
        case .info: return dot.info
        case .warning: return dot.warning
        case .danger: return dot.danger
        case .neutral: return dot.neutral
        }
    }
}

/// 100% opaque floating toast notification (`#222224` Dark / `#FFFFFF` Light, `opacity == 1.0`).
public struct LuxToast: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let message: String
    private let status: LuxStatusDot.Status?
    private let actionTitle: String?
    private let onAction: (() -> Void)?
    private let onDismiss: (() -> Void)?

    public init(
        message: String,
        status: LuxStatusDot.Status? = nil,
        actionTitle: String? = nil,
        onAction: (() -> Void)? = nil,
        onDismiss: (() -> Void)? = nil
    ) {
        self.message = message
        self.status = status
        self.actionTitle = actionTitle
        self.onAction = onAction
        self.onDismiss = onDismiss
    }

    public var body: some View {
        let toast = theme.components.toast
        let hairline = LuxHairline.strokeWidth(forScale: displayScale, contrast: theme.palette.contrastMode)
        let shape = RoundedRectangle(cornerRadius: toast.cornerRadius, style: .continuous)

        HStack(spacing: toast.contentGap) {
            if let status {
                LuxStatusDot(status, large: true)
            }

            Text(message)
                .font(theme.typography.nav.font)
                .foregroundStyle(theme.palette.textPrimary.swiftUIColor)
                .lineLimit(2)

            if let actionTitle, let onAction {
                LuxButton(actionTitle, size: .xs, variant: .secondary, action: onAction)
            }

            if let onDismiss {
                Button(action: onDismiss) {
                    LuxIcon("xmark", role: .small, color: theme.palette.textMuted)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("关闭提示")
            }
        }
        .padding(.horizontal, toast.horizontalPadding)
        .padding(.vertical, toast.verticalPadding)
        .background(
            shape
                .fill(toast.background.swiftUIColor)
                .opacity(toast.material.requiredOpacity)
        )
        .overlay(
            shape.strokeBorder(toast.border.swiftUIColor, lineWidth: hairline)
        )
        .shadow(
            color: toast.shadow.color.swiftUIColor,
            radius: toast.shadow.radius,
            x: toast.shadow.x,
            y: toast.shadow.y
        )
    }
}
