// SPDX-License-Identifier: MIT OR Apache-2.0
// Unified SVG vector icon renderer backed 100% by LuxIconCatalog (195 icons)
// with automatic RTL mirroring (`mirrorInRtl`) and multi-color flag rendering.
// Zero Image(systemName:) escapes.

import LuxTokens
import SwiftUI
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

public struct LuxIcon: View {
    public enum SizeRole: Sendable {
        case sidebar
        case settings
        case feedback
        case back
        case toolbar
        case collapsedTheme
        case mobileTab
        case inline
        case small
        case flag
        case custom(CGFloat)
    }

    @Environment(\.luxTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.displayScale) private var displayScale

    private let iconKey: String?
    private let explicitVector: LuxVectorIcon?
    private let role: SizeRole
    private let color: LuxRgba?
    private let strokeOverride: CGFloat?

    public init(
        _ key: String,
        role: SizeRole = .sidebar,
        color: LuxRgba? = nil,
        strokeWidth: CGFloat? = nil
    ) {
        self.iconKey = key
        self.explicitVector = nil
        self.role = role
        self.color = color
        self.strokeOverride = strokeWidth
    }

    public init(
        vector: LuxVectorIcon,
        role: SizeRole = .sidebar,
        color: LuxRgba? = nil,
        strokeWidth: CGFloat? = nil
    ) {
        self.iconKey = nil
        self.explicitVector = vector
        self.role = role
        self.color = color
        self.strokeOverride = strokeWidth
    }

    public var resolvedVector: LuxVectorIcon {
        if let explicitVector { return explicitVector }
        if let iconKey, let found = LuxIconCatalog.icon(named: iconKey) { return found }
        return LuxIconCatalog.uiLux
    }

    private var isFlagIcon: Bool {
        if case .flag = role { return true }
        if let iconKey, iconKey.hasPrefix("flag.") { return true }
        return resolvedVector.paths.contains { $0.colorHex != nil }
    }

    public var body: some View {
        let vector = resolvedVector
        let vb = LuxViewBox.parse(vector.viewBox)
        let size = resolvedDimension(vector: vector)
        let aspect = vb.width / max(0.001, vb.height)
        let frameW = aspect >= 1.0 ? size * aspect : size
        let frameH = aspect >= 1.0 ? size : size / max(0.001, aspect)
        let baseTint = color ?? theme.palette.textSecondary
        let shouldMirror = (layoutDirection == .rightToLeft) && vector.mirrorInRtl
        let flagMode = isFlagIcon
        let flagShape = RoundedRectangle(cornerRadius: 2.0, style: .continuous)
        let flagHairline = LuxHairline.strokeWidth(
            displayScale: displayScale,
            contrast: theme.contrastMode,
            surfaceProfile: theme.surfaceProfile
        )
        let flagBorderColor = theme.palette.border.withAlpha(0.12).swiftUIColor

        Canvas { context, canvasSize in
            let rect = CGRect(origin: .zero, size: canvasSize)
            let scale = min(rect.width / vb.width, rect.height / vb.height)

            for p in vector.paths {
                let swiftPath = LuxSVGPathParser.swiftUIPath(
                    from: p.d,
                    in: rect,
                    viewBox: vb,
                    mirrorHorizontally: shouldMirror
                )
                let pathColor: Color
                if let hex = p.colorHex, let parsed = LuxRgba.parseHex(hex) {
                    pathColor = parsed.swiftUIColor.opacity(p.opacity)
                } else {
                    pathColor = baseTint.swiftUIColor.opacity(p.opacity)
                }

                if p.isFill {
                    context.fill(
                        swiftPath,
                        with: .color(pathColor),
                        style: FillStyle(eoFill: p.evenOdd)
                    )
                } else {
                    let nominalStroke = strokeOverride ?? CGFloat(p.strokeWidth > 0 ? p.strokeWidth : resolvedStrokeDefault())
                    let lineWidth = max(0.75, nominalStroke * scale)
                    context.stroke(
                        swiftPath,
                        with: .color(pathColor),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
                    )
                }
            }
        }
        .frame(width: frameW, height: frameH)
        .clipShape(RoundedRectangle(cornerRadius: flagMode ? 2.0 : 0.0, style: .continuous))
        .overlay {
            if flagMode {
                flagShape.strokeBorder(flagBorderColor, lineWidth: flagHairline)
            }
        }
        .accessibilityHidden(true)
    }

