// SPDX-License-Identifier: MIT OR Apache-2.0
// Full SVG 1.1 path (`d`) parser supporting M/m, L/l, H/h, V/v, C/c, S/s, Q/q, T/t, A/a, Z/z
// and arbitrary viewBox rectangles (24x24 UI, 512x512 spirits, 24x16 multi-color flags).

import CoreGraphics
import Foundation
import SwiftUI

public struct LuxViewBox: Equatable, Sendable {
    public let minX: CGFloat
    public let minY: CGFloat
    public let width: CGFloat
    public let height: CGFloat

    public static let square24 = LuxViewBox(minX: 0, minY: 0, width: 24, height: 24)
    public static let square512 = LuxViewBox(minX: 0, minY: 0, width: 512, height: 512)

    public init(minX: CGFloat, minY: CGFloat, width: CGFloat, height: CGFloat) {
        self.minX = minX
        self.minY = minY
        self.width = max(0.001, width)
        self.height = max(0.001, height)
    }

    public static func parse(_ raw: String) -> LuxViewBox {
        let parts = raw
            .split { $0 == " " || $0 == "," || $0 == "\t" }
            .compactMap { Double($0) }
        guard parts.count >= 4 else { return .square24 }
        return LuxViewBox(
            minX: CGFloat(parts[0]),
            minY: CGFloat(parts[1]),
            width: CGFloat(parts[2]),
            height: CGFloat(parts[3])
        )
    }
}

public enum LuxSVGPathParser {
    private static let cacheLock = NSLock()
    private static var pathCache: [String: CGPath] = [:]

    public static func cgPath(from d: String) -> CGPath {
        cacheLock.lock()
        if let cached = pathCache[d] {
            cacheLock.unlock()
            return cached
        }
        cacheLock.unlock()

        let parsed = parseUncached(d)
        cacheLock.lock()
        if pathCache.count > 2048 {
            pathCache.removeAll(keepingCapacity: true)
        }
        pathCache[d] = parsed
        cacheLock.unlock()
        return parsed
    }

    public static func swiftUIPath(
        from d: String,
        in rect: CGRect,
        viewBox: LuxViewBox = .square24,
        mirrorHorizontally: Bool = false
    ) -> Path {
        let base = cgPath(from: d)
        guard rect.width > 0, rect.height > 0 else { return Path() }
        let scale = min(rect.width / viewBox.width, rect.height / viewBox.height)
        let renderedW = viewBox.width * scale
        let renderedH = viewBox.height * scale
        let dx = rect.minX + (rect.width - renderedW) * 0.5
        let dy = rect.minY + (rect.height - renderedH) * 0.5

        var transform = CGAffineTransform.identity
        if mirrorHorizontally {
            transform = transform.translatedBy(x: dx + renderedW, y: dy)
            transform = transform.scaledBy(x: -scale, y: scale)
        } else {
            transform = transform.translatedBy(x: dx, y: dy)
            transform = transform.scaledBy(x: scale, y: scale)
        }
        transform = transform.translatedBy(x: -viewBox.minX, y: -viewBox.minY)

        if let copy = base.copy(using: &transform) {
            return Path(copy)
        }
        return Path(base)
    }

