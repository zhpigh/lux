// SPDX-License-Identifier: MIT OR Apache-2.0
// Unified Two-Column Model Picker (trigger button with circular quota ring,
// left Local/Cloud vendor rail, right model list with context window,
// bottom 4-level thinking depth slider) + Add Custom Cloud Vendor sheet.

import SwiftUI

public struct LuxUnifiedModelPickerTrigger: View {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.displayScale) private var displayScale

    @Binding public var state: LuxAiModelsSettingsState
    public let onRefresh: (() -> Void)?

    @State private var isPresented = false

    public init(
        state: Binding<LuxAiModelsSettingsState>,
        onRefresh: (() -> Void)? = nil
    ) {
        self._state = state
        self.onRefresh = onRefresh
    }

    public var body: some View {
        let palette = theme.palette
        let hairline = LuxHairline.width(for: displayScale)
        let shape = RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.control, style: .continuous)
        let provider = state.selectedProvider
        let model = state.selectedModel
        let bottleneck = provider?.activeAccount?.bottleneckQuota

        Button {
            isPresented.toggle()
        } label: {
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                Image(systemName: provider?.isLocal == true ? "terminal" : "globe")
                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                    .foregroundStyle(palette.textSecondary.color)

                Text(model?.displayName ?? "选择模型")
                    .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .medium))
                    .foregroundStyle(palette.textPrimary.color)
                    .lineLimit(1)

                if model?.supportsReasoning == true {
                    Text(state.thinkingDepth.title)
                        .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .medium))
                        .foregroundStyle(palette.textSecondary.color)
                        .padding(.horizontal, LuxSuiteTokens.Spacing.xs)
                        .padding(.vertical, LuxSuiteTokens.Spacing.xxs)
                        .background(
                            palette.bgTrack.color,
                            in: RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.xs, style: .continuous)
                        )
                }

                Image(systemName: "chevron.down")
                    .font(.system(size: LuxSuiteTokens.Typography.micro))
                    .foregroundStyle(palette.textMuted.color)

                if let bottleneck {
                    LuxHairlineDivider(axis: .vertical)
                        .frame(height: LuxSuiteTokens.Icon.capability)
                    LuxQuotaRing(
                        remainingPercent: bottleneck.remainingPercent,
                        isRateLimited: bottleneck.isRateLimited
                    )
                }
            }
            .padding(.horizontal, LuxSuiteTokens.Spacing.md)
            .frame(height: LuxSuiteTokens.Metrics.controlMD)
            .background(palette.bgCardSecondary.color, in: shape)
            .overlay(shape.strokeBorder(palette.border.color, lineWidth: hairline))
        }
        .buttonStyle(.plain)
        .popover(isPresented: $isPresented, arrowEdge: .bottom) {
            LuxModelPickerPopoverView(
                state: $state,
                isPresented: $isPresented,
                onRefresh: onRefresh
            )
        }
    }
}

public struct LuxModelPickerPopoverView: View {
    @Environment(\.luxResolvedTheme) private var theme

    @Binding public var state: LuxAiModelsSettingsState
    @Binding public var isPresented: Bool
    public let onRefresh: (() -> Void)?

    @State private var searchQuery = ""
    @State private var focusedProviderID: String = ""

    public init(
        state: Binding<LuxAiModelsSettingsState>,
        isPresented: Binding<Bool>,
        onRefresh: (() -> Void)? = nil
    ) {
        self._state = state
        self._isPresented = isPresented
        self.onRefresh = onRefresh
    }

    private var eligibleProviders: [LuxAiProvider] {
        state.pickerEligibleProviders
    }

    private var activeRailProvider: LuxAiProvider? {
        eligibleProviders.first(where: { $0.id == focusedProviderID })
            ?? state.selectedProvider
            ?? eligibleProviders.first
    }

