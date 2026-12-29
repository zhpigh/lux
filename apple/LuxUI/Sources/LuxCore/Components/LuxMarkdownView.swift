// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 19: LuxMarkdownView (native SwiftUI rich text renderer for headings, bullets, code & inline emphasis).

import LuxTokens
import SwiftUI

public struct LuxMarkdownView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let markdown: String

    public init(_ markdown: String) {
        self.markdown = markdown
    }

    public var body: some View {
        let p = theme.palette
        let lines = markdown.components(separatedBy: .newlines)

        VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space2)) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, rawLine in
                let trimmed = rawLine.trimmingCharacters(in: .whitespaces)
                if trimmed.isEmpty {
                    Spacer().frame(height: 2)
                } else if trimmed.hasPrefix("## ") {
                    Text(String(trimmed.dropFirst(3)))
                        .font(LuxTypography.sectionTitle.font())
                        .foregroundStyle(p.textPrimary.swiftUIColor)
                } else if trimmed.hasPrefix("# ") {
                    Text(String(trimmed.dropFirst(2)))
                        .font(LuxTypography.pageTitle.font())
                        .foregroundStyle(p.textPrimary.swiftUIColor)
                } else if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") {
                    HStack(alignment: .top, spacing: CGFloat(LuxMetrics.space2)) {
                        Text("•")
                            .font(LuxTypography.body.font())
                            .foregroundStyle(p.textMuted.swiftUIColor)
                        inlineText(String(trimmed.dropFirst(2)), color: p.textPrimary.swiftUIColor)
                    }
                } else if trimmed.hasPrefix("`") && trimmed.hasSuffix("`") && trimmed.count > 2 {
                    let code = String(trimmed.dropFirst().dropLast())
                    let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
                    let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusXs), style: .continuous)
                    Text(code)
                        .font(.system(size: CGFloat(LuxTypography.caption.size), design: .monospaced))
                        .foregroundStyle(p.textPrimary.swiftUIColor)
                        .padding(.horizontal, CGFloat(LuxMetrics.space2))
                        .padding(.vertical, CGFloat(LuxMetrics.space1))
                        .background(shape.fill(p.bgCardSecondary.swiftUIColor))
                        .overlay(shape.strokeBorder(p.border.swiftUIColor, lineWidth: hairline))
                } else {
                    inlineText(trimmed, color: p.textSecondary.swiftUIColor)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func inlineText(_ source: String, color: Color) -> some View {
        let attributed = (try? AttributedString(markdown: source)) ?? AttributedString(source)
        return Text(attributed)
            .font(LuxTypography.body.font())
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }
}
