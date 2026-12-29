// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Page 6 (Advanced) & Page 7 (About). 100% localized via LuxStrings.

import LuxCore
import LuxTokens
import SwiftUI

public struct AdvancedSettingsView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale

    public let onOpenConfig: () -> Void
    public let onExportSnapshot: () -> Void
    public let onImportSnapshot: () -> Void
    public let onResetDefaults: () -> Void

    public init(
        onOpenConfig: @escaping () -> Void = {},
        onExportSnapshot: @escaping () -> Void = {},
        onImportSnapshot: @escaping () -> Void = {},
        onResetDefaults: @escaping () -> Void = {}
    ) {
        self.onOpenConfig = onOpenConfig
        self.onExportSnapshot = onExportSnapshot
        self.onImportSnapshot = onImportSnapshot
        self.onResetDefaults = onResetDefaults
    }

    public var body: some View {
        let p = theme.palette

        LuxSettingsPageScaffold(
            title: locale.string("settingsAdvanced"),
            subtitle: locale.string("settingsAdvancedSubtitle")
        ) {
            LuxCard(padding: 0) {
                VStack(spacing: 0) {
                    actionRow(
                        title: locale.string("advOpenConfig"),
                        subtitle: locale.string("advOpenConfigDesc"),
                        buttonTitle: locale.string("advOpenConfig"),
                        iconKey: "file",
                        variant: .secondary,
                        action: onOpenConfig
                    )

                    LuxHairlineDivider().padding(.horizontal, CGFloat(LuxMetrics.space4))

                    HStack(spacing: CGFloat(LuxMetrics.space3)) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(locale.string("advExportSnapshot"))
                                .font(LuxTypography.body.font())
                                .fontWeight(.medium)
                                .foregroundStyle(p.textPrimary.swiftUIColor)
                            Text(locale.string("settingsAdvancedSubtitle"))
                                .font(LuxTypography.caption.font())
                                .foregroundStyle(p.textSecondary.swiftUIColor)
                        }
                        Spacer()
                        HStack(spacing: CGFloat(LuxMetrics.space2)) {
                            LuxButton(locale.string("advImportSnapshot"), iconKey: "import", variant: .secondary, size: .sm, action: onImportSnapshot)
                            LuxButton(locale.string("advExportSnapshot"), iconKey: "export", variant: .secondary, size: .sm, action: onExportSnapshot)
                        }
                    }
                    .padding(.horizontal, CGFloat(LuxMetrics.space4))
                    .padding(.vertical, CGFloat(LuxMetrics.space3))

                    LuxHairlineDivider().padding(.horizontal, CGFloat(LuxMetrics.space4))

                    actionRow(
                        title: locale.string("advResetDefaults"),
                        subtitle: locale.string("advResetDefaultsDesc"),
                        buttonTitle: locale.string("reset"),
                        iconKey: "refresh",
                        variant: .danger,
                        action: onResetDefaults
                    )
                }
            }
        }
    }

    private func actionRow(
        title: String,
        subtitle: String,
        buttonTitle: String,
        iconKey: String,
        variant: LuxButton.Variant,
        action: @escaping () -> Void
    ) -> some View {
        let p = theme.palette
        return HStack(spacing: CGFloat(LuxMetrics.space3)) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(LuxTypography.body.font())
                    .fontWeight(.medium)
                    .foregroundStyle(p.textPrimary.swiftUIColor)
                Text(subtitle)
                    .font(LuxTypography.caption.font())
                    .foregroundStyle(p.textSecondary.swiftUIColor)
            }
            Spacer()
            LuxButton(buttonTitle, iconKey: iconKey, variant: variant, size: .sm, action: action)
        }
        .padding(.horizontal, CGFloat(LuxMetrics.space4))
        .padding(.vertical, CGFloat(LuxMetrics.space3))
    }
}

public struct AboutSettingsView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.luxHostBridge) private var hostBridge

    public let state: LuxAboutSettingsState
    public let onCheckUpdates: () -> Void

    public init(state: LuxAboutSettingsState, onCheckUpdates: @escaping () -> Void = {}) {
        self.state = state
        self.onCheckUpdates = onCheckUpdates
    }

    public var body: some View {
        let p = theme.palette

        LuxSettingsPageScaffold(
            title: locale.string("settingsAbout"),
            subtitle: locale.string("settingsAboutSubtitle")
        ) {
            LuxCard {
                VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space4)) {
                    HStack(spacing: CGFloat(LuxMetrics.space3)) {
                        LuxSpiritMarkView(spirit: state.spirit, size: 40, interactive: true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(state.spirit.brandCode)
                                .font(LuxTypography.pageTitle.font())
                                .foregroundStyle(p.textPrimary.swiftUIColor)
                            Text(locale.bidiIsolateLtr("v\(state.version) (\(state.buildNumber))"))
                                .font(LuxTypography.caption.font())
                                .foregroundStyle(p.textSecondary.swiftUIColor)
                                .luxTabularDigits()
                        }
                        Spacer()
                        LuxButton(
                            locale.string(state.isUpToDate ? "aboutUpToDate" : "aboutCheckUpdates"),
                            iconKey: "refresh",
                            variant: .secondary,
                            size: .sm,
                            action: onCheckUpdates
                        )
                    }

                    LuxHairlineDivider()

                    HStack(spacing: CGFloat(LuxMetrics.space2)) {
                        LuxIcon("shieldCheck", role: .inline, color: p.statusSuccess)
                        Text(locale.string("aboutPrivacy"))
                            .font(LuxTypography.body.font())
                            .foregroundStyle(p.textSecondary.swiftUIColor)
                    }

                    LuxHairlineDivider()

                    HStack {
                        Text(locale.string("aboutLicense"))
                            .font(LuxTypography.body.font())
                            .foregroundStyle(p.textSecondary.swiftUIColor)
                        Spacer()
                        Text(locale.bidiIsolateLtr(state.license))
                            .font(LuxTypography.caption.font())
                            .foregroundStyle(p.textPrimary.swiftUIColor)
                    }

                    HStack {
                        Text(locale.string("aboutSourceCode"))
                            .font(LuxTypography.body.font())
                            .foregroundStyle(p.textSecondary.swiftUIColor)
                        Spacer()
                        LuxButton(locale.string("aboutSourceCode"), iconKey: "code", variant: .ghost, size: .sm) {
                            hostBridge.openExternalURL(state.sourceURL)
                        }
                    }
                }
            }
        }
    }
}
