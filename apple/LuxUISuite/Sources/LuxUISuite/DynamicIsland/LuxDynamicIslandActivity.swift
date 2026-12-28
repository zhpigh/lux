// SPDX-License-Identifier: MIT OR Apache-2.0
// High-End iPhone Dynamic Island Live Activity state & ActivityKit attributes
// strictly following jvs-motion-orb-dynamic-island.md §3.

import Foundation
#if canImport(ActivityKit) && os(iOS)
import ActivityKit
#endif

/// Semantic phase of an active phone-control Live Activity.
public enum LuxDynamicIslandPhase: String, Codable, Hashable, CaseIterable, Sendable {
    case controlling
    case listening
    case approval
    case paused
}

/// Immediate user action triggered from Dynamic Island or Lock Screen controls.
public enum LuxDynamicIslandAction: String, Codable, Hashable, Sendable {
    case pause
    case resume
    /// 0ms immediate human takeover — halts automation on the exact touch frame.
    case takeoverImmediate
    case rejectApproval
    case confirmApproval
}

/// Dynamic content state updated live on the Dynamic Island & Lock Screen.
public struct LuxDynamicIslandContentState: Codable, Hashable, Sendable {
    public var phase: LuxDynamicIslandPhase
    public var targetAppName: String
    public var humanActionSummary: String
    public var currentStep: Int
    public var totalSteps: Int
    public var elapsedSeconds: Int
    public var approvalTitle: String?
    public var approvalDetailSummary: String?
    public var approvalRiskBadge: String

    public init(
        phase: LuxDynamicIslandPhase,
        targetAppName: String,
        humanActionSummary: String,
        currentStep: Int,
        totalSteps: Int,
        elapsedSeconds: Int,
        approvalTitle: String? = nil,
        approvalDetailSummary: String? = nil,
        approvalRiskBadge: String = "高敏操作"
    ) {
        self.phase = phase
        self.targetAppName = targetAppName
        self.humanActionSummary = humanActionSummary
        self.currentStep = max(0, currentStep)
        self.totalSteps = max(1, totalSteps)
        self.elapsedSeconds = max(0, elapsedSeconds)
        self.approvalTitle = approvalTitle
        self.approvalDetailSummary = approvalDetailSummary
        self.approvalRiskBadge = approvalRiskBadge
    }

    public var progressFraction: Double {
        min(1.0, max(0.0, Double(currentStep) / Double(max(1, totalSteps))))
    }

    public var compactStepText: String {
        "\(currentStep)/\(totalSteps)"
    }

    public var expandedStepAndClockText: String {
        let mins = elapsedSeconds / 60
        let secs = elapsedSeconds % 60
        let mm = mins < 10 ? "0\(mins)" : "\(mins)"
        let ss = secs < 10 ? "0\(secs)" : "\(secs)"
        return "第 \(currentStep)/\(totalSteps) 步 · \(mm):\(ss)"
    }

    /// Validates zero engineering jargon per jvs-motion-orb-dynamic-island.md §3.1.
    public var containsForbiddenEngineeringJargon: Bool {
        let banned = ["accessibility", "wda", "rpc", "action #", "daemon"]
        let joined = [targetAppName, humanActionSummary, approvalTitle ?? "", approvalDetailSummary ?? ""]
            .joined(separator: " ")
            .lowercased()
        return banned.contains { joined.contains($0) }
    }
}

/// Static attributes identifying a Dynamic Island control session.
public struct LuxDynamicIslandAttributes: Codable, Hashable, Sendable {
    public let sessionID: String
    public let brandName: String

    public init(sessionID: String, brandName: String = "jvs") {
        self.sessionID = sessionID
        self.brandName = brandName.lowercased()
    }
}

#if canImport(ActivityKit) && os(iOS)
@available(iOS 16.1, *)
extension LuxDynamicIslandAttributes: ActivityAttributes {
    public typealias ContentState = LuxDynamicIslandContentState
}
#endif

/// Coordinator for immediate 0ms takeover and Live Activity state updates.
@MainActor
public final class LuxDynamicIslandController: ObservableObject {
    @Published public private(set) var state: LuxDynamicIslandContentState
    @Published public private(set) var lastAction: LuxDynamicIslandAction?
    public var onAction: ((LuxDynamicIslandAction) -> Void)?

    public init(
        initialState: LuxDynamicIslandContentState,
        onAction: ((LuxDynamicIslandAction) -> Void)? = nil
    ) {
        self.state = initialState
        self.onAction = onAction
    }

    public func update(_ newState: LuxDynamicIslandContentState) {
        self.state = newState
    }

    public func perform(_ action: LuxDynamicIslandAction) {
        lastAction = action
        switch action {
        case .pause:
            state.phase = .paused
        case .resume:
            state.phase = .controlling
        case .takeoverImmediate:
            state.phase = .paused
            state.humanActionSummary = "已立即交还控制权"
        case .rejectApproval:
            state.phase = .paused
            state.humanActionSummary = "已拒绝该高敏操作"
        case .confirmApproval:
            state.phase = .controlling
        }
        onAction?(action)
    }
}
