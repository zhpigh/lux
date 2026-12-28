// SPDX-License-Identifier: MIT OR Apache-2.0
// Slots 4 & 7:
// - LuxTopologyCanvasSlot (flx native SwiftUI Canvas topology graph)
// - LuxSparklineView (flx/mgo high-sharpness Canvas sparkline with tabular readout).

import SwiftUI

// MARK: - Slot 4: LuxTopologyCanvasSlot

public struct LuxTopologyCanvasSlot: View {
    @Environment(\.luxResolvedTheme) private var theme

    public let nodes: [LuxTopologyNode]
    public let edges: [LuxTopologyEdge]
    @Binding public var selectedNodeID: String?

    public init(
        nodes: [LuxTopologyNode],
        edges: [LuxTopologyEdge],
        selectedNodeID: Binding<String?> = .constant(nil)
    ) {
        self.nodes = nodes
        self.edges = edges
        self._selectedNodeID = selectedNodeID
    }

    public var body: some View {
        let palette = theme.palette

        GeometryReader { geo in
            ZStack {
                Canvas { context, size in
                    let lookup = Dictionary(uniqueKeysWithValues: nodes.map { ($0.id, $0) })
                    for edge in edges {
                        guard let from = lookup[edge.fromNodeID],
                              let to = lookup[edge.toNodeID] else { continue }
                        let p1 = CGPoint(x: from.normalizedX * size.width, y: from.normalizedY * size.height)
                        let p2 = CGPoint(x: to.normalizedX * size.width, y: to.normalizedY * size.height)
                        var path = Path()
                        path.move(to: p1)
                        path.addLine(to: p2)

                        let strokeStyle: StrokeStyle
                        let color: Color
                        switch edge.style {
                        case .directSolid:
                            strokeStyle = StrokeStyle(lineWidth: LuxSuiteTokens.Border.topologySolid)
                            color = palette.borderStrong.color
                        case .relayDashed:
                            strokeStyle = StrokeStyle(
                                lineWidth: LuxSuiteTokens.Border.topologyDashed,
                                dash: [LuxSuiteTokens.Spacing.xs, LuxSuiteTokens.Spacing.xs]
                            )
                            color = palette.textMuted.color
                        case .inactive:
                            strokeStyle = StrokeStyle(lineWidth: LuxSuiteTokens.Border.topologyInactive)
                            color = palette.border.color
                        }
                        context.stroke(path, with: .color(color), style: strokeStyle)
                    }
                }

                ForEach(nodes) { node in
                    let isSelected = selectedNodeID == node.id
                    Button {
                        selectedNodeID = node.id
                    } label: {
                        HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                            LuxStatusDot(tone: node.tone)
                            VStack(alignment: .leading, spacing: .zero) {
                                Text(node.title)
                                    .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .medium))
                                    .foregroundStyle(palette.textPrimary.color)
                                if !node.subtitle.isEmpty {
                                    Text(node.subtitle)
                                        .font(.system(size: LuxSuiteTokens.Typography.micro))
                                        .foregroundStyle(palette.textMuted.color)
                                        .luxTabularDigits()
                                }
                            }
                        }
                        .padding(.horizontal, LuxSuiteTokens.Spacing.md)
                        .padding(.vertical, LuxSuiteTokens.Spacing.sm)
                        .luxCardSurface(
                            cornerRadius: LuxSuiteTokens.Radius.sm,
                            fillSecondary: isSelected
                        )
                    }
                    .buttonStyle(.plain)
                    .position(
                        x: node.normalizedX * geo.size.width,
                        y: node.normalizedY * geo.size.height
                    )
                }
            }
        }
        .background(palette.bgCanvas.color)
    }
}

// MARK: - Slot 7: LuxSparklineView

public struct LuxSparklineView: View {
    @Environment(\.luxResolvedTheme) private var theme

    public let series: LuxSparklineSeries
    public let title: String
    public let tone: LuxSemanticTone

    public init(
        series: LuxSparklineSeries,
        title: String = "",
        tone: LuxSemanticTone = .neutral
    ) {
        self.series = series
        self.title = title
        self.tone = tone
    }

    public var body: some View {
        let palette = theme.palette
        let strokeColor = tone == .neutral ? palette.textPrimary.color : tone.color(in: palette)

        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xs) {
            if !title.isEmpty {
                HStack {
                    Text(title)
                        .font(.system(size: LuxSuiteTokens.Typography.caption))
                        .foregroundStyle(palette.textSecondary.color)
                    Spacer()
                    Text(formattedLatest)
                        .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .medium))
                        .foregroundStyle(palette.textPrimary.color)
                        .luxTabularDigits()
                }
            }

            Canvas { context, size in
                let points = series.normalizedPoints(in: size)
                guard let first = points.first else { return }
                var line = Path()
                line.move(to: first)
                for pt in points.dropFirst() {
                    line.addLine(to: pt)
                }
                context.stroke(
                    line,
                    with: .color(strokeColor),
                    style: StrokeStyle(
                        lineWidth: LuxSuiteTokens.Border.sparklineStroke,
                        lineCap: .round,
                        lineJoin: .round
                    )
                )
            }
            .frame(height: LuxSuiteTokens.Metrics.controlLG)
        }
    }

    private var formattedLatest: String {
        let value = String(format: "%.1f", series.latestValue)
        return series.unitLabel.isEmpty ? value : "\(value) \(series.unitLabel)"
    }
}
