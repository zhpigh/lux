// SPDX-License-Identifier: MIT OR Apache-2.0
// macOS Single-Instance Lock + Headless CoreGraphics Dock Icon Renderer strictly
// consuming LuxTokens & LuxIconCatalog (zero duplicated SVG strings).

import CoreGraphics
import LuxTokens
import SwiftUI

#if os(macOS)
import AppKit
import Darwin

public final class LuxSingleInstanceLock {
    private var fileDescriptor: Int32 = -1
    private let lockPath: String

    public init(identifier: String) {
        let sanitized = identifier.replacingOccurrences(of: "/", with: "_")
        self.lockPath = NSTemporaryDirectory() + "lux-single-\(sanitized).lock"
    }

    deinit { release() }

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

public enum LuxDockIconRenderer {
    public static let canvasPixels: Int = 1024
    public static let safeSquirclePixels: CGFloat = 824
    public static let squircleCornerRadius: CGFloat = 186

    public static func tileBackgroundColor(for theme: LuxTheme) -> LuxRgba {
        let p = LuxTokens.palette(for: theme)
        return (theme == .light || theme == .lightHighContrast) ? p.bgCanvas : p.bgCard
    }

    public static func glyphColor(for theme: LuxTheme) -> LuxRgba {
        LuxTokens.palette(for: theme).textPrimary
    }

    public static func renderCGImage(
        spirit: LuxSpiritKind,
        theme: LuxTheme,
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

        ctx.translateBy(x: 0, y: side)
        ctx.scaleBy(x: 1, y: -1)

        let tilePath = CGPath(roundedRect: tileRect, cornerWidth: radius, cornerHeight: radius, transform: nil)
        ctx.addPath(tilePath)
        ctx.setFillColor(tileBackgroundColor(for: theme).cgColor)
        ctx.fillPath()

        let p = LuxTokens.palette(for: theme)
        ctx.addPath(tilePath)
        ctx.setStrokeColor(p.border.cgColor)
        ctx.setLineWidth(max(1.0, 2.0 * ratio))
        ctx.strokePath()

        let vector = spirit.vectorIcon
        let vb = LuxViewBox.parse(vector.viewBox)
        let glyphScale = (safeSide * 0.72) / vb.width
        let glyphOrigin = CGPoint(
            x: (side - vb.width * glyphScale) * 0.5,
            y: (side - vb.height * glyphScale) * 0.5
        )
        let baseTint = glyphColor(for: theme)

        for layer in vector.paths {
            let baseCG = LuxSVGPathParser.cgPath(from: layer.d)
            var transform = CGAffineTransform(translationX: glyphOrigin.x, y: glyphOrigin.y)
                .scaledBy(x: glyphScale, y: glyphScale)
            guard let transformed = baseCG.copy(using: &transform) else { continue }
            ctx.saveGState()
            let color = baseTint.withAlpha(layer.opacity)
            ctx.addPath(transformed)
            if layer.isFill {
                ctx.setFillColor(color.cgColor)
                ctx.fillPath(using: layer.evenOdd ? .evenOdd : .winding)
            } else {
                ctx.setStrokeColor(color.cgColor)
                ctx.setLineWidth(max(1.0, CGFloat(layer.strokeWidth) * glyphScale))
                ctx.strokePath()
            }
            ctx.restoreGState()
        }

        return ctx.makeImage()
    }

    public static func makeFreshNSImage(
        spirit: LuxSpiritKind,
        theme: LuxTheme,
        pixelSize: Int = 512
    ) -> NSImage? {
        guard let cg = renderCGImage(spirit: spirit, theme: theme, pixelSize: pixelSize) else {
            return nil
        }
        return NSImage(cgImage: cg, size: NSSize(width: 512, height: 512))
    }
}

@MainActor
public final class LuxMacAppCoordinator: NSObject, NSApplicationDelegate {
    public let spirit: LuxSpiritKind
    public let themeController: LuxThemeController
    private let instanceLock: LuxSingleInstanceLock

    public init(
        spirit: LuxSpiritKind = .jvs,
        bundleIdentifier: String = Bundle.main.bundleIdentifier ?? "com.luxui.app",
        themeController: LuxThemeController
    ) {
        self.spirit = spirit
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
        syncStaticDockIcon(for: themeController.env.resolvedTheme)
    }

    public func applicationWillTerminate(_ notification: Notification) {
        instanceLock.release()
    }

    public func syncStaticDockIcon(for resolvedTheme: LuxTheme) {
        guard let app = NSApp else { return }
        if let image = LuxDockIconRenderer.makeFreshNSImage(spirit: spirit, theme: resolvedTheme) {
            app.applicationIconImage = image
        }
    }
}
#endif
