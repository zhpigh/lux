// SPDX-License-Identifier: MIT OR Apache-2.0

import SwiftUI

public enum LuxSettingsShellMode: String, Equatable, Sendable {
    case phone
    case splitView

    public static func resolve(isCompact: Bool) -> LuxSettingsShellMode {
        isCompact ? .phone : .splitView
    }
}

public enum LuxPhoneSettingsOrder {
    private static let canonical: [LuxSettingsSectionID] = [
        .general, .aiModels, .mcpCli, .permissions, .opLog, .advanced, .about
    ]

    /// Business/product pages sit naturally between `general` and `aiModels`
    /// (`lux.contracts.universal-settings-7.v1`); the remaining seven universal
    /// pages keep their canonical order.
    public static func sections(from sections: [LuxSettingsSectionID]) -> [LuxSettingsSectionID] {
        let productModules = sections.filter {
            if case .productModule = $0 { return true }
            return false
        }
        var ordered = canonical.filter { sections.contains($0) }
        if let generalIndex = ordered.firstIndex(of: .general) {
            ordered.insert(contentsOf: productModules, at: generalIndex + 1)
        } else {
            ordered.insert(contentsOf: productModules, at: 0)
        }
        return ordered
    }
}

/// Pushed settings destination with a frameless back chevron.
///
/// The back button lives in its own view so `@Environment(\.dismiss)` resolves
/// against this destination's navigation context and pops exactly one level.
#if os(iOS)
private struct LuxPhoneSettingsDestination<Content: View>: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.luxResolvedTheme) private var theme

    let content: Content
    let canvasColor: Color

    var body: some View {
        content
            .background(canvasColor.ignoresSafeArea())
            .navigationBarBackButtonHidden()
            .toolbar(.hidden, for: .tabBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        HStack(spacing: LuxSuiteTokens.Spacing.xxs) {
                            LuxSettingsIconView(
                                kind: .backChevron,
                                size: LuxSuiteTokens.Icon.backChevron
                            )
                            Text("返回")
                                .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                                .foregroundStyle(theme.palette.textSecondary.color)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("返回")
                }
            }
    }
}
#endif

struct LuxPhoneSettingsListView<Content: View>: View {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    let sections: [LuxSettingsSectionID]
    @Binding var selection: LuxSettingsSectionID
    let onBack: (() -> Void)?
    let content: (LuxSettingsSectionID) -> Content

    var body: some View {
        let palette = theme.palette
        NavigationStack {
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.lg) {
                    if let onBack {
                        Button(action: onBack) {
                            HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                                LuxSettingsIconView(kind: .backChevron, size: LuxSuiteTokens.Icon.backChevron)
                                Text("返回")
                                    .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                            }
                            .foregroundStyle(palette.textSecondary.color)
                        }
                        .buttonStyle(.plain)
                    }
                    settingsCard(palette: palette)
                }
                .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
                .padding(.vertical, LuxSuiteTokens.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollContentBackground(.hidden)
            .background(palette.bgCanvasGroupedMobile.color.ignoresSafeArea())
            .navigationTitle("设置")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(palette.bgCanvasGroupedMobile.color, for: .navigationBar)
            #endif
            .navigationDestination(for: LuxSettingsSectionID.self) { section in
                destination(for: section, palette: palette)
            }
        }
        .tint(palette.textPrimary.color)
    }

    @ViewBuilder
    private func destination(for section: LuxSettingsSectionID, palette: LuxThemePalette) -> some View {
        #if os(iOS)
        // `dismiss` is resolved inside the pushed destination so the custom back
        // button pops one level instead of tearing down the whole NavigationStack.
        LuxPhoneSettingsDestination(
            content: content(section),
            canvasColor: palette.bgCanvas.color
        )
        #else
        content(section)
            .background(palette.bgCanvas.color.ignoresSafeArea())
        #endif
    }

    private func settingsCard(palette: LuxThemePalette) -> some View {
        let ordered = LuxPhoneSettingsOrder.sections(from: sections)
        return VStack(spacing: .zero) {
            ForEach(Array(ordered.enumerated()), id: \.element.id) { index, section in
                NavigationLink(value: section) {
                    HStack(spacing: LuxSuiteTokens.Spacing.md) {
                        LuxSettingsIconView(kind: section.iconKind, size: LuxSuiteTokens.Metrics.phoneSettingsIconSize)
                            .foregroundStyle(palette.textSecondary.color)
                        Text(section.title)
                            .font(.system(size: LuxSuiteTokens.Metrics.phoneSettingsTitleSize, weight: .medium))
                            .foregroundStyle(palette.textPrimary.color)
                            .lineLimit(1)
                        Spacer(minLength: .zero)
                        Image(systemName: "chevron.right")
                            .font(.system(size: LuxSuiteTokens.Metrics.phoneSettingsChevronSize, weight: .medium))
                            .foregroundStyle(palette.textMuted.color)
                    }
                    .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
                    .frame(minHeight: LuxSuiteTokens.Metrics.phoneSettingsRowMinHeight)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .simultaneousGesture(TapGesture().onEnded { selection = section })

                if index < ordered.count - 1 {
                    LuxHairlineDivider()
                        .padding(.leading, LuxSuiteTokens.Metrics.phoneSettingsSeparatorInset)
                }
            }
        }
        .background(palette.bgCard.color)
        .clipShape(RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.lg, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.lg, style: .continuous)
                .strokeBorder(
                    palette.border.color,
                    lineWidth: LuxHairline.width(for: displayScale)
                )
        }
    }
}
