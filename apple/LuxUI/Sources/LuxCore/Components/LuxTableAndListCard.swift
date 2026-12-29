// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 15: LuxTable & LuxListCard (dense tabular data & inset grouped rows).

import LuxTokens
import SwiftUI

public struct LuxTableColumn: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let alignment: HorizontalAlignment
    public let width: CGFloat?

    public init(id: String, title: String, alignment: HorizontalAlignment = .leading, width: CGFloat? = nil) {
        self.id = id
        self.title = title
        self.alignment = alignment
        self.width = width
    }
}

public struct LuxTableRow: Identifiable, Equatable, Sendable {
    public let id: String
    public let cells: [String]
    public let tone: LuxSemanticTone?

    public init(id: String, cells: [String], tone: LuxSemanticTone? = nil) {
        self.id = id
        self.cells = cells
        self.tone = tone
    }
}

public struct LuxTable: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    private let columns: [LuxTableColumn]
    private let rows: [LuxTableRow]
    private let selectedRowID: String?
    private let onSelectRow: ((LuxTableRow) -> Void)?

    public init(
        columns: [LuxTableColumn],
        rows: [LuxTableRow],
        selectedRowID: String? = nil,
        onSelectRow: ((LuxTableRow) -> Void)? = nil
    ) {
        self.columns = columns
        self.rows = rows
        self.selectedRowID = selectedRowID
        self.onSelectRow = onSelectRow
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusMd), style: .continuous)

        VStack(spacing: 0) {
            HStack(spacing: CGFloat(LuxMetrics.space3)) {
                ForEach(columns) { col in
                    Text(col.title)
                        .font(LuxTypography.micro.font())
                        .foregroundStyle(p.textMuted.swiftUIColor)
                        .frame(maxWidth: col.width == nil ? .infinity : col.width, alignment: Alignment(horizontal: col.alignment, vertical: .center))
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, CGFloat(LuxMetrics.space4))
            .frame(height: 32)
            .background(p.bgCardSecondary.swiftUIColor)

            LuxHairlineDivider()

            ForEach(Array(rows.enumerated()), id: \.element.id) { idx, row in
                let isSelected = row.id == selectedRowID
                Button {
                    onSelectRow?(row)
                } label: {
                    HStack(spacing: CGFloat(LuxMetrics.space3)) {
                        ForEach(Array(columns.enumerated()), id: \.element.id) { cIdx, col in
                            let value = cIdx < row.cells.count ? row.cells[cIdx] : ""
                            Text(value)
                                .font(LuxTypography.caption.font())
                                .foregroundStyle(p.textPrimary.swiftUIColor)
                                .luxTabularDigits()
                                .frame(maxWidth: col.width == nil ? .infinity : col.width, alignment: Alignment(horizontal: col.alignment, vertical: .center))
                                .lineLimit(1)
                        }
                    }
                    .padding(.horizontal, CGFloat(LuxMetrics.space4))
                    .frame(minHeight: 38)
                    .background((isSelected ? p.navActive : p.bgCard).swiftUIColor)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if idx < rows.count - 1 {
                    LuxHairlineDivider()
                }
            }
        }
        .background(p.bgCard.swiftUIColor)
        .clipShape(shape)
        .overlay(shape.strokeBorder(p.border.swiftUIColor, lineWidth: hairline))
    }
}

public struct LuxListCardRow: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String?
    public let iconKey: String?
    public let trailingText: String?
    public let showsChevron: Bool

    public init(
        id: String,
        title: String,
        subtitle: String? = nil,
        iconKey: String? = nil,
        trailingText: String? = nil,
        showsChevron: Bool = true
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.iconKey = iconKey
        self.trailingText = trailingText
        self.showsChevron = showsChevron
    }
}

public struct LuxListCard: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxDevice) private var device
    @Environment(\.displayScale) private var displayScale

    private let rows: [LuxListCardRow]
    private let onSelect: ((LuxListCardRow) -> Void)?

    public init(rows: [LuxListCardRow], onSelect: ((LuxListCardRow) -> Void)? = nil) {
        self.rows = rows
        self.onSelect = onSelect
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let shape = RoundedRectangle(cornerRadius: CGFloat(LuxMetrics.radiusMd), style: .continuous)
        let rowHeight = device.formFactor == .phone
            ? CGFloat(LuxFormFactors.Phone.insetGroupedRowMinHeight)
            : CGFloat(LuxMetrics.navItemHeight + 10)

        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { idx, row in
                Button {
                    onSelect?(row)
                } label: {
                    HStack(spacing: CGFloat(LuxMetrics.space3)) {
                        if let iconKey = row.iconKey {
                            LuxIcon(iconKey, role: .inline, color: p.textSecondary)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(row.title)
                                .font(LuxTypography.body.font())
                                .foregroundStyle(p.textPrimary.swiftUIColor)
                                .lineLimit(1)
                            if let subtitle = row.subtitle {
                                Text(subtitle)
                                    .font(LuxTypography.caption.font())
                                    .foregroundStyle(p.textSecondary.swiftUIColor)
                                    .lineLimit(1)
                            }
                        }
                        Spacer(minLength: CGFloat(LuxMetrics.space2))
                        if let trailing = row.trailingText {
                            Text(trailing)
                                .font(LuxTypography.caption.font())
                                .foregroundStyle(p.textMuted.swiftUIColor)
                                .luxTabularDigits()
                        }
                        if row.showsChevron {
                            LuxIcon("chevronRight", role: .small, color: p.textMuted)
                        }
                    }
                    .padding(.horizontal, CGFloat(LuxMetrics.space4))
                    .frame(minHeight: rowHeight)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if idx < rows.count - 1 {
                    LuxHairlineDivider().padding(.leading, CGFloat(LuxMetrics.space4))
                }
            }
        }
        .background(p.bgCard.swiftUIColor)
        .clipShape(shape)
        .overlay(shape.strokeBorder(p.border.swiftUIColor, lineWidth: hairline))
    }
}
