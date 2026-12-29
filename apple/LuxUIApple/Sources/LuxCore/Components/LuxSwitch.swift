// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

/// Native monochrome toggle switch (`36x20pt` standard / `28x16pt` compact),
/// Dark OFF soft-gray knob `#9A9A9A`, and automatic RTL mirroring.
public struct LuxSwitch: View {
    public enum Size: Sendable {
        case standard
        case compact
    }

    @Environment(\.luxTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.isEnabled) private var isEnabled

    @Binding private var isOn: Bool
    private let size: Size
    private let label: String?
    private let isSemanticGreen: Bool

    public init(
        isOn: Binding<Bool>,
        size: Size = .standard,
        label: String? = nil,
        isSemanticGreen: Bool = false
    ) {
        self._isOn = isOn
        self.size = size
        self.label = label
        self.isSemanticGreen = isSemanticGreen
    }

    /// Resolves the ON track and knob tokens; semantic green ALWAYS uses a pure white knob.
    public static func onColorTokens(
        isSemanticGreen: Bool,
        switchTokens: LuxComponentTokens.Switch
    ) -> (track: LuxColorToken, knob: LuxColorToken) {
        isSemanticGreen
            ? (switchTokens.semanticGreenOnTrack, switchTokens.semanticGreenOnKnob)
            : (switchTokens.onTrack, switchTokens.onKnob)
    }

    /// Computes horizontal knob offset accounting for RTL mirroring (unit-testable).
    public static func knobOffsetX(
        isOn: Bool,
        isRTL: Bool,
        trackWidth: CGFloat,
        knobSize: CGFloat,
        inset: CGFloat
    ) -> CGFloat {
        let travel = (trackWidth - knobSize) * 0.5 - inset
        let ltrOffset = isOn ? travel : -travel
        return isRTL ? -ltrOffset : ltrOffset
    }

    public var body: some View {
        let sw = theme.components.switchControl
        let onColors = Self.onColorTokens(isSemanticGreen: isSemanticGreen, switchTokens: sw)
        let width = (size == .standard) ? sw.standardWidth : sw.compactWidth
        let height = (size == .standard) ? sw.standardHeight : sw.compactHeight
        let knob = (size == .standard) ? sw.standardKnob : sw.compactKnob
        let isRTL = (layoutDirection == .rightToLeft)
        let offsetX = Self.knobOffsetX(
            isOn: isOn,
            isRTL: isRTL,
            trackWidth: width,
            knobSize: knob,
            inset: sw.knobInset
        )

        Button {
            withAnimation(theme.motion.switchSpring) {
                isOn.toggle()
            }
        } label: {
            ZStack {
                Capsule(style: .continuous)
                    .fill((isOn ? onColors.track : sw.offTrack).swiftUIColor)
                    .frame(width: width, height: height)

                Circle()
                    .fill((isOn ? onColors.knob : sw.offKnob).swiftUIColor)
                    .frame(width: knob, height: knob)
                    .shadow(
                        color: sw.knobShadow.color.swiftUIColor,
                        radius: sw.knobShadow.radius,
                        x: sw.knobShadow.x,
                        y: sw.knobShadow.y
                    )
                    .offset(x: offsetX)
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .opacity(isEnabled ? 1.0 : theme.components.button.disabledOpacity)
        .accessibilityLabel(label ?? "开关")
        .accessibilityValue(isOn ? "已开启" : "已关闭")
        .accessibilityAddTraits(.isButton)
    }
}
