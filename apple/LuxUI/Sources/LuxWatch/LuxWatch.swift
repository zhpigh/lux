// SPDX-License-Identifier: MIT OR Apache-2.0
// Phase-2 pre-reserved Watch target protocols & OLED surface tokens (zero LuxCore impact).

import CoreGraphics
import Foundation
import LuxTokens

public protocol LuxWatchConfirmationRepresentable: Sendable {
    var titleKey: String { get }
    var approveKey: String { get }
    var rejectKey: String { get }
}

public struct LuxWatchSurfaceSpec: Equatable, Sendable {
    public let palette: LuxPalette
    public let minTapHeight: CGFloat
    public let cardRadius: CGFloat
    public let roundSafeInset: CGFloat
    public let rectSafeInset: CGFloat

    public init() {
        self.palette = LuxTokens.oledWatch
        self.minTapHeight = CGFloat(LuxFormFactors.Watch.minTapHeight)
        self.cardRadius = CGFloat(LuxFormFactors.Watch.cardRadius)
        self.roundSafeInset = CGFloat(LuxFormFactors.Watch.roundSafeInset)
        self.rectSafeInset = CGFloat(LuxFormFactors.Watch.rectSafeInset)
    }
}
