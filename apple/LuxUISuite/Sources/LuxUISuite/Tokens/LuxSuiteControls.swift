// SPDX-License-Identifier: MIT OR Apache-2.0
// Pure SwiftUI token-driven atomic controls matching unified-component-metrics-ssot.md:
// - LuxSegmentedControl (28pt height, 7pt radius, 0.5pt outer border, borderless thumb)
// - LuxToggleSwitch (36x20pt MD / 28x16pt SM, Strategy B monochrome)
// - LuxActionButton (24/28/32/36pt heights, Strategy B primary CTA)
// - LuxStatusDot, LuxHairlineDivider, LuxQuotaRing, LuxSettingsVectorIcon.

import SwiftUI

// MARK: - Segmented Control (Exact 28pt SSOT)

public struct LuxSegmentedItem<Value: Hashable>: Identifiable {
    public let value: Value
    public let title: String
    public var id: Value { value }

    public init(value: Value, title: String) {
        self.value = value
        self.title = title
    }
}

public struct LuxSegmentedControl<Value: Hashable>: View {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.displayScale) private var displayScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Binding public var selection: Value
    public let items: [LuxSegmentedItem<Value>]
    public let expandEqually: Bool

    public init(
        selection: Binding<Value>,
        items: [LuxSegmentedItem<Value>],
        expandEqually: Bool = false
    ) {
        self._selection = selection
        self.items = items
        self.expandEqually = expandEqually
    }

    public var body: some View {
        let palette = theme.palette
        let hairline = LuxHairline.width(for: displayScale)
        let outerShape = RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.control, style: .continuous)
        let thumbShape = RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.xs, style: .continuous)

        HStack(spacing: LuxSuiteTokens.Spacing.xxs) {
            ForEach(items) { item in
                let isSelected = selection == item.value
                Button {
                    if reduceMotion {
                        selection = item.value
                    } else {
                        withAnimation(LuxSuiteTokens.Motion.spring) {
                            selection = item.value
                        }
                    }
                } label: {
                    Text(item.title)
                        .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .medium))
                        .foregroundStyle(isSelected ? palette.textPrimary.color : palette.textMuted.color)
                        .lineLimit(1)
                        .padding(.horizontal, expandEqually ? LuxSuiteTokens.Spacing.xs : LuxSuiteTokens.Spacing.md)
                        .frame(maxWidth: expandEqually ? .infinity : nil, maxHeight: .infinity)
                        .background(
                            Group {
                                if isSelected {
                                    thumbShape
                                        .fill(palette.segThumb.color)
                                        .shadow(
                                            color: palette.cardShadow.color,
                                            radius: LuxSuiteTokens.Spacing.xxs,
                                            x: .zero,
                                            y: LuxSuiteTokens.Border.hairlineStandard
                                        )
                                }
                            }
                        )
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(LuxSuiteTokens.Spacing.xxs)
        .frame(height: LuxSuiteTokens.Metrics.controlSM)
        .background(palette.bgTrack.color, in: outerShape)
        .overlay(
            outerShape.strokeBorder(palette.segBorder.color, lineWidth: hairline)
        )
    }
}

// MARK: - Toggle Switch (Strategy B Monochrome, MD 36x20 / SM 28x16)

public enum LuxSwitchSize: Sendable {
    case md
    case sm

    var width: CGFloat {
        self == .md ? LuxSuiteTokens.Metrics.switchWidthMD : LuxSuiteTokens.Metrics.switchWidthSM
    }

    var height: CGFloat {
        self == .md ? LuxSuiteTokens.Metrics.switchHeightMD : LuxSuiteTokens.Metrics.switchHeightSM
    }

    var knob: CGFloat {
        self == .md ? LuxSuiteTokens.Metrics.switchKnobMD : LuxSuiteTokens.Metrics.switchKnobSM
    }
}

public struct LuxToggleSwitch: View {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding public var isOn: Bool
    public let size: LuxSwitchSize
    public let accessibilityLabel: String

    public init(
        isOn: Binding<Bool>,
        size: LuxSwitchSize = .md,
        accessibilityLabel: String = ""
    ) {
        self._isOn = isOn
        self.size = size
        self.accessibilityLabel = accessibilityLabel
    }

    public var body: some View {
        let palette = theme.palette
        let inset = (size.height - size.knob) / 2.0

        Button {
            if reduceMotion {
                isOn.toggle()
            } else {
                withAnimation(LuxSuiteTokens.Motion.spring) {
                    isOn.toggle()
                }
            }
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? palette.switchOnTrack.color : palette.switchOffTrack.color)
                Circle()
                    .fill(isOn ? palette.switchOnKnob.color : palette.switchOffKnob.color)
                    .frame(width: size.knob, height: size.knob)
                    .padding(inset)
            }
            .frame(width: size.width, height: size.height)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(isOn ? "已开启" : "已关闭")
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Action Button (24 / 28 / 32 / 36pt SSOT)

public enum LuxButtonVariant: Sendable {
    case primary
    case secondary
    case ghost
    case danger
}

public enum LuxButtonSize: Sendable {
    case xs
    case sm
    case md
    case lg

    var height: CGFloat {
        switch self {
        case .xs: return LuxSuiteTokens.Metrics.controlXS
        case .sm: return LuxSuiteTokens.Metrics.controlSM
        case .md: return LuxSuiteTokens.Metrics.controlMD
        case .lg: return LuxSuiteTokens.Metrics.controlLG
        }
    }

    var cornerRadius: CGFloat {
        self == .xs ? LuxSuiteTokens.Radius.compact : LuxSuiteTokens.Radius.control
    }

