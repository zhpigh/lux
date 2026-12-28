// SPDX-License-Identifier: MIT OR Apache-2.0
// 6-State Desktop Floating Assistant Orb state machine strictly aligned with
// jvs-motion-orb-dynamic-island.md §2.

import Foundation
import Combine

/// The 6 canonical visual & behavioral states of the jvs Desktop Floating Orb.
public enum LuxFloatingOrbPhase: String, CaseIterable, Equatable, Hashable, Codable, Sendable {
    /// 0% background CPU; static sculpture until hovered or invoked.
    case idle
    /// 280ms elastic bounce + single 420ms cold-silver ripple + Baize 380ms head-lift.
    case wake
    /// Ice-blue #64D2FF 1.5pt ring + 3 live audio bars + gentle Baize vertical float.
    case listening
    /// 220° cold-silver rotating arc (1.6s linear) + subtle Baize breath + progress capsule.
    case working
    /// Single emerald #30D158 confirmation flash (480ms) + Baize gentle nod (320ms).
    case replying
    /// Top-right 8pt jewel amber #FFD60A dot with #0A0A0A outline + slow 2.4s breath.
    case approval

    /// Guarantees 0% CPU timer allocation during idle state.
    public var requiresActiveAnimationDriver: Bool {
        self != .idle
    }
}

public struct LuxOrbApprovalRequest: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let title: String
    public let summary: String
    public let riskBadge: String

    public init(id: String, title: String, summary: String, riskBadge: String = "高敏操作") {
        self.id = id
        self.title = title
        self.summary = summary
        self.riskBadge = riskBadge
    }
}

@MainActor
public final class LuxFloatingOrbModel: ObservableObject {
    @Published public private(set) var phase: LuxFloatingOrbPhase
    @Published public var audioBarLevels: [CGFloat]
    @Published public var workingStatusText: String
    @Published public var hasUnreadReplySummary: Bool
    @Published public var pendingApproval: LuxOrbApprovalRequest?
    @Published public private(set) var wakeGeneration: Int = 0
    @Published public private(set) var replyGeneration: Int = 0

    private var lastWakeTimestamp: Date = .distantPast

    public init(
        phase: LuxFloatingOrbPhase = .idle,
        audioBarLevels: [CGFloat] = [0.35, 0.75, 0.50],
        workingStatusText: String = "",
        hasUnreadReplySummary: Bool = false,
        pendingApproval: LuxOrbApprovalRequest? = nil
    ) {
        self.phase = phase
        self.audioBarLevels = Self.normalizedLevels(audioBarLevels)
        self.workingStatusText = workingStatusText
        self.hasUnreadReplySummary = hasUnreadReplySummary
        self.pendingApproval = pendingApproval
    }

    /// Triggers Wake greeting (throttled at 1.2s per spec when re-triggered rapidly).
    @discardableResult
    public func triggerWake(now: Date = Date()) -> Bool {
        if phase == .wake, now.timeIntervalSince(lastWakeTimestamp) < LuxSuiteTokens.Motion.baizeThrottle {
            return false
        }
        lastWakeTimestamp = now
        phase = .wake
        wakeGeneration += 1
        return true
    }

    public func startListening(levels: [CGFloat] = [0.25, 0.65, 0.40]) {
        audioBarLevels = Self.normalizedLevels(levels)
        phase = .listening
    }

    public func updateAudioLevels(_ levels: [CGFloat]) {
        audioBarLevels = Self.normalizedLevels(levels)
    }

    public func startWorking(statusText: String) {
        workingStatusText = statusText
        phase = .working
    }

    public func deliverReply(hasUnreadSummary: Bool = true) {
        hasUnreadReplySummary = hasUnreadSummary
        phase = .replying
        replyGeneration += 1
    }

    public func requestApproval(_ request: LuxOrbApprovalRequest) {
        pendingApproval = request
        phase = .approval
    }

    public func resolveApproval(approved: Bool) {
        pendingApproval = nil
        if approved {
            phase = .working
        } else {
            phase = .idle
        }
    }

    public func returnToIdle() {
        phase = .idle
    }

    public static func normalizedLevels(_ raw: [CGFloat]) -> [CGFloat] {
        let padded = (raw + [0.15, 0.15, 0.15]).prefix(3)
        return padded.map { max(0.0, min(1.0, $0)) }
    }
}
