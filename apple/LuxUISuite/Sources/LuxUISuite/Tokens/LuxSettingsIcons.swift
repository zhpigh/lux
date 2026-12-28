// SPDX-License-Identifier: MIT OR Apache-2.0
// Exact monochrome vector icons for the 7 universal settings sidebar tabs
// (brand-and-iconography.md §7), Apple borderless back chevron, square.and.pencil
// feedback icon, and AI model capability / OpLog actor glyphs.

import SwiftUI

public enum LuxSettingsIconKind: String, CaseIterable, Hashable, Sendable {
    case general
    case aiModels
    case mcpCli
    case permissions
    case opLog
    case advanced
    case about
    case custom
    case backChevron
    case feedback
}

public struct LuxSettingsIconView: View {
    public let kind: LuxSettingsIconKind
    public let size: CGFloat
    public let strokeWidth: CGFloat

    public init(
        kind: LuxSettingsIconKind,
        size: CGFloat = LuxSuiteTokens.Icon.navSettings,
        strokeWidth: CGFloat = LuxSuiteTokens.Icon.strokeSettings
    ) {
        self.kind = kind
        self.size = size
        self.strokeWidth = strokeWidth
    }

    public var body: some View {
        let style = StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round)
        Group {
            switch kind {
            case .general:
                LuxGeneralSlidersIcon(strokeWidth: strokeWidth)
            case .aiModels:
                LuxSparkleStarShape().stroke(style: style)
            case .mcpCli:
                LuxTerminalPromptShape().stroke(style: style)
            case .permissions:
                LuxShieldShape().stroke(style: style)
            case .opLog:
                LuxLogLinesShape().stroke(style: style)
            case .advanced:
                LuxCodeBracketsShape().stroke(style: style)
            case .about:
                LuxAboutInfoIcon(strokeWidth: strokeWidth)
            case .custom:
                LuxCustomModuleShape().stroke(style: style)
            case .backChevron:
                LuxBackChevronShape().stroke(style: style)
            case .feedback:
                LuxFeedbackComposeShape().stroke(
                    style: StrokeStyle(
                        lineWidth: LuxSuiteTokens.Icon.strokeFeedback,
                        lineCap: .round,
                        lineJoin: .round
                    )
                )
            }
        }
        .frame(width: size, height: size)
    }
}

private struct LuxGeneralSlidersIcon: View {
    @Environment(\.luxResolvedTheme) private var theme
    let strokeWidth: CGFloat

    var body: some View {
        let style = StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round)
        ZStack {
            Path { p in
                p.move(to: CGPoint(x: 4, y: 7))
                p.addLine(to: CGPoint(x: 20, y: 7))
                p.move(to: CGPoint(x: 4, y: 17))
                p.addLine(to: CGPoint(x: 20, y: 17))
            }
            .scaled24()
            .stroke(style: style)

            CirclePair24(c1: CGPoint(x: 9, y: 7), c2: CGPoint(x: 15, y: 17), r: 2)
                .fill(theme.palette.bgSidebar.color)
            CirclePair24(c1: CGPoint(x: 9, y: 7), c2: CGPoint(x: 15, y: 17), r: 2)
                .stroke(style: style)
        }
    }
}

private struct LuxAboutInfoIcon: View {
    let strokeWidth: CGFloat

    var body: some View {
        let style = StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round)
        ZStack {
            Path { p in
                p.addEllipse(in: CGRect(x: 3, y: 3, width: 18, height: 18))
                p.move(to: CGPoint(x: 12, y: 11))
                p.addLine(to: CGPoint(x: 12, y: 16))
            }
            .scaled24()
            .stroke(style: style)

            Path { p in
                p.addEllipse(in: CGRect(x: 11.25, y: 7.25, width: 1.5, height: 1.5))
            }
            .scaled24()
            .fill()
        }
    }
}

private struct CirclePair24: Shape {
    let c1: CGPoint
    let c2: CGPoint
    let r: CGFloat

    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 24.0
        let sy = rect.height / 24.0
        var p = Path()
        p.addEllipse(in: CGRect(x: (c1.x - r) * sx, y: (c1.y - r) * sy, width: r * 2 * sx, height: r * 2 * sy))
        p.addEllipse(in: CGRect(x: (c2.x - r) * sx, y: (c2.y - r) * sy, width: r * 2 * sx, height: r * 2 * sy))
        return p
    }
}

private struct Scaled24Shape: Shape {
    let raw: Path

    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 24.0
        let sy = rect.height / 24.0
        return raw.applying(CGAffineTransform(scaleX: sx, y: sy))
    }
}

private extension Path {
    func scaled24() -> Scaled24Shape {
        Scaled24Shape(raw: self)
    }
}

