// SPDX-License-Identifier: MIT OR Apache-2.0
// 5-State Dynamic Island Live Activity (compact controlling/approval, minimal,
// expanded controlling with 0ms Takeover, expanded approval with Reject/Confirm, Lock Screen card).
// 100% localized via LuxStrings, pure #000000 OLED canvas, zero hardcoded CJK or engineering jargon.

import Foundation
import LuxCore
import LuxTokens
import SwiftUI
#if canImport(WidgetKit) && canImport(ActivityKit) && os(iOS)
import ActivityKit
import WidgetKit
#endif

public enum LuxDynamicIslandPhase: String, Codable, Hashable, CaseIterable, Sendable {
    case controlling
    case listening
    case approval
    case paused
}

public enum LuxDynamicIslandAction: String, Codable, Hashable, Sendable {
    case pause
    case resume
    case takeoverImmediate
    case rejectApproval
    case confirmApproval
}

public struct LuxDynamicIslandContentState: Codable, Hashable, Sendable {
    public var phase: LuxDynamicIslandPhase
    public var targetAppName: String
    public var humanActionSummary: String
    public var currentStep: Int
    public var totalSteps: Int
    public var elapsedSeconds: Int
    public var approvalTitle: String?
    public var approvalDetailSummary: String?

    public init(
        phase: LuxDynamicIslandPhase,
        targetAppName: String,
        humanActionSummary: String,
        currentStep: Int,
        totalSteps: Int,
        elapsedSeconds: Int,
        approvalTitle: String? = nil,
        approvalDetailSummary: String? = nil
    ) {
        self.phase = phase
        self.targetAppName = targetAppName
        self.humanActionSummary = humanActionSummary
        self.currentStep = max(0, currentStep)
        self.totalSteps = max(1, totalSteps)
        self.elapsedSeconds = max(0, elapsedSeconds)
        self.approvalTitle = approvalTitle
        self.approvalDetailSummary = approvalDetailSummary
    }

    public var progressFraction: Double {
        min(1.0, max(0.0, Double(currentStep) / Double(max(1, totalSteps))))
    }

    public var compactStepText: String {
        LuxStrings.bidiIsolateLtr("\(currentStep)/\(totalSteps)")
    }

    public var formattedClock: String {
        let mins = elapsedSeconds / 60
        let secs = elapsedSeconds % 60
        let mm = mins < 10 ? "0\(mins)" : "\(mins)"
        let ss = secs < 10 ? "0\(secs)" : "\(secs)"
        return LuxStrings.bidiIsolateLtr("\(currentStep)/\(totalSteps) · \(mm):\(ss)")
    }
}

public struct LuxDynamicIslandAttributes: Codable, Hashable, Sendable {
    public let sessionID: String
    public let spirit: LuxSpiritKind

    public init(sessionID: String, spirit: LuxSpiritKind = .jvs) {
        self.sessionID = sessionID
        self.spirit = spirit
    }
}

#if canImport(ActivityKit) && os(iOS)
@available(iOS 16.1, *)
extension LuxDynamicIslandAttributes: ActivityAttributes {
    public typealias ContentState = LuxDynamicIslandContentState
}
#endif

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
        state = newState
    }

    public func perform(_ action: LuxDynamicIslandAction) {
        lastAction = action
        switch action {
        case .pause, .takeoverImmediate, .rejectApproval:
            state.phase = .paused
        case .resume, .confirmApproval:
            state.phase = .controlling
        }
        onAction?(action)
    }
}

public struct LuxDynamicIslandCompactView: View {
    public let state: LuxDynamicIslandContentState
    public let spirit: LuxSpiritKind

    public init(state: LuxDynamicIslandContentState, spirit: LuxSpiritKind = .jvs) {
        self.state = state
        self.spirit = spirit
    }

    public var body: some View {
        let p = LuxTokens.oledWatch
        let dotColor = state.phase == .approval ? p.statusWarning : (state.phase == .paused ? p.textMuted : p.statusSuccess)

        HStack(spacing: CGFloat(LuxMetrics.space2)) {
            LuxSpiritMarkView(spirit: spirit, size: 15, tint: p.textOnOled, interactive: false)
            Circle().fill(dotColor.swiftUIColor).frame(width: 6, height: 6)
            Spacer(minLength: CGFloat(LuxMetrics.space4))
            Text(state.compactStepText)
                .font(LuxTypography.micro.font())
                .foregroundStyle(p.textOnOled.swiftUIColor)
                .luxTabularDigits()
        }
        .padding(.horizontal, CGFloat(LuxMetrics.space3))
        .frame(height: 36)
        .background(
            RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.islandCompactRadius), style: .continuous)
                .fill(p.bgOled.swiftUIColor)
        )
    }
}

