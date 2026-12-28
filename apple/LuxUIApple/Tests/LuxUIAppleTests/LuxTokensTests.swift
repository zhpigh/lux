// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import CoreGraphics
import LuxTokens
import XCTest

final class LuxTokensTests: XCTestCase {
    func testDarkPaletteMatchesSSOT() {
        let p = LuxPalette.dark
        XCTAssertEqual(p.bgCanvas.hexString, "#0A0A0A")
        XCTAssertEqual(p.bgCanvas.alpha, 1.0, accuracy: 0.0001)
        XCTAssertEqual(p.bgSidebar.hexString, "#111111")
        XCTAssertEqual(p.bgCard.hexString, "#161616")
        XCTAssertEqual(p.bgCard2.hexString, "#1F1F1F")
        XCTAssertEqual(p.bgBtnHover.hexString, "#2A2A2A")
        XCTAssertEqual(p.bgTrack.hexString, "#0E0E0E")
        XCTAssertEqual(p.bgExpand.hexString, "#0E0E0E")
        XCTAssertEqual(p.bgElevated.hexString, "#222224")
        XCTAssertEqual(p.bgPopMenu.hexString, "#222224")
        XCTAssertEqual(p.bgPopMenu.alpha, 1.0, accuracy: 0.0001)
        XCTAssertEqual(p.segThumb.hexString, "#2A2A2A")

        XCTAssertEqual(p.textPrimary.hexString, "#F5F5F5")
        XCTAssertEqual(p.textSecondary.hexString, "#B5B5B5")
        XCTAssertEqual(p.textMuted.hexString, "#888888")

        XCTAssertEqual(p.border.alpha, 0.11, accuracy: 0.0001)
        XCTAssertEqual(p.borderStrong.alpha, 0.17, accuracy: 0.0001)
        XCTAssertEqual(p.segBorder.alpha, 0.08, accuracy: 0.0001)
        XCTAssertEqual(p.cardCatchlight.alpha, 0.06, accuracy: 0.0001)
        XCTAssertEqual(p.navHover.alpha, 0.06, accuracy: 0.0001)
        XCTAssertEqual(p.navActive.alpha, 0.11, accuracy: 0.0001)

        XCTAssertEqual(p.switchOffTrack.alpha, 0.22, accuracy: 0.0001)
        XCTAssertEqual(p.switchOffKnob.hexString, "#9A9A9A")
        XCTAssertEqual(p.pillActive.hexString, "#F5F5F5")
        XCTAssertEqual(p.pillActiveText.hexString, "#0A0A0A")

        XCTAssertEqual(p.statusSuccess.hexString, "#30D158")
        XCTAssertEqual(p.statusInfo.hexString, "#64D2FF")
        XCTAssertEqual(p.statusWarning.hexString, "#FFD60A")
        XCTAssertEqual(p.statusDanger.hexString, "#FF453A")

        // Verify dark neutral surfaces and typography have zero cool-blue tint (|B - R| <= 1)
        let neutralTokens = [
            p.bgCanvas, p.bgSidebar, p.bgCard, p.bgCard2, p.bgTrack,
            p.segThumb, p.textPrimary, p.textSecondary, p.textMuted, p.switchOffKnob,
        ]
        for token in neutralTokens {
            XCTAssertLessThanOrEqual(abs(Int(token.blue) - Int(token.red)), 1, "Cool-blue drift in \(token.hexString)")
        }
    }