    var fontSize: CGFloat {
        switch self {
        case .xs: return LuxSuiteTokens.Typography.micro
        case .sm: return LuxSuiteTokens.Typography.caption
        case .md: return LuxSuiteTokens.Typography.control
        case .lg: return LuxSuiteTokens.Typography.body
        }
    }

    var horizontalPadding: CGFloat {
        switch self {
        case .xs: return LuxSuiteTokens.Spacing.sm
        case .sm: return LuxSuiteTokens.Spacing.md
        case .md, .lg: return LuxSuiteTokens.Spacing.md
        }
    }
}

public struct LuxActionButton: View {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.displayScale) private var displayScale
    @State private var isHovered = false

    public let title: String
    public let variant: LuxButtonVariant
    public let size: LuxButtonSize
    public let minWidth: CGFloat?
    public let isDisabled: Bool
    public let action: () -> Void

    public init(
        _ title: String,
        variant: LuxButtonVariant = .secondary,
        size: LuxButtonSize = .md,
        minWidth: CGFloat? = nil,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.variant = variant
        self.size = size
        self.minWidth = minWidth
        self.isDisabled = isDisabled
        self.action = action
    }

    public var body: some View {
        let palette = theme.palette
        let hairline = LuxHairline.width(for: displayScale)
        let shape = RoundedRectangle(cornerRadius: size.cornerRadius, style: .continuous)

        Button(action: action) {
            Text(title)
                .font(.system(size: size.fontSize, weight: .medium))
                .foregroundStyle(foregroundColor(palette))
                .lineLimit(1)
                .padding(.horizontal, size.horizontalPadding)
                .frame(minWidth: minWidth, minHeight: size.height, maxHeight: size.height)
                .background(backgroundColor(palette), in: shape)
                .overlay(
                    shape.strokeBorder(borderColor(palette), lineWidth: variant == .secondary ? hairline : .zero)
                )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .onHover { hovering in
            isHovered = hovering
        }
    }

    private func foregroundColor(_ palette: LuxThemePalette) -> Color {
        if isDisabled { return palette.textDisabled.color }
        switch variant {
        case .primary: return palette.pillActiveText.color
        case .secondary, .ghost: return palette.textPrimary.color
        case .danger: return palette.statusDanger.color
        }
    }

    private func backgroundColor(_ palette: LuxThemePalette) -> Color {
        switch variant {
        case .primary:
            return isDisabled ? palette.bgCardSecondary.color : palette.pillActive.color
        case .secondary:
            return isHovered ? palette.bgCardHover.color : palette.bgCardSecondary.color
        case .ghost:
            return isHovered ? palette.navHover.color : palette.resizerIdle.color
        case .danger:
            return palette.statusDangerSoft.color
        }
    }

    private func borderColor(_ palette: LuxThemePalette) -> Color {
        palette.border.color
    }
}

// MARK: - Status Dot, Hairline Divider & Quota Ring

public enum LuxSemanticTone: String, Codable, Sendable {
    case neutral
    case success
    case info
    case warning
    case danger

    public func color(in palette: LuxThemePalette) -> Color {
        switch self {
        case .neutral: return palette.textMuted.color
        case .success: return palette.statusSuccess.color
        case .info: return palette.statusInfo.color
        case .warning: return palette.statusWarning.color
        case .danger: return palette.statusDanger.color
        }
    }
}

public struct LuxStatusDot: View {
    @Environment(\.luxResolvedTheme) private var theme
    public let tone: LuxSemanticTone
    public let size: CGFloat

    public init(tone: LuxSemanticTone, size: CGFloat = LuxSuiteTokens.Metrics.statusDotSize) {
        self.tone = tone
        self.size = size
    }

    public var body: some View {
        Circle()
            .fill(tone.color(in: theme.palette))
            .frame(width: size, height: size)
    }
}

public struct LuxHairlineDivider: View {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.displayScale) private var displayScale
    public let axis: Axis

    public init(axis: Axis = .horizontal) {
        self.axis = axis
    }

    public var body: some View {
        let thickness = LuxHairline.width(for: displayScale)
        Rectangle()
            .fill(theme.palette.border.color)
            .frame(
                width: axis == .vertical ? thickness : nil,
                height: axis == .horizontal ? thickness : nil
            )
    }
}

/// Circular quota ring strictly following the 3-tier quota color scale.
public struct LuxQuotaRing: View {
    @Environment(\.luxResolvedTheme) private var theme
    public let remainingPercent: Int
    public let isRateLimited: Bool
    public let size: CGFloat

    public init(
        remainingPercent: Int,
        isRateLimited: Bool = false,
        size: CGFloat = LuxSuiteTokens.Metrics.quotaRingSize
    ) {
        self.remainingPercent = max(0, min(100, remainingPercent))
        self.isRateLimited = isRateLimited
        self.size = size
    }

    public var body: some View {
        let palette = theme.palette
        let fraction = CGFloat(remainingPercent) / 100.0
        let strokeColor = ringColor(in: palette)

        ZStack {
            Circle()
                .stroke(palette.border.color, lineWidth: LuxSuiteTokens.Metrics.quotaRingStroke)
            Circle()
                .trim(from: .zero, to: fraction)
                .stroke(
                    strokeColor,
                    style: StrokeStyle(
                        lineWidth: LuxSuiteTokens.Metrics.quotaRingStroke,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
        }
        .frame(width: size, height: size)
        .accessibilityLabel("剩余额度 \(remainingPercent)%")
    }

    private func ringColor(in palette: LuxThemePalette) -> Color {
        if isRateLimited || remainingPercent <= LuxSuiteTokens.Quota.dangerThresholdPercent {
            return palette.statusDanger.color
        }
        if remainingPercent <= LuxSuiteTokens.Quota.warningThresholdPercent {
            return palette.statusWarning.color
        }
        return palette.textPrimary.color
    }
}
