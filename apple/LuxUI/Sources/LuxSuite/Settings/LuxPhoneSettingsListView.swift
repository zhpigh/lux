// SPDX-License-Identifier: MIT OR Apache-2.0
// Fixed iOS Phone Inset Grouped Settings Root:
// - `< Back` ALWAYS placed in the top-left navigation bar ABOVE Large Title "Settings" (never below!)
// - 52pt Inset Grouped rows with SVG icons + mirrored chevronRight
// - Dedicated bottom Feedback Inset Grouped card
// - 120Hz native Push destination hiding bottom tab bar.

import LuxCore
import LuxTokens
import SwiftUI

public enum LuxPhoneSettingsOrder {
    private static let canonical: [LuxSettingsSectionID] = LuxSettingsSectionID.universalSeven

    public static func sections(from sections: [LuxSettingsSectionID]) -> [LuxSettingsSectionID] {
        let productModules = sections.filter {
            if case .productModule = $0 { return true }
            return false
        }
        var ordered = canonical.filter { sections.contains($0) }
        if let generalIdx = ordered.firstIndex(of: .general) {
            ordered.insert(contentsOf: productModules, at: generalIdx + 1)
        } else {
            ordered.insert(contentsOf: productModules, at: 0)
        }
        return ordered
    }
}

public enum LuxPhoneSettingsHeaderLayout: String, Equatable, Sendable {
    case backInTopBarAboveLargeTitle
}

