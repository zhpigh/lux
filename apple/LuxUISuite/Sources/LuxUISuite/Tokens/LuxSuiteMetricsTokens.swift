// SPDX-License-Identifier: MIT OR Apache-2.0
// Layer 0 Metrics, Radii, Spacing, Typography, Icon, 120Hz Motion, Orb,
// Dynamic Island, Quota & Baize Geometry tokens (100% SSOT aligned).

import SwiftUI

public extension LuxSuiteTokens {

    // MARK: - Hairlines & Borders

    enum Border {
        public static let hairlineRetina: CGFloat = 0.5
        public static let hairlineStandard: CGFloat = 1.0
        public static let progressHeight: CGFloat = 2.0
        public static let topologySolid: CGFloat = 0.85
        public static let topologyDashed: CGFloat = 0.65
        public static let topologyInactive: CGFloat = 0.5
        public static let sparklineStroke: CGFloat = 1.5
    }

    // MARK: - Radii (Concentric Scale)

    enum Radius {
        public static let xs: CGFloat = 5.0
        public static let compact: CGFloat = 6.0
        public static let control: CGFloat = 7.0
        public static let sm: CGFloat = 8.0
        public static let cardInner: CGFloat = 9.5
        public static let md: CGFloat = 12.0
        public static let lg: CGFloat = 16.0
        public static let sheet: CGFloat = 20.0
        public static let pill: CGFloat = 9999.0
    }

    // MARK: - Spacing (4pt / 8pt Rhythm)

    enum Spacing {
        public static let xxs: CGFloat = 2.0
        public static let xs: CGFloat = 4.0
        public static let sm: CGFloat = 8.0
        public static let md: CGFloat = 12.0
        public static let lg: CGFloat = 16.0
        public static let xl: CGFloat = 20.0
        public static let xxl: CGFloat = 24.0
        public static let section: CGFloat = 32.0
    }

    // MARK: - Unified Component Heights & Sidebar Metrics (SSOT)

    enum Metrics {
        public static let phoneSettingsRowMinHeight: CGFloat = 52.0
        public static let phoneSettingsIconSize: CGFloat = 18.0
        public static let phoneSettingsTitleSize: CGFloat = 15.0
        public static let phoneSettingsChevronSize: CGFloat = 13.0
        public static let phoneSettingsSeparatorInset: CGFloat = 48.0

        public static let controlXS: CGFloat = 24.0
        public static let controlSM: CGFloat = 28.0
        public static let controlMD: CGFloat = 32.0
        public static let controlLG: CGFloat = 36.0
        public static let rowMinHeight: CGFloat = 44.0
        public static let logRowHeight: CGFloat = 54.0

        public static let switchWidthMD: CGFloat = 36.0
        public static let switchHeightMD: CGFloat = 20.0
        public static let switchKnobMD: CGFloat = 16.0
        public static let switchWidthSM: CGFloat = 28.0
        public static let switchHeightSM: CGFloat = 16.0
        public static let switchKnobSM: CGFloat = 12.0

        public static let mainSidebarDefault: CGFloat = 156.0
        public static let mainSidebarMin: CGFloat = 118.0
        public static let mainSidebarMax: CGFloat = 240.0
        public static let mainSidebarSnapCollapse: CGFloat = 96.0
        public static let mainSidebarCollapsed: CGFloat = 72.0

        public static let settingsSidebarDefault: CGFloat = 184.0
        public static let settingsSidebarMin: CGFloat = 156.0
        public static let settingsSidebarMax: CGFloat = 260.0
        public static let resizerHitWidth: CGFloat = 6.0

        public static let contentMaxWidth: CGFloat = 820.0
        public static let permissionActionWidth: CGFloat = 78.0
        public static let statusDotSize: CGFloat = 6.5
        public static let quotaLabelWidth: CGFloat = 46.0
        public static let quotaMetaWidth: CGFloat = 146.0
        public static let quotaRingSize: CGFloat = 18.0
        public static let quotaRingStroke: CGFloat = 2.0
        public static let thinkingTrackHeight: CGFloat = 8.0
        public static let thinkingThumbSize: CGFloat = 18.0
        public static let pickerWidth: CGFloat = 420.0
        public static let pickerRailWidth: CGFloat = 54.0
        public static let pickerHeight: CGFloat = 340.0
        public static let badgeMinWidth: CGFloat = 44.0
    }

    // MARK: - Typography Scale (<= 6 effective sizes, tabular-nums enforced)

    enum Typography {
        public static let pageTitle: CGFloat = 20.0
        public static let sectionTitle: CGFloat = 16.0
        public static let body: CGFloat = 13.5
        public static let control: CGFloat = 12.5
        public static let caption: CGFloat = 12.0
        public static let micro: CGFloat = 11.0
    }

    // MARK: - Icon Metrics

    enum Icon {
        public static let navMain: CGFloat = 18.0
        public static let navSettings: CGFloat = 16.0
        public static let backChevron: CGFloat = 15.0
        public static let feedback: CGFloat = 19.0
        public static let brandVendor: CGFloat = 24.0
        public static let capability: CGFloat = 14.0
        public static let logActor: CGFloat = 14.0
        public static let strokeMain: CGFloat = 1.65
        public static let strokeSettings: CGFloat = 1.45
        public static let strokeFeedback: CGFloat = 1.3
    }