    private func resolvedDimension(vector: LuxVectorIcon) -> CGFloat {
        switch role {
        case .sidebar: return CGFloat(LuxMetrics.sidebarIconSize)
        case .settings: return CGFloat(LuxMetrics.settingsIconSize)
        case .feedback: return CGFloat(LuxMetrics.feedbackIconSize)
        case .back: return CGFloat(LuxMetrics.backIconSize)
        case .toolbar: return CGFloat(LuxMetrics.toolbarIconSize)
        case .collapsedTheme: return CGFloat(LuxMetrics.collapsedThemeIconSize)
        case .mobileTab: return CGFloat(LuxFormFactors.Phone.tabIconOptical)
        case .inline: return CGFloat(LuxMetrics.toolbarIconSize)
        case .small: return CGFloat(LuxMetrics.backIconSize - 1.0)
        case .flag: return CGFloat(LuxMetrics.toolbarIconSize)
        case .custom(let v): return v
        }
    }

    private func resolvedStrokeDefault() -> Double {
        switch role {
        case .sidebar: return LuxMetrics.sidebarIconStroke
        case .feedback: return LuxMetrics.feedbackIconStroke
        case .settings: return LuxMetrics.settingsIconStroke
        case .back: return LuxMetrics.backIconStroke
        case .toolbar, .inline: return LuxMetrics.toolbarIconStroke
        default: return LuxMetrics.sidebarIconStroke
        }
    }
}

public struct LuxSpiritMarkView: View {
    @Environment(\.luxTheme) private var theme
    @State private var isPulsing = false
    @State private var lastTap = Date.distantPast

    private let spirit: LuxSpiritKind
    private let size: CGFloat
    private let tint: LuxRgba?
    private let interactive: Bool

    public init(
        spirit: LuxSpiritKind = .jvs,
        size: CGFloat = CGFloat(LuxMetrics.orbMarkSize),
        tint: LuxRgba? = nil,
        interactive: Bool = true
    ) {
        self.spirit = spirit
        self.size = size
        self.tint = tint
        self.interactive = interactive
    }

    public var body: some View {
        let motion = spirit.motionSpec
        let peakDeg = isPulsing ? motion.primaryPeakDeg : 0.0
        let liftY: CGFloat = isPulsing ? -2.0 : 0.0

        LuxIcon(vector: spirit.vectorIcon, role: .custom(size), color: tint ?? theme.palette.textPrimary)
            .rotationEffect(.degrees(peakDeg))
            .offset(y: liftY)
            .contentShape(Rectangle())
            .onTapGesture {
                guard interactive, !theme.reducedMotion else { return }
                let now = Date()
                let throttle = Double(LuxMotion.spiritThrottleMs) / 1000.0
                guard now.timeIntervalSince(lastTap) >= throttle else { return }
                lastTap = now
                let halfDur = spirit.durationSeconds * 0.45
                let c = motion.curve
                withAnimation(.timingCurve(c.x1, c.y1, c.x2, c.y2, duration: halfDur)) {
                    isPulsing = true
                }
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: UInt64(halfDur * 1_000_000_000))
                    withAnimation(.easeOut(duration: spirit.durationSeconds * 0.55)) {
                        isPulsing = false
                    }
                }
            }
            .accessibilityLabel(spirit.brandCode)
    }
}

public typealias LuxBeastMarkView = LuxSpiritMarkView
