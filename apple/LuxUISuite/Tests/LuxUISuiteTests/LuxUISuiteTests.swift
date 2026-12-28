// SPDX-License-Identifier: MIT OR Apache-2.0
// Unit tests covering Layer 0 tokens, all 7 universal settings models,
// 6-state Floating Orb & NSPanel NSWindowSharingNone, Dynamic Island Live Activity,
// and all 7-app native business slots.

import XCTest
import SwiftUI
@testable import LuxUISuite

final class LuxUISuiteTests: XCTestCase {

    // MARK: - Layer 0 Tokens & Metrics

    func testJvsPaletteExactValuesAndNeutralDarkSurfaces() {
        XCTAssertEqual(LuxSuiteTokens.dark.bgCanvas, LuxRGBA(hex: 0x0A0A0A))
        XCTAssertEqual(LuxSuiteTokens.dark.bgSidebar, LuxRGBA(hex: 0x111111))
        XCTAssertEqual(LuxSuiteTokens.dark.bgCard, LuxRGBA(hex: 0x161616))
        XCTAssertEqual(LuxSuiteTokens.dark.bgElevated, LuxRGBA(hex: 0x222224))
        XCTAssertEqual(LuxSuiteTokens.dark.textPrimary, LuxRGBA(hex: 0xF5F5F5))
        XCTAssertEqual(LuxSuiteTokens.dark.textSecondary, LuxRGBA(hex: 0xB5B5B5))
        XCTAssertEqual(LuxSuiteTokens.dark.textMuted, LuxRGBA(hex: 0x888888))
        XCTAssertEqual(LuxSuiteTokens.dark.islandOledBlack, LuxRGBA(hex: 0x000000))

        XCTAssertEqual(LuxSuiteTokens.light.bgCanvas, LuxRGBA(hex: 0xFAFAFB))
        XCTAssertEqual(LuxSuiteTokens.light.bgCanvasGroupedMobile, LuxRGBA(hex: 0xF7F7F9))
        XCTAssertEqual(LuxSuiteTokens.light.bgSidebar, LuxRGBA(hex: 0xF6F7F9))
        XCTAssertEqual(LuxSuiteTokens.light.bgCard, LuxRGBA(hex: 0xFFFFFF))
        XCTAssertEqual(LuxSuiteTokens.light.textPrimary, LuxRGBA(hex: 0x0F1115))
        XCTAssertEqual(LuxSuiteTokens.light.textSecondary, LuxRGBA(hex: 0x454B54))

        // Neutral R=G=B dark surfaces (zero blue cast)
        XCTAssertEqual(LuxSuiteTokens.dark.bgCanvas.r, LuxSuiteTokens.dark.bgCanvas.b, accuracy: 1e-6)
        XCTAssertEqual(LuxSuiteTokens.dark.bgCard.r, LuxSuiteTokens.dark.bgCard.b, accuracy: 1e-6)
    }

    func testUnifiedComponentMetricsSSOT() {
        XCTAssertEqual(LuxSuiteTokens.Border.hairlineRetina, 0.5)
        XCTAssertEqual(LuxHairline.width(for: 2.0), 0.5)
        XCTAssertEqual(LuxHairline.width(for: 1.0), 1.0)
        XCTAssertEqual(LuxSuiteTokens.Metrics.controlXS, 24.0)
        XCTAssertEqual(LuxSuiteTokens.Metrics.controlSM, 28.0)
        XCTAssertEqual(LuxSuiteTokens.Metrics.controlMD, 32.0)
        XCTAssertEqual(LuxSuiteTokens.Metrics.controlLG, 36.0)
        XCTAssertEqual(LuxSuiteTokens.Metrics.mainSidebarDefault, 156.0)
        XCTAssertEqual(LuxSuiteTokens.Metrics.mainSidebarCollapsed, 72.0)
        XCTAssertEqual(LuxSuiteTokens.Metrics.settingsSidebarDefault, 184.0)
        XCTAssertEqual(LuxSuiteTokens.Metrics.settingsSidebarMin, 156.0)
        XCTAssertEqual(LuxSuiteTokens.Metrics.settingsSidebarMax, 260.0)
    }

    // MARK: - Settings Sidebar & General (30 Languages + 3-State Appearance)

