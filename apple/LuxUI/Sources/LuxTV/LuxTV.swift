// SPDX-License-Identifier: MIT OR Apache-2.0
// Phase-2 pre-reserved TV target protocols & 10-foot Focus Engine / Overscan specs.

import CoreGraphics
import Foundation
import LuxTokens

public protocol LuxTVFocusRailRepresentable: Sendable {
    var collapsedWidth: CGFloat { get }
    var expandedWidth: CGFloat { get }
    var focusScale: CGFloat { get }
}

public struct LuxTVSurfaceSpec: LuxTVFocusRailRepresentable, Equatable, Sendable {
    public let overscanHorizontalPct: CGFloat
    public let overscanVerticalPct: CGFloat
    public let collapsedWidth: CGFloat
    public let expandedWidth: CGFloat
    public let focusRingWidth: CGFloat
    public let focusScale: CGFloat
    public let minBodyFontSize: CGFloat
    public let rowHeight: CGFloat
    public let cardRadius: CGFloat

    public init() {
        self.overscanHorizontalPct = CGFloat(LuxFormFactors.Tv.overscanHorizontalPct)
        self.overscanVerticalPct = CGFloat(LuxFormFactors.Tv.overscanVerticalPct)
        self.collapsedWidth = CGFloat(LuxFormFactors.Tv.railCollapsedWidth)
        self.expandedWidth = CGFloat(LuxFormFactors.Tv.railExpandedWidth)
        self.focusRingWidth = CGFloat(LuxFormFactors.Tv.focusRingWidth)
        self.focusScale = CGFloat(LuxFormFactors.Tv.focusScale)
        self.minBodyFontSize = CGFloat(LuxFormFactors.Tv.minBodyFontSize)
        self.rowHeight = CGFloat(LuxFormFactors.Tv.rowHeight)
        self.cardRadius = CGFloat(LuxFormFactors.Tv.cardRadius)
    }

    public func overscanMargin(for viewport: CGSize) -> CGSize {
        CGSize(
            width: viewport.width * (overscanHorizontalPct / 100.0),
            height: viewport.height * (overscanVerticalPct / 100.0)
        )
    }
}
