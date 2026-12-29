// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import CoreGraphics
import LuxCore
import LuxTokens
import XCTest

final class LuxCoreBehaviorTests: XCTestCase {
    @MainActor
    func testThemeControllerResolutionAndCurrentSync() {
        let suiteName = "lux.ui.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        var callbackThemes: [LuxResolvedTheme] = []
        let controller = LuxThemeController(
            userDefaults: defaults,
            initialMode: .system,
            initialSystemTheme: .dark
        )
        controller.onResolvedThemeChange = { callbackThemes.append($0) }

        XCTAssertEqual(controller.resolvedAppTheme, .dark)
        XCTAssertEqual(LuxTheme.current.palette.bgCanvas.hexString, "#0A0A0A")

        // OS switches to light while in system mode
        controller.updateSystemTheme(.light)
        XCTAssertEqual(controller.resolvedAppTheme, .light)
        XCTAssertEqual(LuxTheme.current.palette.bgCanvas.hexString, "#FAFAFB")
        XCTAssertEqual(callbackThemes, [.light])

        // Explicit dark overrides light OS
        controller.appearanceMode = .dark
        XCTAssertEqual(controller.resolvedAppTheme, .dark)
        XCTAssertEqual(LuxTheme.current.palette.bgCanvas.hexString, "#0A0A0A")
        XCTAssertEqual(callbackThemes, [.light, .dark])

        // Cycle mode returns to system (which is currently light)
        controller.cycleAppearanceMode()
        XCTAssertEqual(controller.appearanceMode, .system)
        XCTAssertEqual(controller.resolvedAppTheme, .light)

        // High contrast updates LuxTheme.current
        controller.contrastMode = .highContrast
        XCTAssertEqual(LuxTheme.current.palette.contrastMode, .highContrast)
        XCTAssertEqual(LuxTheme.current.palette.bgCanvas.hexString, "#FFFFFF")
    }

    func testSidebarResizeClampCollapseAndRTLMirroring() {
        let sb = LuxTheme.dark.components.sidebar

        // Normal LTR expand & clamp at 240pt
        let expanded = LuxSidebarResizeLogic.computeMainDrag(
            startWidth: 156,
            startCollapsed: false,
            translationX: 120,
            isRTL: false,
            tokens: sb
        )
        XCTAssertFalse(expanded.isCollapsed)
        XCTAssertEqual(expanded.width, 240)

        // Dragging below 96pt snaps to collapsed 72pt
        let collapsed = LuxSidebarResizeLogic.computeMainDrag(
            startWidth: 156,
            startCollapsed: false,
            translationX: -70,
            isRTL: false,
            tokens: sb
        )
        XCTAssertTrue(collapsed.isCollapsed)
        XCTAssertEqual(collapsed.width, 72)

        // RTL mirrors drag direction (negative X widens sidebar in RTL)
        let rtlExpanded = LuxSidebarResizeLogic.computeMainDrag(
            startWidth: 156,
            startCollapsed: false,
            translationX: -40,
            isRTL: true,
            tokens: sb
        )
        XCTAssertFalse(rtlExpanded.isCollapsed)
        XCTAssertEqual(rtlExpanded.width, 196)

        // Settings sidebar clamps to [156, 260] and mirrors in RTL
        let settingsLTR = LuxSidebarResizeLogic.computeSettingsDrag(
            startWidth: 184,
            translationX: 120,
            isRTL: false,
            tokens: sb
        )
        XCTAssertEqual(settingsLTR, 260)

        let settingsRTL = LuxSidebarResizeLogic.computeSettingsDrag(
            startWidth: 184,
            translationX: 60,
            isRTL: true,
            tokens: sb
        )
        XCTAssertEqual(settingsRTL, 156)
    }

    func testSwitchKnobOffsetMirrorsInRTL() {
        let sw = LuxTheme.dark.components.switchControl
        let ltrOn = LuxSwitch.knobOffsetX(
            isOn: true,
            isRTL: false,
            trackWidth: sw.standardWidth,
            knobSize: sw.standardKnob,
            inset: sw.knobInset
        )
        let ltrOff = LuxSwitch.knobOffsetX(
            isOn: false,
            isRTL: false,
            trackWidth: sw.standardWidth,
            knobSize: sw.standardKnob,
            inset: sw.knobInset
        )
        let rtlOn = LuxSwitch.knobOffsetX(
            isOn: true,
            isRTL: true,
            trackWidth: sw.standardWidth,
            knobSize: sw.standardKnob,
            inset: sw.knobInset
        )
        XCTAssertEqual(ltrOn, 8, accuracy: 0.001)
        XCTAssertEqual(ltrOff, -8, accuracy: 0.001)
        XCTAssertEqual(rtlOn, -8, accuracy: 0.001)
    }

