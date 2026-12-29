// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 11: LuxToast (100% opaque overlay, 5s undo / 15s rollback durations).

import LuxTokens
import SwiftUI

public enum LuxToastDuration: Sendable {
    case brief
    case undo5s
    case rollback15s

    public var seconds: Double {
        switch self {
        case .brief: return 2.5
        case .undo5s: return 5.0
        case .rollback15s: return 15.0
        }
    }
}

public struct LuxToastItem: Identifiable, Equatable, Sendable {
    public let id: String
    public let message: String
    public let tone: LuxSemanticTone
    public let actionTitle: String?
    public let duration: LuxToastDuration

    public init(
        id: String = UUID().uuidString,
        message: String,
        tone: LuxSemanticTone = .neutral,
        actionTitle: String? = nil,
        duration: LuxToastDuration = .undo5s
    ) {
        self.id = id
        self.message = message
        self.tone = tone
        self.actionTitle = actionTitle
        self.duration = duration
    }
}

public struct LuxToastView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale

    private let item: LuxToastItem
    private let onAction: (() -> Void)?
    private let onDismiss: () -> Void

    public init(
        item: LuxToastItem,
        onAction: (() -> Void)? = nil,
        onDismiss: @escaping () -> Void = {}
    ) {
        self.item = item
        self.onAction = onAction
        self.onDismiss = onDismiss
    }

    public var body: some View {
        let p = theme.palette

        HStack(spacing: CGFloat(LuxMetrics.space3)) {
            LuxStatusDot(tone: item.tone)
            Text(item.message)
                .font(LuxTypography.caption.font())
                .foregroundStyle(p.textPrimary.swiftUIColor)
                .lineLimit(2)

            if let actionTitle = item.actionTitle, let onAction {
                LuxButton(actionTitle, variant: .secondary, size: .xs) {
                    onAction()
                    onDismiss()
                }
            }

            LuxIconButton(
                iconKey: "close",
                role: .small,
                size: CGFloat(LuxMetrics.buttonXsHeight),
                accessibilityLabel: locale.string("close"),
                action: onDismiss
            )
        }
        .padding(.horizontal, CGFloat(LuxMetrics.space3))
        .padding(.vertical, CGFloat(LuxMetrics.space2))
        .luxOpaqueOverlay(cornerRadius: CGFloat(LuxMetrics.radiusSm))
        .zIndex(Double(LuxZIndex.toast))
    }
}
