// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 20: LuxTrayPopover (332pt 100% opaque desktop menu-bar popover template with locked .mb-foot).

import LuxTokens
import SwiftUI

public struct LuxTrayPopover<BodyContent: View>: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.displayScale) private var displayScale

    private let spirit: LuxSpiritKind
    private let title: String
    private let statusTone: LuxSemanticTone
    private let statusText: String
    private let onOpenMainWindow: () -> Void
    private let onOpenSettings: () -> Void
    private let onQuit: () -> Void
    private let bodyContent: BodyContent

    public init(
        spirit: LuxSpiritKind = .jvs,
        title: String,
        statusTone: LuxSemanticTone = .success,
        statusText: String,
        onOpenMainWindow: @escaping () -> Void = {},
        onOpenSettings: @escaping () -> Void = {},
        onQuit: @escaping () -> Void = {},
        @ViewBuilder content: () -> BodyContent
    ) {
        self.spirit = spirit
        self.title = title
        self.statusTone = statusTone
        self.statusText = statusText
        self.onOpenMainWindow = onOpenMainWindow
        self.onOpenSettings = onOpenSettings
        self.onQuit = onQuit
        self.bodyContent = content()
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusMd), style: .continuous)

        VStack(spacing: 0) {
            HStack(spacing: CGFloat(LuxMetrics.space2)) {
                LuxSpiritMarkView(spirit: spirit, size: 20, interactive: false)
                Text(title)
                    .font(LuxTypography.navItem.font())
                    .foregroundStyle(p.textPrimary.swiftUIColor)
                Spacer()
                HStack(spacing: 6) {
                    LuxStatusDot(tone: statusTone)
                    Text(statusText)
                        .font(LuxTypography.micro.font())
                        .foregroundStyle(p.textSecondary.swiftUIColor)
                }
            }
            .padding(.horizontal, CGFloat(LuxMetrics.space4))
            .padding(.vertical, CGFloat(LuxMetrics.space3))

            LuxHairlineDivider()

            bodyContent
                .padding(CGFloat(LuxMetrics.space4))

            LuxHairlineDivider()

            // Locked .mb-foot tray footer
            HStack(spacing: CGFloat(LuxMetrics.space2)) {
                LuxButton(locale.string("settings"), iconKey: "settings", variant: .ghost, size: .xs, action: onOpenSettings)
                Spacer()
                LuxButton(locale.string("done"), variant: .secondary, size: .xs, action: onOpenMainWindow)
                LuxIconButton(
                    iconKey: "close",
                    role: .small,
                    size: CGFloat(LuxMetrics.buttonXsHeight),
                    accessibilityLabel: locale.string("close"),
                    action: onQuit
                )
            }
            .padding(.horizontal, CGFloat(LuxMetrics.space3))
            .padding(.vertical, CGFloat(LuxMetrics.space2))
        }
        .frame(width: CGFloat(LuxMetrics.trayPopoverWidth))
        .background(shape.fill(p.bgElevated.swiftUIColor).opacity(LuxMaterials.minOpaqueOpacity))
        .overlay(shape.strokeBorder(p.borderStrong.swiftUIColor, lineWidth: hairline))
        .clipShape(shape)
    }
}
