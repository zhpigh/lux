// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

/// Native opaque text input (`32pt` standard / `28pt` compact toolbar) with hairline focus border
/// and optional leading icon & clear button.
public struct LuxTextInput: View {
    public enum Size: Sendable {
        case standard
        case compact
    }

    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale
    @FocusState private var isFocused: Bool

    @Binding private var text: String
    private let placeholder: String
    private let systemImage: String?
    private let size: Size
    private let monospaced: Bool
    private let showsClearButton: Bool

    public init(
        text: Binding<String>,
        placeholder: String,
        systemImage: String? = nil,
        size: Size = .standard,
        monospaced: Bool = false,
        showsClearButton: Bool = true
    ) {
        self._text = text
        self.placeholder = placeholder
        self.systemImage = systemImage
        self.size = size
        self.monospaced = monospaced
        self.showsClearButton = showsClearButton
    }

    public var body: some View {
        let input = theme.components.textInput
        let height = (size == .standard) ? input.standardHeight : input.compactHeight
        let hairline = LuxHairline.strokeWidth(forScale: displayScale, contrast: theme.palette.contrastMode)
        let shape = RoundedRectangle(cornerRadius: input.cornerRadius, style: .continuous)
        let activeBorder = isFocused ? input.focusBorder : input.border
        let textFont = monospaced ? theme.typography.mono.font : input.font.font

        HStack(spacing: theme.spacing.sm) {
            if let systemImage {
                LuxIcon(systemImage, role: .inline, color: isFocused ? theme.palette.textPrimary : input.placeholder)
            }

            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder)
                        .font(textFont)
                        .foregroundStyle(input.placeholder.swiftUIColor)
                        .allowsHitTesting(false)
                }

                TextField("", text: $text)
                    .textFieldStyle(.plain)
                    .font(textFont)
                    .foregroundStyle(input.text.swiftUIColor)
                    .focused($isFocused)
            }

            if showsClearButton && !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    LuxIcon("xmark.circle.fill", role: .small, color: input.clearIconColor)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("清除输入")
            }
        }
        .padding(.horizontal, input.horizontalPadding)
        .frame(height: height)
        .background(
            shape
                .fill(input.background.swiftUIColor)
                .opacity(input.material.requiredOpacity)
        )
        .overlay(
            shape.strokeBorder(activeBorder.swiftUIColor, lineWidth: hairline)
        )
        .animation(theme.motion.fastEaseOut, value: isFocused)
    }
}
