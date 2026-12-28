// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

/// Unified monochrome icon view locked to `LuxTheme.components.icon` sizes and uniform stroke weight.
public struct LuxIcon: View {
    public enum SizeRole: Sendable {
        case sidebar
        case collapsedTheme
        case inline
        case small
        case custom(CGFloat)
    }

    @Environment(\.luxTheme) private var theme
    private let systemName: String
    private let role: SizeRole
    private let color: LuxColorToken?

    public init(
        _ systemName: String,
        role: SizeRole = .sidebar,
        color: LuxColorToken? = nil
    ) {
        self.systemName = systemName
        self.role = role
        self.color = color
    }

    public var body: some View {
        let iconTokens = theme.components.icon
        let resolvedSize = dimension(from: iconTokens)
        let resolvedColor = (color ?? theme.palette.textSecondary).swiftUIColor

        Image(systemName: systemName)
            .font(.system(size: resolvedSize, weight: .regular))
            .symbolRenderingMode(.monochrome)
            .foregroundStyle(resolvedColor)
            .frame(width: resolvedSize, height: resolvedSize, alignment: .center)
    }

    private func dimension(from tokens: LuxComponentTokens.Icon) -> CGFloat {
        switch role {
        case .sidebar: return tokens.sidebarSize
        case .collapsedTheme: return tokens.collapsedThemeSize
        case .inline: return tokens.inlineSize
        case .small: return tokens.smallSize
        case .custom(let value): return value
        }
    }
}