    public var body: some View {
        let palette = theme.palette
        let localProviders = eligibleProviders.filter(\.isLocal)
        let cloudProviders = eligibleProviders.filter { !$0.isLocal }
        let models = filteredModels(for: activeRailProvider)

        VStack(spacing: .zero) {
            // Top search + refresh bar
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                    .foregroundStyle(palette.textMuted.color)
                TextField("搜索模型", text: $searchQuery)
                    .textFieldStyle(.plain)
                    .font(.system(size: LuxSuiteTokens.Typography.body))
                    .foregroundStyle(palette.textPrimary.color)
                if let onRefresh {
                    LuxActionButton("刷新", variant: .ghost, size: .xs, action: onRefresh)
                }
            }
            .padding(.horizontal, LuxSuiteTokens.Spacing.md)
            .frame(height: LuxSuiteTokens.Metrics.rowMinHeight)

            LuxHairlineDivider()

            // Two-column vendor rail + model list
            HStack(spacing: .zero) {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: LuxSuiteTokens.Spacing.xs) {
                        if !localProviders.isEmpty {
                            railSectionHeader("本机", palette: palette)
                            ForEach(localProviders) { provider in
                                vendorRailButton(provider, palette: palette)
                            }
                        }
                        if !localProviders.isEmpty && !cloudProviders.isEmpty {
                            LuxHairlineDivider()
                                .padding(.vertical, LuxSuiteTokens.Spacing.xs)
                        }
                        if !cloudProviders.isEmpty {
                            railSectionHeader("云端", palette: palette)
                            ForEach(cloudProviders) { provider in
                                vendorRailButton(provider, palette: palette)
                            }
                        }
                    }
                    .padding(LuxSuiteTokens.Spacing.sm)
                }
                .frame(width: LuxSuiteTokens.Metrics.pickerRailWidth)

                LuxHairlineDivider(axis: .vertical)

                ScrollView(.vertical) {
                    LazyVStack(spacing: LuxSuiteTokens.Spacing.xxs) {
                        ForEach(models) { model in
                            modelRow(model: model, provider: activeRailProvider, palette: palette)
                        }
                    }
                    .padding(LuxSuiteTokens.Spacing.sm)
                }
            }

            LuxHairlineDivider()

            // Bottom 4-level thinking depth slider
            thinkingDepthBar(palette: palette)
        }
        .frame(width: LuxSuiteTokens.Metrics.pickerWidth, height: LuxSuiteTokens.Metrics.pickerHeight)
        .luxOpaqueOverlay()
        .onAppear {
            focusedProviderID = state.selectedProviderID
        }
    }

    private func railSectionHeader(_ title: String, palette: LuxThemePalette) -> some View {
        Text(title)
            .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .medium))
            .foregroundStyle(palette.textMuted.color)
    }

    private func vendorRailButton(_ provider: LuxAiProvider, palette: LuxThemePalette) -> some View {
        let isFocused = activeRailProvider?.id == provider.id
        return Button {
            focusedProviderID = provider.id
        } label: {
            Image(systemName: provider.isLocal ? "terminal" : "globe")
                .font(.system(size: LuxSuiteTokens.Icon.capability))
                .foregroundStyle(isFocused ? palette.textPrimary.color : palette.textMuted.color)
                .frame(width: LuxSuiteTokens.Metrics.controlLG, height: LuxSuiteTokens.Metrics.controlLG)
                .background(
                    isFocused ? palette.navActive.color : palette.resizerIdle.color,
                    in: RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.control, style: .continuous)
                )
        }
        .buttonStyle(.plain)
        .help(provider.name)
    }

    private func modelRow(
        model: LuxAiModelDescriptor,
        provider: LuxAiProvider?,
        palette: LuxThemePalette
    ) -> some View {
        let isSelected = provider?.id == state.selectedProviderID && model.id == state.selectedModelID
        return Button {
            if let provider {
                state.selectedProviderID = provider.id
                state.selectedModelID = model.id
            }
            isPresented = false
        } label: {
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                Text(model.displayName)
                    .font(.system(size: LuxSuiteTokens.Typography.body, weight: isSelected ? .medium : .regular))
                    .foregroundStyle(palette.textPrimary.color)
                    .lineLimit(1)
                Spacer()
                Text(model.contextWindow)
                    .font(.system(size: LuxSuiteTokens.Typography.micro))
                    .foregroundStyle(palette.textMuted.color)
                    .luxTabularDigits()
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: LuxSuiteTokens.Typography.micro, weight: .semibold))
                        .foregroundStyle(palette.textPrimary.color)
                }
            }
            .padding(.horizontal, LuxSuiteTokens.Spacing.sm)
            .frame(height: LuxSuiteTokens.Metrics.controlLG)
            .background(
                isSelected ? palette.navActive.color : palette.resizerIdle.color,
                in: RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.compact, style: .continuous)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func thinkingDepthBar(palette: LuxThemePalette) -> some View {
        let supportsReasoning = state.selectedModel?.supportsReasoning ?? false
        return VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.xs) {
            HStack {
                Text("思考深度")
                    .font(.system(size: LuxSuiteTokens.Typography.caption, weight: .medium))
                    .foregroundStyle(supportsReasoning ? palette.textPrimary.color : palette.textDisabled.color)
                Spacer()
                Text(supportsReasoning ? state.thinkingDepth.title : "当前模型不支持")
                    .font(.system(size: LuxSuiteTokens.Typography.micro))
                    .foregroundStyle(palette.textMuted.color)
            }

            GeometryReader { geo in
                let count = CGFloat(LuxThinkingDepth.allCases.count - 1)
                let progress = CGFloat(state.thinkingDepth.rawValue) / max(1, count)
                let thumb = LuxSuiteTokens.Metrics.thinkingThumbSize
                let usable = max(0, geo.size.width - thumb)
                let thumbX = usable * progress

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(palette.bgTrack.color)
                        .frame(height: LuxSuiteTokens.Metrics.thinkingTrackHeight)
                    Capsule()
                        .fill(supportsReasoning ? palette.pillActive.color : palette.textDisabled.color)
                        .frame(
                            width: thumbX + thumb / 2.0,
                            height: LuxSuiteTokens.Metrics.thinkingTrackHeight
                        )
                    Circle()
                        .fill(supportsReasoning ? palette.pillActive.color : palette.textDisabled.color)
                        .frame(width: thumb, height: thumb)
                        .offset(x: thumbX)
                }
                .frame(height: thumb)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: .zero)
                        .onChanged { drag in
                            guard supportsReasoning else { return }
                            let ratio = max(0, min(1, (drag.location.x - thumb / 2.0) / max(1, usable)))
                            let idx = Int((ratio * count).rounded())
                            if let depth = LuxThinkingDepth(rawValue: idx) {
                                state.thinkingDepth = depth
                            }
                        }
                )
            }
            .frame(height: LuxSuiteTokens.Metrics.thinkingThumbSize)
        }
        .padding(LuxSuiteTokens.Spacing.md)
    }

    private func filteredModels(for provider: LuxAiProvider?) -> [LuxAiModelDescriptor] {
        let models = provider?.activeAccount?.models ?? []
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return models }
        return models.filter { $0.displayName.lowercased().contains(q) }
    }
}

