// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import SwiftUI
#if os(macOS)
import AppKit

/// Pure AppKit window chrome mutation, separated from SwiftUI for direct unit testing.
@MainActor
public enum LuxMacWindowChromeConfigurator {
    /// Applies full-bleed content view chrome so sidebars reach `y = 0` behind traffic lights.
    public static func apply(to window: NSWindow) {
        window.styleMask.insert(.fullSizeContentView)
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.toolbar = nil
        window.isMovableByWindowBackground = false
    }

    /// Returns true when the hosting window already has the required full-bleed chrome.
    public static func isApplied(to window: NSWindow) -> Bool {
        window.styleMask.contains(.fullSizeContentView)
            && window.titleVisibility == .hidden
            && window.titlebarAppearsTransparent
            && window.toolbar == nil
            && !window.isMovableByWindowBackground
    }
}

/// `NSViewRepresentable` that configures the hosting `NSWindow` upon `viewDidMoveToWindow`.
public struct LuxMacWindowChromeView: NSViewRepresentable {
    public init() {}

    public func makeNSView(context: Context) -> LuxMacWindowChromeNSView {
        LuxMacWindowChromeNSView()
    }

    public func updateNSView(_ nsView: LuxMacWindowChromeNSView, context: Context) {
        nsView.applyChrome()
    }
}

/// Zero-sized bridge view whose `viewDidMoveToWindow` triggers automatic configuration.
public final class LuxMacWindowChromeNSView: NSView {
    public override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        applyChrome()
    }

    @MainActor
    func applyChrome() {
        guard let window else { return }
        LuxMacWindowChromeConfigurator.apply(to: window)
    }
}

public extension View {
    /// Configures the hosting macOS window for full-bleed sidebar/traffic-light integration.
    @ViewBuilder
    func luxFullBleedWindowChrome() -> some View {
        #if os(macOS)
        background(LuxMacWindowChromeView().frame(width: 0, height: 0).allowsHitTesting(false))
        #else
        self
        #endif
    }
}
#else
public extension View {
    @ViewBuilder
    func luxFullBleedWindowChrome() -> some View {
        self
    }
}
#endif
