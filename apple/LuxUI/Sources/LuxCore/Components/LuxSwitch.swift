// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 4: Dual-Semantic LuxSwitch (monochrome default vs semanticGreen with always-#FFFFFF knob)
// + RTL directional mirroring and standard (36x20) / compact (28x16) sizes.

import LuxTokens
import SwiftUI

public struct LuxSwitch: View {
    public enum Size: Sendable {
        case standard
        case compact
    }

    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.isEnabled) private var isEnabled

    @Binding private var isOn: Bool
    private let size: Size
    private let tone: LuxSwitchTone
    private let accessibilityLabelText: String?

    public init(
        isOn: Binding<Bool>,
        size: Size = .standard,
        tone: LuxSwitchTone = .monochrome,
        label: String? = nil
    ) {
        self._isOn = isOn
        self.size = size
        self.tone = tone
        self.accessibilityLabelText = label
    }

    public static func resolvedColors(
        isOn: Bool,
        tone: LuxSwitchTone,
        palette: LuxPalette
    ) -> (track: LuxRgba, knob: LuxRgba) {
        if isOn {
            switch tone {
            case .monochrome:
                return (palette.switchMonoOnTrack, palette.switchMonoOnKnob)
            case .semanticGreen:
                return (palette.switchGreenOnTrack, palette.switchGreenOnKnob)
            }
        } else {
            switch tone {
            case .monochrome:
                return (palette.switchMonoOffTrack, palette.switchMonoOffKnob)
            case .semanticGreen:
                return (palette.switchGreenOffTrack, palette.switchGreenOffKnob)
            }
        }
    }

    public static func knobOffsetX(
        isOn: Bool,
        isRTL: Bool,
        trackWidth: CGFloat,
        knobSize: CGFloat,
        inset: CGFloat = 2.0
    ) -> CGFloat {
        let travel = (trackWidth - knobSize) * 0.5 - inset
        let ltr = isOn ? travel : -travel
        return isRTL ? -ltr : ltr
    }

    public var body: some View {
        let p = theme.palette
        let width = CGFloat(size == .standard ? LuxMetrics.switchWidth : LuxMetrics.switchCompactWidth)
        let height = CGFloat(size == .standard ? LuxMetrics.switchHeight : LuxMetrics.switchCompactHeight)
        let knob = CGFloat(size == .standard ? LuxMetrics.switchKnob : LuxMetrics.switchCompactKnob)
        let inset = (height - knob) * 0.5
        let colors = Self.resolvedColors(isOn: isOn, tone: tone, palette: p)

        Button {
            withAnimation(theme.snappySpring) {
                isOn.toggle()
            }
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule(style: .continuous)
                    .fill(colors.track.swiftUIColor)
                    .frame(width: width, height: height)

                Circle()
                    .fill(colors.knob.swiftUIColor)
                    .frame(width: knob, height: knob)
                    .shadow(
                        color: p.shadowAmbient.swiftUIColor,
                        radius: CGFloat(LuxShadows.xs.blur),
                        x: 0,
                        y: CGFloat(LuxShadows.xs.offsetY)
                    )
                    .padding(.horizontal, inset)
            }
            .frame(width: width, height: height)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .opacity(isEnabled ? 1.0 : theme.style(for: .toggleSwitch).disabledOpacity)
        .accessibilityLabel(accessibilityLabelText ?? locale.string("apply"))
        .accessibilityAddTraits(.isButton)
    }
}