/// Add Cloud Vendor modal with `自定义供应商` pinned first + 4 real compatible protocols.
public struct LuxAddCloudVendorSheet: View {
    @Environment(\.luxResolvedTheme) private var theme
    @Environment(\.dismiss) private var dismiss

    @State private var selectedPreset = "自定义供应商"
    @State private var customName = ""
    @State private var selectedProtocol: LuxCloudProtocol = .openAIChat
    @State private var baseURL = ""
    @State private var apiKey = ""
    @State private var manualModelID = ""

    private let presets = ["自定义供应商", "OpenAI", "Anthropic", "Gemini", "Qwen", "DeepSeek"]
    public let onSave: (String, LuxCloudProtocol, String, String, String) -> Void

    public init(onSave: @escaping (String, LuxCloudProtocol, String, String, String) -> Void) {
        self.onSave = onSave
    }

    public var body: some View {
        let palette = theme.palette
        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.md) {
            Text("添加云端模型")
                .font(.system(size: LuxSuiteTokens.Typography.sectionTitle, weight: .semibold))
                .foregroundStyle(palette.textPrimary.color)

            Picker("供应商", selection: $selectedPreset) {
                ForEach(presets, id: \.self) { Text($0).tag($0) }
            }

            if selectedPreset == "自定义供应商" {
                TextField("供应商名称", text: $customName)
                Picker("兼容协议", selection: $selectedProtocol) {
                    ForEach(LuxCloudProtocol.allCases) { Text($0.rawValue).tag($0) }
                }
                TextField("接口地址 (Base URL)", text: $baseURL)
            }

            SecureField("API Key", text: $apiKey)
            TextField("模型 ID（可手动填写）", text: $manualModelID)

            HStack {
                Spacer()
                LuxActionButton("取消", variant: .secondary, size: .md) { dismiss() }
                LuxActionButton("保存", variant: .primary, size: .md, isDisabled: apiKey.isEmpty) {
                    let finalName = selectedPreset == "自定义供应商" && !customName.isEmpty ? customName : selectedPreset
                    onSave(finalName, selectedProtocol, baseURL, apiKey, manualModelID)
                    dismiss()
                }
            }
        }
        .padding(LuxSuiteTokens.Spacing.xl)
        .frame(width: LuxSuiteTokens.Metrics.pickerWidth)
        .luxOpaqueOverlay(cornerRadius: LuxSuiteTokens.Radius.lg)
    }
}
