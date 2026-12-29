// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 17: LuxAvatar (monochrome initials / icon avatar with optional channel badge & status dot).

import LuxTokens
import SwiftUI

public struct LuxAvatar: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let initials: String
    private let size: CGFloat
    private let channelIconKey: String?
    private let statusTone: LuxSemanticTone?

    public init(
        initials: String,
        size: CGFloat = 36,
        channelIconKey: String? = nil,
        statusTone: LuxSemanticTone? = nil
    ) {
        self.initials = String(initials.prefix(2)).uppercased()
        self.size = size
        self.channelIconKey = channelIconKey
        self.statusTone = statusTone
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let badgeSize = max(14, size * 0.42)

        ZStack {
            Circle()
                .fill(p.bgCardSecondary.swiftUIColor)
                .overlay(Circle().strokeBorder(p.borderStrong.swiftUIColor, lineWidth: hairline))
                .frame(width: size, height: size)

            Text(initials)
                .font(.system(size: size * 0.36, weight: .semibold))
                .foregroundStyle(p.textPrimary.swiftUIColor)
        }
        .overlay(alignment: .bottomTrailing) {
            if let channelIconKey {
                ZStack {
                    Circle()
                        .fill(p.bgCard.swiftUIColor)
                        .overlay(Circle().strokeBorder(p.border.swiftUIColor, lineWidth: hairline))
                    LuxIcon(channelIconKey, role: .custom(badgeSize * 0.65), color: p.textPrimary)
                }
                .frame(width: badgeSize, height: badgeSize)
                .offset(x: 2, y: 2)
            } else if let statusTone {
                ZStack {
                    Circle()
                        .fill(p.bgCanvas.swiftUIColor)
                        .frame(width: 10, height: 10)
                    LuxStatusDot(tone: statusTone, size: 6)
                }
                .offset(x: 1, y: 1)
            }
        }
    }
}