    func testSettingsSidebarResizerClampAndRTL() {
        XCTAssertEqual(LuxSettingsSidebarResizerMath.clamp(100), 156)
        XCTAssertEqual(LuxSettingsSidebarResizerMath.clamp(320), 260)
        XCTAssertEqual(LuxSettingsSidebarResizerMath.nextWidth(startWidth: 184, dragDeltaX: 20, isRTL: false), 204)
        XCTAssertEqual(LuxSettingsSidebarResizerMath.nextWidth(startWidth: 184, dragDeltaX: 20, isRTL: true), 164)
    }

    func testLanguageCatalogHas30EntriesAndRTLSet() {
        XCTAssertEqual(LuxLanguageCatalog.all.count, 30)
        XCTAssertEqual(LuxLanguageCatalog.all.first?.code, "system")
        XCTAssertEqual(LuxLanguageCatalog.all.first?.nativeName, "系统")

        let rtlCodes = Set(LuxLanguageCatalog.all.filter(\.isRTL).map(\.code))
        XCTAssertEqual(rtlCodes, Set(["ar", "fa", "he"]))
    }

    func testThreeStateAppearanceResolution() {
        XCTAssertEqual(LuxAppearanceMode.allCases.map(\.displayTitle), ["系统", "浅色", "深色"])
        XCTAssertEqual(LuxAppearanceMode.system.resolve(systemColorScheme: .dark), .dark)
        XCTAssertEqual(LuxAppearanceMode.system.resolve(systemColorScheme: .light), .light)
        XCTAssertEqual(LuxAppearanceMode.light.resolve(systemColorScheme: .dark), .light)
        XCTAssertEqual(LuxAppearanceMode.dark.resolve(systemColorScheme: .light), .dark)
    }

    // MARK: - AI Models: 3-Tier Quota, Multi-Account Reorder & Capabilities

    func testQuotaThreeTierSeverityAndBottleneck() {
        XCTAssertEqual(LuxQuotaSeverity.evaluate(remainingPercent: 85), .healthy)
        XCTAssertEqual(LuxQuotaSeverity.evaluate(remainingPercent: 31), .healthy)
        XCTAssertEqual(LuxQuotaSeverity.evaluate(remainingPercent: 30), .warning)
        XCTAssertEqual(LuxQuotaSeverity.evaluate(remainingPercent: 11), .warning)
        XCTAssertEqual(LuxQuotaSeverity.evaluate(remainingPercent: 10), .critical)
        XCTAssertEqual(LuxQuotaSeverity.evaluate(remainingPercent: 90, isRateLimited: true), .critical)

        let account = LuxAiAccount(
            id: "a1",
            displayName: "主账号",
            subtitle: "OAuth",
            quotas: [
                LuxQuotaDimension(id: "5h", label: "5 小时", remainingPercent: 72, resetDescription: "2 小时后"),
                LuxQuotaDimension(id: "wk", label: "每周", remainingPercent: 18, resetDescription: "周四重置")
            ]
        )
        XCTAssertEqual(account.bottleneckQuota?.id, "wk")
        XCTAssertEqual(account.bottleneckQuota?.severity, .warning)
    }

    func testAiProviderMultiAccountDragReorderAndFailover() {
        let a1 = LuxAiAccount(id: "1", displayName: "账号 A", subtitle: "OAuth", isEnabled: false)
        let a2 = LuxAiAccount(id: "2", displayName: "账号 B", subtitle: "OAuth", isEnabled: true)
        var provider = LuxAiProvider(
            id: "claude",
            name: "Claude Code",
            isLocal: true,
            isInstalledOrConfigured: true,
            accounts: [a1, a2]
        )

        XCTAssertEqual(provider.activeAccount?.id, "2")
        provider.reorderAccounts(from: IndexSet(integer: 1), to: 0)
        XCTAssertEqual(provider.accounts.map(\.id), ["2", "1"])
        XCTAssertEqual(LuxModelCapability.allCases.count, 6)
        XCTAssertEqual(LuxCloudProtocol.allCases.count, 4)
    }

    // MARK: - MCP & CLI 4-Level Permissions & 5-Option Resource Override

