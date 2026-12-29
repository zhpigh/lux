// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import LuxTokens
import SwiftUI

public struct LuxMobileTabItem: Identifiable, Equatable, Sendable {
    public let id: String
    public let label: String
    public let systemIcon: String?
    public let svgPath: String?

    public init(id: String, label: String, systemIcon: String? = nil, svgPath: String? = nil) {
        self.id = id
        self.label = label
        self.systemIcon = systemIcon
        self.svgPath = svgPath
    }
}

public struct LuxMobileTabBar: View {
    @Environment(\.luxTheme) private var theme
    public let items: [LuxMobileTabItem]
    public let selectedItemID: String
    public let onSelect: (String) -> Void

    public init(
        items: [LuxMobileTabItem],
        selectedItemID: String,
        onSelect: @escaping (String) -> Void
    ) {
        self.items = items
        self.selectedItemID = selectedItemID
        self.onSelect = onSelect
    }

    public var body: some View {
        HStack(spacing: .zero) {
            ForEach(items) { item in
                tab(item)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture { onSelect(item.id) }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(item.label)
                    .accessibilityAddTraits(selectedItemID == item.id ? .isSelected : [])
            }
        }
        .padding(.horizontal, LuxMetrics.mobileTabItemSpacing)
        .frame(height: LuxMetrics.mobileTabBarHeight)
        .background(theme.palette.bgSidebar.swiftUIColor)
        .overlay(alignment: .top) {
            LuxHairlineDivider(color: theme.palette.border.swiftUIColor)
        }
    }

    @ViewBuilder
    private func tab(_ item: LuxMobileTabItem) -> some View {
        let isSelected = item.id == selectedItemID
        let tint = (isSelected ? theme.palette.textPrimary : theme.palette.textMuted).swiftUIColor

        VStack(spacing: LuxMetrics.mobileTabItemSpacing) {
            Group {
                if let svgPath = item.svgPath {
                    LuxVectorIcon(path: svgPath, size: LuxMetrics.mobileTabIconOpticalSize)
                        .foregroundStyle(tint)
                } else if let systemIcon = item.systemIcon {
                    Image(systemName: systemIcon)
                        .font(.system(size: LuxMetrics.mobileTabSymbolFontSize, weight: .regular))
                        .symbolRenderingMode(.monochrome)
                        .foregroundStyle(tint)
                }
            }
            .frame(width: LuxMetrics.mobileTabIconFrameSize, height: LuxMetrics.mobileTabIconFrameSize)

            Text(item.label)
                .font(.system(size: LuxMetrics.mobileTabLabelFontSize, weight: isSelected ? .semibold : .medium))
                .foregroundStyle(tint)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }
}

public struct LuxPhoneShell<Content: View>: View {
    @State private var isSecondaryPage = false
    public let items: [LuxMobileTabItem]
    @Binding public var selectedItemID: String
    public let hideBottomBar: Bool
    public let content: (LuxMobileTabItem) -> Content

    public init(
        items: [LuxMobileTabItem],
        selectedItemID: Binding<String>,
        hideBottomBar: Bool = false,
        @ViewBuilder content: @escaping (LuxMobileTabItem) -> Content
    ) {
        self.items = items
        self._selectedItemID = selectedItemID
        self.hideBottomBar = hideBottomBar
        self.content = content
    }

    public var body: some View {
        LuxNeutralNavigationContainer(isGroupedCanvas: false) {
            if let selected = items.first(where: { $0.id == selectedItemID }) {
                content(selected)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: .zero) {
            if !hideBottomBar && !isSecondaryPage && !items.isEmpty {
                LuxMobileTabBar(items: items, selectedItemID: selectedItemID) {
                    selectedItemID = $0
                }
            }
        }
        .onPreferenceChange(LuxPhoneTabBarHiddenPreference.self) { isSecondaryPage = $0 }
    }
}

/// Monochrome vector icon rendered from an SVG path (`d`) at a locked optical size.
///
/// The incoming `d` string is expressed in a 24-unit viewBox (the same coordinate
/// space as the rest of the design-system icon set). The path is scaled into the
/// requested optical size and tinted with the caller's `foregroundStyle`, so an
/// outer tint actually reaches the stroke.
public struct LuxVectorIcon: View {
    public let path: String
    public let size: CGFloat

    public init(path: String, size: CGFloat, strokeWidth: CGFloat = LuxMetrics.iconStrokeWidth) {
        self.path = path
        self.size = size
        self.strokeWidth = strokeWidth
    }

    private let strokeWidth: CGFloat

    public var body: some View {
        let scale = size / LuxMetrics.mobileTabSVGViewBoxSize
        var transform = CGAffineTransform(scaleX: scale, y: scale)
        let basePath = LuxSVGPathParser.cgPath(from: path)
        let scaledPath = basePath.copy(using: &transform) ?? basePath

        return Path(scaledPath)
            .stroke(style: StrokeStyle(
                lineWidth: strokeWidth * scale,
                lineCap: .round,
                lineJoin: .round
            ))
            .frame(width: size, height: size)
    }
}
