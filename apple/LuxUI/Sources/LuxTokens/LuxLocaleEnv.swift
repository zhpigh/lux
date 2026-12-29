// SPDX-License-Identifier: MIT OR Apache-2.0
// Axis 2: LuxLocaleEnv — 30-locale live switcher, automatic RTL mirroring,
// tier-aware string lookup (default/compact/wrist), and BiDi LTR isolation.

import Foundation
import SwiftUI

public struct LuxLocaleEnv: Equatable, Sendable {
    public let localeCode: String
    public let systemLocaleCode: String

    public init(localeCode: String = "system", systemLocaleCode: String = "en") {
        self.localeCode = LuxLocaleCatalog.normalize(localeCode)
        self.systemLocaleCode = LuxLocaleCatalog.normalize(systemLocaleCode)
    }

    public var effectiveCode: String {
        let code = localeCode == "system" ? systemLocaleCode : localeCode
        return LuxLocaleCatalog.normalize(code)
    }

    public var bcp47Tag: String {
        effectiveCode
    }

    public var info: LuxLocaleInfo {
        LuxLocaleCatalog.all.first(where: { $0.code == localeCode })
            ?? LuxLocaleCatalog.all.first(where: { $0.code == effectiveCode })
            ?? LuxLocaleCatalog.all[0]
    }

    public var isRTL: Bool {
        LuxLocaleCatalog.isRtl(effectiveCode)
    }

    public var direction: LuxLocaleDirection {
        isRTL ? .rtl : .ltr
    }

    public var layoutDirection: LayoutDirection {
        isRTL ? .rightToLeft : .leftToRight
    }

    public func string(_ key: String, tier: LuxStringTier = .default) -> String {
        LuxStrings.get(effectiveCode, key, tier: tier)
    }

    public func bidiIsolateLtr(_ text: String) -> String {
        LuxStrings.bidiIsolateLtr(text)
    }

    public func formattedCount(_ current: Int, of total: Int) -> String {
        bidiIsolateLtr("\(current)/\(total)")
    }

    public static func detectSystemLocaleCode() -> String {
        let preferred = Locale.preferredLanguages.first ?? "en"
        let normalized = LuxLocaleCatalog.normalize(preferred)
        if LuxLocaleCatalog.all.contains(where: { $0.code == normalized }) {
            return normalized
        }
        if preferred.hasPrefix("zh-Hant") || preferred.hasPrefix("zh-TW") || preferred.hasPrefix("zh-HK") {
            return "zh-Hant"
        }
        if preferred.hasPrefix("zh") {
            return "zh-Hans"
        }
        if preferred.hasPrefix("pt") {
            return "pt-BR"
        }
        let prefix = String(preferred.prefix(2))
        if LuxLocaleCatalog.all.contains(where: { $0.code == prefix }) {
            return prefix
        }
        return "en"
    }
}

@MainActor
public final class LuxLocaleController: ObservableObject {
    @Published public var localeCode: String {
        didSet {
            let norm = LuxLocaleCatalog.normalize(localeCode)
            if localeCode != norm {
                localeCode = norm
            }
        }
    }
    @Published public var systemLocaleCode: String

    public init(
        localeCode: String = "system",
        systemLocaleCode: String = LuxLocaleEnv.detectSystemLocaleCode()
    ) {
        self.localeCode = LuxLocaleCatalog.normalize(localeCode)
        self.systemLocaleCode = LuxLocaleCatalog.normalize(systemLocaleCode)
    }

    public var env: LuxLocaleEnv {
        LuxLocaleEnv(localeCode: localeCode, systemLocaleCode: systemLocaleCode)
    }
}

private struct LuxLocaleEnvKey: EnvironmentKey {
    static let defaultValue = LuxLocaleEnv(localeCode: "en", systemLocaleCode: "en")
}

public extension EnvironmentValues {
    var luxLocale: LuxLocaleEnv {
        get { self[LuxLocaleEnvKey.self] }
        set { self[LuxLocaleEnvKey.self] = newValue }
    }
}

public extension View {
    func luxLocaleEnvironment(_ env: LuxLocaleEnv) -> some View {
        self
            .environment(\.luxLocale, env)
            .environment(\.layoutDirection, env.layoutDirection)
    }
}
