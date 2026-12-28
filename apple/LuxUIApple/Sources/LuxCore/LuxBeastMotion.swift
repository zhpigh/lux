// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

/// Evaluated affine transform for a single vector layer at a point in time.
public struct LuxLayerTransform: Equatable, Sendable {
    public let rotationDegrees: Double
    public let translateX: CGFloat
    public let translateY: CGFloat
    public let scaleX: CGFloat
    public let scaleY: CGFloat

    public static let identity = LuxLayerTransform(
        rotationDegrees: 0,
        translateX: 0,
        translateY: 0,
        scaleX: 1,
        scaleY: 1
    )

    public init(
        rotationDegrees: Double,
        translateX: CGFloat,
        translateY: CGFloat,
        scaleX: CGFloat,
        scaleY: CGFloat
    ) {
        self.rotationDegrees = rotationDegrees
        self.translateX = translateX
        self.translateY = translateY
        self.scaleX = scaleX
        self.scaleY = scaleY
    }

    /// Builds a `CGAffineTransform` centered around `pivot` in viewBox coordinates.
    public func affineTransform(around pivot: CGPoint) -> CGAffineTransform {
        let radians = CGFloat(rotationDegrees * .pi / 180.0)
        var t = CGAffineTransform.identity
        t = t.translatedBy(x: pivot.x + translateX, y: pivot.y + translateY)
        t = t.rotated(by: radians)
        t = t.scaledBy(x: scaleX, y: scaleY)
        t = t.translatedBy(x: -pivot.x, y: -pivot.y)
        return t
    }
}

/// Deterministic keyframe evaluator using `cubic-bezier(0.22, 1, 0.36, 1)`.
/// Strictly guarantees `t <= 0` and `t >= duration` evaluate to `.identity` (resting frame == official SVG).
public enum LuxBeastMotionEvaluator {
    /// Evaluates cubic-bezier `(0.22, 1.0, 0.36, 1.0)` easing for normalized progress `u` in `[0, 1]`.
    public static func easeOutQuinticLike(_ u: Double) -> Double {
        let clamped = max(0.0, min(1.0, u))
        return cubicBezierY(x: clamped, x1: 0.22, y1: 1.0, x2: 0.36, y2: 1.0)
    }

    public static func evaluate(
        spec: LuxBeastVectorSpec,
        role: LuxVectorLayer.Role,
        elapsed: Double
    ) -> LuxLayerTransform {
        let delay = (role == .secondaryAccent) ? spec.secondaryDelay : 0.0
        let localElapsed = elapsed - delay
        let activeDuration = max(0.01, spec.duration - delay)

        if localElapsed <= 0.0 || localElapsed >= activeDuration {
            return .identity
        }

        let normalized = localElapsed / activeDuration
        let keyframes = (role == .secondaryAccent) ? spec.secondaryKeyframes : spec.primaryKeyframes
        return interpolate(keyframes: keyframes, at: normalized)
    }

    private static func interpolate(keyframes: [LuxLayerKeyframe], at t: Double) -> LuxLayerTransform {
        guard keyframes.count >= 2 else { return .identity }
        if t <= keyframes[0].time || t >= keyframes[keyframes.count - 1].time {
            return .identity
        }

        var lower = keyframes[0]
        var upper = keyframes[keyframes.count - 1]
        for idx in 0..<(keyframes.count - 1) {
            if t >= keyframes[idx].time && t <= keyframes[idx + 1].time {
                lower = keyframes[idx]
                upper = keyframes[idx + 1]
                break
            }
        }

        let span = max(0.0001, upper.time - lower.time)
        let localT = (t - lower.time) / span
        let eased = easeOutQuinticLike(localT)
        let e = CGFloat(eased)

        return LuxLayerTransform(
            rotationDegrees: lower.rotationDegrees + (upper.rotationDegrees - lower.rotationDegrees) * eased,
            translateX: lower.translateX + (upper.translateX - lower.translateX) * e,
            translateY: lower.translateY + (upper.translateY - lower.translateY) * e,
            scaleX: lower.scaleX + (upper.scaleX - lower.scaleX) * e,
            scaleY: lower.scaleY + (upper.scaleY - lower.scaleY) * e
        )
    }

    private static func cubicBezierY(x: Double, x1: Double, y1: Double, x2: Double, y2: Double) -> Double {
        var t = x
        for _ in 0..<6 {
            let inv = 1.0 - t
            let cx = 3.0 * inv * inv * t * x1 + 3.0 * inv * t * t * x2 + t * t * t
            let dx = 3.0 * inv * inv * x1 + 6.0 * inv * t * (x2 - x1) + 3.0 * t * t * (1.0 - x2)
            let err = cx - x
            if abs(err) < 1e-5 || abs(dx) < 1e-6 { break }
            t = max(0.0, min(1.0, t - err / dx))
        }
        let inv = 1.0 - t
        return 3.0 * inv * inv * t * y1 + 3.0 * inv * t * t * y2 + t * t * t
    }
}