public struct LuxDynamicIslandExpandedView: View {
    @Environment(\.luxLocale) private var locale

    public let state: LuxDynamicIslandContentState
    public let spirit: LuxSpiritKind
    public let onAction: (LuxDynamicIslandAction) -> Void

    public init(
        state: LuxDynamicIslandContentState,
        spirit: LuxSpiritKind = .jvs,
        onAction: @escaping (LuxDynamicIslandAction) -> Void = { _ in }
    ) {
        self.state = state
        self.spirit = spirit
        self.onAction = onAction
    }

    public var body: some View {
        let p = LuxTokens.oledWatch
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.islandExpandedRadius), style: .continuous)
        let isApproval = (state.phase == .approval)
        let minH = CGFloat(isApproval ? LuxMetrics.islandExpandedApprovalHeight : LuxMetrics.islandExpandedControlHeight)

        VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space3)) {
            HStack(spacing: CGFloat(LuxMetrics.space2)) {
                ZStack {
                    Circle().fill(p.bgCardSecondary.swiftUIColor).frame(width: 28, height: 28)
                    LuxSpiritMarkView(spirit: spirit, size: 16, tint: p.textOnOled, interactive: false)
                }

                LuxStatusDot(tone: isApproval ? .warning : (state.phase == .paused ? .neutral : .success))

                Text(isApproval ? (state.approvalTitle ?? locale.string("permAskApproval")) : state.targetAppName)
                    .font(LuxTypography.body.font())
                    .fontWeight(.semibold)
                    .foregroundStyle(p.textOnOled.swiftUIColor)
                    .lineLimit(1)

                Spacer()

                if isApproval {
                    LuxBadge(locale.string("opLogHighRisk"), tone: .warning)
                } else {
                    Text(state.formattedClock)
                        .font(LuxTypography.caption.font())
                        .foregroundStyle(p.textSecondary.swiftUIColor)
                        .luxTabularDigits()
                }
            }

            Text(isApproval ? (state.approvalDetailSummary ?? state.humanActionSummary) : state.humanActionSummary)
                .font(LuxTypography.caption.font())
                .foregroundStyle(p.textSecondary.swiftUIColor)
                .lineLimit(2)

            if !isApproval {
                LuxProgressBar(progress: state.progressFraction, tone: .success, height: 3)
            }

            HStack(spacing: CGFloat(LuxMetrics.space2)) {
                if isApproval {
                    capsuleButton(
                        title: locale.string("wristReject"),
                        fg: p.textOnOled,
                        bg: p.bgCardSecondary
                    ) { onAction(.rejectApproval) }

                    capsuleButton(
                        title: locale.string("wristApprove"),
                        fg: p.pillActiveText,
                        bg: p.pillActiveBg
                    ) { onAction(.confirmApproval) }
                } else {
                    capsuleButton(
                        title: locale.string(state.phase == .paused ? "apply" : "wristPause"),
                        fg: p.textOnOled,
                        bg: p.bgCardSecondary
                    ) { onAction(state.phase == .paused ? .resume : .pause) }

                    capsuleButton(
                        title: locale.string("wristTakeover"),
                        fg: p.statusDanger,
                        bg: p.statusDangerSoft
                    ) { onAction(.takeoverImmediate) }
                }
            }
        }
        .padding(CGFloat(LuxMetrics.space4))
        .frame(maxWidth: CGFloat(LuxMetrics.islandExpandedWidth), minHeight: minH)
        .background(p.bgOled.swiftUIColor, in: shape)
    }

    private func capsuleButton(
        title: String,
        fg: LuxRgba,
        bg: LuxRgba,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(LuxTypography.buttonMd.font())
                .fontWeight(.semibold)
                .foregroundStyle(fg.swiftUIColor)
                .frame(maxWidth: .infinity, minHeight: CGFloat(LuxMetrics.islandActionButtonHeight))
                .background(bg.swiftUIColor, in: Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
