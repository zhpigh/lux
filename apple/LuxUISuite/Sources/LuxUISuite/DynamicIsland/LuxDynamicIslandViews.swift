// SPDX-License-Identifier: MIT OR Apache-2.0
// Pure #000000 OLED Expanded Controlling (Pause + 0ms Immediate Takeover),
// Expanded Approval (Reject + Strategy B Confirm), Lock Screen / StandBy card,
// and iOS ActivityConfiguration Widget registration.

import SwiftUI
#if canImport(WidgetKit) && canImport(ActivityKit) && os(iOS)
import WidgetKit
import ActivityKit
#endif

// MARK: - 4. Expanded Controlling (~364x156pt, 44pt concentric radius, 0ms Takeover)

public struct LuxDynamicIslandExpandedControllingView: View {
    public let state: LuxDynamicIslandContentState
    public let onAction: (LuxDynamicIslandAction) -> Void

    public init(
        state: LuxDynamicIslandContentState,
        onAction: @escaping (LuxDynamicIslandAction) -> Void = { _ in }
    ) {
        self.state = state
        self.onAction = onAction
    }

    public var body: some View {
        let palette = LuxSuiteTokens.dark
        let shape = RoundedRectangle(cornerRadius: LuxSuiteTokens.DynamicIsland.expandedRadius, style: .continuous)

        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.md) {
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(palette.islandBadgeSurface.color)
                        .frame(
                            width: LuxSuiteTokens.DynamicIsland.expandedBadgeSize,
                            height: LuxSuiteTokens.DynamicIsland.expandedBadgeSize
                        )
                    LuxBaizeMarkView(
                        size: LuxSuiteTokens.DynamicIsland.expandedMarkSize,
                        tint: palette.islandTextPrimary.color
                    )
                }

                HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                    Text(state.phase == .paused ? "jvs 已暂停" : "jvs 正在控机")
                        .font(.system(size: LuxSuiteTokens.Typography.body, weight: .semibold))
                        .foregroundStyle(palette.islandTextPrimary.color)
                    Circle()
                        .fill(state.phase == .paused ? palette.islandTextMuted.color : palette.statusSuccess.color)
                        .frame(
                            width: LuxSuiteTokens.DynamicIsland.compactDotSize,
                            height: LuxSuiteTokens.DynamicIsland.compactDotSize
                        )
                }

                Spacer()

                Text(state.expandedStepAndClockText)
                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                    .foregroundStyle(palette.islandTextSecondary.color)
                    .luxTabularDigits()
            }

            VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.sm) {
                Text("\(state.targetAppName) · \(state.humanActionSummary)")
                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                    .foregroundStyle(palette.islandTextSecondary.color)
                    .lineLimit(1)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(palette.bgCardSecondary.color)
                        Capsule()
                            .fill(palette.statusSuccess.color)
                            .frame(width: geo.size.width * state.progressFraction)
                    }
                }
                .frame(height: LuxSuiteTokens.DynamicIsland.progressHeight)
            }

            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                islandCapsuleButton(
                    title: state.phase == .paused ? "继续" : "暂停",
                    foreground: palette.textPrimary.color,
                    background: palette.bgCardSecondary.color
                ) {
                    onAction(state.phase == .paused ? .resume : .pause)
                }

                islandCapsuleButton(
                    title: "立即接管",
                    foreground: palette.statusDanger.color,
                    background: palette.islandDangerSurface.color
                ) {
                    onAction(.takeoverImmediate)
                }
            }
        }
        .padding(LuxSuiteTokens.Spacing.lg)
        .frame(
            maxWidth: LuxSuiteTokens.DynamicIsland.expandedWidth,
            minHeight: LuxSuiteTokens.DynamicIsland.expandedControllingHeight
        )
        .background(palette.islandOledBlack.color, in: shape)
    }
}

// MARK: - 5. Expanded Approval (~364x164pt, 44pt radius, Reject + Strategy B Confirm)

public struct LuxDynamicIslandExpandedApprovalView: View {
    public let state: LuxDynamicIslandContentState
    public let onAction: (LuxDynamicIslandAction) -> Void

    public init(
        state: LuxDynamicIslandContentState,
        onAction: @escaping (LuxDynamicIslandAction) -> Void = { _ in }
    ) {
        self.state = state
        self.onAction = onAction
    }

    public var body: some View {
        let palette = LuxSuiteTokens.dark
        let shape = RoundedRectangle(cornerRadius: LuxSuiteTokens.DynamicIsland.expandedRadius, style: .continuous)

        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.md) {
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(palette.islandBadgeSurface.color)
                        .frame(
                            width: LuxSuiteTokens.DynamicIsland.expandedBadgeSize,
                            height: LuxSuiteTokens.DynamicIsland.expandedBadgeSize
                        )
                    LuxBaizeMarkView(
                        size: LuxSuiteTokens.DynamicIsland.expandedMarkSize,
                        tint: palette.islandTextPrimary.color
                    )
                }

