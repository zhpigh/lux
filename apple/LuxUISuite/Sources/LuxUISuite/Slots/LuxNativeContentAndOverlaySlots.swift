// SPDX-License-Identifier: MIT OR Apache-2.0
// Slots 2, 3 & 6:
// - LuxNativeContentSlotHost (zero-flicker native NSView/UIView content host)
// - LuxNonActivatingOverlay (non-focus-stealing HUD / candidate panel with NSWindowSharingNone)
// - LuxMasterDetailSplit (ew-resize 6pt split view with double-click reset & RTL mirror).

import SwiftUI

// MARK: - Slot 2: LuxNativeContentSlotHost

#if os(macOS)
import AppKit

public final class LuxNativeSlotContainerNSView: NSView {
    public weak var provider: LuxNativeContentSlotProvider?

    public override func layout() {
        super.layout()
        subviews.forEach { $0.frame = bounds }
        provider?.nativeSlotDidResize(to: bounds.size)
    }
}

public struct LuxNativeContentSlotHost: NSViewRepresentable {
    public let makeHostedView: () -> NSView
    public weak var provider: LuxNativeContentSlotProvider?

    public init(
        provider: LuxNativeContentSlotProvider? = nil,
        makeHostedView: @escaping () -> NSView
    ) {
        self.provider = provider
        self.makeHostedView = makeHostedView
    }

    public func makeNSView(context: Context) -> LuxNativeSlotContainerNSView {
        let container = LuxNativeSlotContainerNSView(frame: .zero)
        container.provider = provider
        let child = makeHostedView()
        child.autoresizingMask = [.width, .height]
        container.addSubview(child)
        return container
    }

    public func updateNSView(_ nsView: LuxNativeSlotContainerNSView, context: Context) {
        nsView.provider = provider
    }
}
#else
import UIKit

public final class LuxNativeSlotContainerUIView: UIView {
    public weak var provider: LuxNativeContentSlotProvider?

    public override func layoutSubviews() {
        super.layoutSubviews()
        subviews.forEach { $0.frame = bounds }
        provider?.nativeSlotDidResize(to: bounds.size)
    }
}

public struct LuxNativeContentSlotHost: UIViewRepresentable {
    public let makeHostedView: () -> UIView
    public weak var provider: LuxNativeContentSlotProvider?

    public init(
        provider: LuxNativeContentSlotProvider? = nil,
        makeHostedView: @escaping () -> UIView
    ) {
        self.provider = provider
        self.makeHostedView = makeHostedView
    }

    public func makeUIView(context: Context) -> LuxNativeSlotContainerUIView {
        let container = LuxNativeSlotContainerUIView(frame: .zero)
        container.provider = provider
        let child = makeHostedView()
        child.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container.addSubview(child)
        return container
    }

    public func updateUIView(_ uiView: LuxNativeSlotContainerUIView, context: Context) {
        uiView.provider = provider
    }
}
#endif

// MARK: - Slot 3: LuxNonActivatingOverlay

@MainActor
public final class LuxNonActivatingOverlayPresenter {
    public let spec: LuxOverlayFrameSpec
    #if os(macOS)
    private var panel: LuxNonActivatingFloatingPanel?
    #endif
    public private(set) var isPresented: Bool = false

    public init(spec: LuxOverlayFrameSpec) {
        self.spec = spec
    }

    public func present<Content: View>(theme: LuxResolvedTheme = .dark, @ViewBuilder content: () -> Content) {
        #if os(macOS)
        let rect = NSRect(origin: spec.anchorPoint, size: spec.size)
        let panel = self.panel ?? LuxNonActivatingFloatingPanel(contentRect: rect, policy: spec.policy)
        panel.setFrame(rect, display: true)
        let hosting = NSHostingView(rootView: content().luxTheme(theme))
        hosting.frame = NSRect(origin: .zero, size: spec.size)
        panel.contentView = hosting
        panel.orderFrontRegardless()
        self.panel = panel
        #endif
        isPresented = true
    }

    public func dismiss() {
        #if os(macOS)
        panel?.orderOut(nil)
        #endif
        isPresented = false
    }
}

/// SwiftUI view modifier exposing a non-activating floating overlay slot (ori candidate bar / HUD).
public struct LuxNonActivatingOverlaySlot<OverlayContent: View>: View {
    @Environment(\.luxResolvedTheme) private var theme
    public let isVisible: Bool
    public let alignment: Alignment
    public let overlayContent: () -> OverlayContent

    public init(
        isVisible: Bool,
        alignment: Alignment = .topTrailing,
        @ViewBuilder overlayContent: @escaping () -> OverlayContent
    ) {
        self.isVisible = isVisible
        self.alignment = alignment
        self.overlayContent = overlayContent
    }

    public var body: some View {
        ZStack(alignment: alignment) {
            if isVisible {
                overlayContent()
                    .luxOpaqueOverlay(cornerRadius: LuxSuiteTokens.Radius.md)
                    .transition(.opacity)
            }
        }
        .allowsHitTesting(isVisible)
    }
}

// MARK: - Slot 6: LuxMasterDetailSplit

public struct LuxMasterDetailSplit<Master: View, Detail: View>: View {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection

    public let spec: LuxMasterDetailSplitSpec
    public let master: () -> Master
    public let detail: () -> Detail

    @State private var masterWidth: CGFloat
    @State private var dragStartWidth: CGFloat?
    @State private var isHovered = false
    @State private var isDragging = false

    public init(
        spec: LuxMasterDetailSplitSpec = LuxMasterDetailSplitSpec(),
        @ViewBuilder master: @escaping () -> Master,
        @ViewBuilder detail: @escaping () -> Detail
    ) {
        self.spec = spec
        self._masterWidth = State(initialValue: spec.clamp(spec.defaultWidth))
        self.master = master
        self.detail = detail
    }

    public var body: some View {
        let palette = theme.palette
        let bandColor: Color = isDragging
            ? palette.resizerDragging.color
            : (isHovered ? palette.resizerHover.color : palette.resizerIdle.color)

        HStack(spacing: .zero) {
            master()
                .frame(width: masterWidth)
                .frame(maxHeight: .infinity)

            ZStack {
                LuxHairlineDivider(axis: .vertical)
                Rectangle()
                    .fill(bandColor)
                    .frame(width: LuxSuiteTokens.Metrics.resizerHitWidth)
            }
            .frame(width: LuxSuiteTokens.Metrics.resizerHitWidth)
            .contentShape(Rectangle())
            .onHover { hovering in
                isHovered = hovering
                #if os(macOS)
                if hovering {
                    NSCursor.resizeLeftRight.push()
                } else if !isDragging {
                    NSCursor.pop()
                }
                #endif
            }
            .gesture(
                DragGesture(minimumDistance: LuxSuiteTokens.Border.hairlineStandard)
                    .onChanged { value in
                        if dragStartWidth == nil {
                            dragStartWidth = masterWidth
                            isDragging = true
                        }
                        let base = dragStartWidth ?? masterWidth
                        let signed = layoutDirection == .rightToLeft ? -value.translation.width : value.translation.width
                        masterWidth = spec.clamp(base + signed)
                    }
                    .onEnded { _ in
                        dragStartWidth = nil
                        isDragging = false
                        #if os(macOS)
                        if !isHovered {
                            NSCursor.pop()
                        }
                        #endif
                    }
            )
            .onTapGesture(count: 2) {
                masterWidth = spec.defaultWidth
            }

            detail()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(palette.bgCanvas.color)
    }
}