    func testSemanticGreenSwitchAlwaysUsesPureWhiteKnob() {
        for theme in [LuxTheme.dark, LuxTheme.light] {
            let sw = theme.components.switchControl
            let green = LuxSwitch.onColorTokens(isSemanticGreen: true, switchTokens: sw)
            let mono = LuxSwitch.onColorTokens(isSemanticGreen: false, switchTokens: sw)

            XCTAssertEqual(green.knob.hexString, "#FFFFFF")
            XCTAssertEqual(green.knob.alpha, 1.0, accuracy: 0.0001)
            XCTAssertEqual(green.knob, LuxPalette.semanticGreenOnKnob)
            XCTAssertEqual(green.track, theme.palette.statusSuccess)
            XCTAssertEqual(green.track.hexString, theme.palette.resolvedTheme.isDark ? "#30D158" : "#248A3D")
            XCTAssertEqual(mono.track, sw.onTrack)
            XCTAssertEqual(mono.knob, sw.onKnob)
        }
    }

    func testMacSemanticSidebarTintAndTrafficLightInset() {
        XCTAssertEqual(LuxPalette.macTrafficLightTopInset, 38)
        XCTAssertEqual(LuxPalette.macSidebarTint(for: .dark).hexString, "#111111")
        XCTAssertEqual(LuxPalette.macSidebarTint(for: .light).hexString, "#F6F7F9")
        XCTAssertEqual(LuxPalette.macSidebarTint(for: .dark).alpha, LuxMetrics.macSidebarTintOpacity, accuracy: 0.0001)
        XCTAssertEqual(LuxPalette.macSidebarTint(for: .light).alpha, LuxMetrics.macSidebarTintOpacity, accuracy: 0.0001)
    }

    #if os(macOS)
    @MainActor
    func testMacWindowChromeConfiguratorAppliesFullBleedFlags() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "LuxUI Test"
        window.isMovableByWindowBackground = true
        XCTAssertFalse(window.styleMask.contains(.fullSizeContentView))

        LuxMacWindowChromeConfigurator.apply(to: window)

        XCTAssertTrue(LuxMacWindowChromeConfigurator.isApplied(to: window))
        XCTAssertTrue(window.styleMask.contains(.fullSizeContentView))
        XCTAssertEqual(window.titleVisibility, .hidden)
        XCTAssertTrue(window.titlebarAppearsTransparent)
        XCTAssertNil(window.toolbar)
        XCTAssertFalse(window.isMovableByWindowBackground)

