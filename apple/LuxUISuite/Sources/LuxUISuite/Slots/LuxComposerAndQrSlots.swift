// SPDX-License-Identifier: MIT OR Apache-2.0
// Slots 5 & 8:
// - LuxUnifiedComposer (emo/jvs composer with zero cliché send/newline hints)
// - LuxQrScannerSlot (native AVFoundation camera QR scanner + viewfinder frame).

import SwiftUI
#if canImport(AVFoundation)
import AVFoundation
#endif

// MARK: - Slot 5: LuxUnifiedComposer

public struct LuxUnifiedComposer: View {
    @Environment(\.luxResolvedTheme) private var theme

    @Binding public var text: String
    @Binding public var attachments: [LuxComposerAttachment]
    public let placeholder: String
    public let onAttach: (() -> Void)?
    public let onVoiceToggle: (() -> Void)?
    public let onSubmit: (LuxComposerSubmission) -> Void

    public init(
        text: Binding<String>,
        attachments: Binding<[LuxComposerAttachment]> = .constant([]),
        placeholder: String = "输入消息…",
        onAttach: (() -> Void)? = nil,
        onVoiceToggle: (() -> Void)? = nil,
        onSubmit: @escaping (LuxComposerSubmission) -> Void
    ) {
        self._text = text
        self._attachments = attachments
        self.placeholder = placeholder
        self.onAttach = onAttach
        self.onVoiceToggle = onVoiceToggle
        self.onSubmit = onSubmit
    }

    public var body: some View {
        let palette = theme.palette
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let canSend = !trimmed.isEmpty || !attachments.isEmpty

        VStack(alignment: .leading, spacing: LuxSuiteTokens.Spacing.sm) {
            if !attachments.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                        ForEach(attachments) { item in
                            HStack(spacing: LuxSuiteTokens.Spacing.xs) {
                                Text(item.name)
                                    .font(.system(size: LuxSuiteTokens.Typography.micro))
                                    .foregroundStyle(palette.textSecondary.color)
                                Button {
                                    attachments.removeAll(where: { $0.id == item.id })
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.system(size: LuxSuiteTokens.Typography.micro))
                                        .foregroundStyle(palette.textMuted.color)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, LuxSuiteTokens.Spacing.sm)
                            .frame(height: LuxSuiteTokens.Metrics.controlXS)
                            .background(
                                palette.bgCardSecondary.color,
                                in: RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.compact, style: .continuous)
                            )
                        }
                    }
                }
            }

            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                if let onAttach {
                    Button(action: onAttach) {
                        Image(systemName: "paperclip")
                            .font(.system(size: LuxSuiteTokens.Icon.capability))
                            .foregroundStyle(palette.textSecondary.color)
                            .frame(width: LuxSuiteTokens.Metrics.controlSM, height: LuxSuiteTokens.Metrics.controlSM)
                    }
                    .buttonStyle(.plain)
                }

                TextField(placeholder, text: $text, axis: .vertical)
                    .textFieldStyle(.plain)
                    .font(.system(size: LuxSuiteTokens.Typography.body))
                    .foregroundStyle(palette.textPrimary.color)
                    .lineLimit(1...5)

                if let onVoiceToggle {
                    Button(action: onVoiceToggle) {
                        Image(systemName: "mic")
                            .font(.system(size: LuxSuiteTokens.Icon.capability))
                            .foregroundStyle(palette.textSecondary.color)
                            .frame(width: LuxSuiteTokens.Metrics.controlSM, height: LuxSuiteTokens.Metrics.controlSM)
                    }
                    .buttonStyle(.plain)
                }

                LuxActionButton("发送", variant: .primary, size: .sm, isDisabled: !canSend) {
                    let submission = LuxComposerSubmission(text: trimmed, attachments: attachments)
                    text = ""
                    attachments = []
                    onSubmit(submission)
                }
            }
        }
        .padding(LuxSuiteTokens.Spacing.md)
        .luxCardSurface(cornerRadius: LuxSuiteTokens.Radius.md)
    }
}

// MARK: - Slot 8: LuxQrScannerSlot

public struct LuxQrScannerSlot: View {
    @Environment(\.luxResolvedTheme) private var theme

