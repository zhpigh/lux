// SPDX-License-Identifier: MIT OR Apache-2.0
// Universal Settings Shell with draggable .settings-sb (156–260pt, default 184pt,
// double-click reset, ew-resize cursor, 6pt hit zone, RTL mirror drag),
// frosted macOS sidebar backdrop, and 100%-opaque full-bleed right canvas.

import SwiftUI
#if os(macOS)
import AppKit
#endif

/// Pure calculation helper for `.settings-sb` width clamping and RTL drag math.
public enum LuxSettingsSidebarResizerMath {
    public static func clamp(_ width: CGFloat) -> CGFloat {
        min(
            LuxSuiteTokens.Metrics.settingsSidebarMax,
            max(LuxSuiteTokens.Metrics.settingsSidebarMin, width)
        )
    }

    public static func nextWidth(
        startWidth: CGFloat,
        dragDeltaX: CGFloat,
        isRTL: Bool
    ) -> CGFloat {
        let signedDelta = isRTL ? -dragDeltaX : dragDeltaX
        return clamp(startWidth + signedDelta)
    }
}

public struct LuxSettingsShellView<Content: View>: View {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    public let sections: [LuxSettingsSectionID]
    @Binding public var selection: LuxSettingsSectionID
    public let onBack: (() -> Void)?
    public let onOpenCommandPalette: (() -> Void)?
    public let content: (LuxSettingsSectionID) -> Content

    @State private var sidebarWidth: CGFloat
    @State private var dragStartWidth: CGFloat?
    @State private var isResizerHovered = false
    @State private var isResizerDragging = false

    public init(
        sections: [LuxSettingsSectionID] = [
            .general, .aiModels, .mcpCli, .permissions, .opLog, .advanced, .about
        ],
        selection: Binding<LuxSettingsSectionID>,
        initialSidebarWidth: CGFloat = LuxSuiteTokens.Metrics.settingsSidebarDefault,
        onBack: (() -> Void)? = nil,
        onOpenCommandPalette: (() -> Void)? = nil,
        @ViewBuilder content: @escaping (LuxSettingsSectionID) -> Content
    ) {
        self.sections = sections
        self._selection = selection
        self._sidebarWidth = State(initialValue: LuxSettingsSidebarResizerMath.clamp(initialSidebarWidth))
        self.onBack = onBack
        self.onOpenCommandPalette = onOpenCommandPalette
        self.content = content
    }

    public var body: some View {
        let palette = theme.palette

        #if os(iOS)
        if LuxSettingsShellMode.resolve(isCompact: horizontalSizeClass == .compact) == .phone {
            LuxPhoneSettingsListView(
                sections: sections,
                selection: $selection,
                onBack: onBack,
                content: content
            )
        } else {
            splitView(palette: palette)
        }
        #else
        splitView(palette: palette)
        #endif
    }

    private func splitView(palette: LuxThemePalette) -> some View {
        HStack(spacing: .zero) {
            sidebarView(palette: palette)
                .frame(width: sidebarWidth)

            ZStack {
                LuxHairlineDivider(axis: .vertical)
                resizerHandle(palette: palette)
            }
            .frame(width: LuxSuiteTokens.Metrics.resizerHitWidth)
            .zIndex(Double(LuxSuiteTokens.Spacing.section))

            content(selection)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(palette.bgCanvas.color)
        }
        .background(palette.bgCanvas.color)
    }

