// SPDX-License-Identifier: MIT OR Apache-2.0
// Comprehensive Unit Tests for LuxUI v2.0 (Tokens, 4D Env, SVG Path Parser + Arcs + 195 Icons,
// 30 Locales + RTL + BiDi, 22 Components, 3 Device Shells, 7 Settings Pages, Orb, Dynamic Island, Watch/TV).

import CoreGraphics
import LuxCore
import LuxShowcase
import LuxSuite
import LuxTokens
import LuxTV
import LuxWatch
import SwiftUI
import XCTest

final class LuxUITests: XCTestCase {
    func testFivePalettesAndMandatoryOpaqueOverlays() {
        XCTAssertEqual(LuxTokens.dark.bgCanvas.argb, 0xFF0A0A0A)
        XCTAssertEqual(LuxTokens.dark.bgElevated.argb, 0xFF222224)
        XCTAssertEqual(LuxTokens.light.bgCanvas.argb, 0xFFFAFAFB)
        XCTAssertEqual(LuxTokens.light.bgElevated.argb, 0xFFFFFFFF)
        XCTAssertEqual(LuxTokens.darkHighContrast.bgCanvas.argb, 0xFF000000)
        XCTAssertEqual(LuxTokens.lightHighContrast.bgCanvas.argb, 0xFFFFFFFF)
        XCTAssertEqual(LuxTokens.oledWatch.bgCanvas.argb, 0xFF000000)

        XCTAssertEqual(LuxMaterials.minOpaqueOpacity, 1.0)
        XCTAssertEqual(LuxMaterials.minAncestorOpacity, 1.0)
        XCTAssertFalse(LuxMaterials.allowBackdropBlurOnOpaque)

        for comp in LuxMaterials.mandatoryOpaqueComponents {
            let darkStyle = LuxTokens.style(for: comp, theme: .dark)
            let lightStyle = LuxTokens.style(for: comp, theme: .light)
            XCTAssertEqual(darkStyle.bg.a, 1.0, "Dark \(comp) must be 100% opaque")
            XCTAssertEqual(lightStyle.bg.a, 1.0, "Light \(comp) must be 100% opaque")
        }
    }

    func testFourOrthogonalEnvironmentAxes() {
        let darkHC = LuxThemeEnv(themeMode: .dark, contrastMode: .high)
        XCTAssertEqual(darkHC.resolvedTheme, .darkHighContrast)

        let oled = LuxThemeEnv(themeMode: .dark, surfaceProfile: .oledBlack)
        XCTAssertEqual(oled.resolvedTheme, .oledWatch)

        XCTAssertEqual(LuxHairline.strokeWidth(displayScale: 2.0, contrast: .standard), 0.5)
        XCTAssertEqual(LuxHairline.strokeWidth(displayScale: 1.0, contrast: .standard), 1.0)
        XCTAssertEqual(LuxHairline.strokeWidth(displayScale: 2.0, contrast: .high), 1.5)
        XCTAssertEqual(LuxHairline.strokeWidth(displayScale: 2.0, surfaceProfile: .livingRoomDark), 1.0)

        let arEnv = LuxLocaleEnv(localeCode: "ar")
        XCTAssertTrue(arEnv.isRTL)
        XCTAssertEqual(arEnv.layoutDirection, .rightToLeft)
        XCTAssertEqual(arEnv.bidiIsolateLtr("14.6 MB/s"), "\u{2066}14.6 MB/s\u{2069}")

        let zhAlias = LuxLocaleEnv(localeCode: "zh-CN")
        XCTAssertEqual(zhAlias.effectiveCode, "zh-Hans")
        XCTAssertFalse(zhAlias.isRTL)
        XCTAssertEqual(LuxLocaleCatalog.all.count, 30)

        let tabletWide = LuxDeviceEnv.tablet(width: 1024, height: 768)
        XCTAssertTrue(tabletWide.isTabletMasterDetailSplit)
        let tabletNarrow = LuxDeviceEnv.tablet(width: 740, height: 1024)
        XCTAssertFalse(tabletNarrow.isTabletMasterDetailSplit)
    }

