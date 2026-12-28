// SPDX-License-Identifier: MIT OR Apache-2.0
// Official jvs Baize B5 monochrome vector mark (verbatim 2-path geometry from
// skills/lux-ui-design/assets/logos/jvs/mark-mono.svg, 512x512 viewBox) +
// 380ms head-lift & mane-flourish micro-motion + 320ms replying nod.

import SwiftUI

/// Layer 2: Baize titanium-silver flowing cloud mane (`fill-opacity: 0.54`, pivot 204,262).
public struct LuxBaizeManeShape: Shape {
    public init() {}

    public func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / LuxSuiteTokens.BaizeGeometry.viewBoxSize
        let ox = rect.midX - (LuxSuiteTokens.BaizeGeometry.viewBoxSize * scale) / 2.0
        let oy = rect.midY - (LuxSuiteTokens.BaizeGeometry.viewBoxSize * scale) / 2.0
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: ox + x * scale, y: oy + y * scale)
        }

        var path = Path()
        path.move(to: pt(202.5, 190))
        path.addCurve(to: pt(177.7, 224.1), control1: pt(194.8, 201.4), control2: pt(183.9, 211.2))
        path.addCurve(to: pt(195.3, 330.4), control1: pt(160.2, 260.2), control2: pt(166.9, 302.5))
        path.addCurve(to: pt(272.7, 402.6), control1: pt(220.6, 355.1), control2: pt(259.8, 366.5))
        path.addCurve(to: pt(275.8, 423.2), control1: pt(275.3, 409.3), control2: pt(276.6, 416.5))
        path.addCurve(to: pt(239.1, 387.6), control1: pt(266.5, 407.8), control2: pt(255.1, 396.4))
        path.addCurve(to: pt(174.6, 355.7), control1: pt(218, 376.3), control2: pt(193.2, 371.6))
        path.addCurve(to: pt(154.5, 323.1), control1: pt(164.3, 346.9), control2: pt(159.7, 335))
        path.addCurve(to: pt(148.3, 348.4), control1: pt(149.7, 331.4), control2: pt(148.4, 339.1))
        path.addCurve(to: pt(139.3, 282.4), control1: pt(134.4, 331.4), control2: pt(132.8, 303))
        path.addCurve(to: pt(151.9, 254), control1: pt(142.4, 272.6), control2: pt(146.8, 263.3))
        path.addCurve(to: pt(133.4, 266.2), control1: pt(144.5, 256.6), control2: pt(139, 260.7))
        path.addCurve(to: pt(202.5, 190), control1: pt(135.2, 230.8), control2: pt(170.5, 199.3))
        path.closeSubpath()
        return path
    }
}

/// Layer 1: Baize body, twin antlers, and negative-space sharp eye (pivot 242,278).
public struct LuxBaizeBodyShape: Shape {
    public init() {}

