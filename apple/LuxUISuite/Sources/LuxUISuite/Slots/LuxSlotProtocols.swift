// SPDX-License-Identifier: MIT OR Apache-2.0
// Protocols & data models for all 7-app exclusive native business slots:
// LuxVideoMirrorSlot, LuxNativeContentSlotHost, LuxNonActivatingOverlay,
// LuxTopologyCanvasSlot, LuxUnifiedComposer, LuxMasterDetailSplit,
// LuxSparklineView, LuxQrScannerSlot.

import Foundation
import CoreGraphics

// MARK: - 1. Video Mirror Slot (CAMetalLayer)

public struct LuxNormalizedPointerEvent: Equatable, Sendable {
    public enum Kind: String, Equatable, Sendable {
        case down
        case move
        case up
    }

    public let kind: Kind
    /// Normalized [0, 1] x coordinate within active video rect.
    public let x: CGFloat
    /// Normalized [0, 1] y coordinate within active video rect.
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

public enum LuxAspectFitMath {
    public static func fittedRect(contentAspect: CGSize, in bounds: CGRect) -> CGRect {
        guard contentAspect.width > 0, contentAspect.height > 0,
              bounds.width > 0, bounds.height > 0 else {
            return bounds
        }
        let scale = min(bounds.width / contentAspect.width, bounds.height / contentAspect.height)
        let width = contentAspect.width * scale
        let height = contentAspect.height * scale
        return CGRect(
            x: bounds.midX - width / 2.0,
            y: bounds.midY - height / 2.0,
            width: width,
            height: height
        )
    }

    public static func normalizedPoint(_ point: CGPoint, in fittedRect: CGRect) -> CGPoint? {
        guard fittedRect.width > 0, fittedRect.height > 0, fittedRect.contains(point) else {
            return nil
        }
        return CGPoint(
            x: (point.x - fittedRect.minX) / fittedRect.width,
            y: (point.y - fittedRect.minY) / fittedRect.height
        )
    }
}

// MARK: - 2. Native Content Slot Host

public protocol LuxNativeContentSlotProvider: AnyObject {
    var slotIdentifier: String { get }
    func nativeSlotDidResize(to size: CGSize)
}

// MARK: - 3. Non-Activating Overlay

public struct LuxOverlayFrameSpec: Equatable, Sendable {
    public let size: CGSize
    public let anchorPoint: CGPoint
    public let policy: LuxFloatingPanelPolicy

    public init(
        size: CGSize,
        anchorPoint: CGPoint,
        policy: LuxFloatingPanelPolicy = .standard
    ) {
        self.size = size
        self.anchorPoint = anchorPoint
        self.policy = policy
    }
}

// MARK: - 4. Topology Canvas Slot

public enum LuxTopologyLinkStyle: String, Codable, Sendable {
    case directSolid
    case relayDashed
    case inactive
}

public struct LuxTopologyNode: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    /// Normalized canvas position [0, 1].
    public let normalizedX: CGFloat
    public let normalizedY: CGFloat
    public let tone: LuxSemanticTone

    public init(
        id: String,
        title: String,
        subtitle: String = "",
        normalizedX: CGFloat,
        normalizedY: CGFloat,
        tone: LuxSemanticTone = .neutral
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.normalizedX = max(0.05, min(0.95, normalizedX))
        self.normalizedY = max(0.08, min(0.92, normalizedY))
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

// MARK: - 5. Unified Composer Slot

public struct LuxComposerAttachment: Identifiable, Equatable, Codable, Sendable {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct LuxComposerSubmission: Equatable, Codable, Sendable {
    public let text: String
    public let attachments: [LuxComposerAttachment]

    public init(text: String, attachments: [LuxComposerAttachment] = []) {
        self.text = text
        self.attachments = attachments
    }
}

// MARK: - 6. Master-Detail Split Metrics

public struct LuxMasterDetailSplitSpec: Equatable, Sendable {
    public let defaultWidth: CGFloat
    public let minWidth: CGFloat
    public let maxWidth: CGFloat

    public init(
        defaultWidth: CGFloat = LuxSuiteTokens.Metrics.settingsSidebarMax,
        minWidth: CGFloat = LuxSuiteTokens.Metrics.settingsSidebarDefault,
        maxWidth: CGFloat = LuxSuiteTokens.Metrics.pickerWidth
    ) {
        self.defaultWidth = defaultWidth
        self.minWidth = minWidth
        self.maxWidth = maxWidth
    }

    public func clamp(_ width: CGFloat) -> CGFloat {
        min(maxWidth, max(minWidth, width))
    }
}

// MARK: - 7. Sparkline Series

public struct LuxSparklineSeries: Equatable, Sendable {
    public let samples: [Double]
    public let unitLabel: String

    public init(samples: [Double], unitLabel: String = "") {
        self.samples = samples
        self.unitLabel = unitLabel
    }

    public var latestValue: Double { samples.last ?? 0 }
    public var peakValue: Double { samples.max() ?? 0 }

    public func normalizedPoints(in size: CGSize) -> [CGPoint] {
        guard samples.count >= 2, size.width > 0, size.height > 0 else { return [] }
        let minVal = samples.min() ?? 0
        let maxVal = max(samples.max() ?? 1, minVal + 0.0001)
        let span = maxVal - minVal
        let stepX = size.width / CGFloat(samples.count - 1)
        return samples.enumerated().map { idx, val in
            let ratio = CGFloat((val - minVal) / span)
            return CGPoint(
                x: CGFloat(idx) * stepX,
                y: size.height - ratio * size.height
            )
        }
    }
}

// MARK: - 8. QR Scanner Result

public struct LuxQrScanResult: Equatable, Codable, Sendable {
    public let payload: String
    public let scannedAt: Date

    public init(payload: String, scannedAt: Date = Date()) {
        self.payload = payload
        self.scannedAt = scannedAt
    }
}
