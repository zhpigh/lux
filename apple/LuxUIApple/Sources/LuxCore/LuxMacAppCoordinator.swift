// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

#if os(macOS)
import AppKit
import Darwin

/// Single-instance POSIX lock & bundle activator preventing duplicate macOS app launches.
public final class LuxSingleInstanceLock {
    private var fileDescriptor: Int32 = -1
    private let lockPath: String

    public init(identifier: String) {
        let sanitized = identifier.replacingOccurrences(of: "/", with: "_")
        self.lockPath = NSTemporaryDirectory() + "lux-single-\(sanitized).lock"
    }

    deinit {
        release()
    }

    /// Attempts to acquire an exclusive non-blocking lock. Returns `false` if another instance holds it.
    public func acquire() -> Bool {
        let fd = open(lockPath, O_CREAT | O_RDWR, 0o600)
        guard fd >= 0 else { return true }
        if flock(fd, LOCK_EX | LOCK_NB) == 0 {
            fileDescriptor = fd
            return true
        }
        close(fd)
        return false
    }

    public func release() {
        if fileDescriptor >= 0 {
            flock(fileDescriptor, LOCK_UN)
            close(fileDescriptor)
            fileDescriptor = -1
        }
    }

    /// Activates any already-running app matching `bundleIdentifier`.
    @MainActor
    public static func activateExistingInstance(bundleIdentifier: String) -> Bool {
        let currentPID = ProcessInfo.processInfo.processIdentifier
        let matches = NSRunningApplication.runningApplications(withBundleIdentifier: bundleIdentifier)
            .filter { $0.processIdentifier != currentPID }
        guard let existing = matches.first else { return false }
        existing.activate(options: [.activateAllWindows])
        return true
    }
}

/// Headless CoreGraphics Dock icon & animation frame renderer strictly bound to `resolvedAppTheme`.
/// Constructs a fresh `NSImage` on every sync to defeat AppKit's same-pointer Dock IPC cache.
public enum LuxDockIconRenderer {
    public static let canvasPixels: Int = 1024
    public static let safeSquirclePixels: CGFloat = 824
    public static let squircleCornerRadius: CGFloat = 186

    public static func tileBackgroundColor(for theme: LuxResolvedTheme) -> LuxColorToken {
        let palette = LuxPalette.resolve(theme: theme)
        return theme.isDark ? palette.bgCard : palette.bgCanvas
    }

    public static func glyphColor(for theme: LuxResolvedTheme) -> LuxColorToken {
        LuxPalette.resolve(theme: theme).textPrimary
    }

    /// Renders a single CGImage frame at `elapsed` seconds (0 = resting official icon) for `resolvedTheme`.
    public static func renderCGImage(
        beast: LuxBeastKind,
        resolvedTheme: LuxResolvedTheme,
        elapsed: Double = 0,
        pixelSize: Int = canvasPixels
    ) -> CGImage? {
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: nil,
            width: pixelSize,
            height: pixelSize,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return nil
        }

        let side = CGFloat(pixelSize)
        let ratio = side / CGFloat(canvasPixels)
        let safeSide = safeSquirclePixels * ratio
        let inset = (side - safeSide) * 0.5
        let tileRect = CGRect(x: inset, y: inset, width: safeSide, height: safeSide)
        let radius = squircleCornerRadius * ratio

        // Flip to top-left SVG coordinates
        ctx.translateBy(x: 0, y: side)
        ctx.scaleBy(x: 1, y: -1)

        // Draw HIG-safe squircle tile strictly using resolvedAppTheme (zero light/dark flash)
        let tilePath = CGPath(roundedRect: tileRect, cornerWidth: radius, cornerHeight: radius, transform: nil)
        ctx.addPath(tilePath)
        ctx.setFillColor(tileBackgroundColor(for: resolvedTheme).cgColor)
        ctx.fillPath()

        // Hairline tile bevel border
        let borderToken = LuxPalette.resolve(theme: resolvedTheme).border
        ctx.addPath(tilePath)
        ctx.setStrokeColor(borderToken.cgColor)
        ctx.setLineWidth(max(1.0, 2.0 * ratio))
        ctx.strokePath()

        // Draw official beast vector layers
        let spec = LuxBeastVectorSpec.spec(for: beast)
        let glyphScale = (safeSide * 0.72) / spec.viewBoxSize
        let glyphOrigin = CGPoint(
            x: (side - spec.viewBoxSize * glyphScale) * 0.5,
            y: (side - spec.viewBoxSize * glyphScale) * 0.5
        )
        let baseTint = glyphColor(for: resolvedTheme)

        for layer in spec.layers {
            let baseCG = LuxSVGPathParser.cgPath(from: layer.pathData)
            let motion = elapsed > 0
                ? LuxBeastMotionEvaluator.evaluate(spec: spec, role: layer.role, elapsed: elapsed)
                : .identity

            var transform = motion.affineTransform(around: layer.pivot)
                .concatenating(CGAffineTransform(scaleX: glyphScale, y: glyphScale))
                .concatenating(CGAffineTransform(translationX: glyphOrigin.x, y: glyphOrigin.y))

            guard let transformed = baseCG.copy(using: &transform) else { continue }
            ctx.saveGState()
            let layerColor = LuxColorToken(
                r: baseTint.red,
                g: baseTint.green,
                b: baseTint.blue,
                a: layer.fillOpacity
            )
            ctx.setFillColor(layerColor.cgColor)
            ctx.addPath(transformed)
            ctx.fillPath(using: .evenOdd)
            ctx.restoreGState()
        }

