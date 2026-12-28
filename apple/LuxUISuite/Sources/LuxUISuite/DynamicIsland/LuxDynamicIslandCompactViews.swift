// SPDX-License-Identifier: MIT OR Apache-2.0
// Compact Controlling, Compact Approval, and Minimal Dynamic Island views
// strictly fusing into pure #000000 OLED cutout geometry.

import SwiftUI

// MARK: - 1. Compact Controlling (Leading + Trailing)

public struct LuxDynamicIslandCompactControllingLeading: View {
    public init() {}

    public var body: some View {
        let palette = LuxSuiteTokens.dark
        HStack(spacing: LuxSuiteTokens.Spacing.xs) {
            LuxBaizeMarkView(
                size: LuxSuiteTokens.DynamicIsland.compactMarkSize,
                tint: palette.islandTextPrimary.color
            )
            Circle()
                .fill(palette.statusSuccess.color)
                .frame(
                    width: LuxSuiteTokens.DynamicIsland.compactDotSize,
                    height: LuxSuiteTokens.DynamicIsland.compactDotSize
                )
        }
    }
}

public struct LuxDynamicIslandCompactControllingTrailing: View {
    public let state: LuxDynamicIslandContentState

    public init(state: LuxDynamicIslandContentState) {
        self.state = state
    }

    public var body: some View {
        let palette = LuxSuiteTokens.dark
        HStack(spacing: LuxSuiteTokens.Spacing.xs) {
            HStack(spacing: LuxSuiteTokens.Spacing.xxs) {
                ForEach(Array(LuxSuiteTokens.DynamicIsland.eqBarHeights.enumerated()), id: \.offset) { _, h in
                    Capsule()
                        .fill(palette.statusSuccess.color)
                        .frame(width: LuxSuiteTokens.DynamicIsland.eqBarWidth, height: h)
                }
            }
            Text(state.compactStepText)
                .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .medium))
                .foregroundStyle(palette.islandTextSecondary.color)
                .luxTabularDigits()
        }
    }
}

// MARK: - 2. Compact Approval (Leading + Trailing)

public struct LuxDynamicIslandCompactApprovalLeading: View {
    public init() {}

    public var body: some View {
        let palette = LuxSuiteTokens.dark
        HStack(spacing: LuxSuiteTokens.Spacing.xs) {
            LuxBaizeMarkView(
                size: LuxSuiteTokens.DynamicIsland.compactMarkSize,
                tint: palette.islandTextPrimary.color
            )
            Circle()
                .fill(palette.statusWarning.color)
                .frame(
                    width: LuxSuiteTokens.DynamicIsland.compactDotSize,
                    height: LuxSuiteTokens.DynamicIsland.compactDotSize
                )
        }
    }
}

public struct LuxDynamicIslandCompactApprovalTrailing: View {
    public init() {}

    public var body: some View {
        let palette = LuxSuiteTokens.dark
        Text("待确认")
            .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .semibold))
            .foregroundStyle(palette.statusWarning.color)
    }
}

// MARK: - 3. Minimal Mode

public struct LuxDynamicIslandMinimalView: View {
    public let phase: LuxDynamicIslandPhase

    public init(phase: LuxDynamicIslandPhase) {
        self.phase = phase
    }

    public var body: some View {
        let palette = LuxSuiteTokens.dark
        let ringColor: Color = {
            switch phase {
            case .controlling: return palette.statusSuccess.color
            case .listening: return palette.statusInfo.color
            case .approval: return palette.statusWarning.color
            case .paused: return palette.islandTextMuted.color
            }
        }()

        ZStack {
            Circle()
                .stroke(ringColor, lineWidth: LuxSuiteTokens.DynamicIsland.minimalRingWidth)
            LuxBaizeMarkView(
                size: LuxSuiteTokens.DynamicIsland.minimalMarkSize,
                tint: palette.islandTextPrimary.color
            )
        }
        .padding(LuxSuiteTokens.Spacing.xxs)
        .background(palette.islandOledBlack.color)
    }
}
