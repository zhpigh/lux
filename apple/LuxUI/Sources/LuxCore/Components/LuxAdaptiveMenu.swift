// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 8: LuxPopMenu (100% opaque top-caret desktop menu) & LuxAdaptiveMenu
// (macOS: opaque top-caret LuxPopMenu; iPadOS: anchored UIKit/SwiftUI popover; iOS Phone: LuxBottomSheet).

import LuxTokens
import SwiftUI

public struct LuxMenuAction: Identifiable {
    public let id: String
    public let title: String
    public let iconKey: String?
    public let isDestructive: Bool
    public let isSelected: Bool
    public let action: () -> Void

    public init(
        id: String = UUID().uuidString,
        title: String,
        iconKey: String? = nil,
        isDestructive: Bool = false,
        isSelected: Bool = false,
        action: @escaping () -> Void
    ) {
        self.id = id
        self.title = title
        self.iconKey = iconKey
        self.isDestructive = isDestructive
        self.isSelected = isSelected
        self.action = action
    }
}

public typealias LuxPopMenuItem = LuxMenuAction

private struct LuxTopCaretShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

public struct LuxPopMenu: View {
    public enum CaretAlignment: Sendable {
        case leading
        case center
        case trailing
    }

    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let items: [LuxMenuAction]
    private let caretAlignment: CaretAlignment
    private let onDismiss: () -> Void

    @State private var hoveredID: String?

    public init(
        items: [LuxMenuAction],
        caretAlignment: CaretAlignment = .center,
        onDismiss: @escaping () -> Void = {}
    ) {
        self.items = items
        self.caretAlignment = caretAlignment
        self.onDismiss = onDismiss
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let cardShape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusSm + 2), style: .continuous)

        VStack(alignment: alignment, spacing: 0) {
            LuxTopCaretShape()
                .fill(p.bgElevated.swiftUIColor)
                .frame(width: 12, height: 6)
                .overlay(LuxTopCaretShape().stroke(p.borderStrong.swiftUIColor, lineWidth: hairline))
                .padding(.horizontal, CGFloat(LuxMetrics.space4))
                .offset(y: hairline)
                .zIndex(1)

            VStack(alignment: .leading, spacing: 2) {
                ForEach(items) { item in
                    menuRow(item: item, palette: p)
                }
            }
            .padding(CGFloat(LuxMetrics.space1 + 2))
            .frame(minWidth: 180, maxWidth: CGFloat(LuxFormFactors.Tablet.popoverMaxWidth), alignment: .leading)
            .background(cardShape.fill(p.bgElevated.swiftUIColor).opacity(LuxMaterials.minOpaqueOpacity))
            .overlay(cardShape.strokeBorder(p.borderStrong.swiftUIColor, lineWidth: hairline))
        }
        .shadow(
            color: p.shadowAmbient.swiftUIColor,
            radius: CGFloat(LuxShadows.md.blur * 0.5),
            x: 0,
            y: CGFloat(LuxShadows.md.offsetY * 0.5)
        )
    }

    private var alignment: HorizontalAlignment {
        switch caretAlignment {
        case .leading: return .leading
        case .center: return .center
        case .trailing: return .trailing
        }
    }

    private func menuRow(item: LuxMenuAction, palette p: LuxPalette) -> some View {
        let isHovered = (hoveredID == item.id)
        let fg = item.isDestructive ? p.statusDanger : p.textPrimary
        let iconColor = item.isDestructive ? p.statusDanger : p.textSecondary
        let rowShape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusXs), style: .continuous)

        return Button {
            item.action()
            onDismiss()
        } label: {
            HStack(spacing: CGFloat(LuxMetrics.space2)) {
                if let iconKey = item.iconKey {
                    LuxIcon(iconKey, role: .inline, color: iconColor)
                }
                Text(item.title)
                    .font(LuxTypography.navItem.font())
                    .foregroundStyle(fg.swiftUIColor)
                    .lineLimit(1)
                Spacer(minLength: CGFloat(LuxMetrics.space2))
                if item.isSelected {
                    LuxIcon("check", role: .small, color: p.textPrimary)
                }
            }
            .padding(.horizontal, CGFloat(LuxMetrics.space2 + 2))
            .frame(height: CGFloat(LuxMetrics.buttonMdHeight))
            .background(rowShape.fill(isHovered ? p.navHover.swiftUIColor : .clear))
            .contentShape(rowShape)
        }
        .buttonStyle(.plain)
        .onHover { hovered in
            hoveredID = hovered ? item.id : (hoveredID == item.id ? nil : hoveredID)
        }
    }
}

