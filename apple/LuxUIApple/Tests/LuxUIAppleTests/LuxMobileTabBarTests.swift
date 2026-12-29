// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import CoreGraphics
import LuxCore
import LuxTokens
import XCTest

final class LuxMobileTabBarTests: XCTestCase {
    func testMobileTabBarIconOpticalSizeLockedTo21ptInside22ptFrame() {
        XCTAssertEqual(LuxMetrics.mobileTabIconOpticalSize, 21)
        XCTAssertEqual(LuxMetrics.mobileTabIconFrameSize, 22)
        XCTAssertGreaterThanOrEqual(LuxMetrics.mobileTabIconOpticalSize, 21)
        XCTAssertLessThanOrEqual(LuxMetrics.mobileTabIconOpticalSize, 22)
        XCTAssertGreaterThanOrEqual(LuxMetrics.mobileTabIconFrameSize, 21)
        XCTAssertLessThanOrEqual(LuxMetrics.mobileTabIconFrameSize, 22)
    }

    func testMobileTabBarTypographyAndHeightTokens() {
        XCTAssertEqual(LuxMetrics.mobileTabLabelFontSize, 10.5)
        XCTAssertEqual(LuxMetrics.mobileTabSymbolFontSize, 20)
        XCTAssertEqual(LuxMetrics.mobileTabItemSpacing, 3)
        XCTAssertEqual(LuxMetrics.mobileTabBarHeight, 50)
    }

    func testMobileTabItemCarriesOptionalSystemIconAndSVGPath() {
        let symbolOnly = LuxMobileTabItem(id: "home", label: "首页", systemIcon: "house")
        XCTAssertEqual(symbolOnly.systemIcon, "house")
        XCTAssertNil(symbolOnly.svgPath)

        let vectorOnly = LuxMobileTabItem(id: "mesh", label: "网络", svgPath: "M0 0L10 10")
        XCTAssertEqual(vectorOnly.svgPath, "M0 0L10 10")
        XCTAssertNil(vectorOnly.systemIcon)

        XCTAssertEqual(vectorOnly.id, "mesh")
        XCTAssertEqual(vectorOnly.label, "网络")
    }

    func testTabBarBackgroundAndTintsArePureNeutralThemeColors() {
        let theme = LuxTheme.dark
        XCTAssertEqual(theme.palette.bgSidebar.hexString, "#111111")
        XCTAssertEqual(theme.palette.textPrimary.hexString, "#F5F5F5")
        XCTAssertEqual(theme.palette.textMuted.hexString, "#888888")
        XCTAssertNotEqual(theme.palette.bgSidebar.hexString, "#007AFF")
        XCTAssertNotEqual(theme.palette.textPrimary.hexString, "#007AFF")
        XCTAssertNotEqual(theme.palette.textMuted.hexString, "#007AFF")
    }

    func testSVGPathIconParsesIntoBoundedGeometry() {
        let path = LuxSVGPathParser.cgPath(from: "M4 4L20 4L20 20L4 20Z")
        let bounds = path.boundingBox
        XCTAssertEqual(bounds.width, 16, accuracy: 0.001)
        XCTAssertEqual(bounds.height, 16, accuracy: 0.001)
    }

    func testVectorIconScalesSVGPathIntoRequestedOpticalSize() {
        let svgPath = "M4 4L20 4L20 20L4 20Z"
        let base = LuxSVGPathParser.cgPath(from: svgPath)
        XCTAssertEqual(base.boundingBox.width, 16, accuracy: 0.001)

        // The 24-unit viewBox path must scale down into the 21pt optical size
        // instead of being clipped by the 21pt frame.
        let scale = LuxMetrics.mobileTabIconOpticalSize / LuxMetrics.mobileTabSVGViewBoxSize
        var transform = CGAffineTransform(scaleX: scale, y: scale)
        let scaled = base.copy(using: &transform)
        XCTAssertNotNil(scaled)
        XCTAssertEqual(scaled?.boundingBox.width ?? 0, 14, accuracy: 0.001)
        XCTAssertLessThanOrEqual(
            scaled?.boundingBox.width ?? .infinity,
            LuxMetrics.mobileTabIconOpticalSize
        )
    }

    func testVectorIconInkFitsInsideTheOpticalSizeRatherThanBeingClipped() {
        // A 24-unit path must land fully inside a 21pt frame (offset 4 -> 3.5pt).
        let svgPath = "M4 4L20 4L20 20L4 20Z"
        let base = LuxSVGPathParser.cgPath(from: svgPath)
        let scale = LuxMetrics.mobileTabIconOpticalSize / LuxMetrics.mobileTabSVGViewBoxSize
        var transform = CGAffineTransform(scaleX: scale, y: scale)
        let scaled = base.copy(using: &transform)
        let bounds = scaled?.boundingBox ?? .zero

        XCTAssertGreaterThanOrEqual(bounds.minX, 0)
        XCTAssertGreaterThanOrEqual(bounds.minY, 0)
        XCTAssertLessThanOrEqual(bounds.maxX, LuxMetrics.mobileTabIconOpticalSize)
        XCTAssertLessThanOrEqual(bounds.maxY, LuxMetrics.mobileTabIconOpticalSize)
    }
}