public struct LuxPhoneSettingsListView<Content: View>: View {
    public static var headerLayout: LuxPhoneSettingsHeaderLayout { .backInTopBarAboveLargeTitle }

    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.displayScale) private var displayScale

    public let sections: [LuxSettingsSectionID]
    @Binding public var selection: LuxSettingsSectionID
    public let onBack: (() -> Void)?
    public let onFeedbackTap: (() -> Void)?
    public let content: (LuxSettingsSectionID) -> Content

    @State private var pushedSection: LuxSettingsSectionID?

    public init(
        sections: [LuxSettingsSectionID] = LuxSettingsSectionID.universalSeven,
        selection: Binding<LuxSettingsSectionID>,
        onBack: (() -> Void)? = nil,
        onFeedbackTap: (() -> Void)? = nil,
        @ViewBuilder content: @escaping (LuxSettingsSectionID) -> Content
    ) {
        self.sections = sections
        self._selection = selection
        self.onBack = onBack
        self.onFeedbackTap = onFeedbackTap
        self.content = content
    }

    public var body: some View {
        let p = theme.palette

        VStack(spacing: 0) {
            if let active = pushedSection {
                pushedDestinationView(section: active, palette: p)
                    .transition(.move(edge: .trailing))
            } else {
                rootSettingsList(palette: p)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(p.bgCanvasMobileGroup.swiftUIColor.ignoresSafeArea())
        .animation(theme.snappySpring, value: pushedSection)
    }

    private func rootSettingsList(palette p: LuxPalette) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top navigation bar row: `< Back` strictly ABOVE Large Title
            HStack {
                if let onBack {
                    Button(action: onBack) {
                        HStack(spacing: CGFloat(LuxMetrics.space1)) {
                            LuxIcon("back", role: .back, color: p.textSecondary)
                            Text(locale.string("back"))
                                .font(LuxTypography.body.font())
                                .fontWeight(.medium)
                                .foregroundStyle(p.textSecondary.swiftUIColor)
                        }
                        .frame(minHeight: CGFloat(LuxFormFactors.Tablet.touchMinTarget))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(locale.string("back"))
                }
                Spacer()
            }
            .padding(.horizontal, CGFloat(LuxMetrics.space4))
            .padding(.top, CGFloat(LuxMetrics.space2))

            // Large Title ("设置" / "Settings" / "الإعدادات") strictly BELOW the top-left `< Back` bar
            Text(locale.string("settings"))
                .font(.system(size: CGFloat(LuxFormFactors.Phone.largeTitleSize), weight: .bold))
                .foregroundStyle(p.textPrimary.swiftUIColor)
                .padding(.horizontal, CGFloat(LuxMetrics.space4))
                .padding(.top, CGFloat(LuxMetrics.space1))
                .padding(.bottom, CGFloat(LuxMetrics.space3))

            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space4)) {
                    insetGroupedCard(palette: p)
                    feedbackCard(palette: p)
                }
                .padding(.horizontal, CGFloat(LuxMetrics.space4))
                .padding(.bottom, CGFloat(LuxMetrics.space6))
            }
        }
    }

    private func insetGroupedCard(palette p: LuxPalette) -> some View {
        let ordered = LuxPhoneSettingsOrder.sections(from: sections)
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusLg), style: .continuous)
        let rowMinH = CGFloat(LuxFormFactors.Phone.insetGroupedRowMinHeight)

        return VStack(spacing: 0) {
            ForEach(Array(ordered.enumerated()), id: \.element.id) { idx, section in
                Button {
                    selection = section
                    withAnimation(theme.snappySpring) {
                        pushedSection = section
                    }
                } label: {
                    HStack(spacing: CGFloat(LuxMetrics.space3)) {
                        LuxIcon(section.iconKey, role: .sidebar, color: p.textSecondary)
                        Text(section.localizedTitle(locale))
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(p.textPrimary.swiftUIColor)
                            .lineLimit(1)
                        Spacer(minLength: 0)
                        LuxIcon("chevronRight", role: .small, color: p.textMuted)
                    }
                    .padding(.horizontal, CGFloat(LuxMetrics.space4))
                    .frame(minHeight: rowMinH)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if idx < ordered.count - 1 {
                    LuxHairlineDivider().padding(.leading, 48)
                }
            }
        }
        .background(p.bgCard.swiftUIColor)
        .clipShape(shape)
        .overlay(shape.strokeBorder(p.border.swiftUIColor, lineWidth: hairline))
    }

    private func feedbackCard(palette p: LuxPalette) -> some View {
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusLg), style: .continuous)
        let rowMinH = CGFloat(LuxFormFactors.Phone.insetGroupedRowMinHeight)

        return Button {
            onFeedbackTap?()
        } label: {
            HStack(spacing: CGFloat(LuxMetrics.space3)) {
                LuxIcon("feedback", role: .feedback, color: p.textSecondary)
                Text(locale.string("feedback"))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(p.textPrimary.swiftUIColor)
                Spacer(minLength: 0)
                LuxIcon("chevronRight", role: .small, color: p.textMuted)
            }
            .padding(.horizontal, CGFloat(LuxMetrics.space4))
            .frame(minHeight: rowMinH)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(p.bgCard.swiftUIColor)
        .clipShape(shape)
        .overlay(shape.strokeBorder(p.border.swiftUIColor, lineWidth: hairline))
    }

    private func pushedDestinationView(section: LuxSettingsSectionID, palette p: LuxPalette) -> some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    withAnimation(theme.snappySpring) {
                        pushedSection = nil
                    }
                } label: {
                    HStack(spacing: CGFloat(LuxMetrics.space1)) {
                        LuxIcon("back", role: .back, color: p.textSecondary)
                        Text(locale.string("back"))
                            .font(LuxTypography.body.font())
                            .fontWeight(.medium)
                            .foregroundStyle(p.textSecondary.swiftUIColor)
                    }
                    .frame(minHeight: CGFloat(LuxFormFactors.Tablet.touchMinTarget))
                }
                .buttonStyle(.plain)
                Spacer()
                Text(section.localizedTitle(locale))
                    .font(LuxTypography.navItem.font())
                    .fontWeight(.semibold)
                    .foregroundStyle(p.textPrimary.swiftUIColor)
                Spacer()
                Color.clear.frame(width: 44, height: 1)
            }
            .padding(.horizontal, CGFloat(LuxMetrics.space4))
            .background(p.bgCanvas.swiftUIColor)

            LuxHairlineDivider()

            content(section)
                .luxSecondaryPageChrome()
        }
    }
}
