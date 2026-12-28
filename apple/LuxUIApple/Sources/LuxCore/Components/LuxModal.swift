// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

/// 100% opaque solid modal dialog (`#222224` Dark / `#FFFFFF` Light, `opacity == 1.0`)
/// with dark top catchlight, hairline border, scrim backdrop, and standard `32pt` footer actions.
public struct LuxModal<BodyContent: View, FooterContent: View>: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    @Binding private var isPresented: Bool
    private let title: String
    private let subtitle: String?
    private let bodyContent: BodyContent
    private let footerContent: FooterContent

    public init(
        isPresented: Binding<Bool>,
        title: String,
        subtitle: String? = nil,
        @ViewBuilder content: () -> BodyContent,
        @ViewBuilder footer: () -> FooterContent
    ) {
        self._isPresented = isPresented
        self.title = title
        self.subtitle = subtitle
        self.bodyContent = content()
        self.footerContent = footer()
    }

    public var body: some View {
        let modal = theme.components.modal
        let hairline = LuxHairline.strokeWidth(forScale: displayScale, contrast: theme.palette.contrastMode)
        let shape = RoundedRectangle(cornerRadius: modal.cornerRadius, style: .continuous)

        if isPresented {
            ZStack {
                modal.scrim.swiftUIColor
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(theme.motion.fastEaseOut) {
                            isPresented = false
                        }
                    }

                VStack(alignment: .leading, spacing: modal.sectionGap) {
                    HStack(alignment: .top, spacing: theme.spacing.sm) {
                        VStack(alignment: .leading, spacing: theme.spacing.xs) {
                            Text(title)
                                .font(theme.typography.sectionTitle.font)
                                .foregroundStyle(theme.palette.textPrimary.swiftUIColor)

                            if let subtitle {
                                Text(subtitle)
                                    .font(theme.typography.caption.font)
                                    .foregroundStyle(theme.palette.textSecondary.swiftUIColor)
                            }
                        }

                        Spacer(minLength: theme.spacing.sm)

                        LuxIconButton(
                            systemImage: "xmark",
                            bordered: false,
                            accessibilityLabel: "关闭弹窗"
                        ) {
                            withAnimation(theme.motion.fastEaseOut) {
                                isPresented = false
                            }
                        }
                    }

                    bodyContent

                    HStack(spacing: modal.footerGap) {
                        Spacer()
                        footerContent
                    }
                    .padding(.top, theme.spacing.xs)
                }
                .padding(modal.padding)
                .frame(maxWidth: modal.maxWidth)
                .background(
                    shape
                        .fill(modal.background.swiftUIColor)
                        .opacity(modal.material.requiredOpacity)
                )
                .overlay(alignment: .top) {
                    if modal.catchlight.color.alpha > 0 {
                        Rectangle()
                            .fill(modal.catchlight.color.swiftUIColor)
                            .frame(height: min(hairline, modal.catchlight.thickness))
                            .padding(.horizontal, modal.cornerRadius)
                    }
                }
                .overlay(
                    shape.strokeBorder(modal.border.swiftUIColor, lineWidth: hairline)
                )
                .clipShape(shape)
                .shadow(
                    color: modal.shadow.color.swiftUIColor,
                    radius: modal.shadow.radius,
                    x: modal.shadow.x,
                    y: modal.shadow.y
                )
                .padding(theme.spacing.lg)
                .transition(.opacity.combined(with: .scale(scale: theme.motion.popoverScale)))
            }
            .animation(theme.motion.normalEaseOut, value: isPresented)
        }
    }
}
