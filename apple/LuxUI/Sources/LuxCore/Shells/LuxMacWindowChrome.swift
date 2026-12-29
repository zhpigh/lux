// SPDX-License-Identifier: MIT OR Apache-2.0
// Full-bleed macOS window chrome (.fullSizeContentView, zero 28px native titlebar bar,
// and RTL-mirrored top-right traffic lights with close button rightmost).

import LuxTokens
import SwiftUI
#if os(macOS)
import AppKit

@MainActor
public enum LuxMacWindowChromeConfigurator {
    public static func apply(to window: NSWindow, isRTL: Bool = false) {
        window.styleMask.insert(.fullSizeContentView)
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.toolbar = nil
        window.isMovableByWindowBackground = false
        window.contentView?.userInterfaceLayoutDirection = isRTL ? .rightToLeft : .leftToRight
        positionTrafficLights(in: window, isRTL: isRTL)
    }

    public static func isApplied(to window: NSWindow) -> Bool {
        window.styleMask.contains(.fullSizeContentView)
            && window.titleVisibility == .hidden
            && window.titlebarAppearsTransparent
            && window.toolbar == nil
            && !window.isMovableByWindowBackground
    }

    public static func positionTrafficLights(in window: NSWindow, isRTL: Bool) {
        guard let closeBtn = window.standardWindowButton(.closeButton),
              let miniBtn = window.standardWindowButton(.miniaturizeButton),
              let zoomBtn = window.standardWindowButton(.zoomButton),
              let container = closeBtn.superview else {
            return
        }
        let buttons = [closeBtn, miniBtn, zoomBtn]
        let btnW = closeBtn.frame.width
        let spacing: CGFloat = 6.0
        let edgeInset: CGFloat = 14.0
        let yPos = closeBtn.frame.origin.y

        if isRTL {
            let maxX = container.bounds.width
            for (idx, btn) in buttons.enumerated() {
                let x = maxX - edgeInset - CGFloat(idx + 1) * btnW - CGFloat(idx) * spacing
                btn.setFrameOrigin(NSPoint(x: x, y: yPos))
            }
        } else {
            for (idx, btn) in buttons.enumerated() {
                let x = edgeInset + CGFloat(idx) * (btnW + spacing)
                btn.setFrameOrigin(NSPoint(x: x, y: yPos))
            }
        }
    }
}

public struct LuxMacWindowChromeView: NSViewRepresentable {
    let isRTL: Bool

    public init(isRTL: Bool = false) {
        self.isRTL = isRTL
    }

    public func makeNSView(context: Context) -> LuxMacWindowChromeNSView {
        let view = LuxMacWindowChromeNSView()
        view.isRTL = isRTL
        return view
    }

    public func updateNSView(_ nsView: LuxMacWindowChromeNSView, context: Context) {
        nsView.isRTL = isRTL
        nsView.applyChrome()
    }
}

public final class LuxMacWindowChromeNSView: NSView {
    var isRTL: Bool = false

    public override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        applyChrome()
    }

    @MainActor
    func applyChrome() {
        guard let window else { return }
        LuxMacWindowChromeConfigurator.apply(to: window, isRTL: isRTL)
    }
}

public extension View {
    @ViewBuilder
    func luxFullBleedWindowChrome(isRTL: Bool = false) -> some View {
        background(LuxMacWindowChromeView(isRTL: isRTL).frame(width: 0, height: 0).allowsHitTesting(false))
    }
}
#else
public extension View {
    @ViewBuilder
    func luxFullBleedWindowChrome(isRTL: Bool = false) -> some View {
        self
    }
}
#endif
