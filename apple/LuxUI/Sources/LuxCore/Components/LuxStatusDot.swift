// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 7: LuxStatusDot (6-7pt restrained status indicator).

import LuxTokens
import SwiftUI

public struct LuxStatusDot: View {
    @Environment(\.luxTheme) private var theme

    private let tone: LuxSemanticTone
    private let size: CGFloat

    public init(tone: LuxSemanticTone = .success, size: CGFloat = CGFloat(LuxMetrics.statusDotSize)) {
        self.tone = tone
        self.size = min(CGFloat(LuxMetrics.statusDotMaxSize), max(4.0, size))
    }

    public var body: some View {
        let p = theme.palette
        let color: LuxRgba = switch tone {
        case .neutral: p.textMuted
        case .success: p.statusSuccess
        case .info: p.statusInfo
        case .warning: p.statusWarning
        case .danger: p.statusDanger
        }
        Circle()
            .fill(color.swiftUIColor)
            .frame(width: size, height: size)
    }
}
