// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Page 1: General Settings (Launch at login, silent tray launch,
// 3-state appearance segmented control, 30-language live switcher). Zero hardcoded CJK.

import LuxCore
import LuxTokens
import SwiftUI

public struct GeneralSettingsView: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.displayScale) private var displayScale

    @Binding public var state: LuxGeneralSettingsState
    public let onChanged: ((LuxGeneralSettingsState) -> Void)?

    @State private var showLanguagePicker = false

    public init(
        state: Binding<LuxGeneralSettingsState>,
        onChanged: ((LuxGeneralSettingsState) -> Void)? = nil
    ) {
        self._state = state
        self.onChanged = onChanged
    }

    public var body: some View {
        let p = theme.palette
        let appearanceItems = LuxAppearanceMode.allCases.map {
            LuxSegmentedControl<LuxAppearanceMode>.Item(
                option: $0,
                title: locale.string($0.stringKey),
                iconKey: $0.iconKey
            )
        }

        LuxSettingsPageScaffold(
            title: locale.string("settingsGeneral"),
            subtitle: locale.string("settingsGeneralSubtitle")
        ) {
            LuxCard(padding: 0) {
                VStack(spacing: 0) {
                    row(
                        title: locale.string("launchAtLogin"),
                        subtitle: locale.string("launchAtLoginDesc")
                    ) {
                        LuxSwitch(
                            isOn: Binding(
                                get: { state.launchAtLogin },
                                set: { state.launchAtLogin = $0; onChanged?(state) }
                            ),
                            label: locale.string("launchAtLogin")
                        )
                    }

                    LuxHairlineDivider().padding(.horizontal, CGFloat(LuxMetrics.space4))

                    row(
                        title: locale.string("silentLaunchToTray"),
                        subtitle: locale.string("silentLaunchToTrayDesc")
                    ) {
                        LuxSwitch(
                            isOn: Binding(
                                get: { state.silentLaunchToTray },
                                set: { state.silentLaunchToTray = $0; onChanged?(state) }
                            ),
                            label: locale.string("silentLaunchToTray")
                        )
                    }

                    LuxHairlineDivider().padding(.horizontal, CGFloat(LuxMetrics.space4))

                    row(
                        title: locale.string("appearance"),
                        subtitle: locale.string("appearanceDesc")
                    ) {
                        LuxSegmentedControl(
                            selection: Binding(
                                get: { state.appearance },
                                set: { state.appearance = $0; onChanged?(state) }
                            ),
                            items: appearanceItems
                        )
                    }

                    LuxHairlineDivider().padding(.horizontal, CGFloat(LuxMetrics.space4))

                    row(
                        title: locale.string("language"),
                        subtitle: locale.string("languageDesc")
                    ) {
                        languageTrigger(palette: p)
                    }
                }
            }
        }
    }

    private func row<Control: View>(
        title: String,
        subtitle: String,
        @ViewBuilder control: () -> Control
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
            Spacer(minLength: CGFloat(LuxMetrics.space3))
            control()
        }
        .padding(.horizontal, CGFloat(LuxMetrics.space4))
        .padding(.vertical, CGFloat(LuxMetrics.space3))
        .frame(minHeight: 54)
    }

    private func languageTrigger(palette p: LuxPalette) -> some View {
        let currentInfo = LuxLocaleCatalog.all.first(where: { $0.code == state.languageCode }) ?? LuxLocaleCatalog.all[0]
        let displayTitle = currentInfo.code == "system" ? locale.string("languageSystem") : currentInfo.nativeName
        let items = LuxLocaleCatalog.all.map { info in
            LuxMenuAction(
                id: info.code,
                title: info.code == "system" ? locale.string("languageSystem") : info.nativeName,
                isSelected: info.code == state.languageCode
            ) {
                state.languageCode = info.code
                onChanged?(state)
            }
        }

        return LuxAdaptiveMenu(
            isPresented: $showLanguagePicker,
            title: locale.string("language"),
            items: items
        ) {
            LuxButton(displayTitle, iconKey: "translate", variant: .secondary, size: .sm) {
                showLanguagePicker.toggle()
            }
        }
    }
}
