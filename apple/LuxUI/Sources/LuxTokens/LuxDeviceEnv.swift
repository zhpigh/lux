// SPDX-License-Identifier: MIT OR Apache-2.0
// Axis 3 & 4: LuxDeviceEnv (6 Form Factors x 6 Modalities) & LuxHostBridge.

import CoreGraphics
import Foundation
import SwiftUI

public struct LuxEdgeInsets: Equatable, Sendable {
    public let top: CGFloat
    public let leading: CGFloat
    public let bottom: CGFloat
    public let trailing: CGFloat

    public static let zero = LuxEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)

    public init(top: CGFloat = 0, leading: CGFloat = 0, bottom: CGFloat = 0, trailing: CGFloat = 0) {
        self.top = top
        self.leading = leading
        self.bottom = bottom
        self.trailing = trailing
    }
}

public struct LuxDeviceEnv: Equatable, Sendable {
    public let formFactor: LuxFormFactor
    public let inputModality: LuxInputModality
    public let densityTier: LuxDensityTier
    public let viewportPt: CGSize
    public let isLandscape: Bool
    public let safeAreaInsets: LuxEdgeInsets
    public let overscanInsets: LuxEdgeInsets
    public let keyboardHeight: CGFloat
    public let displayScale: CGFloat

    public init(
        formFactor: LuxFormFactor = Self.defaultFormFactor(),
        inputModality: LuxInputModality? = nil,
        densityTier: LuxDensityTier? = nil,
        viewportPt: CGSize = CGSize(width: LuxMetrics.windowDefaultWidth, height: LuxMetrics.windowDefaultHeight),
        isLandscape: Bool? = nil,
        safeAreaInsets: LuxEdgeInsets = .zero,
        overscanInsets: LuxEdgeInsets = .zero,
        keyboardHeight: CGFloat = 0,
        displayScale: CGFloat = 2.0
    ) {
        let spec = LuxFormFactors.spec(for: formFactor)
        self.formFactor = formFactor
        self.inputModality = inputModality ?? spec.inputModality
        self.densityTier = densityTier ?? spec.densityTier
        self.viewportPt = viewportPt
        self.isLandscape = isLandscape ?? (viewportPt.width >= viewportPt.height)
        self.safeAreaInsets = safeAreaInsets
        self.overscanInsets = overscanInsets
        self.keyboardHeight = max(0, keyboardHeight)
        self.displayScale = max(1.0, displayScale)
    }

    public var spec: LuxFormFactorSpec {
        LuxFormFactors.spec(for: formFactor)
    }

    public var isTabletMasterDetailSplit: Bool {
        formFactor == .tablet && viewportPt.width >= CGFloat(LuxFormFactors.Tablet.masterDetailBreakpoint)
    }

    public var stringTier: LuxStringTier {
        switch formFactor {
        case .watch: return .wrist
        case .phone: return .compact
        default: return .default
        }
    }

    public static func defaultFormFactor() -> LuxFormFactor {
        #if os(macOS)
        return .desktop
        #elseif os(watchOS)
        return .watch
        #elseif os(tvOS)
        return .tv
        #elseif os(iOS)
        return .phone
        #else
        return .desktop
        #endif
    }

    public static func desktop(width: CGFloat = 960, height: CGFloat = 640, scale: CGFloat = 2.0) -> LuxDeviceEnv {
        LuxDeviceEnv(formFactor: .desktop, viewportPt: CGSize(width: width, height: height), displayScale: scale)
    }

    public static func tablet(width: CGFloat = 1024, height: CGFloat = 768, scale: CGFloat = 2.0) -> LuxDeviceEnv {
        LuxDeviceEnv(formFactor: .tablet, viewportPt: CGSize(width: width, height: height), displayScale: scale)
    }

    public static func phone(width: CGFloat = 393, height: CGFloat = 852, scale: CGFloat = 3.0) -> LuxDeviceEnv {
        LuxDeviceEnv(formFactor: .phone, viewportPt: CGSize(width: width, height: height), displayScale: scale)
    }
}

public enum LuxHapticFeedbackKind: String, Sendable {
    case selection
    case impactLight
    case success
    case warning
    case error
}

public struct LuxHostBridge: Sendable {
    public let supportsFullBleedMacChrome: Bool
    public let supportsNativePopover: Bool
    public let supportsLiveCompanion: Bool
    public let triggerHaptic: @Sendable (LuxHapticFeedbackKind) -> Void
    public let openExternalURL: @Sendable (String) -> Void
    public let copyToClipboard: @Sendable (String) -> Void

    public init(
        supportsFullBleedMacChrome: Bool = Self.defaultSupportsMacChrome,
        supportsNativePopover: Bool = true,
        supportsLiveCompanion: Bool = true,
        triggerHaptic: @escaping @Sendable (LuxHapticFeedbackKind) -> Void = { _ in },
        openExternalURL: @escaping @Sendable (String) -> Void = { _ in },
        copyToClipboard: @escaping @Sendable (String) -> Void = { _ in }
    ) {
        self.supportsFullBleedMacChrome = supportsFullBleedMacChrome
        self.supportsNativePopover = supportsNativePopover
        self.supportsLiveCompanion = supportsLiveCompanion
        self.triggerHaptic = triggerHaptic
        self.openExternalURL = openExternalURL
        self.copyToClipboard = copyToClipboard
    }

    public static var defaultSupportsMacChrome: Bool {
        #if os(macOS)
        return true
        #else
        return false
        #endif
    }

    public static let `default` = LuxHostBridge()
}

private struct LuxDeviceEnvKey: EnvironmentKey {
    static let defaultValue = LuxDeviceEnv()
}

private struct LuxHostBridgeKey: EnvironmentKey {
    static let defaultValue = LuxHostBridge.default
}

public extension EnvironmentValues {
    var luxDevice: LuxDeviceEnv {
        get { self[LuxDeviceEnvKey.self] }
        set { self[LuxDeviceEnvKey.self] = newValue }
    }

    var luxHostBridge: LuxHostBridge {
        get { self[LuxHostBridgeKey.self] }
        set { self[LuxHostBridgeKey.self] = newValue }
    }
}

public extension View {
    func luxDeviceEnvironment(_ env: LuxDeviceEnv) -> some View {
        environment(\.luxDevice, env)
    }

    func luxHostBridge(_ bridge: LuxHostBridge) -> some View {
        environment(\.luxHostBridge, bridge)
    }
}
