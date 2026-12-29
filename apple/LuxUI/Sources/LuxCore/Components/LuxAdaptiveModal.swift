// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 9: LuxAdaptiveModal (440-480pt desktop / 540pt iPadOS Form Sheet / Phone Alert)
// and 600pt Cmd-K LuxCommandPalette. Strictly 100% opaque overlay (#222224 / #FFFFFF).

import LuxTokens
import SwiftUI

public enum LuxModalPresentationKind: Equatable, Sendable {
    case desktopDialog
    case tabletFormSheet
    case commandPalette
    case phoneAlert

    public func resolvedMaxWidth(for formFactor: LuxFormFactor) -> CGFloat {
        switch self {
        case .commandPalette:
            return CGFloat(LuxMetrics.cmdkWidth)
        case .tabletFormSheet:
            return CGFloat(LuxFormFactors.Tablet.formSheetWidth)
        case .phoneAlert:
            return 320.0
        case .desktopDialog:
            switch formFactor {
            case .tablet: return CGFloat(LuxFormFactors.Tablet.formSheetWidth)
            case .phone: return 320.0
            default: return CGFloat(LuxMetrics.modalWidth)
            }
        }
    }
}

public struct LuxAdaptiveModal<BodyContent: View, FooterContent: View>: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.luxDevice) private var device
    @Environment(\.displayScale) private var displayScale

    @Binding private var isPresented: Bool
    private let title: String
    private let subtitle: String?
    private let kind: LuxModalPresentationKind
    private let bodyContent: BodyContent
    private let footerContent: FooterContent

    public init(
        isPresented: Binding<Bool>,
        title: String,
        subtitle: String? = nil,
        kind: LuxModalPresentationKind = .desktopDialog,
        @ViewBuilder content: () -> BodyContent,
        @ViewBuilder footer: () -> FooterContent
    ) {
        self._isPresented = isPresented
        self.title = title
        self.subtitle = subtitle
        self.kind = kind
        self.bodyContent = content()
        self.footerContent = footer()
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let corner = CGFloat(LuxMetrics.radiusMd)
        let shape = RoundedRectangle(cornerRadius: corner, style: .continuous)
        let maxW = kind.resolvedMaxWidth(for: device.formFactor)

        if isPresented {
            ZStack {
                p.scrim.swiftUIColor
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(theme.fastAnimation) {
                            isPresented = false
                        }
                    }

                VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space4)) {
                    HStack(alignment: .top, spacing: CGFloat(LuxMetrics.space2)) {
                        VStack(alignment: .leading, spacing: CGFloat(LuxMetrics.space1)) {
                            Text(title)
                                .font(LuxTypography.sectionTitle.font())
                                .foregroundStyle(p.textPrimary.swiftUIColor)
                            if let subtitle {
                                Text(subtitle)
                                    .font(LuxTypography.caption.font())
                                    .foregroundStyle(p.textSecondary.swiftUIColor)
                            }
                        }
                        Spacer(minLength: CGFloat(LuxMetrics.space2))
                        LuxIconButton(
                            iconKey: "close",
                            role: .toolbar,
                            accessibilityLabel: locale.string("close")
                        ) {
                            withAnimation(theme.fastAnimation) {
                                isPresented = false
                            }
                        }
                    }

                    bodyContent

                    HStack(spacing: CGFloat(LuxMetrics.space2)) {
                        Spacer()
                        footerContent
                    }
                }
                .padding(CGFloat(LuxMetrics.space5))
                .frame(maxWidth: maxW)
                .background(shape.fill(p.bgElevated.swiftUIColor).opacity(LuxMaterials.minOpaqueOpacity))
                .overlay(alignment: .top) {
                    if p.cardCatchlight.a > 0 {
                        Rectangle()
                            .fill(p.cardCatchlight.swiftUIColor)
                            .frame(height: min(hairline, CGFloat(LuxShadows.md.darkInsetCatchlightPx)))
                            .padding(.horizontal, corner)
                    }
                }
                .overlay(shape.strokeBorder(p.borderStrong.swiftUIColor, lineWidth: hairline))
                .clipShape(shape)
                .shadow(
                    color: p.shadowAmbient.swiftUIColor,
                    radius: CGFloat(LuxShadows.lg.blur * 0.5),
                    x: 0,
                    y: CGFloat(LuxShadows.lg.offsetY * 0.5)
                )
                .padding(CGFloat(LuxMetrics.space5))
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
            .zIndex(Double(LuxZIndex.modal))
            .animation(theme.normalAnimation, value: isPresented)
        }
    }
}

