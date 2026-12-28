// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

/// Menu action descriptor for `LuxPopMenu`.
public struct LuxPopMenuItem: Identifiable {
    public let id: String
    public let title: String
    public let systemImage: String?
    public let isDestructive: Bool
    public let isSelected: Bool
    public let action: () -> Void

    public init(
        id: String = UUID().uuidString,
        title: String,
        systemImage: String? = nil,
        isDestructive: Bool = false,
        isSelected: Bool = false,
        action: @escaping () -> Void
    ) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
        self.isDestructive = isDestructive
        self.isSelected = isSelected
        self.action = action
    }
}

/// Top directional caret triangle shape for `LuxPopMenu`.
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

/// 100% opaque solid pop menu (`#222224` Dark / `#FFFFFF` Light, `opacity == 1.0`, zero blur bleed)
/// featuring a crisp top caret (`顶尖角`) and hairline border.
public struct LuxPopMenu: View {
    public enum CaretAlignment: Sendable {
        case leading
        case center
        case trailing
    }

    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let items: [LuxPopMenuItem]
    private let caretAlignment: CaretAlignment
    private let onDismiss: () -> Void

    @State private var hoveredID: String?

    public init(
        items: [LuxPopMenuItem],
        caretAlignment: CaretAlignment = .center,
        onDismiss: @escaping () -> Void = {}
    ) {
        self.items = items
        self.caretAlignment = caretAlignment
        self.onDismiss = onDismiss
    }

    public var body: some View {
        let menu = theme.components.popMenu
        let hairline = LuxHairline.strokeWidth(forScale: displayScale, contrast: theme.palette.contrastMode)
        let cardShape = RoundedRectangle(cornerRadius: menu.cornerRadius, style: .continuous)

        VStack(alignment: horizontalAlignment, spacing: 0) {
            LuxTopCaretShape()
                .fill(menu.background.swiftUIColor)
                .frame(width: menu.caretWidth, height: menu.caretHeight)
                .overlay(
                    LuxTopCaretShape()
                        .stroke(menu.border.swiftUIColor, lineWidth: hairline)
                )
                .padding(.horizontal, menu.cornerRadius + theme.spacing.xs)
                .offset(y: hairline)
                .zIndex(1)

            VStack(alignment: .leading, spacing: theme.spacing.xxs) {
                ForEach(items) { item in
                    menuRow(item: item, menu: menu)
                }
            }
            .padding(menu.contentPadding)
            .frame(minWidth: menu.minWidth, alignment: .leading)
            .background(
                cardShape
                    .fill(menu.background.swiftUIColor)
                    .opacity(menu.material.requiredOpacity)
            )
            .overlay(
                cardShape.strokeBorder(menu.border.swiftUIColor, lineWidth: hairline)
            )
        }
        .shadow(
            color: menu.shadow.color.swiftUIColor,
            radius: menu.shadow.radius,
            x: menu.shadow.x,
            y: menu.shadow.y
        )
    }

    private var horizontalAlignment: HorizontalAlignment {
        switch caretAlignment {
        case .leading: return .leading
        case .center: return .center
        case .trailing: return .trailing
        }
    }

    private func menuRow(item: LuxPopMenuItem, menu: LuxComponentTokens.PopMenu) -> some View {
        let isHovered = (hoveredID == item.id)
        let textColor = item.isDestructive ? theme.palette.statusDanger : theme.palette.textPrimary
        let rowShape = RoundedRectangle(cornerRadius: menu.itemCornerRadius, style: .continuous)

        return Button {
            item.action()
            onDismiss()
        } label: {
            HStack(spacing: theme.spacing.sm) {
                if let icon = item.systemImage {
                    LuxIcon(icon, role: .inline, color: item.isDestructive ? theme.palette.statusDanger : theme.palette.textSecondary)
                }
                Text(item.title)
                    .font(theme.typography.nav.font)
                    .foregroundStyle(textColor.swiftUIColor)
                    .lineLimit(1)
                Spacer(minLength: theme.spacing.sm)
                if item.isSelected {
                    LuxIcon("checkmark", role: .small, color: theme.palette.textPrimary)
                }
            }
            .padding(.horizontal, menu.itemHorizontalPadding)
            .frame(height: menu.itemHeight)
            .background(rowShape.fill(isHovered ? menu.itemHover.swiftUIColor : .clear))
            .contentShape(rowShape)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            hoveredID = hovering ? item.id : (hoveredID == item.id ? nil : hoveredID)
        }
    }
}
