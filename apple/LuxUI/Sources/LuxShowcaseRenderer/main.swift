// SPDX-License-Identifier: MIT OR Apache-2.0
// Headless 2x Retina Visual Proof Generator for macOS Desktop, iPadOS Tablet, and iOS Phone.
// Uses an offscreen NSHostingView + NSWindow with .prohibited activation policy (ZERO focus steal!)
// so ScrollView, TextField, NSVisualEffectView, Canvas SVG icons, and RTL layouts all render 100% natively!

import Foundation
import LuxCore
import LuxShowcase
import LuxSuite
import LuxTokens
import SwiftUI

#if os(macOS)
import AppKit
import ImageIO
import UniformTypeIdentifiers

struct RenderTargetSpec {
    let folder: String
    let formFactor: LuxFormFactor
    let widthPt: CGFloat
    let heightPt: CGFloat
    let scale: CGFloat
}

struct RenderStateSpec {
    let filename: String
    let appearance: LuxAppearanceMode
    let localeCode: String
    let showSettings: Bool
}

@MainActor
@main
struct LuxShowcaseRendererApp {
    static func main() {
        let args = CommandLine.arguments
        let outputRoot: URL
        if let idx = args.firstIndex(of: "--out"), idx + 1 < args.count {
            outputRoot = URL(fileURLWithPath: args[idx + 1], isDirectory: true)
        } else {
            let cwd = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
            outputRoot = cwd.appendingPathComponent("qa/visual-proofs", isDirectory: true)
        }

        // Strict headless policy: NEVER appears in Dock, NEVER steals foreground focus!
        let app = NSApplication.shared
        app.setActivationPolicy(.prohibited)

        let targets: [RenderTargetSpec] = [
            RenderTargetSpec(folder: "macos-desktop", formFactor: .desktop, widthPt: 920, heightPt: 620, scale: 2.0),
            RenderTargetSpec(folder: "ipados-tablet", formFactor: .tablet, widthPt: 1024, heightPt: 720, scale: 2.0),
            RenderTargetSpec(folder: "ios-phone", formFactor: .phone, widthPt: 393, heightPt: 780, scale: 2.0),
        ]

        let states: [RenderStateSpec] = [
            RenderStateSpec(filename: "dark-zh.png", appearance: .dark, localeCode: "zh-Hans", showSettings: false),
            RenderStateSpec(filename: "light-zh.png", appearance: .light, localeCode: "zh-Hans", showSettings: false),
            RenderStateSpec(filename: "dark-en.png", appearance: .dark, localeCode: "en", showSettings: false),
            RenderStateSpec(filename: "light-en.png", appearance: .light, localeCode: "en", showSettings: false),
            RenderStateSpec(filename: "dark-ar-rtl.png", appearance: .dark, localeCode: "ar", showSettings: false),
            RenderStateSpec(filename: "settings-dark.png", appearance: .dark, localeCode: "zh-Hans", showSettings: true),
        ]

        var writtenCount = 0
        for target in targets {
            let dir = outputRoot.appendingPathComponent(target.folder, isDirectory: true)
            do {
                try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            } catch {
                fputs("Failed to create dir \(dir.path): \(error)\n", stderr)
                exit(1)
            }

            for st in states {
                let themeEnv = LuxThemeEnv(themeMode: st.appearance, systemIsDark: st.appearance != .light)
                let localeEnv = LuxLocaleEnv(localeCode: st.localeCode, systemLocaleCode: st.localeCode)
                let deviceEnv = LuxDeviceEnv(
                    formFactor: target.formFactor,
                    viewportPt: CGSize(width: target.widthPt, height: target.heightPt),
                    displayScale: target.scale
                )

                let rootView = makeView(target: target, state: st)
                    .frame(width: target.widthPt, height: target.heightPt)
                    .background(themeEnv.palette.bgCanvas.swiftUIColor)
                    .luxThemeEnvironment(themeEnv)
                    .luxLocaleEnvironment(localeEnv)
                    .luxDeviceEnvironment(deviceEnv)
                    .environment(\.displayScale, target.scale)
                    .environment(\.colorScheme, themeEnv.colorScheme)

                guard let cgImage = renderOffscreen(
                    view: rootView,
                    widthPt: target.widthPt,
                    heightPt: target.heightPt,
                    scale: target.scale,
                    isDark: themeEnv.isDark,
                    isRTL: localeEnv.isRTL
                ) else {
                    fputs("Failed to render \(target.folder)/\(st.filename)\n", stderr)
                    exit(1)
                }

                let destURL = dir.appendingPathComponent(st.filename)
                guard writePNG(cgImage: cgImage, to: destURL) else {
                    fputs("Failed to write PNG \(destURL.path)\n", stderr)
                    exit(1)
                }
                writtenCount += 1
                print("Rendered \(target.folder)/\(st.filename) (\(cgImage.width)x\(cgImage.height))")
            }
        }
        print("SUCCESS: Generated \(writtenCount) Retina PNGs under \(outputRoot.path)")
    }

    static func renderOffscreen<V: View>(
        view: V,
        widthPt: CGFloat,
        heightPt: CGFloat,
        scale: CGFloat,
        isDark: Bool,
        isRTL: Bool
    ) -> CGImage? {
        let size = NSSize(width: widthPt, height: heightPt)
        let hostingView = NSHostingView(rootView: view)
        hostingView.frame = NSRect(origin: .zero, size: size)
        hostingView.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
        hostingView.userInterfaceLayoutDirection = isRTL ? .rightToLeft : .leftToRight
        hostingView.wantsLayer = true

        // Offscreen borderless window (never ordered front, never steals focus)
        let window = NSWindow(
            contentRect: NSRect(x: -16000, y: -16000, width: widthPt, height: heightPt),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
        window.contentView = hostingView
        window.isReleasedWhenClosed = false

        // Pump run loop briefly so SwiftUI layout & Canvas subviews settle cleanly
        hostingView.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.08))
        hostingView.layoutSubtreeIfNeeded()

        let pxW = Int((widthPt * scale).rounded())
        let pxH = Int((heightPt * scale).rounded())
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: pxW,
            pixelsHigh: pxH,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .calibratedRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else {
            return nil
        }
        rep.size = size
        hostingView.cacheDisplay(in: hostingView.bounds, to: rep)
        window.contentView = nil
        return rep.cgImage
    }

    @ViewBuilder
    static func makeView(target: RenderTargetSpec, state: RenderStateSpec) -> some View {
        switch target.formFactor {
        case .desktop:
            LuxDesktopShowcaseView(
                appearance: state.appearance,
                localeCode: state.localeCode,
                showSettings: state.showSettings
            )
        case .tablet:
            LuxTabletShowcaseView(
                appearance: state.appearance,
                localeCode: state.localeCode,
                showSettings: state.showSettings
            )
        default:
            LuxPhoneShowcaseView(
                appearance: state.appearance,
                localeCode: state.localeCode,
                showSettings: state.showSettings
            )
        }
    }

    static func writePNG(cgImage: CGImage, to url: URL) -> Bool {
        guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
            return false
        }
        CGImageDestinationAddImage(dest, cgImage, nil)
        return CGImageDestinationFinalize(dest)
    }
}
#else
@main
struct LuxShowcaseRendererApp {
    static func main() {}
}
#endif
