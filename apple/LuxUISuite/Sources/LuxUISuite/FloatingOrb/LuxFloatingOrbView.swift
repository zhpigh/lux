// SPDX-License-Identifier: MIT OR Apache-2.0
// 6-State Desktop Floating Assistant Orb View (48pt sphere + 24pt Baize B5)
// strictly implementing jvs-motion-orb-dynamic-island.md §2 with zero magic numbers.

import SwiftUI

public struct LuxFloatingOrbView: View {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.displayScale) private var displayScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @ObservedObject public var model: LuxFloatingOrbModel
    public let onTapOrb: () -> Void
    public let onPauseWorking: (() -> Void)?
    public let onApprovalDecision: ((LuxOrbApprovalRequest, Bool) -> Void)?

    @State private var isHovered = false
    @State private var showApprovalCard = false

    // Wake transient choreography
    @State private var wakeOrbScale: CGFloat = 1.0
    @State private var wakeRippleScale: CGFloat = 1.0
    @State private var wakeRippleOpacity: Double = 0.0
    @State private var baizeBodyAngle: Double = 0.0
    @State private var baizeBodyOffsetY: CGFloat = 0.0
    @State private var baizeManeAngle: Double = 0.0
    @State private var baizeManeScale: CGFloat = 1.0

    // Continuous phase states (only active when phase != .idle)
    @State private var workingArcRotation: Double = 0.0
    @State private var workingMarkOpacity: Double = 1.0
    @State private var listeningFloatY: CGFloat = 0.0
    @State private var replyingFlashOpacity: Double = 0.0
    @State private var approvalDotOpacity: Double = 1.0

    public init(
        model: LuxFloatingOrbModel,
        onTapOrb: @escaping () -> Void = {},
        onPauseWorking: (() -> Void)? = nil,
        onApprovalDecision: ((LuxOrbApprovalRequest, Bool) -> Void)? = nil
    ) {
        self.model = model
        self.onTapOrb = onTapOrb
        self.onPauseWorking = onPauseWorking
        self.onApprovalDecision = onApprovalDecision
    }

    public var body: some View {
        let palette = theme.palette

        HStack(spacing: LuxSuiteTokens.Spacing.sm) {
            ZStack {
                // Single non-looping Wake ripple
                Circle()
                    .stroke(palette.orbRipple.color, lineWidth: LuxSuiteTokens.Border.hairlineStandard)
                    .frame(width: LuxSuiteTokens.Orb.diameter, height: LuxSuiteTokens.Orb.diameter)
                    .scaleEffect(wakeRippleScale)
                    .opacity(wakeRippleOpacity)
                    .allowsHitTesting(false)

                orbCore(palette: palette)
            }
            .frame(
                width: LuxSuiteTokens.Orb.diameter * LuxSuiteTokens.Orb.wakeRippleMaxScale,
                height: LuxSuiteTokens.Orb.diameter * LuxSuiteTokens.Orb.wakeRippleMaxScale
            )

            // Listening 3-bar audio equalizer micro-capsule
            if model.phase == .listening {
                listeningEqualizerCapsule(palette: palette)
                    .transition(.opacity)
            }

            // Working single-line human progress capsule (visible on hover or when status set)
            if model.phase == .working, !model.workingStatusText.isEmpty, isHovered {
                workingProgressCapsule(palette: palette)
                    .transition(.opacity)
            }
        }
        .onChange(of: model.wakeGeneration) { _ in runWakeSequence() }
        .onChange(of: model.replyGeneration) { _ in runReplyingSequence() }
        .onChange(of: model.phase) { newPhase in syncPhaseDrivers(newPhase) }
        .onAppear { syncPhaseDrivers(model.phase) }
        .popover(isPresented: $showApprovalCard, arrowEdge: .top) {
            if let req = model.pendingApproval {
                approvalPopoverCard(request: req, palette: palette)
            }
        }
    }

    private func orbCore(palette: LuxThemePalette) -> some View {
        let hairline = LuxHairline.width(for: displayScale)
        let borderColor = isHovered ? palette.orbBorderHover.color : palette.orbBorder.color
        let hoverScale: CGFloat = (model.phase == .idle && isHovered) ? LuxSuiteTokens.Orb.hoverScale : 1.0

        return Button {
            if model.phase == .approval, model.pendingApproval != nil {
                showApprovalCard = true
            } else {
                onTapOrb()
            }
        } label: {
            ZStack {
                Circle()
                    .fill(palette.orbSurface.color)
                    .overlay(Circle().strokeBorder(borderColor, lineWidth: hairline))
                    .shadow(
                        color: palette.orbShadow.color,
                        radius: LuxSuiteTokens.Spacing.md,
                        x: .zero,
                        y: LuxSuiteTokens.Spacing.xs
                    )

                // Listening ice-blue halo
                if model.phase == .listening {
                    Circle()
                        .stroke(palette.statusInfo.color, lineWidth: LuxSuiteTokens.Orb.listeningRingWidth)
                        .shadow(
                            color: palette.statusInfoSoft.color,
                            radius: LuxSuiteTokens.Orb.listeningGlowRadius
                        )
                }

                // Working 220-degree cold-silver rotating sweep arc
                if model.phase == .working {
                    Circle()
                        .trim(from: .zero, to: CGFloat(LuxSuiteTokens.Orb.workingArcDegrees / 360.0))
                        .stroke(
                            AngularGradient(
                                colors: [palette.resizerIdle.color, palette.textPrimary.color],
                                center: .center
                            ),
                            style: StrokeStyle(
                                lineWidth: LuxSuiteTokens.Orb.workingArcWidth,
                                lineCap: .round
                            )
                        )
                        .rotationEffect(.degrees(workingArcRotation))
                }

                // Replying emerald confirmation flash ring
                if replyingFlashOpacity > 0.01 {
                    Circle()
                        .stroke(palette.statusSuccess.color, lineWidth: LuxSuiteTokens.Orb.listeningRingWidth)
                        .opacity(replyingFlashOpacity)
                }

                LuxBaizeMarkView(
                    size: LuxSuiteTokens.Orb.markSize,
                    tint: palette.textPrimary.color,
                    bodyRotationDegrees: baizeBodyAngle,
                    bodyOffsetY: baizeBodyOffsetY,
                    maneRotationDegrees: baizeManeAngle,
                    maneScale: baizeManeScale
                )
                .opacity(workingMarkOpacity)
                .offset(y: listeningFloatY)
            }
            .frame(width: LuxSuiteTokens.Orb.diameter, height: LuxSuiteTokens.Orb.diameter)
            .overlay(alignment: .topTrailing) {
                topRightIndicator(palette: palette)
            }
            .scaleEffect(wakeOrbScale * hoverScale)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            if reduceMotion {
                isHovered = hovering
            } else {
                withAnimation(LuxSuiteTokens.Motion.easeOutFast) {
                    isHovered = hovering
                }
            }
        }
        .accessibilityLabel("jvs 悬浮助手")
        .accessibilityValue(model.phase.rawValue)
    }

    @ViewBuilder
    private func topRightIndicator(palette: LuxThemePalette) -> some View {
        if model.phase == .approval {
            Circle()
                .fill(palette.statusWarning.color)
                .frame(width: LuxSuiteTokens.Orb.approvalDotSize, height: LuxSuiteTokens.Orb.approvalDotSize)
                .overlay(
                    Circle().stroke(palette.bgCanvas.color, lineWidth: LuxSuiteTokens.Orb.approvalDotOutline)
                )
                .opacity(approvalDotOpacity)
        } else if model.phase == .replying && model.hasUnreadReplySummary {
            Circle()
                .fill(palette.textPrimary.color)
                .frame(width: LuxSuiteTokens.Orb.unreadDotSize, height: LuxSuiteTokens.Orb.unreadDotSize)
        }
    }

    private func listeningEqualizerCapsule(palette: LuxThemePalette) -> some View {
        HStack(spacing: LuxSuiteTokens.Spacing.xs) {
            ForEach(0..<3, id: \.self) { idx in
                let level = idx < model.audioBarLevels.count ? model.audioBarLevels[idx] : 0.2
                let barHeight = LuxSuiteTokens.Orb.listeningBarMinHeight
                    + (LuxSuiteTokens.Orb.listeningBarMaxHeight - LuxSuiteTokens.Orb.listeningBarMinHeight) * level
                Capsule()
                    .fill(palette.statusInfo.color)
                    .frame(width: LuxSuiteTokens.Orb.listeningBarWidth, height: barHeight)
            }
        }
        .padding(.horizontal, LuxSuiteTokens.Spacing.sm)
        .frame(height: LuxSuiteTokens.Metrics.controlXS)
        .luxOpaqueOverlay(cornerRadius: LuxSuiteTokens.Radius.pill)
    }

    private func workingProgressCapsule(palette: LuxThemePalette) -> some View {
        HStack(spacing: LuxSuiteTokens.Spacing.sm) {
            Text(model.workingStatusText)
                .font(.system(size: LuxSuiteTokens.Typography.caption))
                .foregroundStyle(palette.textPrimary.color)
                .lineLimit(1)
            if let onPauseWorking {
                LuxActionButton("暂停", variant: .secondary, size: .xs, action: onPauseWorking)
            }
        }
        .padding(.horizontal, LuxSuiteTokens.Spacing.md)
        .frame(height: LuxSuiteTokens.Metrics.controlMD)
        .luxOpaqueOverlay(cornerRadius: LuxSuiteTokens.Radius.pill)
    }

    private func approvalPopoverCard(request: LuxOrbApprovalRequest, palette: LuxThemePalette) -> some View {
        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.md) {
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                LuxStatusDot(tone: .warning)
                Text(request.title)
                    .font(.system(size: LuxSuiteTokens.Typography.body, weight: .semibold))
                    .foregroundStyle(palette.textPrimary.color)
                Spacer()
                Text(request.riskBadge)
                    .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .medium))
                    .foregroundStyle(palette.statusWarning.color)
                    .padding(.horizontal, LuxSuiteTokens.Spacing.xs)
                    .padding(.vertical, LuxSuiteTokens.Spacing.xxs)
                    .background(palette.statusWarningSoft.color, in: Capsule())
            }
            Text(request.summary)
                .font(.system(size: LuxSuiteTokens.Typography.caption))
                .foregroundStyle(palette.textSecondary.color)
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                LuxActionButton("拒绝", variant: .secondary, size: .md) {
                    showApprovalCard = false
                    model.resolveApproval(approved: false)
                    onApprovalDecision?(request, false)
                }
                LuxActionButton("确认执行", variant: .primary, size: .md) {
                    showApprovalCard = false
                    model.resolveApproval(approved: true)
                    onApprovalDecision?(request, true)
                }
            }
        }
        .padding(LuxSuiteTokens.Spacing.lg)
        .frame(width: LuxSuiteTokens.Metrics.settingsSidebarMax)
        .luxOpaqueOverlay(cornerRadius: LuxSuiteTokens.Radius.md)
    }

    // MARK: - Motion Choreography (0% CPU at idle, respects Reduce Motion)

    private func syncPhaseDrivers(_ phase: LuxFloatingOrbPhase) {
        // Always reset continuous animation state first so idle uses 0% CPU.
        workingArcRotation = 0
        workingMarkOpacity = 1.0
        listeningFloatY = 0
        approvalDotOpacity = 1.0

        guard !reduceMotion else { return }

        switch phase {
        case .idle, .wake, .replying:
            break
        case .listening:
            withAnimation(
                .easeInOut(duration: LuxSuiteTokens.Orb.listeningFloatPeriod / 2.0)
                    .repeatForever(autoreverses: true)
            ) {
                listeningFloatY = -LuxSuiteTokens.Orb.listeningFloatAmplitude
            }
        case .working:
            withAnimation(
                .linear(duration: LuxSuiteTokens.Orb.workingRotationPeriod)
                    .repeatForever(autoreverses: false)
            ) {
                workingArcRotation = 360.0
            }
            withAnimation(
                .easeInOut(duration: LuxSuiteTokens.Orb.workingBreathPeriod / 2.0)
                    .repeatForever(autoreverses: true)
            ) {
                workingMarkOpacity = LuxSuiteTokens.Orb.workingBreathMinOpacity
            }
        case .approval:
            withAnimation(
                .easeInOut(duration: LuxSuiteTokens.Orb.approvalBreathPeriod / 2.0)
                    .repeatForever(autoreverses: true)
            ) {
                approvalDotOpacity = LuxSuiteTokens.Orb.approvalBreathMinOpacity
            }
        }
    }

    private func runWakeSequence() {
        guard !reduceMotion else { return }
        // 1. Elastic 280ms orb bounce (1 -> 0.93 -> 1.04 -> 1)
        let step = LuxSuiteTokens.Orb.wakeBounceDuration / 3.0
        withAnimation(.easeOut(duration: step)) { wakeOrbScale = LuxSuiteTokens.Orb.wakePressScale }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(step * 1_000_000_000))
            withAnimation(.easeOut(duration: step)) { wakeOrbScale = LuxSuiteTokens.Orb.wakeOvershootScale }
            try? await Task.sleep(nanoseconds: UInt64(step * 1_000_000_000))
            withAnimation(.easeOut(duration: step)) { wakeOrbScale = 1.0 }
        }

        // 2. Single 420ms cold-silver ripple (non-looping)
        wakeRippleScale = 1.0
        wakeRippleOpacity = 1.0
        withAnimation(.easeOut(duration: LuxSuiteTokens.Orb.wakeRippleDuration)) {
            wakeRippleScale = LuxSuiteTokens.Orb.wakeRippleMaxScale
            wakeRippleOpacity = 0.0
        }

        // 3. Baize 380ms head-lift + 30ms delayed mane flourish
        let peakDur = LuxSuiteTokens.Motion.baizeClickDuration * 0.34
        let reboundDur = LuxSuiteTokens.Motion.baizeClickDuration * 0.34
        let settleDur = LuxSuiteTokens.Motion.baizeClickDuration * 0.32
        withAnimation(.timingCurve(0.22, 1.0, 0.36, 1.0, duration: peakDur)) {
            baizeBodyAngle = LuxSuiteTokens.BaizeGeometry.bodyPeakAngle
            baizeBodyOffsetY = LuxSuiteTokens.BaizeGeometry.bodyPeakOffsetY
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(LuxSuiteTokens.Motion.baizeManeDelay * 1_000_000_000))
            withAnimation(.timingCurve(0.22, 1.0, 0.36, 1.0, duration: peakDur)) {
                baizeManeAngle = LuxSuiteTokens.BaizeGeometry.manePeakAngle
                baizeManeScale = LuxSuiteTokens.BaizeGeometry.manePeakScale
            }
            try? await Task.sleep(nanoseconds: UInt64(peakDur * 1_000_000_000))
            withAnimation(.easeOut(duration: reboundDur)) {
                baizeBodyAngle = LuxSuiteTokens.BaizeGeometry.bodyReboundAngle
                baizeBodyOffsetY = LuxSuiteTokens.BaizeGeometry.bodyReboundOffsetY
                baizeManeAngle = LuxSuiteTokens.BaizeGeometry.maneReboundAngle
                baizeManeScale = 1.0
            }
            try? await Task.sleep(nanoseconds: UInt64(reboundDur * 1_000_000_000))
            withAnimation(.easeOut(duration: settleDur)) {
                baizeBodyAngle = 0
                baizeBodyOffsetY = 0
                baizeManeAngle = 0
            }
        }
    }

    private func runReplyingSequence() {
        guard !reduceMotion else { return }
        // Single 480ms emerald confirmation flash ring + 320ms Baize nod
        let halfFlash = LuxSuiteTokens.Orb.replyingFlashDuration / 2.0
        withAnimation(.easeOut(duration: halfFlash)) { replyingFlashOpacity = 1.0 }
        withAnimation(.easeOut(duration: LuxSuiteTokens.Orb.replyingNodDuration / 2.0)) {
            baizeBodyAngle = LuxSuiteTokens.Orb.replyingNodDegrees
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64((LuxSuiteTokens.Orb.replyingNodDuration / 2.0) * 1_000_000_000))
            withAnimation(.easeOut(duration: LuxSuiteTokens.Orb.replyingNodDuration / 2.0)) {
                baizeBodyAngle = 0
            }
            try? await Task.sleep(nanoseconds: UInt64(max(0, halfFlash - LuxSuiteTokens.Orb.replyingNodDuration / 2.0) * 1_000_000_000))
            withAnimation(.easeOut(duration: halfFlash)) { replyingFlashOpacity = 0.0 }
        }
    }
}
