// SPDX-License-Identifier: MIT OR Apache-2.0
// Reusable Native Business Slots for ori · emo · flx · mgo · sen · jvs · neo:
// LuxVideoMirrorSlot, LuxNativeContentSlotHost, LuxTopologyCanvasSlot,
// LuxSparklineView, LuxUnifiedComposer, LuxQrPairingSlot.

import CoreGraphics
import LuxCore
import LuxTokens
import SwiftUI

public struct LuxNormalizedPointerEvent: Equatable, Sendable {
    public enum Kind: String, Equatable, Sendable { case down, move, up }
    public let kind: Kind
    public let x: CGFloat
    public let y: CGFloat

    public init(kind: Kind, x: CGFloat, y: CGFloat) {
        self.kind = kind
        self.x = max(0, min(1, x))
        self.y = max(0, min(1, y))
    }
}

public protocol LuxVideoMirrorSurfaceDelegate: AnyObject {
    func videoMirrorDidAttachMetalLayer(_ layer: AnyObject, drawableSize: CGSize)
    func videoMirrorDidResize(drawableSize: CGSize)
    func videoMirrorDidReceivePointer(_ event: LuxNormalizedPointerEvent)
}

public protocol LuxNativeContentSlotProvider: AnyObject {
    var slotIdentifier: String { get }
    func nativeSlotDidResize(to size: CGSize)
}

public enum LuxAspectFitMath {
    public static func fittedRect(contentAspect: CGSize, in bounds: CGRect) -> CGRect {
        guard contentAspect.width > 0, contentAspect.height > 0,
              bounds.width > 0, bounds.height > 0 else { return bounds }
        let scale = min(bounds.width / contentAspect.width, bounds.height / contentAspect.height)
        let w = contentAspect.width * scale
        let h = contentAspect.height * scale
        return CGRect(x: bounds.midX - w * 0.5, y: bounds.midY - h * 0.5, width: w, height: h)
    }
}

// MARK: - Topology Canvas Slot

public enum LuxTopologyLinkStyle: String, Codable, Sendable {
    case directSolid, relayDashed, inactive
}

public struct LuxTopologyNode: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let normalizedX: CGFloat
    public let normalizedY: CGFloat
    public let tone: LuxSemanticTone

    public init(id: String, title: String, subtitle: String = "", normalizedX: CGFloat, normalizedY: CGFloat, tone: LuxSemanticTone = .neutral) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.normalizedX = max(0.08, min(0.92, normalizedX))
        self.normalizedY = max(0.12, min(0.88, normalizedY))
        self.tone = tone
    }
}

public struct LuxTopologyEdge: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let fromNodeID: String
    public let toNodeID: String
    public let style: LuxTopologyLinkStyle

    public init(id: String, fromNodeID: String, toNodeID: String, style: LuxTopologyLinkStyle) {
        self.id = id
        self.fromNodeID = fromNodeID
        self.toNodeID = toNodeID
        self.style = style
    }
}

public struct LuxTopologyCanvasSlot: View {
    @Environment(\.luxTheme) private var theme
    public let nodes: [LuxTopologyNode]
    public let edges: [LuxTopologyEdge]

    public init(nodes: [LuxTopologyNode], edges: [LuxTopologyEdge]) {
        self.nodes = nodes
        self.edges = edges
    }

    public var body: some View {
        let p = theme.palette
        GeometryReader { geo in
            ZStack {
                Canvas { context, size in
                    let byID = Dictionary(uniqueKeysWithValues: nodes.map { ($0.id, $0) })
                    for edge in edges {
                        guard let a = byID[edge.fromNodeID], let b = byID[edge.toNodeID] else { continue }
                        var path = Path()
                        path.move(to: CGPoint(x: a.normalizedX * size.width, y: a.normalizedY * size.height))
                        path.addLine(to: CGPoint(x: b.normalizedX * size.width, y: b.normalizedY * size.height))
                        let strokeColor = edge.style == .inactive ? p.border.swiftUIColor : p.borderStrong.swiftUIColor
                        let dash: [CGFloat] = edge.style == .relayDashed ? [5, 4] : []
                        context.stroke(path, with: .color(strokeColor), style: StrokeStyle(lineWidth: 1.25, dash: dash))
                    }
                }

                ForEach(nodes) { node in
                    HStack(spacing: 6) {
                        LuxStatusDot(tone: node.tone)
                        Text(node.title)
                            .font(LuxTypography.caption.font())
                            .foregroundStyle(p.textPrimary.swiftUIColor)
                    }
                    .padding(.horizontal, CGFloat(LuxMetrics.space2))
                    .padding(.vertical, CGFloat(LuxMetrics.space1))
                    .background(Capsule().fill(p.bgCardSecondary.swiftUIColor))
                    .overlay(Capsule().strokeBorder(p.borderStrong.swiftUIColor, lineWidth: 0.5))
                    .position(x: node.normalizedX * geo.size.width, y: node.normalizedY * geo.size.height)
                }
            }
        }
    }
}

// MARK: - Sparkline View

public struct LuxSparklineSeries: Equatable, Sendable {
    public let samples: [Double]
    public let unitLabel: String

    public init(samples: [Double], unitLabel: String = "") {
        self.samples = samples
        self.unitLabel = unitLabel
    }

    public func normalizedPoints(in size: CGSize) -> [CGPoint] {
        guard samples.count >= 2, size.width > 0, size.height > 0 else { return [] }
        let minVal = samples.min() ?? 0
        let maxVal = max(samples.max() ?? 1, minVal + 0.0001)
        let span = maxVal - minVal
        let stepX = size.width / CGFloat(samples.count - 1)
        return samples.enumerated().map { idx, val in
            let ratio = CGFloat((val - minVal) / span)
            return CGPoint(x: CGFloat(idx) * stepX, y: size.height - ratio * size.height)
        }
    }
}

public struct LuxSparklineView: View {
    @Environment(\.luxTheme) private var theme
    public let series: LuxSparklineSeries
    public let tone: LuxSemanticTone

    public init(series: LuxSparklineSeries, tone: LuxSemanticTone = .info) {
        self.series = series
        self.tone = tone
    }

    public var body: some View {
        let p = theme.palette
        let stroke: LuxRgba = switch tone {
        case .success: p.statusSuccess
        case .info: p.statusInfo
        case .warning: p.statusWarning
        case .danger: p.statusDanger
        case .neutral: p.textPrimary
        }

        Canvas { context, size in
            let pts = series.normalizedPoints(in: size)
            guard pts.count >= 2 else { return }
            var line = Path()
            line.move(to: pts[0])
            for pt in pts.dropFirst() { line.addLine(to: pt) }
            context.stroke(line, with: .color(stroke.swiftUIColor), style: StrokeStyle(lineWidth: 1.75, lineCap: .round, lineJoin: .round))
        }
    }
}

// MARK: - Unified Composer Slot

public struct LuxUnifiedComposer: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Binding public var text: String
    public let onSend: (String) -> Void

    public init(text: Binding<String>, onSend: @escaping (String) -> Void) {
        self._text = text
        self.onSend = onSend
    }

    public var body: some View {
        HStack(spacing: CGFloat(LuxMetrics.space2)) {
            LuxTextInput(text: $text, placeholder: locale.string("search"), leadingIconKey: "aiSpark") {
                submit()
            }
            LuxIconButton(
                iconKey: "send",
                role: .toolbar,
                bordered: true,
                accessibilityLabel: locale.string("apply"),
                action: submit
            )
        }
    }

    private func submit() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        onSend(trimmed)
        text = ""
    }
}