    private static func parseUncached(_ d: String) -> CGPath {
        let chars = Array(d)
        let count = chars.count
        var i = 0
        let path = CGMutablePath()
        var current = CGPoint.zero
        var subpathStart = CGPoint.zero
        var lastCubicControl: CGPoint?
        var lastQuadControl: CGPoint?
        var command: Character = "M"

        func skipSeparators() {
            while i < count {
                let c = chars[i]
                if c == " " || c == "\t" || c == "\n" || c == "\r" || c == "," {
                    i += 1
                } else {
                    break
                }
            }
        }

        func hasNumberAhead() -> Bool {
            skipSeparators()
            guard i < count else { return false }
            let c = chars[i]
            return c.isNumber || c == "+" || c == "-" || c == "."
        }

        func readFlag() -> Bool? {
            skipSeparators()
            guard i < count else { return nil }
            let c = chars[i]
            if c == "0" { i += 1; return false }
            if c == "1" { i += 1; return true }
            return nil
        }

        func readNumber() -> CGFloat? {
            skipSeparators()
            guard i < count else { return nil }
            let start = i
            if chars[i] == "+" || chars[i] == "-" { i += 1 }
            var hasDot = false
            var hasDigit = false
            while i < count {
                let ch = chars[i]
                if ch.isNumber {
                    hasDigit = true
                    i += 1
                } else if ch == "." && !hasDot {
                    hasDot = true
                    i += 1
                } else if (ch == "e" || ch == "E") && hasDigit {
                    i += 1
                    if i < count && (chars[i] == "+" || chars[i] == "-") { i += 1 }
                } else {
                    break
                }
            }
            guard hasDigit, let v = Double(String(chars[start..<i])) else {
                i = start
                return nil
            }
            return CGFloat(v)
        }

        while true {
            skipSeparators()
            guard i < count else { break }
            let ch = chars[i]
            if ch.isLetter && ch != "e" && ch != "E" {
                command = ch
                i += 1
                if command == "Z" || command == "z" {
                    path.closeSubpath()
                    current = subpathStart
                    lastCubicControl = nil
                    lastQuadControl = nil
                    continue
                }
            } else if !hasNumberAhead() {
                i += 1
                continue
            }

            switch command {
            case "M", "m":
                guard let x = readNumber(), let y = readNumber() else { break }
                let dest = command == "m" ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.move(to: dest)
                current = dest
                subpathStart = dest
                lastCubicControl = nil
                lastQuadControl = nil
                command = (command == "m") ? "l" : "L"

            case "L", "l":
                guard let x = readNumber(), let y = readNumber() else { break }
                let dest = command == "l" ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addLine(to: dest)
                current = dest
                lastCubicControl = nil
                lastQuadControl = nil

            case "H", "h":
                guard let x = readNumber() else { break }
                let dest = CGPoint(x: command == "h" ? current.x + x : x, y: current.y)
                path.addLine(to: dest)
                current = dest
                lastCubicControl = nil
                lastQuadControl = nil

            case "V", "v":
                guard let y = readNumber() else { break }
                let dest = CGPoint(x: current.x, y: command == "v" ? current.y + y : y)
                path.addLine(to: dest)
                current = dest
                lastCubicControl = nil
                lastQuadControl = nil

            case "C", "c":
                guard let x1 = readNumber(), let y1 = readNumber(),
                      let x2 = readNumber(), let y2 = readNumber(),
                      let x = readNumber(), let y = readNumber() else { break }
                let rel = (command == "c")
                let cp1 = rel ? CGPoint(x: current.x + x1, y: current.y + y1) : CGPoint(x: x1, y: y1)
                let cp2 = rel ? CGPoint(x: current.x + x2, y: current.y + y2) : CGPoint(x: x2, y: y2)
                let dest = rel ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addCurve(to: dest, control1: cp1, control2: cp2)
                current = dest
                lastCubicControl = cp2
                lastQuadControl = nil

            case "S", "s":
                guard let x2 = readNumber(), let y2 = readNumber(),
                      let x = readNumber(), let y = readNumber() else { break }
                let rel = (command == "s")
                let cp1: CGPoint
                if let prev = lastCubicControl {
                    cp1 = CGPoint(x: 2 * current.x - prev.x, y: 2 * current.y - prev.y)
                } else {
                    cp1 = current
                }
                let cp2 = rel ? CGPoint(x: current.x + x2, y: current.y + y2) : CGPoint(x: x2, y: y2)
                let dest = rel ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addCurve(to: dest, control1: cp1, control2: cp2)
                current = dest
                lastCubicControl = cp2
                lastQuadControl = nil

            case "Q", "q":
                guard let x1 = readNumber(), let y1 = readNumber(),
                      let x = readNumber(), let y = readNumber() else { break }
                let rel = (command == "q")
                let cp = rel ? CGPoint(x: current.x + x1, y: current.y + y1) : CGPoint(x: x1, y: y1)
                let dest = rel ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addQuadCurve(to: dest, control: cp)
                current = dest
                lastQuadControl = cp
                lastCubicControl = nil

            case "T", "t":
                guard let x = readNumber(), let y = readNumber() else { break }
                let rel = (command == "t")
                let cp: CGPoint
                if let prev = lastQuadControl {
                    cp = CGPoint(x: 2 * current.x - prev.x, y: 2 * current.y - prev.y)
                } else {
                    cp = current
                }
                let dest = rel ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addQuadCurve(to: dest, control: cp)
                current = dest
                lastQuadControl = cp
                lastCubicControl = nil

            case "A", "a":
                guard let rx = readNumber(), let ry = readNumber(),
                      let rotationDeg = readNumber(),
                      let largeArc = readFlag(), let sweep = readFlag(),
                      let x = readNumber(), let y = readNumber() else { break }
                let rel = (command == "a")
                let dest = rel ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                appendSvgArc(
                    to: path,
                    from: current,
                    to: dest,
                    rx: rx,
                    ry: ry,
                    xAxisRotationDeg: rotationDeg,
                    largeArc: largeArc,
                    sweep: sweep
                )
                current = dest
                lastCubicControl = nil
                lastQuadControl = nil

            default:
                break
            }
        }
        return path.copy() ?? path
    }