    func testLightPaletteMatchesSSOT() {
        let p = LuxPalette.light
        XCTAssertEqual(p.bgCanvas.hexString, "#FAFAFB")
        XCTAssertEqual(p.bgMobileGroupedCanvas.hexString, "#F7F7F9")
        XCTAssertEqual(p.bgSidebar.hexString, "#F6F7F9")
        XCTAssertEqual(p.bgCard.hexString, "#FFFFFF")
        XCTAssertEqual(p.bgPopMenu.hexString, "#FFFFFF")
        XCTAssertEqual(p.bgPopMenu.alpha, 1.0, accuracy: 0.0001)
        XCTAssertEqual(p.bgCard2.hexString, "#F4F5F8")
        XCTAssertEqual(p.bgExpand.hexString, "#F5F6F8")
        XCTAssertEqual(p.bgTrack.hexString, "#ECEEF2")
        XCTAssertEqual(p.segThumb.hexString, "#FFFFFF")

        XCTAssertEqual(p.textPrimary.hexString, "#0F1115")
        XCTAssertEqual(p.textSecondary.hexString, "#454B54")
        XCTAssertEqual(p.textMuted.hexString, "#68707C")

        XCTAssertEqual(p.border.alpha, 0.095, accuracy: 0.0001)
        XCTAssertEqual(p.borderStrong.alpha, 0.145, accuracy: 0.0001)
        XCTAssertEqual(p.segBorder.alpha, 0.07, accuracy: 0.0001)
        XCTAssertEqual(p.navHover.alpha, 0.045, accuracy: 0.0001)
        XCTAssertEqual(p.navActive.alpha, 0.08, accuracy: 0.0001)

        XCTAssertEqual(p.switchOffTrack.alpha, 0.18, accuracy: 0.0001)
        XCTAssertEqual(p.switchOffKnob.hexString, "#FFFFFF")
        XCTAssertEqual(p.pillActive.hexString, "#111318")
        XCTAssertEqual(p.pillActiveText.hexString, "#FFFFFF")

        XCTAssertEqual(p.statusSuccess.hexString, "#248A3D")
        XCTAssertEqual(p.statusInfo.hexString, "#0071E3")
        XCTAssertEqual(p.statusWarning.hexString, "#B25000")
        XCTAssertEqual(p.statusDanger.hexString, "#D70015")
    }

    func testHighContrastPalettesHaveStrongerBordersAndPureContrast() {
        let hcDark = LuxPalette.resolve(theme: .dark, contrast: .highContrast)
        let hcLight = LuxPalette.resolve(theme: .light, contrast: .highContrast)

        XCTAssertEqual(hcDark.bgCanvas.hexString, "#000000")
        XCTAssertEqual(hcDark.textPrimary.hexString, "#FFFFFF")
        XCTAssertGreaterThan(hcDark.border.alpha, LuxPalette.dark.border.alpha * 2.5)

        XCTAssertEqual(hcLight.bgCanvas.hexString, "#FFFFFF")
        XCTAssertEqual(hcLight.textPrimary.hexString, "#000000")
        XCTAssertGreaterThan(hcLight.border.alpha, LuxPalette.light.border.alpha * 2.5)
    }

    func testComponentMetricsAndMaterialsMatchSSOT() {
        let darkTheme = LuxTheme.dark
        let lightTheme = LuxTheme.light

        // Sidebar & Settings Sidebar dimensions
        XCTAssertEqual(darkTheme.components.sidebar.expandedWidth, 156)
        XCTAssertEqual(darkTheme.components.sidebar.minWidth, 118)
        XCTAssertEqual(darkTheme.components.sidebar.maxWidth, 240)
        XCTAssertEqual(darkTheme.components.sidebar.collapseSnapThreshold, 96)
        XCTAssertEqual(darkTheme.components.sidebar.collapsedWidth, 72)
        XCTAssertEqual(darkTheme.components.sidebar.settingsDefaultWidth, 184)
        XCTAssertEqual(darkTheme.components.sidebar.settingsMinWidth, 156)
        XCTAssertEqual(darkTheme.components.sidebar.settingsMaxWidth, 260)
        XCTAssertEqual(darkTheme.components.sidebar.resizerHitWidth, 6)
        XCTAssertEqual(darkTheme.components.sidebar.navItemHeight, 36)

        // Segmented control: 28pt + 0.5pt outer border (0.08/0.07) + 0pt inner thumb border
        XCTAssertEqual(darkTheme.components.segmented.height, 28)
        XCTAssertEqual(darkTheme.components.segmented.padding, 2)
        XCTAssertEqual(darkTheme.components.segmented.gap, 2)
        XCTAssertEqual(darkTheme.components.segmented.outerCornerRadius, 7)
        XCTAssertEqual(darkTheme.components.segmented.thumbCornerRadius, 5)
        XCTAssertEqual(darkTheme.components.segmented.outerBorderRetinaWidth, 0.5)
        XCTAssertEqual(darkTheme.components.segmented.thumbBorderWidth, 0)
        XCTAssertEqual(darkTheme.components.segmented.outerBorder.alpha, 0.08, accuracy: 0.0001)
        XCTAssertEqual(lightTheme.components.segmented.outerBorder.alpha, 0.07, accuracy: 0.0001)

        // Buttons & Icons
        XCTAssertEqual(darkTheme.components.button.xsHeight, 24)
        XCTAssertEqual(darkTheme.components.button.smHeight, 28)
        XCTAssertEqual(darkTheme.components.button.mdHeight, 32)
        XCTAssertEqual(darkTheme.components.button.iconButtonSize, 28)
        XCTAssertEqual(darkTheme.components.icon.sidebarSize, 18)
        XCTAssertEqual(darkTheme.components.icon.collapsedThemeSize, 17)

        // Switches
        XCTAssertEqual(darkTheme.components.switchControl.standardWidth, 36)
        XCTAssertEqual(darkTheme.components.switchControl.standardHeight, 20)
        XCTAssertEqual(darkTheme.components.switchControl.standardKnob, 16)
        XCTAssertEqual(darkTheme.components.switchControl.compactWidth, 28)
        XCTAssertEqual(darkTheme.components.switchControl.compactHeight, 16)
        XCTAssertEqual(darkTheme.components.switchControl.compactKnob, 12)
        XCTAssertEqual(darkTheme.components.switchControl.offKnob.hexString, "#9A9A9A")

        // Materials contract (vibrancy sidebar vs strictly opaque canvas & overlays)
        XCTAssertEqual(darkTheme.materials.mainSidebar, .nativeSidebarVibrancy)
        XCTAssertEqual(darkTheme.materials.settingsSidebar, .nativeSidebarVibrancy)
        XCTAssertEqual(darkTheme.materials.mainCanvas, .opaqueSolid)
        XCTAssertEqual(darkTheme.materials.card, .opaqueSolid)
        XCTAssertEqual(darkTheme.materials.popMenu, .opaqueSolid)
        XCTAssertEqual(darkTheme.materials.modal, .opaqueSolid)
        XCTAssertEqual(darkTheme.materials.toast, .opaqueSolid)
        XCTAssertFalse(darkTheme.materials.popMenu.allowsBackdropBlur)
        XCTAssertEqual(darkTheme.materials.popMenu.requiredOpacity, 1.0, accuracy: 0.0001)
    }

