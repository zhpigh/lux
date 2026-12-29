// SPDX-License-Identifier: MIT OR Apache-2.0
// Official 8 Sovereign Suite Spirit Brands strictly backed by LuxIconCatalog + LuxMotion.

import CoreGraphics
import Foundation

public enum LuxSpiritKind: String, CaseIterable, Codable, Sendable, Identifiable {
    case ori
    case emo
    case flx
    case mgo
    case mgoMirror = "mgo-mirror"
    case sen
    case jvs
    case neo

    public var id: String { rawValue }

    public var brandCode: String { rawValue }

    public var markIconKey: String { "\(rawValue).markMono" }
    public var trayIconKey: String { "\(rawValue).trayMono" }

    public var vectorIcon: LuxVectorIcon {
        LuxIconCatalog.icon(named: markIconKey) ?? LuxIconCatalog.jvsMarkMono
    }

    public var trayVectorIcon: LuxVectorIcon {
        LuxIconCatalog.icon(named: trayIconKey) ?? LuxIconCatalog.jvsTrayMono
    }

    public var motionSpec: LuxSpiritMotion {
        switch self {
        case .ori: return LuxMotion.spiritOri
        case .emo: return LuxMotion.spiritEmo
        case .flx: return LuxMotion.spiritFlx
        case .mgo: return LuxMotion.spiritMgo
        case .mgoMirror: return LuxMotion.spiritMgoMirror
        case .sen: return LuxMotion.spiritSen
        case .jvs: return LuxMotion.spiritJvs
        case .neo: return LuxMotion.spiritNeo
        }
    }

    public var durationSeconds: Double {
        Double(motionSpec.durationMs) / 1000.0
    }
}

public typealias LuxBeastKind = LuxSpiritKind
