// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif

/// Pure geometry math for main & settings sidebar dragging, snap-collapse, double-click reset,
/// and RTL mirroring. Fully unit-testable headless.
public enum LuxSidebarResizeLogic {
    public struct MainDragResult: Equatable, Sendable {
        public let width: CGFloat
        public let isCollapsed: Bool
    }

    /// Computes next main sidebar width & collapsed state from a drag gesture.
    public static func computeMainDrag(
        startWidth: CGFloat,
        startCollapsed: Bool,
        translationX: CGFloat,
        isRTL: Bool,
        tokens: LuxComponentTokens.Sidebar
    ) -> MainDragResult {
        let signedDelta = isRTL ? -translationX : translationX
        let baseWidth = startCollapsed ? tokens.collapsedWidth : startWidth
        let proposed = baseWidth + signedDelta

        if proposed < tokens.collapseSnapThreshold {
            return MainDragResult(width: tokens.collapsedWidth, isCollapsed: true)
        }
        let clamped = min(max(proposed, tokens.minWidth), tokens.maxWidth)
        return MainDragResult(width: clamped, isCollapsed: false)
    }

    /// Computes next settings sidebar width (`156pt - 260pt`, never collapses, RTL mirrored).
    public static func computeSettingsDrag(
        startWidth: CGFloat,
        translationX: CGFloat,
        isRTL: Bool,
        tokens: LuxComponentTokens.Sidebar
    ) -> CGFloat {
        let signedDelta = isRTL ? -translationX : translationX
        let proposed = startWidth + signedDelta
        return min(max(proposed, tokens.settingsMinWidth), tokens.settingsMaxWidth)
    }
}

/// 6pt centered split-pane resizer with soft gray light band (`0.18` hover / `0.28` drag),
/// `NSCursor.resizeLeftRight` (`ew-resize`, zero `col-resize`), double-click reset, and RTL mirroring.
public struct LuxSidebarResizer: View {
    @Environment(\.luxTheme) private var theme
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
        let sb = theme.components.sidebar
        let hairline = LuxHairline.strokeWidth(forScale: displayScale, contrast: theme.palette.contrastMode)
        let isRTL = (layoutDirection == .rightToLeft)

        ZStack {
            // Static 1px/0.5pt hairline divider
            Rectangle()
                .fill(sb.divider.swiftUIColor)
                .frame(width: hairline)

            // Soft gray interactive glow band (0 idle -> 0.18 hover -> 0.28 drag)
            if isDragging || isHovering {
                Rectangle()
                    .fill(isDragging ? sb.resizerDrag.swiftUIColor : sb.resizerHover.swiftUIColor)
                    .frame(width: sb.resizerBandWidth)
                    .transition(.opacity)
            }

            #if os(macOS)
            MacEWResizeCursorView(isDragging: isDragging)
            #endif
        }
        .frame(width: sb.resizerHitWidth)
        .contentShape(Rectangle())
        .onHover { hovering in
            withAnimation(theme.motion.fastEaseOut) {
                isHovering = hovering
            }
        }
        .highPriorityGesture(
            TapGesture(count: 2).onEnded {
                onDoubleClickReset()
            }
        )
        .gesture(
            DragGesture(minimumDistance: 1, coordinateSpace: .global)
                .onChanged { value in
                    if !isDragging {
                        isDragging = true
                    }
                    onDragChanged(value.translation.width, isRTL)
                }
                .onEnded { _ in
                    isDragging = false
                    onDragEnded()
                }
        )
        .accessibilityLabel("调整侧栏宽度")
    }
}

#if os(macOS)
/// AppKit bridge strictly binding `NSCursor.resizeLeftRight` (`ew-resize`, never `col-resize`).
private struct MacEWResizeCursorView: NSViewRepresentable {
    let isDragging: Bool

    func makeNSView(context: Context) -> EWResizeCursorNSView {
        EWResizeCursorNSView()
    }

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

    override func hitTest(_ point: NSPoint) -> NSView? {
        // Let SwiftUI DragGesture & TapGesture receive mouse events while AppKit cursor rects stay active.
        nil
    }
}
#endif
