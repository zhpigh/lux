// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 14: LuxSlider (4-level AI thinking effort discrete knob & continuous slider).

import LuxTokens
import SwiftUI

public struct LuxEffortStep: Identifiable, Equatable, Sendable {
    public let id: Int
    public let label: String

    public init(id: Int, label: String) {
        self.id = id
        self.label = label
    }
}

public struct LuxSlider: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    @Binding private var selectedIndex: Int
    private let steps: [LuxEffortStep]

    public init(selectedIndex: Binding<Int>, steps: [LuxEffortStep]) {
        self._selectedIndex = selectedIndex
        self.steps = steps
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let maxIdx = max(1, steps.count - 1)
        let clamped = max(0, min(maxIdx, selectedIndex))
        let ratio = CGFloat(clamped) / CGFloat(maxIdx)

        VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space2)) {
            GeometryReader { geo in
                let usableW = max(1, geo.size.width - 16)
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(p.bgTrack.swiftUIColor)
                        .frame(height: 4)
                        .padding(.horizontal, 8)

                    Capsule(style: .continuous)
                        .fill(p.textPrimary.swiftUIColor)
                        .frame(width: max(4, usableW * ratio), height: 4)
                        .padding(.leading, 8)

                    HStack {
                        ForEach(steps) { step in
                            let reached = step.id <= clamped
                            Circle()
                                .fill((reached ? p.textPrimary : p.borderStrong).swiftUIColor)
                                .frame(width: 6, height: 6)
                                .onTapGesture {
                                    withAnimation(theme.snappySpring) {
                                        selectedIndex = step.id
                                    }
                                }
                            if step.id < maxIdx {
                                Spacer()
                            }
                        }
                    }
                    .padding(.horizontal, 5)

                    Circle()
                        .fill(p.pillActiveBg.swiftUIColor)
                        .frame(width: 16, height: 16)
                        .overlay(Circle().stroke(p.borderStrong.swiftUIColor, lineWidth: hairline))
                        .shadow(color: p.shadowAmbient.swiftUIColor, radius: 2, x: 0, y: 1)
                        .offset(x: usableW * ratio)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { val in
                                    let norm = max(0, min(1, val.location.x / usableW))
                                    let idx = Int((norm * CGFloat(maxIdx)).rounded())
                                    if idx != selectedIndex {
                                        withAnimation(theme.snappySpring) {
                                            selectedIndex = idx
                                        }
                                    }
                                }
                        )
                }
            }
            .frame(height: 20)

            HStack {
                ForEach(steps) { step in
                    let isSelected = step.id == clamped
                    Button {
                        withAnimation(theme.snappySpring) {
                            selectedIndex = step.id
                        }
                    } label: {
                        Text(step.label)
                            .font(LuxTypography.micro.font())
                            .foregroundStyle((isSelected ? p.textPrimary : p.textMuted).swiftUIColor)
                    }
                    .buttonStyle(.plain)
                    if step.id < maxIdx {
                        Spacer()
                    }
                }
            }
        }
    }
}
