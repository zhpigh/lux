// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 16: LuxFilterBar (horizontal scrollable pill filter chips + optional search).

import LuxTokens
import SwiftUI

public struct LuxFilterChip: Identifiable, Hashable, Sendable {
    public let id: String
    public let label: String
    public let iconKey: String?
    public let count: Int?

    public init(id: String, label: String, iconKey: String? = nil, count: Int? = nil) {
        self.id = id
        self.label = label
        self.iconKey = iconKey
        self.count = count
    }
}

public struct LuxFilterBar: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let chips: [LuxFilterChip]
    @Binding private var selectedID: String

    public init(chips: [LuxFilterChip], selectedID: Binding<String>) {
        self.chips = chips
        self._selectedID = selectedID
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)

        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: CGFloat(LuxMetrics.space2)) {
                ForEach(chips) { chip in
                    let isSelected = (chip.id == selectedID)
                    let bg = isSelected ? p.pillActiveBg : p.bgCardSecondary
                    let fg = isSelected ? p.pillActiveText : p.textSecondary

                    Button {
                        withAnimation(theme.fastAnimation) {
                            selectedID = chip.id
                        }
                    } label: {
                        HStack(spacing: CGFloat(LuxMetrics.space1)) {
                            if let iconKey = chip.iconKey {
                                LuxIcon(iconKey, role: .small, color: fg)
                            }
                            Text(chip.label)
                                .font(LuxTypography.caption.font())
                                .foregroundStyle(fg.swiftUIColor)
                                .lineLimit(1)
                            if let count = chip.count {
                                Text("\(count)")
                                    .font(LuxTypography.micro.font())
                                    .foregroundStyle(fg.withAlpha(0.75).swiftUIColor)
                                    .luxTabularDigits()
                            }
                        }
                        .padding(.horizontal, CGFloat(LuxMetrics.space3))
                        .frame(height: CGFloat(LuxMetrics.buttonSmHeight))
                        .background(Capsule(style: .continuous).fill(bg.swiftUIColor))
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(isSelected ? .clear : p.border.swiftUIColor, lineWidth: hairline)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
