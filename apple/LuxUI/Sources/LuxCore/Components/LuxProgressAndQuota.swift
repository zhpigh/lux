// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 13: LuxProgressBar (2pt hairline track, RTL-aware) & LuxQuotaRing (bottleneck ring).

import LuxTokens
import SwiftUI

public struct LuxProgressBar: View {
    @Environment(\.luxTheme) private var theme

    private let progress: Double
    private let tone: LuxSemanticTone
    private let height: CGFloat

    public init(
        progress: Double,
        tone: LuxSemanticTone = .neutral,
        height: CGFloat = CGFloat(LuxMetrics.progressBarHeight)
    ) {
        self.progress = max(0.0, min(1.0, progress))
        self.tone = tone
        self.height = height
    }

    public var body: some View {
        let p = theme.palette
        let fill: LuxRgba = switch tone {
        case .neutral: p.textPrimary
        case .success: p.statusSuccess
        case .info: p.statusInfo
        case .warning: p.statusWarning
        case .danger: p.statusDanger
        }

        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule(style: .continuous)
                    .fill(p.bgTrack.swiftUIColor)
                Capsule(style: .continuous)
                    .fill(fill.swiftUIColor)
                    .frame(width: geo.size.width * progress)
            }
        }
        .frame(height: height)
    }
}

public struct LuxQuotaRing: View {
    @Environment(\.luxTheme) private var theme

    private let remainingPercent: Int
    private let isRateLimited: Bool
    private let diameter: CGFloat
    private let lineWidth: CGFloat

    public init(
        remainingPercent: Int,
        isRateLimited: Bool = false,
        diameter: CGFloat = 28,
        lineWidth: CGFloat = 2.5
    ) {
        self.remainingPercent = max(0, min(100, remainingPercent))
        self.isRateLimited = isRateLimited
        self.diameter = diameter
        self.lineWidth = lineWidth
    }

    public var resolvedTone: LuxSemanticTone {
        if isRateLimited || remainingPercent <= 10 { return .danger }
        if remainingPercent <= 25 { return .warning }
        return .neutral
    }

    public var body: some View {
        let p = theme.palette
        let activeColor: LuxRgba = switch resolvedTone {
        case .danger: p.statusDanger
        case .warning: p.statusWarning
        default: p.textPrimary
        }

        ZStack {
            Circle()
                .stroke(p.border.swiftUIColor, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(remainingPercent) / 100.0)
                .stroke(activeColor.swiftUIColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(remainingPercent)")
                .font(.system(size: diameter * 0.34, weight: .semibold))
                .foregroundStyle(activeColor.swiftUIColor)
                .luxTabularDigits()
        }
        .frame(width: diameter, height: diameter)
    }
}