        let bridge = LuxMacWindowChromeNSView()
        window.contentView?.addSubview(bridge)
        XCTAssertTrue(LuxMacWindowChromeConfigurator.isApplied(to: window))
    }
    #endif

    func testJvsBaiZe380msMotionKeyframesAndRestingIdentity() {
        let spec = LuxBeastVectorSpec.jvs
        XCTAssertEqual(spec.duration, 0.38, accuracy: 0.0001)

        // Resting frames (start & end) MUST equal identity (exact official icon)
        XCTAssertEqual(LuxBeastMotionEvaluator.evaluate(spec: spec, role: .primary, elapsed: 0), .identity)
        XCTAssertEqual(LuxBeastMotionEvaluator.evaluate(spec: spec, role: .primary, elapsed: 0.38), .identity)
        XCTAssertEqual(LuxBeastMotionEvaluator.evaluate(spec: spec, role: .secondaryAccent, elapsed: 0), .identity)
        XCTAssertEqual(LuxBeastMotionEvaluator.evaluate(spec: spec, role: .secondaryAccent, elapsed: 0.38), .identity)

        // Primary peak at 34% of 380ms: rotate -4deg, translateY -4
        let peakPrimary = LuxBeastMotionEvaluator.evaluate(spec: spec, role: .primary, elapsed: 0.34 * 0.38)
        XCTAssertEqual(peakPrimary.rotationDegrees, -4.0, accuracy: 0.05)
        XCTAssertEqual(peakPrimary.translateY, -4.0, accuracy: 0.05)

        // Secondary mane stays at identity during 30ms delay, then lifts positively
        let duringDelay = LuxBeastMotionEvaluator.evaluate(spec: spec, role: .secondaryAccent, elapsed: 0.020)
        XCTAssertEqual(duringDelay, .identity)
        let manePeakTime = spec.secondaryDelay + 0.36 * (spec.duration - spec.secondaryDelay)
        let peakMane = LuxBeastMotionEvaluator.evaluate(spec: spec, role: .secondaryAccent, elapsed: manePeakTime)
        XCTAssertGreaterThan(peakMane.rotationDegrees, 5.5)
        XCTAssertGreaterThan(peakMane.scaleX, 1.02)
    }

    @MainActor
    func testBeastMotionDriverThrottleAndReduceMotion() {
        let driver = LuxBeastMotionDriver(throttleInterval: 1.2)
        let baseDate = Date(timeIntervalSince1970: 1_000)

        // Reduce motion silently bypasses animation
        XCTAssertFalse(driver.trigger(spec: .jvs, now: baseDate, reduceMotion: true))
        XCTAssertFalse(driver.isPlaying)

        // Normal trigger succeeds, immediate repeat within 1.2s is throttled
        XCTAssertTrue(driver.trigger(spec: .jvs, now: baseDate, reduceMotion: false))
        XCTAssertTrue(driver.isPlaying)
        XCTAssertFalse(driver.trigger(spec: .jvs, now: baseDate.addingTimeInterval(0.5), reduceMotion: false))

        driver.stopImmediately()
        XCTAssertFalse(driver.isPlaying)
        XCTAssertEqual(driver.elapsed, 0)

        // Outside throttle window succeeds again
        XCTAssertTrue(driver.trigger(spec: .jvs, now: baseDate.addingTimeInterval(1.25), reduceMotion: false))
        driver.stopImmediately()
    }

    @MainActor
    func testIOSNeutralChromeHasZeroSystemBlue() {
        let lightTint = LuxIOSChromeAppearance.neutralTint(for: .light)
        let darkTint = LuxIOSChromeAppearance.neutralTint(for: .dark)
        XCTAssertEqual(lightTint.hexString, "#0F1115")
        XCTAssertEqual(darkTint.hexString, "#F5F5F5")
        XCTAssertNotEqual(lightTint.hexString, "#007AFF")
        XCTAssertNotEqual(darkTint.hexString, "#007AFF")
    }

    #if os(macOS)
    func testHeadlessDockIconRendererZeroFlashConsistency() {
        for resolved in LuxResolvedTheme.allCases {
            let staticImg = LuxDockIconRenderer.renderCGImage(
                beast: .jvs,
                resolvedTheme: resolved,
                elapsed: 0,
                pixelSize: 128
            )
            let midImg = LuxDockIconRenderer.renderCGImage(
                beast: .jvs,
                resolvedTheme: resolved,
                elapsed: 0.14,
                pixelSize: 128
            )
            XCTAssertNotNil(staticImg)
            XCTAssertNotNil(midImg)

            // Sample tile corner interior pixel (26, 26) — background must match resolvedTheme identically
            let staticPixel = sampleRGB(staticImg!, x: 26, y: 26)
            let midPixel = sampleRGB(midImg!, x: 26, y: 26)
            XCTAssertEqual(staticPixel.r, midPixel.r)
            XCTAssertEqual(staticPixel.g, midPixel.g)
            XCTAssertEqual(staticPixel.b, midPixel.b)

            if resolved.isDark {
                XCTAssertLessThan(staticPixel.r, 40, "Dark dock tile should stay dark obsidian")
            } else {
                XCTAssertGreaterThan(staticPixel.r, 230, "Light dock tile should stay porcelain light")
            }
        }
    }

    func testSingleInstanceLockEnforcesExclusivity() {
        let id = "lux.test.lock.\(UUID().uuidString)"
        let lockA = LuxSingleInstanceLock(identifier: id)
        let lockB = LuxSingleInstanceLock(identifier: id)

        XCTAssertTrue(lockA.acquire())
        XCTAssertFalse(lockB.acquire())
        lockA.release()
        XCTAssertTrue(lockB.acquire())
        lockB.release()
    }

    private func sampleRGB(_ image: CGImage, x: Int, y: Int) -> (r: UInt8, g: UInt8, b: UInt8) {
        var pixel: [UInt8] = [0, 0, 0, 0]
        let space = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: &pixel,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: space,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return (0, 0, 0)
        }
        ctx.draw(image, in: CGRect(x: -x, y: -(image.height - 1 - y), width: image.width, height: image.height))
        return (pixel[0], pixel[1], pixel[2])
    }
    #endif
}
