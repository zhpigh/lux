// SPDX-License-Identifier: MIT OR Apache-2.0
// Account row, multi-account drag/rank reorder controls, honest 3-tier quota bars,
// and collapsible 6-capability available models list for AiModelsSettingsView.

import SwiftUI

struct AiAccountRowView: View {
    @Environment(\.luxResolvedTheme) private var theme

    let provider: LuxAiProvider
    let account: LuxAiAccount
    let rank: Int
    @Binding var expandedModelListAccountIDs: Set<String>
    let onMoveUp: () -> Void
    let onToggleEnabled: () -> Void
    let onDelete: () -> Void

    var body: some View {
        let palette = theme.palette
        let showModels = expandedModelListAccountIDs.contains(account.id)
        let showDragRank = provider.accounts.count >= 2

        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.sm) {
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                // Opacity/dimming applies strictly to info text — never wraps menu in opacity < 1.
                HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                    if showDragRank {
                        Text("⋮⋮ #\(rank)")
                            .font(.system(size: LuxSuiteTokens.Typography.micro, design: .monospaced))
                            .foregroundStyle(palette.textMuted.color)
                            .luxTabularDigits()
                    }
                    VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xxs) {
                        Text(account.displayName)
                            .font(.system(size: LuxSuiteTokens.Typography.body, weight: .medium))
                            .foregroundStyle(account.isEnabled ? palette.textPrimary.color : palette.textDisabled.color)
                        Text(account.subtitle)
                            .font(.system(size: LuxSuiteTokens.Typography.micro))
                            .foregroundStyle(account.isEnabled ? palette.textSecondary.color : palette.textDisabled.color)
                    }
                }

                Spacer()

                if showDragRank && rank > 1 {
                    LuxActionButton("上移", variant: .ghost, size: .xs, action: onMoveUp)
                }

                Menu("⋯") {
                    Button(account.isEnabled ? "停用" : "启用", action: onToggleEnabled)
                    Button("删除", role: .destructive, action: onDelete)
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
            }

            ForEach(account.quotas) { quota in
                quotaBarRow(quota: quota, palette: palette)
            }

            if !account.models.isEmpty {
                Button {
                    if showModels { expandedModelListAccountIDs.remove(account.id) }
                    else { expandedModelListAccountIDs.insert(account.id) }
                } label: {
                    Text(showModels ? "▾ 可用模型" : "▸ 可用模型")
                        .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .medium))
                        .foregroundStyle(palette.textMuted.color)
                }
                .buttonStyle(.plain)

                if showModels {
                    VStack(spacing: LuxSuiteTokens.Spacing.xs) {
                        ForEach(account.models) { model in
                            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                                Text(model.displayName)
                                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                                    .foregroundStyle(palette.textPrimary.color)
                                Spacer()
                                HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                                    ForEach(model.capabilities) { cap in
                                        Image(systemName: cap.symbolName)
                                            .font(.system(size: LuxSuiteTokens.Typography.micro))
                                            .foregroundStyle(palette.textMuted.color)
                                            .help(cap.label)
                                    }
                                }
                                Text(model.contextWindow)
                                    .font(.system(size: LuxSuiteTokens.Typography.micro))
                                    .foregroundStyle(palette.textMuted.color)
                                    .luxTabularDigits()
                            }
                        }
                    }
                    .padding(.top, LuxSuiteTokens.Spacing.xs)
                }
            }
        }
        .padding(LuxSuiteTokens.Spacing.md)
        .luxCardSurface(cornerRadius: LuxSuiteTokens.Radius.sm, fillSecondary: true)
    }

    private func quotaBarRow(quota: LuxQuotaDimension, palette: LuxThemePalette) -> some View {
        let color = quotaColor(severity: quota.severity, palette: palette)
        let fraction = CGFloat(quota.remainingPercent) / 100.0

        return HStack(spacing: LuxSuiteTokens.Spacing.sm) {
            Text(quota.label)
                .font(.system(size: LuxSuiteTokens.Typography.micro))
                .foregroundStyle(palette.textSecondary.color)
                .frame(width: LuxSuiteTokens.Metrics.quotaLabelWidth, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(palette.bgTrack.color)
                    Capsule().fill(color).frame(width: geo.size.width * fraction)
                }
            }
            .frame(height: LuxSuiteTokens.Border.progressHeight)

            HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                Text("剩 \(quota.remainingPercent)%")
                    .foregroundStyle(color)
                Text("· \(quota.resetDescription)")
                    .foregroundStyle(palette.textMuted.color)
            }
            .font(.system(size: LuxSuiteTokens.Typography.micro))
            .luxTabularDigits()
            .frame(width: LuxSuiteTokens.Metrics.quotaMetaWidth, alignment: .trailing)
            .lineLimit(1)
        }
    }

    private func quotaColor(severity: LuxQuotaSeverity, palette: LuxThemePalette) -> Color {
        switch severity {
        case .healthy: return palette.textPrimary.color
        case .warning: return palette.statusWarning.color
        case .critical: return palette.statusDanger.color
        }
    }
}
