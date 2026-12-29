// SPDX-License-Identifier: MIT OR Apache-2.0

import XCTest
@testable import LuxUISuite

final class LuxPhoneSettingsTests: XCTestCase {
    func testPhoneCompactModeSelectsPhoneLayoutAndRegularSelectsSplitView() {
        XCTAssertEqual(LuxSettingsShellMode.resolve(isCompact: true), .phone)
        XCTAssertEqual(LuxSettingsShellMode.resolve(isCompact: false), .splitView)
    }

    func testPhoneSettingsRowMetricsMatchAndroidDesignContract() {
        XCTAssertEqual(LuxSuiteTokens.Metrics.phoneSettingsRowMinHeight, 52)
        XCTAssertEqual(LuxSuiteTokens.Metrics.phoneSettingsIconSize, 18)
        XCTAssertEqual(LuxSuiteTokens.Metrics.phoneSettingsTitleSize, 15)
        XCTAssertEqual(LuxSuiteTokens.Metrics.phoneSettingsChevronSize, 13)
        XCTAssertEqual(LuxSuiteTokens.Metrics.phoneSettingsSeparatorInset, 48)
        XCTAssertEqual(LuxSuiteTokens.Radius.lg, 16)
        XCTAssertEqual(LuxSuiteTokens.Border.hairlineRetina, 0.5)
    }

    func testPhoneSettingsCanonicalSectionOrderMatchesAndroidShell() {
        let ordered = LuxPhoneSettingsOrder.sections(from: [
            .general, .aiModels, .mcpCli, .permissions, .opLog, .advanced, .about
        ])
        XCTAssertEqual(
            ordered.map(\.id),
            ["general", "ai", "mcp", "permissions", "logs", "advanced", "about"]
        )
        XCTAssertEqual(
            ordered.map(\.title),
            ["通用", "AI 与模型", "MCP 与 CLI", "系统权限", "操作日志", "高级", "关于"]
        )
    }

    func testAppSpecificModuleSectionSitsBetweenGeneralAndAIOnPhone() {
        let ordered = LuxPhoneSettingsOrder.sections(from: [
            .general, .productModule(id: "video", title: "视频"), .aiModels, .about
        ])
        XCTAssertEqual(ordered.map(\.id), ["general", "module.video", "ai", "about"])
    }

    func testAppSpecificModuleSectionLeadsWhenGeneralIsAbsent() {
        let ordered = LuxPhoneSettingsOrder.sections(from: [
            .productModule(id: "video", title: "视频"), .aiModels
        ])
        XCTAssertEqual(ordered.map(\.id), ["module.video", "ai"])
    }

    func testPhoneSettingsGroupedCanvasIsPureNeutral() {
        XCTAssertEqual(LuxSuiteTokens.light.bgCanvasGroupedMobile, LuxRGBA(hex: 0xF7F7F9))
        XCTAssertEqual(LuxSuiteTokens.dark.bgCanvasGroupedMobile, LuxRGBA(hex: 0x0A0A0A))
        XCTAssertNotEqual(LuxSuiteTokens.light.bgCanvasGroupedMobile, LuxRGBA(hex: 0x007AFF))
    }
}