public struct LuxCommandItem: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String?
    public let iconKey: String
    public let shortcut: String?

    public init(
        id: String,
        title: String,
        subtitle: String? = nil,
        iconKey: String = "aiSpark",
        shortcut: String? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.iconKey = iconKey
        self.shortcut = shortcut
    }
}

public struct LuxCommandPalette: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.displayScale) private var displayScale

    @Binding private var isPresented: Bool
    @State private var query: String = ""
    private let commands: [LuxCommandItem]
    private let onSelect: (LuxCommandItem) -> Void

    public init(
        isPresented: Binding<Bool>,
        commands: [LuxCommandItem],
        onSelect: @escaping (LuxCommandItem) -> Void
    ) {
        self._isPresented = isPresented
        self.commands = commands
        self.onSelect = onSelect
    }

    private var filtered: [LuxCommandItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return commands }
        return commands.filter {
            $0.title.lowercased().contains(q) || ($0.subtitle?.lowercased().contains(q) ?? false)
        }
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusMd), style: .continuous)

        if isPresented {
            ZStack {
                p.scrim.swiftUIColor
                    .ignoresSafeArea()
                    .onTapGesture { isPresented = false }

                VStack(spacing: 0) {
                    HStack(spacing: CGFloat(LuxMetrics.space2)) {
                        LuxIcon("search", role: .toolbar, color: p.textMuted)
                        TextField(locale.string("search"), text: $query)
                            .textFieldStyle(.plain)
                            .font(LuxTypography.body.font())
                            .foregroundStyle(p.textPrimary.swiftUIColor)
                        LuxKeycap("ESC")
                    }
                    .padding(.horizontal, CGFloat(LuxMetrics.space4))
                    .frame(height: 46)

                    LuxHairlineDivider()

                    ScrollView(.vertical) {
                        LazyVStack(spacing: CGFloat(LuxMetrics.space1)) {
                            ForEach(filtered) { item in
                                Button {
                                    onSelect(item)
                                    isPresented = false
                                } label: {
                                    HStack(spacing: CGFloat(LuxMetrics.space3)) {
                                        LuxIcon(item.iconKey, role: .inline, color: p.textSecondary)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.title)
                                                .font(LuxTypography.body.font())
                                                .foregroundStyle(p.textPrimary.swiftUIColor)
                                            if let sub = item.subtitle {
                                                Text(sub)
                                                    .font(LuxTypography.caption.font())
                                                    .foregroundStyle(p.textMuted.swiftUIColor)
                                            }
                                        }
                                        Spacer()
                                        if let shortcut = item.shortcut {
                                            LuxKeycap(shortcut)
                                        }
                                    }
                                    .padding(.horizontal, CGFloat(LuxMetrics.space3))
                                    .padding(.vertical, CGFloat(LuxMetrics.space2))
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(CGFloat(LuxMetrics.space2))
                    }
                    .frame(maxHeight: 320)
                }
                .frame(maxWidth: CGFloat(LuxMetrics.cmdkWidth))
                .background(shape.fill(p.bgElevated.swiftUIColor).opacity(LuxMaterials.minOpaqueOpacity))
                .overlay(shape.strokeBorder(p.borderStrong.swiftUIColor, lineWidth: hairline))
                .clipShape(shape)
                .shadow(
                    color: p.shadowAmbient.swiftUIColor,
                    radius: CGFloat(LuxShadows.lg.blur * 0.5),
                    x: 0,
                    y: CGFloat(LuxShadows.lg.offsetY * 0.5)
                )
                .padding(CGFloat(LuxMetrics.space5))
            }
            .zIndex(Double(LuxZIndex.modal))
        }
    }
}