    func testSvgPathParserAllCommandsAnd195Icons() {
        XCTAssertEqual(LuxIconCatalog.totalCount, 251)
        // Verify elliptical arcs (A/a) produce valid non-empty bounding boxes
        let globeIcon = LuxIconCatalog.uiGlobe
        for p in globeIcon.paths {
            let cg = LuxSVGPathParser.cgPath(from: p.d)
            XCTAssertFalse(cg.isEmpty)
            XCTAssertGreaterThan(cg.boundingBox.width, 0)
        }

        // Verify directional icons have mirrorInRtl == true while brands/flags have false
        XCTAssertTrue(LuxIconCatalog.uiBack.mirrorInRtl)
        XCTAssertTrue(LuxIconCatalog.uiChevronRight.mirrorInRtl)
        XCTAssertTrue(LuxIconCatalog.uiSidebarCollapse.mirrorInRtl)
        XCTAssertFalse(LuxIconCatalog.jvsMarkMono.mirrorInRtl)
        XCTAssertFalse(LuxIconCatalog.flagJp.mirrorInRtl)

        // Verify multi-color flag hex parsing
        XCTAssertEqual(LuxViewBox.parse(LuxIconCatalog.flagJp.viewBox), LuxViewBox(minX: 0, minY: 0, width: 24, height: 16))
        XCTAssertNotNil(LuxRgba.parseHex(LuxIconCatalog.flagJp.paths[1].colorHex ?? ""))

        // Verify all 8 spirit brands resolve from catalog
        for spirit in LuxSpiritKind.allCases {
            XCTAssertNotNil(LuxIconCatalog.icon(named: spirit.markIconKey))
            XCTAssertNotNil(LuxIconCatalog.icon(named: spirit.trayIconKey))
        }
    }

    func testDualSemanticSwitchAndRtlOffset() {
        let dark = LuxTokens.dark
        let light = LuxTokens.light

        let darkMono = LuxSwitch.resolvedColors(isOn: true, tone: .monochrome, palette: dark)
        XCTAssertEqual(darkMono.track.argb, 0xFFF5F5F5)
        XCTAssertEqual(darkMono.knob.argb, 0xFF0A0A0A)

        let darkGreen = LuxSwitch.resolvedColors(isOn: true, tone: .semanticGreen, palette: dark)
        XCTAssertEqual(darkGreen.track.argb, 0xFF30D158)
        XCTAssertEqual(darkGreen.knob.argb, 0xFFFFFFFF)

        let lightGreen = LuxSwitch.resolvedColors(isOn: true, tone: .semanticGreen, palette: light)
        XCTAssertEqual(lightGreen.track.argb, 0xFF30D158)
        XCTAssertEqual(lightGreen.knob.argb, 0xFFFFFFFF)

        let ltrOn = LuxSwitch.knobOffsetX(isOn: true, isRTL: false, trackWidth: 36, knobSize: 16)
        let rtlOn = LuxSwitch.knobOffsetX(isOn: true, isRTL: true, trackWidth: 36, knobSize: 16)
        XCTAssertEqual(ltrOn, -rtlOn, accuracy: 0.001)
    }

    func testThreeDeviceDifferentiationAndAdaptivePrimitives() {
        // 1. Desktop sidebar drag + snap collapse + RTL negation
        let collapsed = LuxSidebarResizeLogic.computeMainDrag(
            startWidth: 156,
            startCollapsed: false,
            translationX: -70,
            isRTL: false
        )
        XCTAssertTrue(collapsed.isCollapsed)
        XCTAssertEqual(collapsed.width, 72)

        let rtlExpanded = LuxSidebarResizeLogic.computeMainDrag(
            startWidth: 156,
            startCollapsed: false,
            translationX: -40,
            isRTL: true
        )
        XCTAssertFalse(rtlExpanded.isCollapsed)
        XCTAssertEqual(rtlExpanded.width, 196)

        // 2. Tablet rail + Master-Detail breakpoint
        XCTAssertEqual(LuxFormFactors.Tablet.railWidth, 72)
        XCTAssertEqual(LuxTabletLayoutMode.resolve(viewportWidth: 900), .masterDetailSplit)
        XCTAssertEqual(LuxTabletLayoutMode.resolve(viewportWidth: 899), .compactPush)
        XCTAssertEqual(LuxAdaptiveMenuPresentation.resolve(for: .tablet), .tabletAnchoredPopover)
        XCTAssertEqual(LuxModalPresentationKind.desktopDialog.resolvedMaxWidth(for: .tablet), 540)

        // 3. Phone bottom bar + bottom sheet + settings layout
        XCTAssertEqual(LuxFormFactors.Phone.tabIconFrame, 22)
        XCTAssertEqual(LuxFormFactors.Phone.tabBarHeight, 52)
        XCTAssertEqual(LuxAdaptiveMenuPresentation.resolve(for: .phone), .phoneBottomSheet)
        XCTAssertEqual(LuxBottomSheetScrimBehavior.onScrimTap(keyboardHeight: 300), .blurKeyboardOnly)
        XCTAssertEqual(LuxBottomSheetScrimBehavior.onScrimTap(keyboardHeight: 0), .dismissSheet)
        XCTAssertEqual(LuxPhoneSettingsListView<EmptyView>.headerLayout, .backInTopBarAboveLargeTitle)
        XCTAssertEqual(LuxSettingsShellMode.resolve(formFactor: .phone), .phone)
        XCTAssertEqual(LuxSettingsShellMode.resolve(formFactor: .tablet), .splitView)
        XCTAssertEqual(LuxSettingsShellMode.resolve(formFactor: .desktop), .splitView)
    }