    public let promptText: String
    public let onScan: (LuxQrScanResult) -> Void

    @State private var manualFallbackCode = ""

    public init(
        promptText: String = "将二维码放入框内自动识别",
        onScan: @escaping (LuxQrScanResult) -> Void
    ) {
        self.promptText = promptText
        self.onScan = onScan
    }

    public var body: some View {
        let palette = theme.palette
        let frameShape = RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.md, style: .continuous)

        VStack(spacing: LuxSuiteTokens.Spacing.md) {
            ZStack {
                Rectangle()
                    .fill(palette.islandOledBlack.color)

                #if os(iOS) && canImport(AVFoundation)
                LuxIosQrCameraPreview(onScan: onScan)
                #endif

                RoundedRectangle(cornerRadius: LuxSuiteTokens.Radius.lg, style: .continuous)
                    .strokeBorder(
                        palette.islandTextPrimary.color,
                        lineWidth: LuxSuiteTokens.Border.hairlineStandard
                    )
                    .frame(
                        width: LuxSuiteTokens.Metrics.settingsSidebarDefault,
                        height: LuxSuiteTokens.Metrics.settingsSidebarDefault
                    )
            }
            .frame(height: LuxSuiteTokens.Metrics.settingsSidebarMax)
            .clipShape(frameShape)
            .overlay(frameShape.strokeBorder(palette.border.color, lineWidth: LuxSuiteTokens.Border.hairlineRetina))

            Text(promptText)
                .font(.system(size: LuxSuiteTokens.Typography.caption))
                .foregroundStyle(palette.textSecondary.color)

            #if os(macOS)
            HStack(spacing: LuxSuiteTokens.Spacing.sm) {
                TextField("粘贴配对码或链接", text: $manualFallbackCode)
                    .textFieldStyle(.plain)
                    .font(.system(size: LuxSuiteTokens.Typography.caption))
                    .foregroundStyle(palette.textPrimary.color)
                    .padding(.horizontal, LuxSuiteTokens.Spacing.md)
                    .frame(height: LuxSuiteTokens.Metrics.controlMD)
                    .luxCardSurface(cornerRadius: LuxSuiteTokens.Radius.control, fillSecondary: true)

                LuxActionButton("确认", variant: .primary, size: .md, isDisabled: manualFallbackCode.isEmpty) {
                    onScan(LuxQrScanResult(payload: manualFallbackCode))
                    manualFallbackCode = ""
                }
            }
            #endif
        }
    }
}

#if os(iOS) && canImport(AVFoundation)
import UIKit

private struct LuxIosQrCameraPreview: UIViewRepresentable {
    let onScan: (LuxQrScanResult) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onScan: onScan) }

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        let session = AVCaptureSession()
        if let device = AVCaptureDevice.default(for: .video),
           let input = try? AVCaptureDeviceInput(device: device),
           session.canAddInput(input) {
            session.addInput(input)
            let output = AVCaptureMetadataOutput()
            if session.canAddOutput(output) {
                session.addOutput(output)
                output.setMetadataObjectsDelegate(context.coordinator, queue: .main)
                output.metadataObjectTypes = [.qr]
            }
            let preview = AVCaptureVideoPreviewLayer(session: session)
            preview.videoGravity = .resizeAspectFill
            preview.frame = view.bounds
            view.layer.addSublayer(preview)
            context.coordinator.session = session
            context.coordinator.previewLayer = preview
            DispatchQueue.global(qos: .userInitiated).async {
                session.startRunning()
            }
        }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.previewLayer?.frame = uiView.bounds
    }

    final class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
        let onScan: (LuxQrScanResult) -> Void
        var session: AVCaptureSession?
        var previewLayer: AVCaptureVideoPreviewLayer?

        init(onScan: @escaping (LuxQrScanResult) -> Void) {
            self.onScan = onScan
        }

        func metadataOutput(
            _ output: AVCaptureMetadataOutput,
            didOutput metadataObjects: [AVMetadataObject],
            from connection: AVCaptureConnection
        ) {
            guard let obj = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
                  let text = obj.stringValue, !text.isEmpty else { return }
            onScan(LuxQrScanResult(payload: text))
        }
    }
}
#endif
