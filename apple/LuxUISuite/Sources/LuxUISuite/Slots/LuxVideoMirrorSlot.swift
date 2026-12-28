// SPDX-License-Identifier: MIT OR Apache-2.0
// Slot 1: LuxVideoMirrorSlot — zero-copy CAMetalLayer native surface host
// for mgo phone screen mirroring (macOS AppKit & iOS UIKit).

import SwiftUI
#if canImport(QuartzCore)
import QuartzCore
#endif
#if canImport(Metal)
import Metal
#endif

#if os(macOS)
import AppKit

public final class LuxMetalMirrorNSView: NSView {
    public weak var mirrorDelegate: LuxVideoMirrorSurfaceDelegate?
    public var contentAspectSize: CGSize = CGSize(width: 9, height: 19.5)
    private var attachedLayer: Bool = false

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func makeBackingLayer() -> CALayer {
        let metalLayer = CAMetalLayer()
        #if canImport(Metal)
        metalLayer.device = MTLCreateSystemDefaultDevice()
        metalLayer.pixelFormat = .bgra8Unorm
        #endif
        metalLayer.framebufferOnly = true
        metalLayer.contentsGravity = .resizeAspect
        metalLayer.backgroundColor = LuxSuiteTokens.dark.islandOledBlack.cgColor
        return metalLayer
    }

    public override func layout() {
        super.layout()
        guard let metalLayer = layer as? CAMetalLayer else { return }
        let scale = window?.backingScaleFactor ?? 2.0
        metalLayer.contentsScale = scale
        let drawableSize = CGSize(width: bounds.width * scale, height: bounds.height * scale)
        metalLayer.drawableSize = drawableSize
        if !attachedLayer {
            attachedLayer = true
            mirrorDelegate?.videoMirrorDidAttachMetalLayer(metalLayer, drawableSize: drawableSize)
        } else {
            mirrorDelegate?.videoMirrorDidResize(drawableSize: drawableSize)
        }
    }

    public override func mouseDown(with event: NSEvent) {
        emitPointer(.down, event: event)
    }

    public override func mouseDragged(with event: NSEvent) {
        emitPointer(.move, event: event)
    }

    public override func mouseUp(with event: NSEvent) {
        emitPointer(.up, event: event)
    }

    private func emitPointer(_ kind: LuxNormalizedPointerEvent.Kind, event: NSEvent) {
        let local = convert(event.locationInWindow, from: nil)
        let topLeftPoint = CGPoint(x: local.x, y: bounds.height - local.y)
        let fitted = LuxAspectFitMath.fittedRect(contentAspect: contentAspectSize, in: bounds)
        if let norm = LuxAspectFitMath.normalizedPoint(topLeftPoint, in: fitted) {
            mirrorDelegate?.videoMirrorDidReceivePointer(
                LuxNormalizedPointerEvent(kind: kind, x: norm.x, y: norm.y)
            )
        }
    }
}

public struct LuxVideoMirrorSlot: NSViewRepresentable {
    public let contentAspectSize: CGSize
    public weak var delegate: LuxVideoMirrorSurfaceDelegate?

    public init(
        contentAspectSize: CGSize = CGSize(width: 9, height: 19.5),
        delegate: LuxVideoMirrorSurfaceDelegate? = nil
    ) {
        self.contentAspectSize = contentAspectSize
        self.delegate = delegate
    }

    public func makeNSView(context: Context) -> LuxMetalMirrorNSView {
        let view = LuxMetalMirrorNSView(frame: .zero)
        view.contentAspectSize = contentAspectSize
        view.mirrorDelegate = delegate
        return view
    }

    public func updateNSView(_ nsView: LuxMetalMirrorNSView, context: Context) {
        nsView.contentAspectSize = contentAspectSize
        nsView.mirrorDelegate = delegate
    }
}

#else
import UIKit

public final class LuxMetalMirrorUIView: UIView {
    public weak var mirrorDelegate: LuxVideoMirrorSurfaceDelegate?
    public var contentAspectSize: CGSize = CGSize(width: 9, height: 19.5)
    private var attachedLayer = false

    public override class var layerClass: AnyClass { CAMetalLayer.self }

    public var metalLayer: CAMetalLayer? { layer as? CAMetalLayer }

    public override func layoutSubviews() {
        super.layoutSubviews()
        guard let metalLayer else { return }
        #if canImport(Metal)
        if metalLayer.device == nil {
            metalLayer.device = MTLCreateSystemDefaultDevice()
            metalLayer.pixelFormat = .bgra8Unorm
            metalLayer.framebufferOnly = true
            metalLayer.backgroundColor = LuxSuiteTokens.dark.islandOledBlack.cgColor
        }
        #endif
        let scale = window?.screen.scale ?? 2.0
        metalLayer.contentsScale = scale
        let drawableSize = CGSize(width: bounds.width * scale, height: bounds.height * scale)
        metalLayer.drawableSize = drawableSize
        if !attachedLayer {
            attachedLayer = true
            mirrorDelegate?.videoMirrorDidAttachMetalLayer(metalLayer, drawableSize: drawableSize)
        } else {
            mirrorDelegate?.videoMirrorDidResize(drawableSize: drawableSize)
        }
    }
}

public struct LuxVideoMirrorSlot: UIViewRepresentable {
    public let contentAspectSize: CGSize
    public weak var delegate: LuxVideoMirrorSurfaceDelegate?

    public init(
        contentAspectSize: CGSize = CGSize(width: 9, height: 19.5),
        delegate: LuxVideoMirrorSurfaceDelegate? = nil
    ) {
        self.contentAspectSize = contentAspectSize
        self.delegate = delegate
    }

    public func makeUIView(context: Context) -> LuxMetalMirrorUIView {
        let view = LuxMetalMirrorUIView(frame: .zero)
        view.contentAspectSize = contentAspectSize
        view.mirrorDelegate = delegate
        return view
    }

    public func updateUIView(_ uiView: LuxMetalMirrorUIView, context: Context) {
        uiView.contentAspectSize = contentAspectSize
        uiView.mirrorDelegate = delegate
    }
}
#endif