    private func sidebarView(palette: LuxThemePalette) -> some View {
        VStack(alignment: .leading, spacing: .zero) {
            if let onBack {
                Button(action: onBack) {
                    HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                        LuxSettingsIconView(
                            kind: .backChevron,
                            size: LuxSuiteTokens.Icon.backChevron
                        )
                        Text("返回")
                            .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                    }
                    .foregroundStyle(palette.textSecondary.color)
                    .padding(.horizontal, LuxSuiteTokens.Spacing.sm)
                    .frame(height: LuxSuiteTokens.Metrics.controlLG)
                }
                .buttonStyle(.plain)
                .padding(.top, LuxSuiteTokens.Spacing.lg)
                .padding(.horizontal, LuxSuiteTokens.Spacing.sm)
            }

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                    ForEach(sections) { item in
                        sidebarRow(item: item, palette: palette)
                    }
                }
                .padding(.horizontal, LuxSuiteTokens.Spacing.sm)
                .padding(.vertical, LuxSuiteTokens.Spacing.md)
            }

            Spacer(minLength: .zero)

            if let onOpenCommandPalette {
                Button(action: onOpenCommandPalette) {
                    HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                        Text("⌘K")
                            .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .medium))
                            .foregroundStyle(palette.textSecondary.color)
                            .padding(.horizontal, LuxSuiteTokens.Spacing.xs)
                            .padding(.vertical, LuxSuiteTokens.Spacing.xxs)
                            .background(
                                palette.bgCardSecondary.color,
                                in: RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.compact, style: .continuous)
                            )
                        Text("搜索或告诉 AI")
                            .font(.system(size: LuxSuiteTokens.Typography.caption))
                            .foregroundStyle(palette.textMuted.color)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, LuxSuiteTokens.Spacing.md)
                    .padding(.vertical, LuxSuiteTokens.Spacing.md)
                }
                .buttonStyle(.plain)
            }
        }
        .background(LuxNativeSidebarBackdrop(theme: theme))
    }

    private func sidebarRow(item: LuxSettingsSectionID, palette: LuxThemePalette) -> some View {
        let isSelected = selection == item
        return Button {
            selection = item
        } label: {
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                LuxSettingsIconView(
                    kind: item.iconKind,
                    size: LuxSuiteTokens.Icon.navSettings
                )
                .foregroundStyle(isSelected ? palette.textPrimary.color : palette.textSecondary.color)

                Text(item.title)
                    .font(.system(size: LuxSuiteTokens.Typography.body, weight: isSelected ? .medium : .regular))
                    .foregroundStyle(isSelected ? palette.textPrimary.color : palette.textSecondary.color)
                    .lineLimit(1)

                Spacer(minLength: .zero)
            }
            .padding(.horizontal, LuxSuiteTokens.Spacing.md)
            .frame(height: LuxSuiteTokens.Metrics.controlLG)
            .background(
                isSelected ? palette.navActive.color : palette.resizerIdle.color,
                in: RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.control, style: .continuous)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func resizerHandle(palette: LuxThemePalette) -> some View {
        let bandColor: Color = isResizerDragging
            ? palette.resizerDragging.color
            : (isResizerHovered ? palette.resizerHover.color : palette.resizerIdle.color)

        return Rectangle()
            .fill(bandColor)
            .frame(width: LuxSuiteTokens.Metrics.resizerHitWidth)
            .contentShape(Rectangle())
            .onHover { hovering in
                isResizerHovered = hovering
                #if os(macOS)
                if hovering {
                    NSCursor.resizeLeftRight.push()
                } else if !isResizerDragging {
                    NSCursor.pop()
                }
                #endif
            }
            .gesture(
                DragGesture(minimumDistance: LuxSuiteTokens.Border.hairlineStandard)
                    .onChanged { value in
                        if dragStartWidth == nil {
                            dragStartWidth = sidebarWidth
                            isResizerDragging = true
                        }
                        let base = dragStartWidth ?? sidebarWidth
                        sidebarWidth = LuxSettingsSidebarResizerMath.nextWidth(
                            startWidth: base,
                            dragDeltaX: value.translation.width,
                            isRTL: layoutDirection == .rightToLeft
                        )
                    }
                    .onEnded { _ in
                        dragStartWidth = nil
                        isResizerDragging = false
                        #if os(macOS)
                        if !isResizerHovered {
                            NSCursor.pop()
                        }
                        #endif
                    }
            )
            .onTapGesture(count: 2) {
                sidebarWidth = LuxSuiteTokens.Metrics.settingsSidebarDefault
            }
    }
}

/// Reusable sticky-header + independent-scroll settings page layout (sovereign.dual-iceberg.v1 §1.1).
public struct LuxSettingsPageScaffold<HeaderAccessory: View, BodyContent: View>: View {
    @Environment(\.luxResolvedTheme) private var theme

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
        let palette = theme.palette

        VStack(alignment: .leading, spacing: .zero) {
            VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.md) {
                HStack(alignment: .top, spacing: LuxSuiteTokens.Spacing.md) {
                    VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xs) {
                        Text(title)
                            .font(.system(size: LuxSuiteTokens.Typography.pageTitle, weight: .semibold))
                            .foregroundStyle(palette.textPrimary.color)
                        Text(subtitle)
                            .font(.system(size: LuxSuiteTokens.Typography.caption))
                            .foregroundStyle(palette.textSecondary.color)
                            .lineLimit(1)
                    }
                    Spacer(minLength: LuxSuiteTokens.Spacing.sm)
                    headerAccessory()
                }
            }
            .padding(.horizontal, LuxSuiteTokens.Spacing.xxl)
            .padding(.top, LuxSuiteTokens.Spacing.xl)
            .padding(.bottom, LuxSuiteTokens.Spacing.md)
            .frame(maxWidth: LuxSuiteTokens.Metrics.contentMaxWidth, alignment: .leading)

            LuxHairlineDivider()

            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.lg) {
                    bodyContent()
                }
                .padding(.horizontal, LuxSuiteTokens.Spacing.xxl)
                .padding(.vertical, LuxSuiteTokens.Spacing.lg)
                .frame(maxWidth: LuxSuiteTokens.Metrics.contentMaxWidth, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(palette.bgCanvas.color)
    }
}