                Circle()
                    .fill(palette.statusWarning.color)
                    .frame(
                        width: LuxSuiteTokens.DynamicIsland.compactDotSize,
                        height: LuxSuiteTokens.DynamicIsland.compactDotSize
                    )

                Text(state.approvalTitle ?? "等你点头 · 确认操作")
                    .font(.system(size: LuxSuiteTokens.Typography.body, weight: .semibold))
                    .foregroundStyle(palette.islandTextPrimary.color)
                    .lineLimit(1)

                Spacer()

                Text(state.approvalRiskBadge)
                    .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .semibold))
                    .foregroundStyle(palette.statusWarning.color)
                    .padding(.horizontal, LuxSuiteTokens.Spacing.sm)
                    .padding(.vertical, LuxSuiteTokens.Spacing.xxs)
                    .background(palette.statusWarningSoft.color, in: Capsule())
            }

            Text(state.approvalDetailSummary ?? state.humanActionSummary)
                .font(.system(size: LuxSuiteTokens.Typography.caption))
                .foregroundStyle(palette.islandTextPrimary.color)
                .lineLimit(2)

            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                islandCapsuleButton(
                    title: "拒绝",
                    foreground: palette.textPrimary.color,
                    background: palette.bgCardSecondary.color
                ) {
                    onAction(.rejectApproval)
                }

                islandCapsuleButton(
                    title: "确认执行",
                    foreground: palette.pillActiveText.color,
                    background: palette.pillActive.color
                ) {
                    onAction(.confirmApproval)
                }
            }
        }
        .padding(LuxSuiteTokens.Spacing.lg)
        .frame(
            maxWidth: LuxSuiteTokens.DynamicIsland.expandedWidth,
            minHeight: LuxSuiteTokens.DynamicIsland.expandedApprovalHeight
        )
        .background(palette.islandOledBlack.color, in: shape)
    }
}

// MARK: - 6. Lock Screen / StandBy Synchronized Card

public struct LuxLockScreenControlCardView: View {
    public let state: LuxDynamicIslandContentState
    public let onAction: (LuxDynamicIslandAction) -> Void

    public init(
        state: LuxDynamicIslandContentState,
        onAction: @escaping (LuxDynamicIslandAction) -> Void = { _ in }
    ) {
        self.state = state
        self.onAction = onAction
    }

    public var body: some View {
        let palette = LuxSuiteTokens.dark
        let shape = RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.sheet, style: .continuous)

        Group {
            if state.phase == .approval {
                LuxDynamicIslandExpandedApprovalView(state: state, onAction: onAction)
            } else {
                LuxDynamicIslandExpandedControllingView(state: state, onAction: onAction)
            }
        }
        .background(palette.bgCard.color, in: shape)
        .overlay(shape.strokeBorder(palette.border.color, lineWidth: LuxSuiteTokens.Border.hairlineRetina))
    }
}

private func islandCapsuleButton(
    title: String,
    foreground: Color,
    background: Color,
    action: @escaping () -> Void
) -> some View {
    let capsule = RoundedRectangle(
        cornerRadius: LuxSuiteTokens.DynamicIsland.capsuleButtonRadius,
        style: .continuous
    )
    return Button(action: action) {
        Text(title)
            .font(.system(size: LuxSuiteTokens.Typography.control, weight: .semibold))
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity, minHeight: LuxSuiteTokens.DynamicIsland.capsuleButtonHeight)
            .background(background, in: capsule)
    }
    .buttonStyle(.plain)
}

// MARK: - iOS Live Activity Widget Registration

#if canImport(WidgetKit) && canImport(ActivityKit) && os(iOS)
@available(iOS 16.1, *)
public struct LuxDynamicIslandLiveActivityWidget: Widget {
    public init() {}

    public var body: some WidgetConfiguration {
        ActivityConfiguration(for: LuxDynamicIslandAttributes.self) { context in
            LuxLockScreenControlCardView(state: context.state)
                .activityBackgroundTint(LuxSuiteTokens.dark.bgCanvas.color)
                .activitySystemActionForegroundColor(LuxSuiteTokens.dark.islandTextPrimary.color)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.bottom) {
                    if context.state.phase == .approval {
                        LuxDynamicIslandExpandedApprovalView(state: context.state)
                    } else {
                        LuxDynamicIslandExpandedControllingView(state: context.state)
                    }
                }
            } compactLeading: {
                if context.state.phase == .approval {
                    LuxDynamicIslandCompactApprovalLeading()
                } else {
                    LuxDynamicIslandCompactControllingLeading()
                }
            } compactTrailing: {
                if context.state.phase == .approval {
                    LuxDynamicIslandCompactApprovalTrailing()
                } else {
                    LuxDynamicIslandCompactControllingTrailing(state: context.state)
                }
            } minimal: {
                LuxDynamicIslandMinimalView(phase: context.state.phase)
            }
            .keylineTint(LuxSuiteTokens.dark.islandOledBlack.color)
        }
    }
}
#endif