    func testMcpPermissionsHierarchyAndOverrideResolution() {
        XCTAssertEqual(LuxPermissionLevel.allCases.count, 4)
        XCTAssertEqual(LuxResourcePermissionOverride.allCases.count, 5)

        let defaultState = LuxMcpCliSettingsState()
        XCTAssertTrue(defaultState.stdioEnabled)
        XCTAssertFalse(defaultState.httpEnabled)
        XCTAssertEqual(defaultState.globalPermission, .askApproval)

        XCTAssertEqual(LuxResourcePermissionOverride.followGlobal.effectiveLevel(global: .readOnly), .readOnly)
        XCTAssertEqual(LuxResourcePermissionOverride.denyAll.effectiveLevel(global: .fullAccess), .denyAll)
        XCTAssertEqual(LuxResourcePermissionOverride.fullAccess.effectiveLevel(global: .denyAll), .fullAccess)
    }

    // MARK: - Permissions Sorting, OpLog Time Machine & About Lowercase Brand

    func testPermissionsSortsUngrantedFirst() {
        let state = LuxPermissionsSettingsState(items: [
            .init(id: "mic", title: "麦克风", purpose: "语音输入", privacyPromise: "仅本机处理", status: .granted, settingsDeepLink: ""),
            .init(id: "ax", title: "辅助功能", purpose: "窗口控制", privacyPromise: "仅本机处理", status: .denied, settingsDeepLink: ""),
            .init(id: "scr", title: "屏幕录制", purpose: "画面识别", privacyPromise: "仅本机处理", status: .grantedPendingRestart, settingsDeepLink: "")
        ])
        XCTAssertEqual(state.sortedItems.first?.id, "ax")
    }

    func testOpLogFilterAndTimeMachineCount() {
        let e1 = LuxOpLogEntry(id: "1", timestampText: "14:32:08", source: "⌘K", actor: .ai, summary: "切换全局代理", beforeValue: "智能分流", afterValue: "全局代理")
        let e2 = LuxOpLogEntry(id: "2", timestampText: "14:30:01", source: "设置", actor: .human, summary: "开启静默启动", beforeValue: "关", afterValue: "开")
        let e3 = LuxOpLogEntry(id: "3", timestampText: "14:28:00", source: "系统", actor: .system, summary: "连接失败", beforeValue: "在线", afterValue: "离线", isError: true, isReversible: false)

        var logState = LuxOpLogSettingsState(entries: [e1, e2, e3])
        XCTAssertEqual(logState.timeMachineRevertCount(to: "3"), 2)
        XCTAssertEqual(logState.timeMachineRevertCount(to: "2"), 1)

        logState.activeFilter = .error
        XCTAssertEqual(logState.filteredEntries.map(\.id), ["3"])

        logState.activeFilter = .all
        logState.searchQuery = "代理"
        XCTAssertEqual(logState.filteredEntries.map(\.id), ["1"])
    }

    func testAboutEnforcesLowercaseBrandName() {
        let about = LuxAboutSettingsState(brandName: "JVS", version: "1.0.0", githubURL: "https://github.com/example/jvs")
        XCTAssertEqual(about.brandName, "jvs")
        XCTAssertEqual(about.license, "MIT / Apache-2.0")
    }

    // MARK: - Desktop Floating Orb 6-State Machine & NSPanel

    @MainActor
    func testFloatingOrbSixStatesThrottleAndZeroIdleCpu() {
        let model = LuxFloatingOrbModel()
        XCTAssertEqual(model.phase, .idle)
        XCTAssertFalse(model.phase.requiresActiveAnimationDriver)
        XCTAssertEqual(LuxFloatingOrbPhase.allCases.count, 6)

        let t0 = Date(timeIntervalSince1970: 1_000)
        XCTAssertTrue(model.triggerWake(now: t0))
        XCTAssertEqual(model.phase, .wake)
        XCTAssertTrue(model.phase.requiresActiveAnimationDriver)
        XCTAssertFalse(model.triggerWake(now: t0.addingTimeInterval(0.5)))
        XCTAssertTrue(model.triggerWake(now: t0.addingTimeInterval(1.3)))

        model.startListening(levels: [1.5, -0.2, 0.5])
        XCTAssertEqual(model.phase, .listening)
        XCTAssertEqual(model.audioBarLevels, [1.0, 0.0, 0.5])

        model.startWorking(statusText: "正在准备评审材料…")
        XCTAssertEqual(model.phase, .working)

        model.deliverReply(hasUnreadSummary: true)
        XCTAssertEqual(model.phase, .replying)

        let approval = LuxOrbApprovalRequest(id: "r1", title: "确认发送", summary: "发给林悦：周四评审")
        model.requestApproval(approval)
        XCTAssertEqual(model.phase, .approval)
        model.resolveApproval(approved: false)
        XCTAssertEqual(model.phase, .idle)
        XCTAssertNil(model.pendingApproval)
    }