        return ctx.makeImage()
    }

    /// Constructs a fresh `NSImage` for `NSApp.applicationIconImage` (never reuses stale pointer).
    public static func makeFreshNSImage(
        beast: LuxBeastKind,
        resolvedTheme: LuxResolvedTheme,
        elapsed: Double = 0,
        pixelSize: Int = 512
    ) -> NSImage? {
        guard let cgImage = renderCGImage(
            beast: beast,
            resolvedTheme: resolvedTheme,
            elapsed: elapsed,
            pixelSize: pixelSize
        ) else {
            return nil
        }
        return NSImage(cgImage: cgImage, size: NSSize(width: 512, height: 512))
    }
}

/// Reusable `NSApplicationDelegate` coordinating single-instance reopen, zero-flash
/// `resolvedAppTheme` Dock icon synchronization, and 380ms 30fps beast click Dock motion.
@MainActor
public final class LuxMacAppCoordinator: NSObject, NSApplicationDelegate {
    public let beast: LuxBeastKind
    public let themeController: LuxThemeController
    private let instanceLock: LuxSingleInstanceLock
    private var dockTimer: Timer?
    private var lastDockTrigger: Date = .distantPast

    public init(
        beast: LuxBeastKind = .jvs,
        bundleIdentifier: String = Bundle.main.bundleIdentifier ?? "com.luxui.app",
        themeController: LuxThemeController
    ) {
        self.beast = beast
        self.themeController = themeController
        self.instanceLock = LuxSingleInstanceLock(identifier: bundleIdentifier)
        super.init()

        themeController.onResolvedThemeChange = { [weak self] resolved in
            self?.syncStaticDockIcon(for: resolved)
        }
    }

    public func applicationDidFinishLaunching(_ notification: Notification) {
        if !instanceLock.acquire(),
           let bundleID = Bundle.main.bundleIdentifier,
           LuxSingleInstanceLock.activateExistingInstance(bundleIdentifier: bundleID) {
            NSApp.terminate(nil)
            return
        }
        syncStaticDockIcon(for: themeController.resolvedAppTheme)
        playDockReopenAnimation()
    }

    public func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        if !flag {
            for window in sender.windows {
                window.makeKeyAndOrderFront(nil)
            }
        }
        playDockReopenAnimation()
        return true
    }

    public func applicationWillTerminate(_ notification: Notification) {
        dockTimer?.invalidate()
        dockTimer = nil
        instanceLock.release()
    }

    /// Synchronizes `NSApp.applicationIconImage` with a fresh `NSImage` for `resolvedTheme`.
    public func syncStaticDockIcon(for resolvedTheme: LuxResolvedTheme) {
        guard let app = NSApp else { return }
        if let image = LuxDockIconRenderer.makeFreshNSImage(beast: beast, resolvedTheme: resolvedTheme) {
            app.applicationIconImage = image
        }
        if dockTimer == nil {
            app.dockTile.contentView = nil
            app.dockTile.display()
        }
    }

    /// Plays one 30fps (12 frames) 380ms beast animation on `NSApp.dockTile.contentView`,
    /// strictly reading `themeController.resolvedAppTheme` and freeing CPU immediately upon finish.
    public func playDockReopenAnimation() {
        guard let app = NSApp else { return }
        guard !LuxAccessibilityMotion.shouldReduceMotion else { return }

        let now = Date()
        let motion = themeController.theme.motion
        guard now.timeIntervalSince(lastDockTrigger) >= motion.beastClickThrottle else { return }
        lastDockTrigger = now

        dockTimer?.invalidate()
        let spec = LuxBeastVectorSpec.spec(for: beast)
        let totalFrames = max(1, motion.dockFrames)
        let interval = spec.duration / Double(totalFrames)
        let imageView = NSImageView(frame: NSRect(x: 0, y: 0, width: 128, height: 128))
        imageView.imageScaling = .scaleProportionallyUpOrDown
        app.dockTile.contentView = imageView

        var frameIndex = 0
        dockTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] timer in
            Task { @MainActor [weak self] in
                guard let self, let app = NSApp else {
                    timer.invalidate()
                    return
                }
                let resolved = self.themeController.resolvedAppTheme
                if frameIndex >= totalFrames {
                    timer.invalidate()
                    self.dockTimer = nil
                    self.syncStaticDockIcon(for: resolved)
                    return
                }
                let elapsed = (Double(frameIndex) / Double(totalFrames)) * spec.duration
                if let frameImage = LuxDockIconRenderer.makeFreshNSImage(
                    beast: self.beast,
                    resolvedTheme: resolved,
                    elapsed: elapsed,
                    pixelSize: 256
                ) {
                    imageView.image = frameImage
                    app.dockTile.display()
                }
                frameIndex += 1
            }
        }
    }
}
#endif
