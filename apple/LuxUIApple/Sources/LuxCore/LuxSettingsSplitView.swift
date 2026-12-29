// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

/// Settings page split shell with draggable `.settings-sb` (`184pt` default, `156-260pt`,
/// identical `LuxSidebarResizer`, double-click reset, RTL mirrored, and NO duplicate `.sb-foot`).
public struct LuxSettingsSplitView<DetailContent: View>: View {
    @Environment(\.luxTheme) private var theme

    private let items: [LuxSidebarNavItem]
    @Binding private var selectedItemID: String
    @Binding private var settingsWidth: CGFloat
    private let onBack: () -> Void
    private let detailContent: DetailContent

    @State private var dragStartWidth: CGFloat?
    @State private var hoveredID: String?

    public init(
        items: [LuxSidebarNavItem],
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
        let sb = theme.components.sidebar

        HStack(spacing: 0) {
            ZStack {
                LuxSidebarVisualEffectView(enableWindowDrag: true)
                    .ignoresSafeArea(.container, edges: .top)

                VStack(alignment: .leading, spacing: theme.spacing.sm) {
                    Button(action: onBack) {
                        HStack(spacing: sb.navItemGap) {
                            LuxIcon("chevron.backward", role: .inline, color: sb.navTextInactive)
                            Text("返回")
                                .font(theme.typography.nav.font)
                                .foregroundStyle(sb.navTextInactive.swiftUIColor)
                        }
                        .padding(.horizontal, sb.navItemHorizontalPadding)
                        .frame(height: sb.navItemHeight, alignment: .leading)
                    }
                    .buttonStyle(.plain)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: sb.footerSpacing) {
                            ForEach(items) { item in
                                settingsNavRow(item: item, sb: sb)
                            }
                        }
                    }

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, sb.contentHorizontalPadding)
                .padding(.top, LuxPalette.macTrafficLightTopInset + sb.headerTopPadding)
                .padding(.bottom, theme.spacing.md)
            }
            .frame(width: settingsWidth)

            ZStack(alignment: .leading) {
                sb.canvasBackground.swiftUIColor
                    .opacity(sb.canvasMaterial.requiredOpacity)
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
                            startWidth: dragStartWidth ?? sb.settingsDefaultWidth,
                            translationX: translationX,
                            isRTL: isRTL,
                            tokens: sb
                        )
                    },
                    onDragEnded: {
                        dragStartWidth = nil
                    },
                    onDoubleClickReset: {
                        withAnimation(theme.motion.snappySpring) {
                            settingsWidth = sb.settingsDefaultWidth
                        }
                    }
                )
                .offset(x: -sb.resizerHitWidth * 0.5)
            }
        }
        .luxFullBleedWindowChrome()
    }

    private func settingsNavRow(item: LuxSidebarNavItem, sb: LuxComponentTokens.Sidebar) -> some View {
        let isSelected = (selectedItemID == item.id)
        let isHovered = (hoveredID == item.id)
        let bg: Color = isSelected
            ? sb.navActive.swiftUIColor
            : (isHovered ? sb.navHover.swiftUIColor : .clear)
        let fg = (isSelected || isHovered) ? sb.navTextActive : sb.navTextInactive
        let shape = RoundedRectangle(cornerRadius: sb.navItemCornerRadius, style: .continuous)

        return Button {
            selectedItemID = item.id
        } label: {
            HStack(spacing: sb.navItemGap) {
                LuxIcon(item.systemImage, role: .sidebar, color: fg)
                Text(item.title)
                    .font(theme.typography.nav.font)
                    .foregroundStyle(fg.swiftUIColor)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, sb.navItemHorizontalPadding)
            .frame(height: sb.navItemHeight)
            .background(shape.fill(bg))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            hoveredID = hovering ? item.id : (hoveredID == item.id ? nil : hoveredID)
        }
    }
}