    /// W3C SVG 1.1 F.6.5 elliptical arc endpoint-to-center conversion approximated by <= 90 deg cubic Beziers.
    private static func appendSvgArc(
        to path: CGMutablePath,
        from p1: CGPoint,
        to p2: CGPoint,
        rx rawRx: CGFloat,
        ry rawRy: CGFloat,
        xAxisRotationDeg: CGFloat,
        largeArc: Bool,
        sweep: Bool
    ) {
        if abs(p1.x - p2.x) < 1e-6 && abs(p1.y - p2.y) < 1e-6 { return }
        var rx = abs(Double(rawRx))
        var ry = abs(Double(rawRy))
        if rx < 1e-6 || ry < 1e-6 {
            path.addLine(to: p2)
            return
        }

        let phi = Double(xAxisRotationDeg) * .pi / 180.0
        let cosPhi = cos(phi)
        let sinPhi = sin(phi)
        let dx2 = Double(p1.x - p2.x) * 0.5
        let dy2 = Double(p1.y - p2.y) * 0.5
        let x1p = cosPhi * dx2 + sinPhi * dy2
        let y1p = -sinPhi * dx2 + cosPhi * dy2

        let lambda = (x1p * x1p) / (rx * rx) + (y1p * y1p) / (ry * ry)
        if lambda > 1.0 {
            let s = sqrt(lambda)
            rx *= s
            ry *= s
        }

        let rx2 = rx * rx
        let ry2 = ry * ry
        let x1p2 = x1p * x1p
        let y1p2 = y1p * y1p
        let denom = rx2 * y1p2 + ry2 * x1p2
        let num = max(0.0, rx2 * ry2 - denom)
        let sign = (largeArc == sweep) ? -1.0 : 1.0
        let coef = denom > 1e-12 ? sign * sqrt(num / denom) : 0.0
        let cxp = coef * (rx * y1p / ry)
        let cyp = coef * (-ry * x1p / rx)

        let midX = Double(p1.x + p2.x) * 0.5
        let midY = Double(p1.y + p2.y) * 0.5
        let cx = cosPhi * cxp - sinPhi * cyp + midX
        let cy = sinPhi * cxp + cosPhi * cyp + midY

        func angleBetween(_ ux: Double, _ uy: Double, _ vx: Double, _ vy: Double) -> Double {
            let dot = ux * vx + uy * vy
            let len = sqrt((ux * ux + uy * uy) * (vx * vx + vy * vy))
            let ratio = max(-1.0, min(1.0, dot / max(1e-12, len)))
            let ang = acos(ratio)
            return (ux * vy - uy * vx < 0) ? -ang : ang
        }

        let ux = (x1p - cxp) / rx
        let uy = (y1p - cyp) / ry
        let vx = (-x1p - cxp) / rx
        let vy = (-y1p - cyp) / ry

        let theta1 = angleBetween(1.0, 0.0, ux, uy)
        var dTheta = angleBetween(ux, uy, vx, vy)
        if !sweep && dTheta > 0 { dTheta -= 2.0 * .pi }
        if sweep && dTheta < 0 { dTheta += 2.0 * .pi }

        let segments = max(1, Int(ceil(abs(dTheta) / (.pi * 0.5))))
        let delta = dTheta / Double(segments)
        let alpha = (4.0 / 3.0) * tan(delta * 0.25)

        var angle = theta1
        for _ in 0..<segments {
            let nextAngle = angle + delta
            let cos1 = cos(angle), sin1 = sin(angle)
            let cos2 = cos(nextAngle), sin2 = sin(nextAngle)

            let e1x = cos1 - alpha * sin1
            let e1y = sin1 + alpha * cos1
            let e2x = cos2 + alpha * sin2
            let e2y = sin2 - alpha * cos2

            func map(_ ex: Double, _ ey: Double) -> CGPoint {
                let x = cosPhi * (rx * ex) - sinPhi * (ry * ey) + cx
                let y = sinPhi * (rx * ex) + cosPhi * (ry * ey) + cy
                return CGPoint(x: x, y: y)
            }

            path.addCurve(to: map(cos2, sin2), control1: map(e1x, e1y), control2: map(e2x, e2y))
            angle = nextAngle
        }
    }
}
