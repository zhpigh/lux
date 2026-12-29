// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Settings Shell adapting seamlessly via LuxDeviceEnv:
// - Desktop & iPadOS: 184pt draggable split (LuxSettingsSplitView)
// - iOS Phone: Inset Grouped root list (LuxPhoneSettingsListView) with < Back ABOVE Large Title.

import LuxCore
import LuxTokens
import SwiftUI

public enum LuxSettingsShellMode: String, Equatable, Sendable {
    case phone
    case splitView

    public static func resolve(formFactor: LuxFormFactor, isCompactWidth: Bool = false) -> LuxSettingsShellMode {
        (formFactor == .phone || isCompactWidth) ? .phone : .splitView
    }
}

public struct LuxSettingsShellView<Content: View>: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.luxDevice) private var device
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    public let sections: [LuxSettingsSectionID]
    @Binding public var selection: LuxSettingsSectionID
    public let onBack: (() -> Void)?
    public let onFeedbackTap: (() -> Void)?
    public let content: (LuxSettingsSectionID) -> Content

    @State private var sidebarWidth: CGFloat

    public init(
        sections: [LuxSettingsSectionID] = LuxSettingsSectionID.universalSeven,
        selection: Binding<LuxSettingsSectionID>,
        initialSidebarWidth: CGFloat = CGFloat(LuxMetrics.settingsSidebarDefaultWidth),
        onBack: (() -> Void)? = nil,
        onFeedbackTap: (() -> Void)? = nil,
        @ViewBuilder content: @escaping (LuxSettingsSectionID) -> Content
    ) {
        self.sections = sections
        self._selection = selection
        self._sidebarWidth = State(initialValue: initialSidebarWidth)
        self.onBack = onBack
        self.onFeedbackTap = onFeedbackTap
        self.content = content
    }

    private var isCompactWidth: Bool {
        #if os(iOS)
        return horizontalSizeClass == .compact
        #else
        return false
        #endif
    }

    public var body: some View {
        let mode = LuxSettingsShellMode.resolve(formFactor: device.formFactor, isCompactWidth: isCompactWidth)
        if mode == .phone {
            LuxPhoneSettingsListView(
                sections: sections,
                selection: $selection,
                onBack: onBack,
                onFeedbackTap: onFeedbackTap,
                content: content
            )
        } else {
            let navItems = sections.map { sec in
                LuxNavItem(id: sec.id, title: sec.localizedTitle(locale), iconKey: sec.iconKey)
            }
            let selectedID = Binding<String>(
                get: { selection.id },
                set: { newID in
                    if let matched = sections.first(where: { $0.id == newID }) {
                        selection = matched
                    }
                }
            )
            LuxSettingsSplitView(
                items: navItems,
                selectedItemID: selectedID,
                settingsWidth: $sidebarWidth,
                onBack: { onBack?() }
            ) {
                content(selection)
            }
        }
    }
}

public struct LuxSettingsPageScaffold<HeaderAccessory: View, BodyContent: View>: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxDevice) private var device

    public let title: String
    public let subtitle: String
    public let headerAccessory: () -> HeaderAccessory
    public let bodyContent: () -> BodyContent

    public init(
        title: String,
        subtitle: String,
        @ViewBuilder headerAccessory: @escaping () -> HeaderAccessory = { EmptyView() },
        @ViewBuilder bodyContent: @escaping () -> BodyContent
    ) {
        self.title = title
        self.subtitle = subtitle
        self.headerAccessory = headerAccessory
        self.bodyContent = bodyContent
    }

    public var body: some View {
        let p = theme.palette
        let horizontalPad = CGFloat(device.formFactor == .phone ? LuxMetrics.space4 : LuxMetrics.space6)

        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: CGFloat(LuxMetrics.space3)) {
                VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space1)) {
                    Text(title)
                        .font(LuxTypography.pageTitle.font())
                        .foregroundStyle(p.textPrimary.swiftUIColor)
                    Text(subtitle)
                        .font(LuxTypography.caption.font())
                        .foregroundStyle(p.textSecondary.swiftUIColor)
                        .lineLimit(2)
                }
                Spacer(minLength: CGFloat(LuxMetrics.space2))
                headerAccessory()
            }
            .padding(.horizontal, horizontalPad)
            .padding(.top, CGFloat(LuxMetrics.space5))
            .padding(.bottom, CGFloat(LuxMetrics.space3))
            .frame(maxWidth: CGFloat(LuxMetrics.contentMaxWidth), alignment: .leading)

            LuxHairlineDivider()

            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space4)) {
                    bodyContent()
                }
                .padding(.horizontal, horizontalPad)
                .padding(.vertical, CGFloat(LuxMetrics.space4))
                .frame(maxWidth: CGFloat(LuxMetrics.contentMaxWidth), alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(p.bgCanvas.swiftUIColor)
    }
}