    #if os(macOS)
    @MainActor
    func testNonActivatingFloatingPanelEnforcesSharingNoneAndNoFocusSteal() {
        let panel = LuxNonActivatingFloatingPanel(contentRect: NSRect(x: 0, y: 0, width: 120, height: 80))
        XCTAssertEqual(panel.sharingType, .none)
        XCTAssertFalse(panel.canBecomeKey)
        XCTAssertFalse(panel.canBecomeMain)
        XCTAssertTrue(panel.styleMask.contains(.nonactivatingPanel))
        XCTAssertTrue(panel.isFloatingPanel)
        XCTAssertFalse(panel.hidesOnDeactivate)
    }
    #endif

    // MARK: - Dynamic Island Live Activity & Baize Paths

    @MainActor
    func testDynamicIslandStateAndImmediateTakeover() {
        let initial = LuxDynamicIslandContentState(
            phase: .controlling,
            targetAppName: "微信",
            humanActionSummary: "正在填写收件人信息…",
            currentStep: 2,
            totalSteps: 4,
            elapsedSeconds: 14
        )
        XCTAssertEqual(initial.compactStepText, "2/4")
        XCTAssertEqual(initial.expandedStepAndClockText, "第 2/4 步 · 00:14")
        XCTAssertEqual(initial.progressFraction, 0.5, accuracy: 1e-6)
        XCTAssertFalse(initial.containsForbiddenEngineeringJargon)

        let badState = LuxDynamicIslandContentState(
            phase: .controlling,
            targetAppName: "WDA",
            humanActionSummary: "RPC Action #4",
            currentStep: 1,
            totalSteps: 2,
            elapsedSeconds: 3
        )
        XCTAssertTrue(badState.containsForbiddenEngineeringJargon)

        let controller = LuxDynamicIslandController(initialState: initial)
        controller.perform(.takeoverImmediate)
        XCTAssertEqual(controller.lastAction, .takeoverImmediate)
        XCTAssertEqual(controller.state.phase, .paused)

        // Verify Baize B5 shapes produce non-empty paths
        let rect = CGRect(x: 0, y: 0, width: 24, height: 24)
        XCTAssertFalse(LuxBaizeBodyShape().path(in: rect).isEmpty)
        XCTAssertFalse(LuxBaizeManeShape().path(in: rect).isEmpty)
    }

    // MARK: - 7-App Native Business Slots Math

    func testSlotsAspectFitSplitAndSparklineMath() {
        let fitted = LuxAspectFitMath.fittedRect(
            contentAspect: CGSize(width: 9, height: 18),
            in: CGRect(x: 0, y: 0, width: 200, height: 200)
        )
        XCTAssertEqual(fitted.width, 100, accuracy: 1e-4)
        XCTAssertEqual(fitted.height, 200, accuracy: 1e-4)
        XCTAssertEqual(fitted.minX, 50, accuracy: 1e-4)

        let center = LuxAspectFitMath.normalizedPoint(CGPoint(x: 100, y: 100), in: fitted)
        XCTAssertEqual(center?.x ?? -1, 0.5, accuracy: 1e-4)
        XCTAssertEqual(center?.y ?? -1, 0.5, accuracy: 1e-4)
        XCTAssertNil(LuxAspectFitMath.normalizedPoint(CGPoint(x: 10, y: 100), in: fitted))

        let splitSpec = LuxMasterDetailSplitSpec(defaultWidth: 260, minWidth: 184, maxWidth: 420)
        XCTAssertEqual(splitSpec.clamp(120), 184)
        XCTAssertEqual(splitSpec.clamp(500), 420)

        let sparkline = LuxSparklineSeries(samples: [10, 20, 40, 25], unitLabel: "ms")
        XCTAssertEqual(sparkline.latestValue, 25)
        XCTAssertEqual(sparkline.peakValue, 40)
        let pts = sparkline.normalizedPoints(in: CGSize(width: 90, height: 30))
        XCTAssertEqual(pts.count, 4)
        XCTAssertEqual(pts[0].y, 30, accuracy: 1e-4)
        XCTAssertEqual(pts[2].y, 0, accuracy: 1e-4)
    }
}
