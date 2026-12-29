// SPDX-License-Identifier: MIT OR Apache-2.0
// Component 10: LuxBottomSheet (36x4pt drag handle, swipe-to-dismiss,
// UIKeyboardWillChangeFrameNotification 0px keyboard docking, first scrim tap blurs keyboard only)
// and LuxAdaptiveSheet (320-420pt desktop right drawer / iOS Phone LuxBottomSheet).

import LuxTokens
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

public final class LuxKeyboardObserver: ObservableObject {
    @Published public var keyboardHeight: CGFloat = 0

    public init() {
        #if os(iOS)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleFrameChange(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
        #endif
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    public func dismissKeyboard() {
        #if os(iOS)
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
        #endif
    }

    #if os(iOS)
    @objc private func handleFrameChange(_ notification: Notification) {
        guard let endFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }
        let screenHeight = UIScreen.main.bounds.height
        let overlap = max(0, screenHeight - endFrame.origin.y)
        DispatchQueue.main.async {
            self.keyboardHeight = overlap
        }
    }

    @objc private func handleHide(_ notification: Notification) {
        DispatchQueue.main.async {
            self.keyboardHeight = 0
        }
    }
    #endif
}

public enum LuxBottomSheetScrimBehavior: Equatable, Sendable {
    case blurKeyboardOnly
    case dismissSheet

    public static func onScrimTap(keyboardHeight: CGFloat) -> LuxBottomSheetScrimBehavior {
        keyboardHeight > 0 ? .blurKeyboardOnly : .dismissSheet
    }
}

public struct LuxBottomSheet<Content: View>: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.displayScale) private var displayScale
    @StateObject private var keyboard = LuxKeyboardObserver()

    @Binding private var isPresented: Bool
    private let title: String?
    private let content: Content

    @State private var dragOffsetY: CGFloat = 0

    public init(
        isPresented: Binding<Bool>,
        title: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self._isPresented = isPresented
        self.title = title
        self.content = content()
    }

    public var body: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)
        let topRadius = CGFloat(LuxFormFactors.Phone.sheetTopRadius)
        let handleW = CGFloat(LuxFormFactors.Phone.sheetHandleWidth)
        let handleH = CGFloat(LuxFormFactors.Phone.sheetHandleHeight)

        if isPresented {
            ZStack(alignment: .bottom) {
                p.scrim.swiftUIColor
                    .ignoresSafeArea()
                    .onTapGesture {
                        switch LuxBottomSheetScrimBehavior.onScrimTap(keyboardHeight: keyboard.keyboardHeight) {
                        case .blurKeyboardOnly:
                            keyboard.dismissKeyboard()
                        case .dismissSheet:
                            withAnimation(theme.fastAnimation) {
                                isPresented = false
                            }
                        }
                    }

                VStack(spacing: 0) {
                    Capsule(style: .continuous)
                        .fill(p.borderStrong.swiftUIColor)
                        .frame(width: handleW, height: handleH)
                        .padding(.top, CGFloat(LuxMetrics.space2))
                        .padding(.bottom, CGFloat(LuxMetrics.space3))

                    if let title {
                        Text(title)
                            .font(LuxTypography.sectionTitle.font())
                            .foregroundStyle(p.textPrimary.swiftUIColor)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, CGFloat(LuxMetrics.space4))
                            .padding(.bottom, CGFloat(LuxMetrics.space3))
                        LuxHairlineDivider()
                    }

                    content
                        .padding(.bottom, max(CGFloat(LuxMetrics.space4), keyboard.keyboardHeight))
                }
                .frame(maxWidth: .infinity)
                .background(
                    UnevenRoundedRectangle(
                        topLeadingRadius: topRadius,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: topRadius,
                        style: .continuous
                    )
                    .fill(p.bgElevated.swiftUIColor)
                    .opacity(LuxMaterials.minOpaqueOpacity)
                )
                .overlay(alignment: .top) {
                    UnevenRoundedRectangle(
                        topLeadingRadius: topRadius,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: topRadius,
                        style: .continuous
                    )
                    .strokeBorder(p.borderStrong.swiftUIColor, lineWidth: hairline)
                }
                .offset(y: max(0, dragOffsetY))
                .gesture(
                    DragGesture(minimumDistance: 8)
                        .onChanged { value in
                            dragOffsetY = max(0, value.translation.height)
                        }
                        .onEnded { value in
                            if value.translation.height > 88 || value.predictedEndTranslation.height > 160 {
                                withAnimation(theme.fastAnimation) {
                                    isPresented = false
                                }
                            }
                            withAnimation(theme.snappySpring) {
                                dragOffsetY = 0
                            }
                        }
                )
                .transition(.move(edge: .bottom))
            }
            .zIndex(Double(LuxZIndex.drawer))
            .animation(theme.snappySpring, value: isPresented)
            .animation(theme.fastAnimation, value: keyboard.keyboardHeight)
        }
    }
}

public struct LuxAdaptiveSheet<Content: View>: View {
    @Environment(\.luxTheme) private var theme
    @Environment(\.luxLocale) private var locale
    @Environment(\.luxDevice) private var device
    @Environment(\.displayScale) private var displayScale

    @Binding private var isPresented: Bool
    private let title: String
    private let drawerWidth: CGFloat
    private let content: Content

    public init(
        isPresented: Binding<Bool>,
        title: String,
        drawerWidth: CGFloat = 360,
        @ViewBuilder content: () -> Content
    ) {
        self._isPresented = isPresented
        self.title = title
        self.drawerWidth = min(
            CGFloat(LuxMetrics.drawerMaxWidth),
            max(CGFloat(LuxMetrics.drawerMinWidth), drawerWidth)
        )
        self.content = content()
    }

    public var body: some View {
        if device.formFactor == .phone {
            LuxBottomSheet(isPresented: $isPresented, title: title) {
                content
            }
        } else {
            desktopDrawer
        }
    }

    @ViewBuilder
    private var desktopDrawer: some View {
        let p = theme.palette
        let hairline = LuxHairline.strokeWidth(displayScale: displayScale, contrast: theme.contrastMode)

        if isPresented {
            ZStack(alignment: .trailing) {
                p.scrim.swiftUIColor
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(theme.fastAnimation) { isPresented = false }
                    }

                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text(title)
                            .font(LuxTypography.sectionTitle.font())
                            .foregroundStyle(p.textPrimary.swiftUIColor)
                        Spacer()
                        LuxIconButton(
                            iconKey: "close",
                            role: .toolbar,
                            accessibilityLabel: locale.string("close")
                        ) {
                            withAnimation(theme.fastAnimation) { isPresented = false }
                        }
                    }
                    .padding(CGFloat(LuxMetrics.space4))

                    LuxHairlineDivider()

                    ScrollView(.vertical) {
                        content
                            .padding(CGFloat(LuxMetrics.space4))
                    }
                }
                .frame(width: drawerWidth)
                .frame(maxHeight: .infinity)
                .background(p.bgElevated.swiftUIColor.opacity(LuxMaterials.minOpaqueOpacity))
                .overlay(alignment: .leading) {
                    Rectangle().fill(p.borderStrong.swiftUIColor).frame(width: hairline)
                }
                .transition(.move(edge: .trailing))
            }
            .zIndex(Double(LuxZIndex.drawer))
            .animation(theme.normalAnimation, value: isPresented)
        }
    }
}
