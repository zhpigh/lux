// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Page 1: General Settings (`通用`) —
// Single compact grouped card with Launch at Login, Silent Menu Bar Launch,
// 3-state Appearance (`系统 / 浅色 / 深色`), and 30-language live switcher.

import SwiftUI

public struct GeneralSettingsView: View {
    @Environment(\.luxResolvedTheme) private var theme
    @Binding public var state: LuxGeneralSettingsState
    public let onChanged: ((LuxGeneralSettingsState) -> Void)?

    @State private var showLanguagePicker = false
    @State private var recentlyAppliedField: String?

    public init(
        state: Binding<LuxGeneralSettingsState>,
        onChanged: ((LuxGeneralSettingsState) -> Void)? = nil
    ) {
        self._state = state
        self.onChanged = onChanged
    }

    public var body: some View {
        let palette = theme.palette

        LuxSettingsPageScaffold(
            title: "通用",
            subtitle: "启动方式、外观与界面语言设置，修改后即时生效。"
        ) {
            VStack(spacing: .zero) {
                settingRow(
                    title: "开机自启动",
                    subtitle: "登录系统时自动启动本软件",
                    fieldID: "launch"
                ) {
                    LuxToggleSwitch(
                        isOn: Binding(
                            get: { state.launchAtLogin },
                            set: { newValue in
                                state.launchAtLogin = newValue
                                notifyApplied("launch")
                            }
                        ),
                        accessibilityLabel: "开机自启动"
                    )
                }

                rowDivider

                settingRow(
                    title: "静默启动到菜单栏",
                    subtitle: "开机自启动时不弹出主窗口",
                    fieldID: "silent"
                ) {
                    LuxToggleSwitch(
                        isOn: Binding(
                            get: { state.silentMenuBarLaunch },
                            set: { newValue in
                                state.silentMenuBarLaunch = newValue
                                notifyApplied("silent")
                            }
                        ),
                        accessibilityLabel: "静默启动到菜单栏"
                    )
                }

                rowDivider

                settingRow(
                    title: "外观",
                    subtitle: "应用内与运行中图标将同步跟随",
                    fieldID: "appearance"
                ) {
                    LuxSegmentedControl(
                        selection: Binding(
                            get: { state.appearance },
                            set: { newValue in
                                state.appearance = newValue
                                notifyApplied("appearance")
                            }
                        ),
                        items: LuxAppearanceMode.allCases.map {
                            LuxSegmentedItem(value: $0, title: $0.displayTitle)
                        }
                    )
                }

                rowDivider

                settingRow(
                    title: "语言",
                    subtitle: "界面语言即时切换，无需重启",
                    fieldID: "language"
                ) {
                    languageTrigger(palette: palette)
                }
            }
            .luxCardSurface()
        }
    }

    private var rowDivider: some View {
        LuxHairlineDivider()
            .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
    }

    private func settingRow<Control: View>(
        title: String,
        subtitle: String,
        fieldID: String,
        @ViewBuilder control: () -> Control
    ) -> some View {
        let palette = theme.palette

        return HStack(spacing: LuxSuiteTokens.Spacing.md) {
            VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                    Text(title)
                        .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                        .foregroundStyle(palette.textPrimary.color)
                    if recentlyAppliedField == fieldID {
                        HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                            LuxStatusDot(tone: .success)
                            Text("已生效")
                                .font(.system(size: LuxSuiteTokens.Typography.micro))
                                .foregroundStyle(palette.textMuted.color)
                        }
                        .transition(.opacity)
                    }
                }
                Text(subtitle)
                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                    .foregroundStyle(palette.textSecondary.color)
            }
            Spacer(minLength: LuxSuiteTokens.Spacing.md)
            control()
        }
        .padding(.horizontal, LuxSuiteTokens.Spacing.lg)
        .padding(.vertical, LuxSuiteTokens.Spacing.md)
        .frame(minHeight: LuxSuiteTokens.Metrics.rowMinHeight)
    }

    private func languageTrigger(palette: LuxThemePalette) -> some View {
        let current = LuxLanguageCatalog.option(for: state.languageCode)
        let shape = RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.control, style: .continuous)

        return Button {
            showLanguagePicker.toggle()
        } label: {
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                Text(current.nativeName)
                    .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .medium))
                    .foregroundStyle(palette.textPrimary.color)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: LuxSuiteTokens.Typography.micro))
                    .foregroundStyle(palette.textMuted.color)
            }
            .padding(.horizontal, LuxSuiteTokens.Spacing.md)
            .frame(height: LuxSuiteTokens.Metrics.controlSM)
            .background(palette.bgCardSecondary.color, in: shape)
            .overlay(shape.strokeBorder(palette.border.color, lineWidth: LuxSuiteTokens.Border.hairlineRetina))
        }
        .buttonStyle(.plain)
        #if os(macOS)
        .popover(isPresented: $showLanguagePicker, arrowEdge: .bottom) {
            languageList(palette: palette)
                .frame(width: LuxSuiteTokens.Metrics.settingsSidebarMax, height: LuxSuiteTokens.Metrics.pickerHeight)
                .luxOpaqueOverlay()
        }
        #else
        .sheet(isPresented: $showLanguagePicker) {
            NavigationStack {
                languageList(palette: palette)
                    .navigationTitle("语言")
            }
            .presentationDetents([.medium, .large])
        }
        #endif
    }

    private func languageList(palette: LuxThemePalette) -> some View {
        ScrollView(.vertical) {
            LazyVStack(spacing: LuxSuiteTokens.Spacing.xxs) {
                ForEach(LuxLanguageCatalog.all) { option in
                    let isSelected = option.code == state.languageCode
                    Button {
                        state.languageCode = option.code
                        showLanguagePicker = false
                        notifyApplied("language")
                    } label: {
                        HStack {
                            Text(option.nativeName)
                                .font(.system(size: LuxSuiteTokens.Typography.body))
                                .foregroundStyle(palette.textPrimary.color)
                            Spacer()
                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .semibold))
                                    .foregroundStyle(palette.textPrimary.color)
                            }
                        }
                        .padding(.horizontal, LuxSuiteTokens.Spacing.md)
                        .frame(height: LuxSuiteTokens.Metrics.controlLG)
                        .background(
                            isSelected ? palette.navActive.color : palette.resizerIdle.color,
                            in: RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.compact, style: .continuous)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(LuxSuiteTokens.Spacing.sm)
        }
        .background(palette.bgElevated.color)
    }

    private func notifyApplied(_ field: String) {
        onChanged?(state)
        recentlyAppliedField = field
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(LuxSuiteTokens.Motion.appliedToastSeconds * 1_000_000_000))
            if recentlyAppliedField == field {
                recentlyAppliedField = nil
            }
        }
    }
}