    // MARK: - 120Hz Motion & Spring Tokens

    enum Motion {
        public static let instant: Double = 0.09
        public static let fast: Double = 0.15
        public static let normal: Double = 0.20
        public static let slow: Double = 0.26
        public static let page: Double = 0.32
        public static let springResponse: Double = 0.28
        public static let springDamping: Double = 0.88
        public static let baizeClickDuration: Double = 0.38
        public static let baizeManeDelay: Double = 0.03
        public static let baizeThrottle: Double = 1.20
        public static let appliedToastSeconds: Double = 1.50
        public static let antiLockoutSeconds: Int = 10

        public static var spring: Animation {
            .spring(response: springResponse, dampingFraction: springDamping)
        }

        public static var easeOutFast: Animation {
            .timingCurve(0.2, 0.8, 0.2, 1.0, duration: fast)
        }

        public static var easeOutNormal: Animation {
            .timingCurve(0.2, 0.8, 0.2, 1.0, duration: normal)
        }

        public static var baizeCurve: Animation {
            .timingCurve(0.22, 1.0, 0.36, 1.0, duration: baizeClickDuration)
        }
    }

    // MARK: - Desktop Floating Orb Metrics (jvs-motion-orb-dynamic-island.md)

    enum Orb {
        public static let diameter: CGFloat = 48.0
        public static let markSize: CGFloat = 24.0
        public static let panelPadding: CGFloat = 16.0
        public static let hoverScale: CGFloat = 1.05
        public static let wakePressScale: CGFloat = 0.93
        public static let wakeOvershootScale: CGFloat = 1.04
        public static let wakeBounceDuration: Double = 0.28
        public static let wakeRippleDuration: Double = 0.42
        public static let wakeRippleMaxScale: CGFloat = 1.48
        public static let listeningRingWidth: CGFloat = 1.5
        public static let listeningGlowRadius: CGFloat = 12.0
        public static let listeningBarWidth: CGFloat = 2.5
        public static let listeningBarMinHeight: CGFloat = 5.0
        public static let listeningBarMaxHeight: CGFloat = 14.0
        public static let listeningFloatAmplitude: CGFloat = 1.5
        public static let listeningFloatPeriod: Double = 1.2
        public static let workingArcDegrees: Double = 220.0
        public static let workingArcWidth: CGFloat = 1.5
        public static let workingRotationPeriod: Double = 1.6
        public static let workingBreathMinOpacity: Double = 0.86
        public static let workingBreathPeriod: Double = 1.8
        public static let replyingFlashDuration: Double = 0.48
        public static let replyingNodDegrees: Double = 3.5
        public static let replyingNodDuration: Double = 0.32
        public static let approvalDotSize: CGFloat = 8.0
        public static let approvalDotOutline: CGFloat = 1.5
        public static let approvalBreathMinOpacity: Double = 0.55
        public static let approvalBreathPeriod: Double = 2.4
        public static let unreadDotSize: CGFloat = 5.0
    }

    // MARK: - High-End iPhone Dynamic Island Metrics

    enum DynamicIsland {
        public static let compactRadius: CGFloat = 18.0
        public static let expandedRadius: CGFloat = 44.0
        public static let expandedWidth: CGFloat = 364.0
        public static let expandedControllingHeight: CGFloat = 156.0
        public static let expandedApprovalHeight: CGFloat = 164.0
        public static let capsuleButtonHeight: CGFloat = 38.0
        public static let capsuleButtonRadius: CGFloat = 19.0
        public static let compactMarkSize: CGFloat = 16.0
        public static let compactDotSize: CGFloat = 5.0
        public static let minimalMarkSize: CGFloat = 15.0
        public static let minimalRingWidth: CGFloat = 1.5
        public static let expandedBadgeSize: CGFloat = 28.0
        public static let expandedMarkSize: CGFloat = 16.0
        public static let progressHeight: CGFloat = 2.0
        public static let eqBarWidth: CGFloat = 2.0
        public static let eqBarHeights: [CGFloat] = [6.0, 11.0, 8.0]
    }

    // MARK: - Quota 3-Tier Thresholds

    enum Quota {
        public static let warningThresholdPercent: Int = 30
        public static let dangerThresholdPercent: Int = 10
    }

    // MARK: - Baize B5 Official SVG Geometry (512x512 viewBox)

    enum BaizeGeometry {
        public static let viewBoxSize: CGFloat = 512.0
        public static let bodyPivot = CGPoint(x: 242.0, y: 278.0)
        public static let manePivot = CGPoint(x: 204.0, y: 262.0)
        public static let maneOpacity: Double = 0.54
        public static let bodyPeakAngle: Double = -4.0
        public static let bodyPeakOffsetY: CGFloat = -4.0
        public static let bodyReboundAngle: Double = 1.0
        public static let bodyReboundOffsetY: CGFloat = 0.5
        public static let manePeakAngle: Double = 6.5
        public static let manePeakScale: CGFloat = 1.025
        public static let maneReboundAngle: Double = -1.2
    }
}
