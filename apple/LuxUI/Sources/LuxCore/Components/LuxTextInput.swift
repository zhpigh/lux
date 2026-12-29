// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 6: LuxTextInput & LuxSearchField (16pt min font on Phone to prevent zoom,
// crisp focus ring, SVG leading/clear icons).

import LuxTokens
import SwiftUI

public struct LuxTextInput: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxDevice) private var device
    @Environment(\.displayScale) private var displayScale
    @FocusState private var isFocused: Bool

    @Binding private var text: String
    private let placeholder: String
    private let leadingIconKey: String?
    private let showsClearButton: Bool
    private let onSubmit: (() -> Void)?

    public init(
        text: Binding<String>,
        placeholder: String = "",
        leadingIconKey: String? = nil,
        showsClearButton: Bool = true,
        onSubmit: (() -> Void)? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.leadingIconKey = leadingIconKey
        self.showsClearButton = showsClearButton
        self.onSubmit = onSubmit
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.buttonMdRadius), style: .continuous)
        let fontSize = device.formFactor == .phone
            ? max(CGFloat(LuxFormFactors.Phone.minInputFontSize), CGFloat(LuxTypography.body.size))
            : CGFloat(LuxTypography.body.size)
        let height = device.formFactor == .phone ? CGFloat(LuxMetrics.buttonMdHeight + 8) : CGFloat(LuxMetrics.buttonMdHeight)

        HStack(spacing: CGFloat(LuxMetrics.space2)) {
            if let leadingIconKey {
                LuxIcon(leadingIconKey, role: .inline, color: p.textMuted)
            }
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .font(.system(size: fontSize))
                .foregroundStyle(p.textPrimary.swiftUIColor)
                .focused($isFocused)
                .onSubmit { onSubmit?() }

            if showsClearButton && !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    LuxIcon("close", role: .small, color: p.textMuted)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, CGFloat(LuxMetrics.space3))
        .frame(height: height)
        .background(shape.fill(p.bgInput.swiftUIColor))
        .overlay(
            shape.strokeBorder(
                (isFocused ? p.focusRing : p.borderStrong).swiftUIColor,
                lineWidth: isFocused ? CGFloat(device.spec.focusRingWidthPx) : hairline
            )
        )
    }
}

public struct LuxSearchField: View {
    @Environment(\.luxLocale) private var locale
    @Binding private var query: String
    private let placeholder: String?

    public init(query: Binding<String>, placeholder: String? = nil) {
        self._query = query
        self.placeholder = placeholder
    }

    public var body: some View {
        LuxTextInput(
            text: $query,
            placeholder: placeholder ?? locale.string("search"),
            leadingIconKey: "search",
            showsClearButton: true
        )
    }
}