private struct LuxSparkleStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 12, y: 3))
        p.addLine(to: CGPoint(x: 13.9, y: 8.1))
        p.addLine(to: CGPoint(x: 19, y: 10))
        p.addLine(to: CGPoint(x: 13.9, y: 11.9))
        p.addLine(to: CGPoint(x: 12, y: 17))
        p.addLine(to: CGPoint(x: 10.1, y: 11.9))
        p.addLine(to: CGPoint(x: 5, y: 10))
        p.addLine(to: CGPoint(x: 10.1, y: 8.1))
        p.closeSubpath()
        return p.scaled24().path(in: rect)
    }
}

private struct LuxTerminalPromptShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 4, y: 17))
        p.addLine(to: CGPoint(x: 10, y: 11))
        p.addLine(to: CGPoint(x: 4, y: 5))
        p.move(to: CGPoint(x: 12, y: 19))
        p.addLine(to: CGPoint(x: 20, y: 19))
        return p.scaled24().path(in: rect)
    }
}

private struct LuxShieldShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 12, y: 3))
        p.addLine(to: CGPoint(x: 19, y: 6))
        p.addLine(to: CGPoint(x: 19, y: 11.5))
        p.addCurve(to: CGPoint(x: 12, y: 21), control1: CGPoint(x: 19, y: 16), control2: CGPoint(x: 16, y: 19.3))
        p.addCurve(to: CGPoint(x: 5, y: 11.5), control1: CGPoint(x: 8, y: 19.3), control2: CGPoint(x: 5, y: 16))
        p.addLine(to: CGPoint(x: 5, y: 6))
        p.closeSubpath()
        return p.scaled24().path(in: rect)
    }
}

private struct LuxLogLinesShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 4, y: 6))
        p.addLine(to: CGPoint(x: 20, y: 6))
        p.move(to: CGPoint(x: 4, y: 12))
        p.addLine(to: CGPoint(x: 20, y: 12))
        p.move(to: CGPoint(x: 4, y: 18))
        p.addLine(to: CGPoint(x: 14, y: 18))
        return p.scaled24().path(in: rect)
    }
}

private struct LuxCodeBracketsShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 16, y: 18))
        p.addLine(to: CGPoint(x: 22, y: 12))
        p.addLine(to: CGPoint(x: 16, y: 6))
        p.move(to: CGPoint(x: 8, y: 6))
        p.addLine(to: CGPoint(x: 2, y: 12))
        p.addLine(to: CGPoint(x: 8, y: 18))
        return p.scaled24().path(in: rect)
    }
}

private struct LuxCustomModuleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addRoundedRect(in: CGRect(x: 4, y: 4, width: 7, height: 7), cornerSize: CGSize(width: 1.5, height: 1.5))
        p.addRoundedRect(in: CGRect(x: 13, y: 4, width: 7, height: 7), cornerSize: CGSize(width: 1.5, height: 1.5))
        p.addRoundedRect(in: CGRect(x: 4, y: 13, width: 7, height: 7), cornerSize: CGSize(width: 1.5, height: 1.5))
        p.addRoundedRect(in: CGRect(x: 13, y: 13, width: 7, height: 7), cornerSize: CGSize(width: 1.5, height: 1.5))
        return p.scaled24().path(in: rect)
    }
}

private struct LuxBackChevronShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 15, y: 18))
        p.addLine(to: CGPoint(x: 9, y: 12))
        p.addLine(to: CGPoint(x: 15, y: 6))
        return p.scaled24().path(in: rect)
    }
}

private struct LuxFeedbackComposeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 11.7, y: 5.2))
        p.addLine(to: CGPoint(x: 6.7, y: 5.2))
        p.addQuadCurve(to: CGPoint(x: 4.5, y: 7.4), control: CGPoint(x: 4.5, y: 5.2))
        p.addLine(to: CGPoint(x: 4.5, y: 16.8))
        p.addQuadCurve(to: CGPoint(x: 6.7, y: 19.0), control: CGPoint(x: 4.5, y: 19.0))
        p.addLine(to: CGPoint(x: 16.1, y: 19.0))
        p.addQuadCurve(to: CGPoint(x: 18.3, y: 16.8), control: CGPoint(x: 18.3, y: 19.0))
        p.addLine(to: CGPoint(x: 18.3, y: 11.8))

        p.move(to: CGPoint(x: 16.8, y: 4.8))
        p.addLine(to: CGPoint(x: 19.0, y: 7.0))
        p.addLine(to: CGPoint(x: 12.4, y: 13.6))
        p.addLine(to: CGPoint(x: 9.5, y: 14.3))
        p.addLine(to: CGPoint(x: 10.2, y: 11.4))
        p.closeSubpath()
        return p.scaled24().path(in: rect)
    }
}