    public func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / LuxSuiteTokens.BaizeGeometry.viewBoxSize
        let ox = rect.midX - (LuxSuiteTokens.BaizeGeometry.viewBoxSize * scale) / 2.0
        let oy = rect.midY - (LuxSuiteTokens.BaizeGeometry.viewBoxSize * scale) / 2.0
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: ox + x * scale, y: oy + y * scale)
        }

        var path = Path()
        // Outer body silhouette
        path.move(to: pt(165.9, 83.7))
        path.addCurve(to: pt(187, 117.3), control1: pt(171.5, 94), control2: pt(176.7, 107.5))
        path.addCurve(to: pt(224.2, 132.2), control1: pt(197.3, 126.5), control2: pt(210.8, 130.7))
        path.addCurve(to: pt(223.7, 98.7), control1: pt(220.2, 121.4), control2: pt(217.8, 109))
        path.addCurve(to: pt(238.6, 127.1), control1: pt(228.3, 110), control2: pt(231.4, 120.4))
        path.addCurve(to: pt(274.7, 149.8), control1: pt(248.9, 136.9), control2: pt(263.9, 140))
        path.addCurve(to: pt(290.2, 168.9), control1: pt(280.9, 155.4), control2: pt(284, 163.7))
        path.addCurve(to: pt(324.8, 192.1), control1: pt(301.1, 177.1), control2: pt(316.5, 181.8))
        path.addCurve(to: pt(336.1, 215.3), control1: pt(329.9, 198.8), control2: pt(330.5, 207.6))
        path.addCurve(to: pt(370.2, 243.2), control1: pt(344.4, 225.6), control2: pt(357.3, 233.9))
        path.addCurve(to: pt(372.3, 253.8), control1: pt(373.3, 245.5), control2: pt(373.8, 249.7))
        path.addCurve(to: pt(352.1, 276.2), control1: pt(368.6, 263.3), control2: pt(361.4, 272.1))
        path.addCurve(to: pt(329.9, 272.6), control1: pt(344.9, 279.3), control2: pt(337.2, 278.8))
        path.addCurve(to: pt(300.5, 258.1), control1: pt(321.7, 265.4), control2: pt(312.4, 260.2))
        path.addCurve(to: pt(260.3, 277.2), control1: pt(280.9, 255), control2: pt(263.4, 261.7))
        path.addCurve(to: pt(298, 326.2), control1: pt(257.2, 295.8), control2: pt(283, 309.2))
        path.addCurve(to: pt(307.8, 401.6), control1: pt(316, 347.4), control2: pt(319.6, 375.8))
        path.addCurve(to: pt(291.8, 423.8), control1: pt(303.8, 410), control2: pt(298.7, 418.1))
        path.addCurve(to: pt(270.6, 370.8), control1: pt(289, 403.8), control2: pt(284, 386.3))
        path.addCurve(to: pt(185, 287.2), control1: pt(244, 340.2), control2: pt(198.6, 329.3))
        path.addCurve(to: pt(196.8, 217.9), control1: pt(179, 266.9), control2: pt(181.9, 240.6))
        path.addCurve(to: pt(226.2, 190), control1: pt(204.8, 205.7), control2: pt(215.1, 197.8))
        path.addCurve(to: pt(207.1, 159.6), control1: pt(216.1, 181.8), control2: pt(208.9, 172.7))
        path.addCurve(to: pt(260.1, 177.1), control1: pt(221.1, 161.6), control2: pt(240.2, 165.5))
        path.addCurve(to: pt(240.5, 154.4), control1: pt(258, 165.8), control2: pt(250.5, 159.3))
        path.addCurve(to: pt(204.6, 142.8), control1: pt(229.5, 149.3), control2: pt(216.4, 147.2))
        path.addCurve(to: pt(165.1, 105.4), control1: pt(186, 135.8), control2: pt(170.5, 124))
        path.addCurve(to: pt(165.9, 83.7), control1: pt(162.9, 97.1), control2: pt(163.1, 89.1))
        path.closeSubpath()

        // Negative-space sharp eye cutout (even-odd fill rule)
        path.move(to: pt(280.4, 199.5))
        path.addCurve(to: pt(317.6, 213.8), control1: pt(291.2, 197.2), control2: pt(306.2, 201.2))
        path.addCurve(to: pt(289.7, 211.2), control1: pt(308.3, 215.8), control2: pt(296.9, 215))
        path.addCurve(to: pt(280.4, 199.5), control1: pt(285.1, 208.6), control2: pt(282.2, 203.9))
        path.closeSubpath()
        return path
    }
}

/// Pure static/animated Baize B5 mark supporting Wake head-lift (380ms) and Replying nod (320ms).
public struct LuxBaizeMarkView: View {
    public let size: CGFloat
    public let tint: Color
    public let bodyRotationDegrees: Double
    public let bodyOffsetY: CGFloat
    public let maneRotationDegrees: Double
    public let maneScale: CGFloat

    public init(
        size: CGFloat = LuxSuiteTokens.Orb.markSize,
        tint: Color,
        bodyRotationDegrees: Double = 0,
        bodyOffsetY: CGFloat = 0,
        maneRotationDegrees: Double = 0,
        maneScale: CGFloat = 1.0
    ) {
        self.size = size
        self.tint = tint
        self.bodyRotationDegrees = bodyRotationDegrees
        self.bodyOffsetY = bodyOffsetY
        self.maneRotationDegrees = maneRotationDegrees
        self.maneScale = maneScale
    }

    public var body: some View {
        let box = LuxSuiteTokens.BaizeGeometry.viewBoxSize
        let bodyAnchor = UnitPoint(
            x: LuxSuiteTokens.BaizeGeometry.bodyPivot.x / box,
            y: LuxSuiteTokens.BaizeGeometry.bodyPivot.y / box
        )
        let maneAnchor = UnitPoint(
            x: LuxSuiteTokens.BaizeGeometry.manePivot.x / box,
            y: LuxSuiteTokens.BaizeGeometry.manePivot.y / box
        )
        let pixelScale = size / box

        ZStack {
            LuxBaizeManeShape()
                .fill(tint.opacity(LuxSuiteTokens.BaizeGeometry.maneOpacity), style: FillStyle(eoFill: true))
                .scaleEffect(maneScale, anchor: maneAnchor)
                .rotationEffect(.degrees(maneRotationDegrees), anchor: maneAnchor)

            LuxBaizeBodyShape()
                .fill(tint, style: FillStyle(eoFill: true))
                .rotationEffect(.degrees(bodyRotationDegrees), anchor: bodyAnchor)
                .offset(y: bodyOffsetY * pixelScale)
        }
        .frame(width: size, height: size)
    }
}
