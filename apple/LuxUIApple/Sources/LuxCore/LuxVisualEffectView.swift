// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI
#if canImport(AppKit)
import AppKit
#endif

/// Native sidebar vibrancy background (`NSVisualEffectView(.sidebar)` on macOS,
/// pure neutral subtle surface on iOS/iPadOS). Zero WebView, 0% idle CPU.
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
                resolvedTheme: theme.palette.resolvedTheme,
                material: theme.components.sidebar.sidebarMaterial,
                fallbackColor: theme.components.sidebar.sidebarBackground,
                enableWindowDrag: enableWindowDrag
            )
            MacSidebarSurfaceTintBridge(resolvedTheme: theme.palette.resolvedTheme)
        }
        #else
        theme.components.sidebar.sidebarBackground.swiftUIColor
        #endif
    }
}

#if os(macOS)
/// Translucent semantic surface tint (`#111111` dark / `#F6F7F9` light at 82% opacity)
/// layered over `NSVisualEffectView(.sidebar)` to eliminate muddy vibrancy gray.
private struct MacSidebarSurfaceTintBridge: NSViewRepresentable {
    let resolvedTheme: LuxResolvedTheme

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
        view.appearance = NSAppearance(named: resolvedTheme.isDark ? .darkAqua : .aqua)
        view.layer?.backgroundColor = LuxPalette.macSidebarTint(for: resolvedTheme).cgColor
    }
}
#endif

#if os(macOS)
/// Genuine AppKit `NSVisualEffectView(.sidebar)` with integrated whole-sidebar window drag.
final class LuxDraggableVisualEffectView: NSVisualEffectView {
    var allowsWindowDrag: Bool = true

    override var mouseDownCanMoveWindow: Bool {
        allowsWindowDrag
    }

    override func mouseDown(with event: NSEvent) {
        if allowsWindowDrag {
            window?.performDrag(with: event)
        } else {
            super.mouseDown(with: event)
        }
    }
}

private struct MacSidebarVibrancyBridge: NSViewRepresentable {
    let resolvedTheme: LuxResolvedTheme
    let material: LuxSurfaceMaterial
    let fallbackColor: LuxColorToken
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
        view.appearance = NSAppearance(named: resolvedTheme.isDark ? .darkAqua : .aqua)
        if material.allowsBackdropBlur {
            view.material = .sidebar
            view.layer?.backgroundColor = nil
        } else {
            view.material = .windowBackground
            view.layer?.backgroundColor = fallbackColor.cgColor
        }
    }
}

/// Transparent hit-zone permitting whole-sidebar background dragging without stealing button clicks.
public struct LuxWindowDragHandle: NSViewRepresentable {
    public init() {}

    public func makeNSView(context: Context) -> NSView {
        let view = LuxWindowDragNSView()
        view.wantsLayer = false
        return view
    }

    public func updateNSView(_ nsView: NSView, context: Context) {}
}

private final class LuxWindowDragNSView: NSView {
    override var mouseDownCanMoveWindow: Bool { true }

    override func mouseDown(with event: NSEvent) {
        window?.performDrag(with: event)
    }
}
#else
public struct LuxWindowDragHandle: View {
    public init() {}
    public var body: some View { Color.clear }
}
#endif
