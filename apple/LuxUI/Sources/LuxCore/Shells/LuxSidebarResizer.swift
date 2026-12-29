// SPDX-License-Identifier: MIT OR Apache-2.0
// 6pt split-pane resizer with soft gray glow band (0.18 hover / 0.28 drag),
// ew-resize cursor (NSCursor.resizeLeftRight), double-click reset, and RTL drag negation.

import LuxTokens
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif

public enum LuxSidebarResizeLogic {
    public struct MainDragResult: Equatable, Sendable {
        public let width: CGFloat
        public let isCollapsed: Bool
    }

    public static func computeMainDrag(
        startWidth: CGFloat,
        startCollapsed: Bool,
        translationX: CGFloat,
        isRTL: Bool
    ) -> MainDragResult {
        let signedDelta = isRTL ? -translationX : translationX
        let baseWidth = startCollapsed ? CGFloat(LuxMetrics.sidebarCollapsedWidth) : startWidth
        let proposed = baseWidth + signedDelta

        if proposed < CGFloat(LuxMetrics.sidebarCollapseThreshold) {
            return MainDragResult(width: CGFloat(LuxMetrics.sidebarCollapsedWidth), isCollapsed: true)
        }
        let clamped = min(
            max(proposed, CGFloat(LuxMetrics.sidebarMinWidth)),
            CGFloat(LuxMetrics.sidebarMaxWidth)
        )
        return MainDragResult(width: clamped, isCollapsed: false)
    }

    public static func computeSettingsDrag(
        startWidth: CGFloat,
        translationX: CGFloat,
        isRTL: Bool
    ) -> CGFloat {
        let signedDelta = isRTL ? -translationX : translationX
        let proposed = startWidth + signedDelta
        return min(
            max(proposed, CGFloat(LuxMetrics.settingsSidebarMinWidth)),
            CGFloat(LuxMetrics.settingsSidebarMaxWidth)
        )
    }
}

public struct LuxSidebarResizer: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.displayScale) private var displayScale

    private let onDragChanged: (CGFloat, Bool) -> Void
    private let onDragEnded: () -> Void
    private let onDoubleClickReset: () -> Void

    @State private var isHovering = false
    @State private var isDragging = false

    public init(
        onDragChanged: @escaping (_ translationX: CGFloat, _ isRTL: Bool) -> Void,
        onDragEnded: @escaping () -> Void = {},
        onDoubleClickReset: @escaping () -> Void
    ) {
        self.onDragChanged = onDragChanged
        self.onDragEnded = onDragEnded
        self.onDoubleClickReset = onDoubleClickReset
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let isRTL = (layoutDirection == .rightToLeft)

        ZStack {
            Rectangle()
                .fill(p.border.swiftUIColor)
                .frame(width: hairline)

            if isDragging || isHovering {
                Rectangle()
                    .fill((isDragging ? p.resizerActive : p.resizerHover).swiftUIColor)
                    .frame(width: 4)
                    .transition(.opacity)
            }

            #if os(macOS)
            MacEWResizeCursorView(isDragging: isDragging)
            #endif
        }
        .frame(width: CGFloat(LuxMetrics.resizerHitWidth))
        .contentShape(Rectangle())
        .onHover { hovering in
            withAnimation(theme.fastAnimation) {
                isHovering = hovering
            }
        }
        .highPriorityGesture(
            TapGesture(count: 2).onEnded { onDoubleClickReset() }
        )
        .gesture(
            DragGesture(minimumDistance: 1, coordinateSpace: .global)
                .onChanged { value in
                    if !isDragging { isDragging = true }
                    onDragChanged(value.translation.width, isRTL)
                }
                .onEnded { _ in
                    isDragging = false
                    onDragEnded()
                }
        )
        .accessibilityLabel(locale.string("collapseSidebar"))
    }
}

#if os(macOS)
private struct MacEWResizeCursorView: NSViewRepresentable {
    let isDragging: Bool

    func makeNSView(context: Context) -> EWResizeCursorNSView { EWResizeCursorNSView() }

    func updateNSView(_ nsView: EWResizeCursorNSView, context: Context) {
        nsView.isDragging = isDragging
        if isDragging {
            NSCursor.resizeLeftRight.set()
        }
    }
}

private final class EWResizeCursorNSView: NSView {
    var isDragging: Bool = false

    override func resetCursorRects() {
        super.resetCursorRects()
        addCursorRect(bounds, cursor: .resizeLeftRight)
    }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}
#endif
