// SPDX-License-Identifier: MIT OR Apache-2.0
// Settings split shell (184pt default, 156-260pt draggable, left-aligned localized < Back,
// no duplicate .sb-foot, RTL mirrored).

import LuxTokens
import SwiftUI

public struct LuxSettingsSplitView<DetailContent: View>: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.luxDevice) private var device

    private let items: [LuxNavItem]
    @Binding private var selectedItemID: String
    @Binding private var settingsWidth: CGFloat
    private let onBack: () -> Void
    private let detailContent: DetailContent

    @State private var dragStartWidth: CGFloat?
    @State private var hoveredID: String?

    public init(
        items: [LuxNavItem],
        selectedItemID: Binding<String>,
        settingsWidth: Binding<CGFloat>,
        onBack: @escaping () -> Void,
        @ViewBuilder detailContent: () -> DetailContent
    ) {
        self.items = items
        self._selectedItemID = selectedItemID
        self._settingsWidth = settingsWidth
        self.onBack = onBack
        self.detailContent = detailContent()
    }

    public var body: some View {
        let p = theme.palette
        let topInset: CGFloat = (device.formFactor == .desktop)
            ? LuxHairline.macTrafficLightTopInset + CGFloat(LuxMetrics.space2)
            : CGFloat(LuxMetrics.space4)

        HStack(spacing: 0) {
            ZStack {
                LuxSidebarVisualEffectView(enableWindowDrag: device.formFactor == .desktop)
                    .ignoresSafeArea(.container, edges: .top)

                VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space2)) {
                    Button(action: onBack) {
                        HStack(spacing: CGFloat(LuxMetrics.space2)) {
                            LuxIcon("back", role: .back, color: p.textSecondary)
                            Text(locale.string("back"))
                                .font(LuxTypography.navItem.font())
                                .foregroundStyle(p.textSecondary.swiftUIColor)
                        }
                        .padding(.horizontal, CGFloat(LuxMetrics.navItemPaddingX))
                        .frame(height: CGFloat(LuxMetrics.navItemHeight), alignment: .leading)
                    }
                    .buttonStyle(.plain)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space1)) {
                            ForEach(items) { item in
                                settingsNavRow(item: item, palette: p)
                            }
                        }
                    }

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, CGFloat(LuxMetrics.space2))
                .padding(.top, topInset)
                .padding(.bottom, CGFloat(LuxMetrics.space3))
            }
            .frame(width: settingsWidth)

            ZStack(alignment: .leading) {
                p.bgCanvas.swiftUIColor
                    .opacity(LuxMaterials.minOpaqueOpacity)
                    .ignoresSafeArea()

                detailContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .overlay(alignment: .leading) {
                LuxSidebarResizer(
                    onDragChanged: { translationX, isRTL in
                        if dragStartWidth == nil {
                            dragStartWidth = settingsWidth
                        }
                        settingsWidth = LuxSidebarResizeLogic.computeSettingsDrag(
                            startWidth: dragStartWidth ?? CGFloat(LuxMetrics.settingsSidebarDefaultWidth),
                            translationX: translationX,
                            isRTL: isRTL
                        )
                    },
                    onDragEnded: { dragStartWidth = nil },
                    onDoubleClickReset: {
                        withAnimation(theme.snappySpring) {
                            settingsWidth = CGFloat(LuxMetrics.settingsSidebarDefaultWidth)
                        }
                    }
                )
                .offset(x: CGFloat(LuxMetrics.resizerVisualOffset))
            }
        }
        .luxFullBleedWindowChrome(isRTL: locale.isRTL)
    }

    private func settingsNavRow(item: LuxNavItem, palette p: LuxPalette) -> some View {
        let isSelected = (selectedItemID == item.id)
        let isHovered = (hoveredID == item.id)
        let bg = isSelected ? p.navActive : (isHovered ? p.navHover : p.transparent)
        let fg = (isSelected || isHovered) ? p.textPrimary : p.textSecondary
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.navItemRadius), style: .continuous)

        return Button {
            selectedItemID = item.id
        } label: {
            HStack(spacing: CGFloat(LuxMetrics.space2 + 2)) {
                LuxIcon(item.iconKey, role: .settings, color: fg)
                Text(item.title)
                    .font(LuxTypography.navItem.font())
                    .foregroundStyle(fg.swiftUIColor)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, CGFloat(LuxMetrics.navItemPaddingX))
            .frame(height: CGFloat(LuxMetrics.navItemHeight))
            .background(shape.fill(bg.swiftUIColor))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hoveredID = $0 ? item.id : (hoveredID == item.id ? nil : hoveredID) }
    }
}