public enum LuxAdaptiveMenuPresentation: Equatable, Sendable {
    case desktopPopMenu
    case tabletAnchoredPopover
    case phoneBottomSheet

    public static func resolve(for formFactor: LuxFormFactor) -> LuxAdaptiveMenuPresentation {
        switch formFactor {
        case .phone: return .phoneBottomSheet
        case .tablet: return .tabletAnchoredPopover
        default: return .desktopPopMenu
        }
    }
}

public struct LuxAdaptiveMenu<Trigger: View>: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxDevice) private var device

    @Binding private var isPresented: Bool
    private let title: String?
    private let items: [LuxMenuAction]
    private let caretAlignment: LuxPopMenu.CaretAlignment
    private let trigger: Trigger

    public init(
        isPresented: Binding<Bool>,
        title: String? = nil,
        items: [LuxMenuAction],
        caretAlignment: LuxPopMenu.CaretAlignment = .trailing,
        @ViewBuilder trigger: () -> Trigger
    ) {
        self._isPresented = isPresented
        self.title = title
        self.items = items
        self.caretAlignment = caretAlignment
        self.trigger = trigger()
    }

    public var body: some View {
        let mode = LuxAdaptiveMenuPresentation.resolve(for: device.formFactor)
        switch mode {
        case .desktopPopMenu:
            trigger
                .overlay(alignment: .bottomTrailing) {
                    if isPresented {
                        LuxPopMenu(items: items, caretAlignment: caretAlignment) {
                            isPresented = false
                        }
                        .offset(y: CGFloat(LuxMetrics.buttonMdHeight + 8))
                        .zIndex(Double(LuxZIndex.popover))
                    }
                }
        case .tabletAnchoredPopover:
            trigger
                .popover(isPresented: $isPresented, arrowEdge: .top) {
                    VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space1)) {
                        ForEach(items) { item in
                            Button {
                                item.action()
                                isPresented = false
                            } label: {
                                HStack(spacing: CGFloat(LuxMetrics.space2)) {
                                    if let iconKey = item.iconKey {
                                        LuxIcon(iconKey, role: .inline, color: item.isDestructive ? theme.palette.statusDanger : theme.palette.textSecondary)
                                    }
                                    Text(item.title)
                                        .font(LuxTypography.body.font())
                                        .foregroundStyle((item.isDestructive ? theme.palette.statusDanger : theme.palette.textPrimary).swiftUIColor)
                                    Spacer()
                                    if item.isSelected {
                                        LuxIcon("check", role: .small, color: theme.palette.textPrimary)
                                    }
                                }
                                .padding(.horizontal, CGFloat(LuxMetrics.space3))
                                .frame(minHeight: CGFloat(LuxFormFactors.Tablet.touchMinTarget))
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(CGFloat(LuxMetrics.space2))
                    .frame(minWidth: 220, maxWidth: CGFloat(LuxFormFactors.Tablet.popoverMaxWidth))
                    .background(theme.palette.bgElevated.swiftUIColor)
                    .luxCompactPopoverAdaptation()
                }
        case .phoneBottomSheet:
            trigger
                .overlay {
                    LuxBottomSheet(isPresented: $isPresented, title: title) {
                        VStack(spacing: 0) {
                            ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                                Button {
                                    item.action()
                                    isPresented = false
                                } label: {
                                    HStack(spacing: CGFloat(LuxMetrics.space3)) {
                                        if let iconKey = item.iconKey {
                                            LuxIcon(iconKey, role: .inline, color: item.isDestructive ? theme.palette.statusDanger : theme.palette.textSecondary)
                                        }
                                        Text(item.title)
                                            .font(LuxTypography.body.font())
                                            .foregroundStyle((item.isDestructive ? theme.palette.statusDanger : theme.palette.textPrimary).swiftUIColor)
                                        Spacer()
                                        if item.isSelected {
                                            LuxIcon("check", role: .small, color: theme.palette.textPrimary)
                                        }
                                    }
                                    .padding(.horizontal, CGFloat(LuxMetrics.space4))
                                    .frame(minHeight: CGFloat(LuxFormFactors.Phone.insetGroupedRowMinHeight))
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                if idx < items.count - 1 {
                                    LuxHairlineDivider().padding(.leading, CGFloat(LuxMetrics.space4))
                                }
                            }
                        }
                    }
                }
        }
    }
}

private extension View {
    @ViewBuilder
    func luxCompactPopoverAdaptation() -> some View {
        #if os(iOS)
        if #available(iOS 16.4, *) {
            presentationCompactAdaptation(.popover)
        } else {
            self
        }
        #else
        self
        #endif
    }
}
