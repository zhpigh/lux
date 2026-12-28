// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

/// Standard Lux segmented control (`28pt` fixed height, `0.5pt` Retina outer border `0.08/0.07`,
/// `0pt` inner thumb border, 120Hz spring active-thumb glide).
public struct LuxSegmentedControl<Option: Hashable & Identifiable>: View {
    public struct Item: Identifiable {
        public let option: Option
        public let title: String?
        public let systemImage: String?

        public var id: Option.ID { option.id }

        public init(option: Option, title: String? = nil, systemImage: String? = nil) {
            self.option = option
            self.title = title
            self.systemImage = systemImage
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
        let seg = theme.components.segmented
        let outerStroke = LuxHairline.retinaHairline(
            forScale: displayScale,
            contrast: theme.palette.contrastMode
        )
        let outerShape = RoundedRectangle(cornerRadius: seg.outerCornerRadius, style: .continuous)
        let thumbShape = RoundedRectangle(cornerRadius: seg.thumbCornerRadius, style: .continuous)

        HStack(spacing: seg.gap) {
            ForEach(items) { item in
                let isSelected = (item.option == selection)
                Button {
                    withAnimation(theme.motion.snappySpring) {
                        selection = item.option
                    }
                } label: {
                    HStack(spacing: theme.spacing.xs) {
                        if let icon = item.systemImage {
                            LuxIcon(
                                icon,
                                role: .small,
                                color: isSelected ? seg.activeText : seg.inactiveText
                            )
                        }
                        if let title = item.title {
                            Text(title)
                                .font(seg.font.font)
                                .lineLimit(1)
                                .foregroundStyle(
                                    isSelected
                                        ? seg.activeText.swiftUIColor
                                        : seg.inactiveText.swiftUIColor
                                )
                        }
                    }
                    .padding(.horizontal, fullWidth ? theme.spacing.xxs : seg.horizontalPadding)
                    .frame(maxWidth: fullWidth ? .infinity : nil, maxHeight: .infinity)
                    .background {
                        if isSelected {
                            thumbShape
                                .fill(seg.thumbBackground.swiftUIColor)
                                .overlay(alignment: .top) {
                                    if seg.thumbCatchlight.color.alpha > 0 {
                                        Rectangle()
                                            .fill(seg.thumbCatchlight.color.swiftUIColor)
                                            .frame(height: seg.thumbCatchlight.thickness)
                                            .padding(.horizontal, seg.thumbCornerRadius)
                                    }
                                }
                                .shadow(
                                    color: seg.thumbShadow.color.swiftUIColor,
                                    radius: seg.thumbShadow.radius,
                                    x: seg.thumbShadow.x,
                                    y: seg.thumbShadow.y
                                )
                                .matchedGeometryEffect(id: "luxSegThumb", in: thumbNamespace)
                        }
                    }
                    .contentShape(thumbShape)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(seg.padding)
        .frame(height: seg.height)
        .background(outerShape.fill(seg.trackBackground.swiftUIColor))
        .overlay(
            outerShape.strokeBorder(seg.outerBorder.swiftUIColor, lineWidth: outerStroke)
        )
    }
}
