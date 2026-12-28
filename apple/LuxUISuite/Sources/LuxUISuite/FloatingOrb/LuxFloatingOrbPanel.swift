// SPDX-License-Identifier: MIT OR Apache-2.0
// Non-activating macOS NSPanel host for the jvs Desktop Floating Orb with
// NSWindowSharingNone (`sharingType = .none`) so it never steals focus and
// stays excluded from screen capture/sharing pipelines.

import SwiftUI

/// Screen-edge anchor for the floating assistant orb.
public enum LuxFloatingOrbCorner: String, CaseIterable, Codable, Sendable {
    case bottomRight
    case bottomLeft
    case topRight
    case topLeft
}

/// Configuration descriptor for the non-activating floating panel (testable cross-platform).
public struct LuxFloatingPanelPolicy: Equatable, Sendable {
    public let nonActivating: Bool
    public let excludeFromScreenSharing: Bool
    public let staysAboveRegularWindows: Bool
    public let hidesOnDeactivate: Bool
    public let edgeInset: CGFloat

    public static let standard = LuxFloatingPanelPolicy(
        nonActivating: true,
        excludeFromScreenSharing: true,
        staysAboveRegularWindows: true,
        hidesOnDeactivate: false,
        edgeInset: LuxSuiteTokens.Orb.panelPadding
    )

    public init(
        nonActivating: Bool,
        excludeFromScreenSharing: Bool,
        staysAboveRegularWindows: Bool,
        hidesOnDeactivate: Bool,
        edgeInset: CGFloat
    ) {
        self.nonActivating = nonActivating
        self.excludeFromScreenSharing = excludeFromScreenSharing
        self.staysAboveRegularWindows = staysAboveRegularWindows
        self.hidesOnDeactivate = hidesOnDeactivate
        self.edgeInset = edgeInset
    }
}

#if os(macOS)
import AppKit

/// Borderless, non-activating NSPanel that enforces NSWindowSharingNone and never steals key focus.
public final class LuxNonActivatingFloatingPanel: NSPanel {
    public override var canBecomeKey: Bool { false }
    public override var canBecomeMain: Bool { false }

    public init(contentRect: NSRect, policy: LuxFloatingPanelPolicy = .standard) {
        var mask: NSWindow.StyleMask = [.borderless]
        if policy.nonActivating {
            mask.insert(.nonactivatingPanel)
        }
        super.init(
            contentRect: contentRect,
            styleMask: mask,
            backing: .buffered,
            defer: false
        )

        isFloatingPanel = policy.staysAboveRegularWindows
        level = policy.staysAboveRegularWindows ? .floating : .normal
        hidesOnDeactivate = policy.hidesOnDeactivate
        becomesKeyOnlyIfNeeded = true
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        isMovableByWindowBackground = true
        sharingType = policy.excludeFromScreenSharing ? .none : .readOnly
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
    }
}

/// Controller hosting `LuxFloatingOrbView` inside a non-activating, capture-excluded NSPanel.
@MainActor
public final class LuxFloatingOrbPanelController {
    public let panel: LuxNonActivatingFloatingPanel
    public let model: LuxFloatingOrbModel
    public let policy: LuxFloatingPanelPolicy

    public init(
        model: LuxFloatingOrbModel,
        theme: LuxResolvedTheme = .dark,
        corner: LuxFloatingOrbCorner = .bottomRight,
        policy: LuxFloatingPanelPolicy = .standard,
        onTapOrb: @escaping () -> Void = {},
        onPauseWorking: (() -> Void)? = nil,
        onApprovalDecision: ((LuxOrbApprovalRequest, Bool) -> Void)? = nil
    ) {
        self.model = model
        self.policy = policy

        let frameWidth = LuxSuiteTokens.Metrics.settingsSidebarMax + LuxSuiteTokens.Orb.diameter
        let frameHeight = LuxSuiteTokens.Orb.diameter * LuxSuiteTokens.Orb.wakeRippleMaxScale
        let initialRect = NSRect(x: 0, y: 0, width: frameWidth, height: frameHeight)
        self.panel = LuxNonActivatingFloatingPanel(contentRect: initialRect, policy: policy)

        let rootView = LuxFloatingOrbView(
            model: model,
            onTapOrb: onTapOrb,
            onPauseWorking: onPauseWorking,
            onApprovalDecision: onApprovalDecision
        )
        .luxTheme(theme)

        let hosting = NSHostingView(rootView: rootView)
        hosting.frame = initialRect
        panel.contentView = hosting
        snap(to: corner)
    }

    public func snap(to corner: LuxFloatingOrbCorner, on screen: NSScreen? = NSScreen.main) {
        guard let visible = screen?.visibleFrame else { return }
        let inset = policy.edgeInset
        let size = panel.frame.size
        let origin: NSPoint
        switch corner {
        case .bottomRight:
            origin = NSPoint(x: visible.maxX - size.width - inset, y: visible.minY + inset)
        case .bottomLeft:
            origin = NSPoint(x: visible.minX + inset, y: visible.minY + inset)
        case .topRight:
            origin = NSPoint(x: visible.maxX - size.width - inset, y: visible.maxY - size.height - inset)
        case .topLeft:
            origin = NSPoint(x: visible.minX + inset, y: visible.maxY - size.height - inset)
        }
        panel.setFrameOrigin(origin)
    }

    /// Shows the panel without activating the app or stealing focus from the user's active window.
    public func showWithoutStealingFocus() {
        panel.orderFrontRegardless()
    }

    public func hide() {
        panel.orderOut(nil)
    }
}
#endif
