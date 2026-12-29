// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 12: LuxBadge & LuxKeycap (clamped pill radius, semantic tones, tabular numerals).

import LuxTokens
import SwiftUI

public struct LuxBadge: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let text: String
    private let tone: LuxSemanticTone
    private let iconKey: String?

    public init(_ text: String, tone: LuxSemanticTone = .neutral, iconKey: String? = nil) {
        self.text = text
        self.tone = tone
        self.iconKey = iconKey
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let pair = colors(palette: p)

        HStack(spacing: CGFloat(LuxMetrics.space1)) {
            if let iconKey {
                LuxIcon(iconKey, role: .custom(12), color: pair.fg)
            }
            Text(text)
                .font(LuxTypography.micro.font())
                .foregroundStyle(pair.fg.swiftUIColor)
                .luxTabularDigits()
                .lineLimit(1)
        }
        .padding(.horizontal, CGFloat(LuxMetrics.space2))
        .padding(.vertical, 3)
        .background(Capsule(style: .continuous).fill(pair.bg.swiftUIColor))
        .overlay(Capsule(style: .continuous).strokeBorder(pair.border.swiftUIColor, lineWidth: hairline))
    }

    private func colors(palette p: LuxPalette) -> (bg: LuxRgba, fg: LuxRgba, border: LuxRgba) {
        switch tone {
        case .neutral: return (p.bgCardSecondary, p.textSecondary, p.border)
        case .success: return (p.statusSuccessSoft, p.statusSuccess, p.statusSuccess.withAlpha(0.25))
        case .info: return (p.statusInfoSoft, p.statusInfo, p.statusInfo.withAlpha(0.25))
        case .warning: return (p.statusWarningSoft, p.statusWarning, p.statusWarning.withAlpha(0.25))
        case .danger: return (p.statusDangerSoft, p.statusDanger, p.statusDanger.withAlpha(0.25))
        }
    }
}

public struct LuxKeycap: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let label: String

    public init(_ label: String) {
        self.label = label
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusXs - 1), style: .continuous)

        Text(label)
            .font(.system(size: CGFloat(LuxTypography.micro.size), weight: .medium, design: .monospaced))
            .foregroundStyle(p.textSecondary.swiftUIColor)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(shape.fill(p.bgCardSecondary.swiftUIColor))
            .overlay(shape.strokeBorder(p.borderStrong.swiftUIColor, lineWidth: hairline))
    }
}
