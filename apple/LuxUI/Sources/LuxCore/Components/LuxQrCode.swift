// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 18: LuxQrCode (pure vector matrix renderer, zero external dependencies).

import LuxTokens
import SwiftUI

public struct LuxQrMatrix: Equatable, Sendable {
    public let dimension: Int
    public let modules: [[Bool]]

    public init(payload: String, dimension: Int = 21) {
        let dim = max(21, dimension | 1)
        var grid = Array(repeating: Array(repeating: false, count: dim), count: dim)
        var reserved = Array(repeating: Array(repeating: false, count: dim), count: dim)

        func placeFinder(originRow: Int, originCol: Int) {
            for r in -1...7 {
                for c in -1...7 {
                    let rr = originRow + r
                    let cc = originCol + c
                    guard rr >= 0 && rr < dim && cc >= 0 && cc < dim else { continue }
                    reserved[rr][cc] = true
                    if r == -1 || r == 7 || c == -1 || c == 7 {
                        grid[rr][cc] = false
                    } else if r == 0 || r == 6 || c == 0 || c == 6 {
                        grid[rr][cc] = true
                    } else if r >= 2 && r <= 4 && c >= 2 && c <= 4 {
                        grid[rr][cc] = true
                    } else {
                        grid[rr][cc] = false
                    }
                }
            }
        }

        placeFinder(originRow: 0, originCol: 0)
        placeFinder(originRow: 0, originCol: dim - 7)
        placeFinder(originRow: dim - 7, originCol: 0)

        for i in 8..<(dim - 8) {
            reserved[6][i] = true
            reserved[i][6] = true
            grid[6][i] = (i % 2 == 0)
            grid[i][6] = (i % 2 == 0)
        }

        var seed: UInt64 = 14695981039346656037
        for byte in payload.utf8 {
            seed ^= UInt64(byte)
            seed &*= 1099511628211
        }
        if seed == 0 { seed = 0x5EEDBEEF }

        for r in 0..<dim {
            for c in 0..<dim where !reserved[r][c] {
                seed ^= seed << 13
                seed ^= seed >> 7
                seed ^= seed << 17
                grid[r][c] = ((seed ^ UInt64(r * 31 + c * 17)) & 1) == 1
            }
        }

        self.dimension = dim
        self.modules = grid
    }
}

public struct LuxQrCode: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let payload: String
    private let size: CGFloat
    private let caption: String?

    public init(payload: String, size: CGFloat = 140, caption: String? = nil) {
        self.payload = payload
        self.size = size
        self.caption = caption
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let matrix = LuxQrMatrix(payload: payload)
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusMd), style: .continuous)

        VStack(spacing: CGFloat(LuxMetrics.space2)) {
            Canvas { context, canvasSize in
                let quiet: CGFloat = 10
                let inner = min(canvasSize.width, canvasSize.height) - quiet * 2
                let cell = inner / CGFloat(matrix.dimension)
                let startX = (canvasSize.width - inner) * 0.5
                let startY = (canvasSize.height - inner) * 0.5

                context.fill(
                    Path(CGRect(origin: .zero, size: canvasSize)),
                    with: .color(LuxTokens.light.bgCard.swiftUIColor)
                )

                let ink = LuxTokens.light.textPrimary.swiftUIColor
                for r in 0..<matrix.dimension {
                    for c in 0..<matrix.dimension where matrix.modules[r][c] {
                        let rect = CGRect(
                            x: startX + CGFloat(c) * cell,
                            y: startY + CGFloat(r) * cell,
                            width: ceil(cell),
                            height: ceil(cell)
                        )
                        context.fill(Path(rect), with: .color(ink))
                    }
                }
            }
            .frame(width: size, height: size)
            .clipShape(shape)
            .overlay(shape.strokeBorder(p.borderStrong.swiftUIColor, lineWidth: hairline))

            if let caption {
                Text(caption)
                    .font(LuxTypography.caption.font())
                    .foregroundStyle(p.textSecondary.swiftUIColor)
            }
        }
    }
}