/// Checks OS reduced-motion accessibility setting.
@MainActor
public enum LuxAccessibilityMotion {
    public static var shouldReduceMotion: Bool {
        #if canImport(AppKit)
        return NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        #elseif canImport(UIKit)
        return UIAccessibility.isReduceMotionEnabled
        #else
        return false
        #endif
    }
}

/// One-shot 380ms beast click animation driver with 1.2s throttle and strict 0% idle CPU.
@MainActor
public final class LuxBeastMotionDriver: ObservableObject {
    @Published public private(set) var elapsed: Double = 0
    @Published public private(set) var isPlaying: Bool = false

    private var timer: Timer?
    private var startDate: Date?
    private var lastTriggerDate: Date = .distantPast
    private let throttleInterval: Double

    public init(throttleInterval: Double = LuxMetrics.beastClickThrottleInterval) {
        self.throttleInterval = throttleInterval
    }

    deinit {
        timer?.invalidate()
    }

    /// Triggers a single play if outside throttle window and reduce-motion is disabled.
    @discardableResult
    public func trigger(
        spec: LuxBeastVectorSpec,
        now: Date = Date(),
        reduceMotion: Bool? = nil
    ) -> Bool {
        let shouldSkip = reduceMotion ?? LuxAccessibilityMotion.shouldReduceMotion
        if shouldSkip { return false }
        guard now.timeIntervalSince(lastTriggerDate) >= throttleInterval else { return false }

        lastTriggerDate = now
        startDate = now
        elapsed = 0
        isPlaying = true
        timer?.invalidate()

        let duration = spec.duration
        let stepInterval = 1.0 / 60.0
        timer = Timer.scheduledTimer(withTimeInterval: stepInterval, repeats: true) { [weak self] activeTimer in
            Task { @MainActor [weak self] in
                guard let self, let start = self.startDate else {
                    activeTimer.invalidate()
                    return
                }
                let dt = Date().timeIntervalSince(start)
                if dt >= duration {
                    self.stopImmediately()
                } else {
                    self.elapsed = dt
                }
            }
        }
        return true
    }

    /// Immediately halts timer and returns to resting frame (0% CPU).
    public func stopImmediately() {
        timer?.invalidate()
        timer = nil
        startDate = nil
        elapsed = 0
        isPlaying = false
    }
}

/// Renders any official Sovereign Suite spirit beast mark with optional 380ms tap micro-motion.
public struct LuxBeastMarkView: View {
    @Environment(\.luxTheme) private var theme
    @StateObject private var driver = LuxBeastMotionDriver()

    private let beast: LuxBeastKind
    private let size: CGFloat
    private let tint: LuxColorToken?
    private let interactive: Bool

    public init(
        beast: LuxBeastKind = .jvs,
        size: CGFloat? = nil,
        tint: LuxColorToken? = nil,
        interactive: Bool = true
    ) {
        self.beast = beast
        self.size = size ?? LuxMetrics.sidebarIconSize
        self.tint = tint
        self.interactive = interactive
    }

    public var body: some View {
        let spec = LuxBeastVectorSpec.spec(for: beast)
        let resolvedTint = (tint ?? theme.palette.textPrimary).swiftUIColor

        Canvas { context, canvasSize in
            let side = min(canvasSize.width, canvasSize.height)
            let scale = side / spec.viewBoxSize
            let originX = (canvasSize.width - side) * 0.5
            let originY = (canvasSize.height - side) * 0.5

            for layer in spec.layers {
                let baseCG = LuxSVGPathParser.cgPath(from: layer.pathData)
                let motion = driver.isPlaying
                    ? LuxBeastMotionEvaluator.evaluate(spec: spec, role: layer.role, elapsed: driver.elapsed)
                    : .identity

                var transform = motion.affineTransform(around: layer.pivot)
                    .concatenating(CGAffineTransform(scaleX: scale, y: scale))
                    .concatenating(CGAffineTransform(translationX: originX, y: originY))

                let finalPath = baseCG.copy(using: &transform).map(Path.init) ?? Path(baseCG)
                context.fill(
                    finalPath,
                    with: .color(resolvedTint.opacity(layer.fillOpacity)),
                    style: FillStyle(eoFill: true)
                )
            }
        }
        .frame(width: size, height: size)
        .contentShape(Rectangle())
        .onTapGesture {
            if interactive {
                driver.trigger(spec: spec)
            }
        }
        .accessibilityLabel(beast.displayName)
    }
}
