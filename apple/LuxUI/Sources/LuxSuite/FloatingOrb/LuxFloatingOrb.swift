// SPDX-License-Identifier: MIT OR Apache-2.0
// 6-State Desktop Floating Assistant Orb (48pt sphere + 24pt spirit mark, 0% idle CPU,
// 100% localized via LuxStrings, zero hardcoded CJK).

import Combine
import LuxCore
import LuxTokens
import SwiftUI

public enum LuxFloatingOrbPhase: String, CaseIterable, Equatable, Hashable, Codable, Sendable {
    case idle
    case wake
    case listening
    case working
    case replying
    case approval

    public var requiresActiveAnimationDriver: Bool { self != .idle }
}

public struct LuxOrbApprovalRequest: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let title: String
    public let summary: String

    public init(id: String, title: String, summary: String) {
        self.id = id
        self.title = title
        self.summary = summary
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

    @discardableResult
    public func triggerWake(now: Date = Date()) -> Bool {
        let throttle = Double(LuxMotion.spiritThrottleMs) / 1000.0
        if phase == .wake, now.timeIntervalSince(lastWakeTimestamp) < throttle {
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
        phase = approved ? .working : .idle
    }

    public func returnToIdle() { phase = .idle }

    public static func normalizedLevels(_ raw: [CGFloat]) -> [CGFloat] {
        (raw + [0.15, 0.15, 0.15]).prefix(3).map { max(0.0, min(1.0, $0)) }
    }
}

public struct LuxFloatingOrbView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.displayScale) private var displayScale

    @ObservedObject public var model: LuxFloatingOrbModel
    public let spirit: LuxSpiritKind
    public let onTapOrb: () -> Void
    public let onPauseWorking: (() -> Void)?
    public let onApprovalDecision: ((LuxOrbApprovalRequest, Bool) -> Void)?

    @State private var isHovered = false
    @State private var showApprovalCard = false
    @State private var workingArcRotation: Double = 0

    public init(
        model: LuxFloatingOrbModel,
        spirit: LuxSpiritKind = .jvs,
        onTapOrb: @escaping () -> Void = {},
        onPauseWorking: (() -> Void)? = nil,
        onApprovalDecision: ((LuxOrbApprovalRequest, Bool) -> Void)? = nil
    ) {
        self.model = model
        self.spirit = spirit
        self.onTapOrb = onTapOrb
        self.onPauseWorking = onPauseWorking
        self.onApprovalDecision = onApprovalDecision
    }

    public var body: some View {
        let p = theme.palette
        let diameter = CGFloat(LuxMetrics.orbDiameter)
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)

        HStack(spacing: CGFloat(LuxMetrics.space2)) {
            Button {
                if model.phase == .approval, model.pendingApproval != nil {
                    showApprovalCard.toggle()
                } else {
                    onTapOrb()
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(p.orbSurface.swiftUIColor)
                        .overlay(Circle().strokeBorder(p.orbBorder.swiftUIColor, lineWidth: hairline))
                        .shadow(color: p.shadowAmbient.swiftUIColor, radius: 10, x: 0, y: 4)

                    if model.phase == .listening {
                        Circle().stroke(p.statusInfo.swiftUIColor, lineWidth: 1.5)
                    }

                    if model.phase == .working {
                        Circle()
                            .trim(from: 0, to: 220.0 / 360.0)
                            .stroke(p.textPrimary.swiftUIColor, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                            .rotationEffect(.degrees(workingArcRotation))
                    }

                    if model.phase == .replying {
                        Circle().stroke(p.statusSuccess.swiftUIColor, lineWidth: 1.5)
                    }

                    LuxSpiritMarkView(spirit: spirit, size: CGFloat(LuxMetrics.orbMarkSize), interactive: false)
                }
                .frame(width: diameter, height: diameter)
                .overlay(alignment: .topTrailing) {
                    if model.phase == .approval {
                        Circle()
                            .fill(p.statusWarning.swiftUIColor)
                            .frame(width: CGFloat(LuxMetrics.orbBadgeSize), height: CGFloat(LuxMetrics.orbBadgeSize))
                            .overlay(Circle().stroke(p.bgCanvas.swiftUIColor, lineWidth: 1.5))
                    } else if model.phase == .replying && model.hasUnreadReplySummary {
                        Circle()
                            .fill(p.textPrimary.swiftUIColor)
                            .frame(width: 6, height: 6)
                    }
                }
            }
            .buttonStyle(.plain)
            .onHover { isHovered = $0 }
            .accessibilityLabel(locale.string("aiAssistant"))
            .accessibilityValue(model.phase.rawValue)

            if model.phase == .listening {
                HStack(spacing: 3) {
                    ForEach(0..<3, id: \.self) { idx in
                        let lv = idx < model.audioBarLevels.count ? model.audioBarLevels[idx] : 0.2
                        Capsule()
                            .fill(p.statusInfo.swiftUIColor)
                            .frame(width: 2.5, height: 6 + 10 * lv)
                    }
                }
                .padding(.horizontal, CGFloat(LuxMetrics.space2))
                .frame(height: CGFloat(LuxMetrics.buttonXsHeight))
                .luxOpaqueOverlay(cornerRadius: CGFloat(LuxMetrics.radiusMd))
            }

            if model.phase == .working, !model.workingStatusText.isEmpty {
                HStack(spacing: CGFloat(LuxMetrics.space2)) {
                    Text(model.workingStatusText)
                        .font(LuxTypography.caption.font())
                        .foregroundStyle(p.textPrimary.swiftUIColor)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                    if let onPauseWorking {
                        LuxButton(locale.string("wristPause"), variant: .secondary, size: .xs, action: onPauseWorking)
                    }
                }
                .padding(.horizontal, CGFloat(LuxMetrics.space3))
                .frame(height: CGFloat(LuxMetrics.buttonMdHeight))
                .fixedSize(horizontal: true, vertical: false)
                .luxOpaqueOverlay(cornerRadius: CGFloat(LuxMetrics.radiusMd))
            }
        }
        .popover(isPresented: $showApprovalCard, arrowEdge: .top) {
            if let req = model.pendingApproval {
                VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space3)) {
                    HStack(spacing: CGFloat(LuxMetrics.space2)) {
                        LuxStatusDot(tone: .warning)
                        Text(req.title)
                            .font(LuxTypography.body.font())
                            .fontWeight(.semibold)
                            .foregroundStyle(p.textPrimary.swiftUIColor)
                        Spacer()
                        LuxBadge(locale.string("opLogHighRisk"), tone: .warning)
                    }
                    Text(req.summary)
                        .font(LuxTypography.caption.font())
                        .foregroundStyle(p.textSecondary.swiftUIColor)
                    HStack(spacing: CGFloat(LuxMetrics.space2)) {
                        LuxButton(locale.string("wristReject"), variant: .secondary, size: .sm, fullWidth: true) {
                            showApprovalCard = false
                            model.resolveApproval(approved: false)
                            onApprovalDecision?(req, false)
                        }
                        LuxButton(locale.string("wristApprove"), variant: .primary, size: .sm, fullWidth: true) {
                            showApprovalCard = false
                            model.resolveApproval(approved: true)
                            onApprovalDecision?(req, true)
                        }
                    }
                }
                .padding(CGFloat(LuxMetrics.space4))
                .frame(width: CGFloat(LuxMetrics.settingsSidebarMaxWidth))
                .luxOpaqueOverlay(cornerRadius: CGFloat(LuxMetrics.radiusMd))
            }
        }
        .onChange(of: model.phase) { newPhase in
            guard !theme.reducedMotion else { workingArcRotation = 0; return }
            if newPhase == .working {
                withAnimation(.linear(duration: Double(LuxMotion.orbWorkingSpinMs) / 1000.0).repeatForever(autoreverses: false)) {
                    workingArcRotation = 360
                }
            } else {
                workingArcRotation = 0
            }
        }
    }
}
