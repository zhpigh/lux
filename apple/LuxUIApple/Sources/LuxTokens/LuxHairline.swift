// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import SwiftUI
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

/// Physical-pixel hairline calculator (`1 / backingScaleFactor` on macOS, `1 / displayScale` on iOS).
public enum LuxHairline {
    /// Exact single physical pixel width (`1.0 / scale`): `1.0pt` at 1x, `0.5pt` at 2x, `0.333pt` at 3x.
    public static func physicalPixel(forScale scale: CGFloat) -> CGFloat {
        let safeScale = max(1.0, scale)
        return 1.0 / safeScale
    }

    /// Standard Lux hairline matching `@media (min-resolution: 2dppx) { --bw: 0.5px }`.
    /// In high-contrast mode, enforces a crisp `1.0pt` minimum stroke for accessibility.
    public static func strokeWidth(
        forScale scale: CGFloat,
        contrast: LuxContrastMode = .standard
    ) -> CGFloat {
        if contrast == .highContrast {
            return 1.0
        }
        return physicalPixel(forScale: scale)
    }

    /// Retina-snapped hairline (`0.5pt` on >=2x displays, `1.0pt` on 1x displays).
    public static func retinaHairline(
        forScale scale: CGFloat,
        contrast: LuxContrastMode = .standard
    ) -> CGFloat {
        if contrast == .highContrast {
            return 1.0
        }
        return scale >= 2.0 ? 0.5 : 1.0
    }

    /// Current primary screen scale factor without creating windows or stealing focus.
    @MainActor
    public static var currentBackingScaleFactor: CGFloat {
        #if canImport(AppKit)
        return NSScreen.main?.backingScaleFactor
            ?? NSScreen.screens.first?.backingScaleFactor
            ?? 2.0
        #elseif canImport(UIKit)
        return UIScreen.main.scale
        #else
        return 2.0
        #endif
    }
}

/// Hairline separator view rendered at exact `1 / displayScale` physical width.
public struct LuxHairlineDivider: View {
    public enum Axis: Sendable {
        case horizontal
        case vertical
    }

    @Environment(\.displayScale) private var displayScale
    private let axis: Axis
    private let color: Color
    private let contrast: LuxContrastMode

    public init(
        axis: Axis = .horizontal,
        color: Color,
        contrast: LuxContrastMode = .standard
    ) {
        self.axis = axis
        self.color = color
        self.contrast = contrast
    }

    public var body: some View {
        let width = LuxHairline.strokeWidth(forScale: displayScale, contrast: contrast)
        switch axis {
        case .horizontal:
            Rectangle()
                .fill(color)
                .frame(height: width)
        case .vertical:
            Rectangle()
                .fill(color)
                .frame(width: width)
        }
    }
}

/// View modifier applying a crisp rounded-rectangle hairline stroke (`1 / displayScale`).
public struct LuxHairlineBorderModifier: ViewModifier {
    @Environment(\.displayScale) private var displayScale
    private let cornerRadius: CGFloat
    private let color: Color
    private let contrast: LuxContrastMode

    public init(cornerRadius: CGFloat, color: Color, contrast: LuxContrastMode = .standard) {
        self.cornerRadius = cornerRadius
        self.color = color
        self.contrast = contrast
    }

    public func body(content: Content) -> some View {
        let width = LuxHairline.strokeWidth(forScale: displayScale, contrast: contrast)
        content.overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(color, lineWidth: width)
        )
    }
}

public extension View {
    func luxHairlineBorder(
        cornerRadius: CGFloat,
        color: Color,
        contrast: LuxContrastMode = .standard
    ) -> some View {
        modifier(LuxHairlineBorderModifier(cornerRadius: cornerRadius, color: color, contrast: contrast))
    }
}
