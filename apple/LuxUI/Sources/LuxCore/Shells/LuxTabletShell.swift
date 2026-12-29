// SPDX-License-Identifier: MIT OR Apache-2.0
// Device 2 (iPadOS Tablet): Dedicated LuxTabletShell —
// Fixed 72pt left icon Rail (.ipad-rail, bottom locked Feedback -> Settings -> centered theme cycle button),
// ZERO 38pt macOS traffic-light top inset, built-in Master-Detail SplitView for >= 900pt landscape
// gracefully collapsing to single-pane push on narrow split-screen.

import LuxTokens
import SwiftUI

public enum LuxTabletLayoutMode: Equatable, Sendable {
    case masterDetailSplit
    case compactPush

    public static func resolve(viewportWidth: CGFloat) -> LuxTabletLayoutMode {
        viewportWidth >= CGFloat(LuxFormFactors.Tablet.masterDetailBreakpoint)
            ? .masterDetailSplit
            : .compactPush
    }
}

public struct LuxTabletShell<MasterContent: View, DetailContent: View>: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.displayScale) private var displayScale

    private let spirit: LuxSpiritKind
    private let items: [LuxNavItem]
    @Binding private var selectedItemID: String
    @Binding private var appearanceMode: LuxAppearanceMode
    private let isSettingsSelected: Bool
    private let masterWidth: CGFloat
    private let onFeedbackTap: () -> Void
    private let onSettingsTap: () -> Void
    private let masterContent: MasterContent
    private let detailContent: DetailContent

    @State private var showingNarrowDetail = false

    public init(
        spirit: LuxSpiritKind = .jvs,
        items: [LuxNavItem],
        selectedItemID: Binding<String>,
        appearanceMode: Binding<LuxAppearanceMode>,
        isSettingsSelected: Bool = false,
        masterWidth: CGFloat = 310,
        onFeedbackTap: @escaping () -> Void = {},
        onSettingsTap: @escaping () -> Void = {},
        @ViewBuilder master: () -> MasterContent,
        @ViewBuilder detail: () -> DetailContent
    ) {
        self.spirit = spirit
        self.items = items
        self._selectedItemID = selectedItemID
        self._appearanceMode = appearanceMode
        self.isSettingsSelected = isSettingsSelected
        self.masterWidth = masterWidth
        self.onFeedbackTap = onFeedbackTap
        self.onSettingsTap = onSettingsTap
        self.masterContent = master()
        self.detailContent = detail()
    }

    public var body: some View {
        let p = theme.palette

        GeometryReader { geo in
            let layoutMode = LuxTabletLayoutMode.resolve(viewportWidth: geo.size.width)

            HStack(spacing: 0) {
                tabletIconRail(palette: p)

                LuxHairlineDivider(axis: .vertical)

                if layoutMode == .masterDetailSplit {
                    HStack(spacing: 0) {
                        masterContent
                            .frame(width: masterWidth)
                            .frame(maxHeight: .infinity)
                            .background(p.bgSidebar.swiftUIColor.opacity(0.65))

                        LuxHairlineDivider(axis: .vertical)

                        detailContent
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(p.bgCanvas.swiftUIColor.opacity(LuxMaterials.minOpaqueOpacity))
                    }
                } else {
                    ZStack {
                        if showingNarrowDetail {
                            VStack(spacing: 0) {
                                HStack {
                                    Button {
                                        withAnimation(theme.snappySpring) {
                                            showingNarrowDetail = false
                                        }
                                    } label: {
                                        HStack(spacing: CGFloat(LuxMetrics.space1)) {
                                            LuxIcon("back", role: .back, color: p.textSecondary)
                                            Text(locale.string("back"))
                                                .font(LuxTypography.navItem.font())
                                                .foregroundStyle(p.textSecondary.swiftUIColor)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                    Spacer()
                                }
                                .padding(.horizontal, CGFloat(LuxMetrics.space4))
                                .frame(height: CGFloat(LuxFormFactors.Tablet.touchMinTarget))
                                LuxHairlineDivider()
                                detailContent
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                            .background(p.bgCanvas.swiftUIColor)
                        } else {
                            masterContent
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .background(p.bgCanvas.swiftUIColor)
                        }
                    }
                }
            }
            .background(p.bgCanvas.swiftUIColor)
        }
    }

    private func tabletIconRail(palette p: LuxPalette) -> some View {
        let railWidth = CGFloat(LuxFormFactors.Tablet.railWidth)
        let targetSize = CGFloat(LuxFormFactors.Tablet.touchMinTarget)

        return VStack(alignment: .center, spacing: CGFloat(LuxMetrics.space2)) {
            // NO macOS 38pt traffic-light inset on iPadOS!
            LuxSpiritMarkView(spirit: spirit, size: 26, interactive: true)
                .frame(width: targetSize, height: targetSize)
                .padding(.top, CGFloat(LuxMetrics.space3))

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: CGFloat(LuxMetrics.space2)) {
                    ForEach(items) { item in
                        let isSelected = (!isSettingsSelected && selectedItemID == item.id)
                        railButton(
                            iconKey: item.iconKey,
                            role: .sidebar,
                            label: item.title,
                            isSelected: isSelected,
                            targetSize: targetSize,
                            palette: p
                        ) {
                            selectedItemID = item.id
                            showingNarrowDetail = false
                        }
                    }
                }
            }

            Spacer(minLength: CGFloat(LuxMetrics.space2))

            // Locked iPad rail bottom order: Feedback -> Settings -> Centered Theme Cycle
            VStack(spacing: CGFloat(LuxMetrics.space2)) {
                railButton(
                    iconKey: "feedback",
                    role: .feedback,
                    label: locale.string("feedback"),
                    isSelected: false,
                    targetSize: targetSize,
                    palette: p,
                    action: onFeedbackTap
                )

                railButton(
                    iconKey: "settings",
                    role: .sidebar,
                    label: locale.string("settings"),
                    isSelected: isSettingsSelected,
                    targetSize: targetSize,
                    palette: p,
                    action: onSettingsTap
                )

                railButton(
                    iconKey: appearanceMode.iconKey,
                    role: .collapsedTheme,
                    label: locale.string("switchTheme"),
                    isSelected: false,
                    targetSize: targetSize,
                    palette: p
                ) {
                    appearanceMode = appearanceMode.nextCycleMode
                }
            }
            .padding(.bottom, CGFloat(LuxMetrics.space4))
        }
        .frame(width: railWidth)
        .frame(maxHeight: .infinity)
        .background(p.bgSidebar.swiftUIColor)
    }

    private func railButton(
        iconKey: String,
        role: LuxIcon.SizeRole,
        label: String,
        isSelected: Bool,
        targetSize: CGFloat,
        palette p: LuxPalette,
        action: @escaping () -> Void
    ) -> some View {
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusSm + 2), style: .continuous)
        return Button(action: action) {
            LuxIcon(iconKey, role: role, color: isSelected ? p.textPrimary : p.textSecondary)
                .frame(width: targetSize, height: targetSize)
                .background(shape.fill((isSelected ? p.navActive : p.transparent).swiftUIColor))
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
