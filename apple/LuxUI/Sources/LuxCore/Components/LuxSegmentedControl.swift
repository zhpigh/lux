// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 5: LuxSegmentedControl — locked 28pt height, 0.5pt outer border,
// 0pt inner thumb border, 120Hz spring active-thumb glide, SVG icon support.

import LuxTokens
import SwiftUI

public struct LuxSegmentedControl<Option: Hashable & Identifiable>: View {
    public struct Item: Identifiable {
        public let option: Option
        public let title: String?
        public let iconKey: String?

        public var id: Option.ID { option.id }

        public init(option: Option, title: String? = nil, iconKey: String? = nil) {
            self.option = option
            self.title = title
            self.iconKey = iconKey
        }
    }

    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale
    @Namespace private var thumbNamespace

    @Binding private var selection: Option
    private let items: [Item]
    private let fullWidth: Bool

    public init(
        selection: Binding<Option>,
        items: [Item],
        fullWidth: Bool = false
    ) {
        self._selection = selection
        self.items = items
        self.fullWidth = fullWidth
    }

    public var body: some View {
        let p = theme.palette
        let outerStroke = LuxHairline.strokeWidth(
            displayScale: displayScale,
            contrast: theme.contrastMode,
            surfaceProfile: theme.surfaceProfile
        )
        let outerShape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.segmentRadius), style: .continuous)
        let thumbShape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.segmentThumbRadius), style: .continuous)

        HStack(spacing: CGFloat(LuxMetrics.segmentGap)) {
            ForEach(items) { item in
                let isSelected = (item.option == selection)
                Button {
                    withAnimation(theme.snappySpring) {
                        selection = item.option
                    }
                } label: {
                    HStack(spacing: CGFloat(LuxMetrics.space1)) {
                        if let iconKey = item.iconKey {
                            LuxIcon(
                                iconKey,
                                role: .small,
                                color: isSelected ? p.textPrimary : p.textSecondary
                            )
                        }
                        if let title = item.title {
                            Text(title)
                                .font(LuxTypography.caption.font())
                                .lineLimit(1)
                                .foregroundStyle(
                                    (isSelected ? p.textPrimary : p.textSecondary).swiftUIColor
                                )
                        }
                    }
                    .padding(.horizontal, fullWidth ? CGFloat(LuxMetrics.space1) : CGFloat(LuxMetrics.segmentThumbPaddingX))
                    .frame(maxWidth: fullWidth ? .infinity : nil, maxHeight: .infinity)
                    .background {
                        if isSelected {
                            thumbShape
                                .fill(p.segThumb.swiftUIColor)
                                .overlay(alignment: .top) {
                                    if p.segThumbCatchlight.a > 0 {
                                        Rectangle()
                                            .fill(p.segThumbCatchlight.swiftUIColor)
                                            .frame(height: CGFloat(LuxShadows.xs.darkInsetCatchlightPx))
                                            .padding(.horizontal, CGFloat(LuxMetrics.segmentThumbRadius))
                                    }
                                }
                                .shadow(
                                    color: p.shadowAmbient.swiftUIColor,
                                    radius: CGFloat(LuxShadows.xs.blur),
                                    x: 0,
                                    y: CGFloat(LuxShadows.xs.offsetY)
                                )
                                .matchedGeometryEffect(id: "luxSegThumb", in: thumbNamespace)
                        }
                    }
                    .contentShape(thumbShape)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(CGFloat(LuxMetrics.segmentPadding))
        .frame(height: CGFloat(LuxMetrics.segmentHeight))
        .background(outerShape.fill(p.bgTrack.swiftUIColor))
        .overlay(outerShape.strokeBorder(p.segBorder.swiftUIColor, lineWidth: outerStroke))
    }
}
