// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import CoreGraphics
import SwiftUI

/// Clean-room SVG path (`d`) parser converting official 512x512 vector marks into `CGPath` and `SwiftUI.Path`.
public enum LuxSVGPathParser {
    private enum Token {
        case command(Character)
        case number(CGFloat)
    }

    /// Parses an SVG path data string (`M/m`, `L/l`, `H/h`, `V/v`, `C/c`, `Q/q`, `Z/z`) into an immutable `CGPath`.
    public static func cgPath(from d: String) -> CGPath {
        let tokens = tokenize(d)
        let path = CGMutablePath()
        var index = 0
        var current = CGPoint.zero
        var subpathStart = CGPoint.zero
        var activeCommand: Character = "M"

        func nextNumber() -> CGFloat? {
            guard index < tokens.count else { return nil }
            if case let .number(val) = tokens[index] {
                index += 1
                return val
            }
            return nil
        }

        while index < tokens.count {
            if case let .command(cmd) = tokens[index] {
                activeCommand = cmd
                index += 1
                if cmd == "Z" || cmd == "z" {
                    path.closeSubpath()
                    current = subpathStart
                }
                continue
            }

            switch activeCommand {
            case "M", "m":
                guard let x = nextNumber(), let y = nextNumber() else { break }
                let dest = activeCommand == "m"
                    ? CGPoint(x: current.x + x, y: current.y + y)
                    : CGPoint(x: x, y: y)
                path.move(to: dest)
                current = dest
                subpathStart = dest
                activeCommand = (activeCommand == "m") ? "l" : "L"

            case "L", "l":
                guard let x = nextNumber(), let y = nextNumber() else { break }
                let dest = activeCommand == "l"
                    ? CGPoint(x: current.x + x, y: current.y + y)
                    : CGPoint(x: x, y: y)
                path.addLine(to: dest)
                current = dest

            case "H", "h":
                guard let x = nextNumber() else { break }
                let dest = CGPoint(x: activeCommand == "h" ? current.x + x : x, y: current.y)
                path.addLine(to: dest)
                current = dest

            case "V", "v":
                guard let y = nextNumber() else { break }
                let dest = CGPoint(x: current.x, y: activeCommand == "v" ? current.y + y : y)
                path.addLine(to: dest)
                current = dest

            case "C", "c":
                guard let x1 = nextNumber(), let y1 = nextNumber(),
                      let x2 = nextNumber(), let y2 = nextNumber(),
                      let x = nextNumber(), let y = nextNumber()
                else { break }
                let isRel = activeCommand == "c"
                let cp1 = isRel ? CGPoint(x: current.x + x1, y: current.y + y1) : CGPoint(x: x1, y: y1)
                let cp2 = isRel ? CGPoint(x: current.x + x2, y: current.y + y2) : CGPoint(x: x2, y: y2)
                let dest = isRel ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addCurve(to: dest, control1: cp1, control2: cp2)
                current = dest

            case "Q", "q":
                guard let x1 = nextNumber(), let y1 = nextNumber(),
                      let x = nextNumber(), let y = nextNumber()
                else { break }
                let isRel = activeCommand == "q"
                let cp = isRel ? CGPoint(x: current.x + x1, y: current.y + y1) : CGPoint(x: x1, y: y1)
                let dest = isRel ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addQuadCurve(to: dest, control: cp)
                current = dest

            default:
                index += 1
            }
        }
        return path.copy() ?? path
    }

    /// Returns a `SwiftUI.Path` fit inside `rect` from a square `viewBox` (default `512`).
    public static func swiftUIPath(from d: String, in rect: CGRect, viewBox: CGFloat = 512) -> Path {
        let base = cgPath(from: d)
        guard viewBox > 0, rect.width > 0, rect.height > 0 else { return Path() }
        let scale = min(rect.width, rect.height) / viewBox
        let dx = rect.minX + (rect.width - viewBox * scale) * 0.5
        let dy = rect.minY + (rect.height - viewBox * scale) * 0.5
        var transform = CGAffineTransform(translationX: dx, y: dy).scaledBy(x: scale, y: scale)
        if let transformed = base.copy(using: &transform) {
            return Path(transformed)
        }
        return Path(base)
    }

    private static func tokenize(_ d: String) -> [Token] {
        var result: [Token] = []
        let chars = Array(d)
        var i = 0
        let count = chars.count

        while i < count {
            let c = chars[i]
            if c == " " || c == "\t" || c == "\n" || c == "\r" || c == "," {
                i += 1
                continue
            }
            if c.isLetter && c != "e" && c != "E" {
                result.append(.command(c))
                i += 1
                continue
            }
            let start = i
            if c == "+" || c == "-" {
                i += 1
            }
            var hasDot = false
            while i < count {
                let ch = chars[i]
                if ch.isNumber {
                    i += 1
                } else if ch == "." && !hasDot {
                    hasDot = true
                    i += 1
                } else if (ch == "e" || ch == "E") && i > start {
                    i += 1
                    if i < count && (chars[i] == "+" || chars[i] == "-") {
                        i += 1
                    }
                } else {
                    break
                }
            }
            if i > start, let value = Double(String(chars[start..<i])) {
                result.append(.number(CGFloat(value)))
            } else {
                i += 1
            }
        }
        return result
    }
}