    func testPhysicalPixelHairlineCalculation() {
        XCTAssertEqual(LuxHairline.physicalPixel(forScale: 1.0), 1.0, accuracy: 0.0001)
        XCTAssertEqual(LuxHairline.physicalPixel(forScale: 2.0), 0.5, accuracy: 0.0001)
        XCTAssertEqual(LuxHairline.physicalPixel(forScale: 3.0), 1.0 / 3.0, accuracy: 0.0001)

        XCTAssertEqual(LuxHairline.retinaHairline(forScale: 1.0), 1.0, accuracy: 0.0001)
        XCTAssertEqual(LuxHairline.retinaHairline(forScale: 2.0), 0.5, accuracy: 0.0001)
        XCTAssertEqual(LuxHairline.retinaHairline(forScale: 3.0), 0.5, accuracy: 0.0001)
        XCTAssertEqual(LuxHairline.retinaHairline(forScale: 2.0, contrast: .highContrast), 1.0, accuracy: 0.0001)
    }

    func testAppearanceModeLabelsAndCycleOrder() {
        XCTAssertEqual(LuxAppearanceMode.system.localizedLabel, "系统")
        XCTAssertEqual(LuxAppearanceMode.light.localizedLabel, "浅色")
        XCTAssertEqual(LuxAppearanceMode.dark.localizedLabel, "深色")
        XCTAssertEqual(LuxAppearanceMode.system.nextCycleMode, .light)
        XCTAssertEqual(LuxAppearanceMode.light.nextCycleMode, .dark)
        XCTAssertEqual(LuxAppearanceMode.dark.nextCycleMode, .system)
    }

    func testAllSevenOfficialBeastVectorsParseIntoValidPaths() {
        XCTAssertEqual(LuxBeastKind.allCases.count, 7)
        for kind in LuxBeastKind.allCases {
            let spec = LuxBeastVectorSpec.spec(for: kind)
            XCTAssertEqual(spec.viewBoxSize, 512)
            XCTAssertFalse(spec.layers.isEmpty, "No layers for \(kind.rawValue)")
            for layer in spec.layers {
                let path = LuxSVGPathParser.cgPath(from: layer.pathData)
                XCTAssertFalse(path.isEmpty, "Empty parsed path for \(kind.rawValue)")
                let bounds = path.boundingBoxOfPath
                XCTAssertGreaterThan(bounds.width, 40)
                XCTAssertGreaterThan(bounds.height, 40)
                XCTAssertGreaterThanOrEqual(bounds.minX, 0)
                XCTAssertLessThanOrEqual(bounds.maxX, 512)
                XCTAssertGreaterThanOrEqual(bounds.minY, 0)
                XCTAssertLessThanOrEqual(bounds.maxY, 512)
            }
        }
    }
}