    @MainActor
    func testSettingsModelsOrbDynamicIslandAndPhase2Targets() {
        let ordered = LuxPhoneSettingsOrder.sections(from: [
            .about, .productModule(id: "net", titleKey: "settingsMcpCli", iconKey: "mesh"), .general, .aiModels,
        ])
        XCTAssertEqual(ordered.first, .general)
        if case .productModule(let id, _, _) = ordered[1] {
            XCTAssertEqual(id, "net")
        } else {
            XCTFail("Product module must appear directly after .general")
        }

        let perms = LuxPermissionsSettingsState(items: [
            LuxSystemPermissionItem(id: "1", title: "A", isGranted: true),
            LuxSystemPermissionItem(id: "2", title: "B", isGranted: false),
        ])
        XCTAssertEqual(perms.sortedItems.first?.id, "2")

        let orb = LuxFloatingOrbModel()
        XCTAssertFalse(orb.phase.requiresActiveAnimationDriver)
        XCTAssertTrue(orb.triggerWake(now: Date()))
        XCTAssertTrue(orb.phase.requiresActiveAnimationDriver)
        orb.returnToIdle()
        XCTAssertFalse(orb.phase.requiresActiveAnimationDriver)

        let islandCtrl = LuxDynamicIslandController(initialState: LuxShowcaseFixtures.islandState())
        islandCtrl.perform(.takeoverImmediate)
        XCTAssertEqual(islandCtrl.state.phase, .paused)
        XCTAssertEqual(islandCtrl.lastAction, .takeoverImmediate)

        let aiFixture = LuxShowcaseFixtures.aiState()
        let primaryAccount = aiFixture.providers.first?.accounts.first
        XCTAssertEqual(primaryAccount?.bottleneckQuota?.remainingPercent, 84)
        XCTAssertEqual(primaryAccount?.quotas.first?.remainingPercent, 84)

        let qr = LuxQrMatrix(payload: "lux://pair/test")
        XCTAssertEqual(qr.dimension, 21)
        XCTAssertTrue(qr.modules[0][0])

        let watchSpec = LuxWatchSurfaceSpec()
        XCTAssertEqual(watchSpec.palette.bgCanvas.argb, 0xFF000000)

        let tvSpec = LuxTVSurfaceSpec()
        let overscan = tvSpec.overscanMargin(for: CGSize(width: 1920, height: 1080))
        XCTAssertEqual(overscan.width, 96, accuracy: 0.1)
        XCTAssertEqual(overscan.height, 54, accuracy: 0.1)
    }

    #if os(macOS)
    @MainActor
    func testMacDockRendererAndWindowChrome() {
        let cg = LuxDockIconRenderer.renderCGImage(spirit: .jvs, theme: .dark, pixelSize: 256)
        XCTAssertNotNil(cg)
        XCTAssertEqual(cg?.width, 256)

        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        LuxMacWindowChromeConfigurator.apply(to: win, isRTL: true)
        XCTAssertTrue(LuxMacWindowChromeConfigurator.isApplied(to: win))
    }
    #endif
}
