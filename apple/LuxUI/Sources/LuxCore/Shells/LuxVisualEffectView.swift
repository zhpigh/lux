// SPDX-License-Identifier: MIT OR Apache-2.0
// Native sidebar vibrancy (`NSVisualEffectView(.sidebar)` + 82% calibrated tint on macOS;
// solid neutral bgSidebar on iOS/iPadOS). Zero WebView, 0% idle CPU.

import LuxTokens
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif

public struct LuxSidebarVisualEffectView: View {
    @Environment(\.luxTheme) private var theme
    private let enableWindowDrag: Bool

    public init(enableWindowDrag: Bool = true) {
        self.enableWindowDrag = enableWindowDrag
    }

    public var body: some View {
        #if os(macOS)
        ZStack {
            MacSidebarVibrancyBridge(
                isDark: theme.isDark,
                fallbackColor: theme.palette.bgSidebar,
                enableWindowDrag: enableWindowDrag
            )
            MacSidebarSurfaceTintBridge(
                isDark: theme.isDark,
                tintColor: theme.palette.bgSidebar.withAlpha(LuxHairline.macSidebarTintAlpha())
            )
        }
        #else
        theme.palette.bgSidebar.swiftUIColor
        #endif
    }
}

#if os(macOS)
private struct MacSidebarSurfaceTintBridge: NSViewRepresentable {
    let isDark: Bool
    let tintColor: LuxRgba

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        view.wantsLayer = true
        configure(view)
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        configure(nsView)
    }

    private func configure(_ view: NSView) {
        view.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
        view.layer?.backgroundColor = tintColor.cgColor
    }
}

final class LuxDraggableVisualEffectView: NSVisualEffectView {
    var allowsWindowDrag: Bool = true

    override var mouseDownCanMoveWindow: Bool { allowsWindowDrag }

    override func mouseDown(with event: NSEvent) {
        if allowsWindowDrag {
            window?.performDrag(with: event)
        } else {
            super.mouseDown(with: event)
        }
    }
}

private struct MacSidebarVibrancyBridge: NSViewRepresentable {
    let isDark: Bool
    let fallbackColor: LuxRgba
    let enableWindowDrag: Bool

    func makeNSView(context: Context) -> LuxDraggableVisualEffectView {
        let view = LuxDraggableVisualEffectView()
        view.blendingMode = .behindWindow
        view.state = .followsWindowActiveState
        view.wantsLayer = true
        configure(view)
        return view
    }

    func updateNSView(_ nsView: LuxDraggableVisualEffectView, context: Context) {
        configure(nsView)
    }

    private func configure(_ view: LuxDraggableVisualEffectView) {
        view.allowsWindowDrag = enableWindowDrag
        view.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
        if NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency {
            view.material = .windowBackground
            view.layer?.backgroundColor = fallbackColor.cgColor
        } else {
            view.material = .sidebar
            view.layer?.backgroundColor = nil
        }
    }
}
#endif
