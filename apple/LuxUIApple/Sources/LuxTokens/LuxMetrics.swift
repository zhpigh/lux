// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import CoreGraphics

/// Single Source of Truth for all component dimensions, radii, spacing, and motion durations.
/// Matches `unified-component-metrics-ssot.md` and `jvs-motion-orb-dynamic-island.md`.
public enum LuxMetrics {
    // MARK: - Mobile Tab Bar
    public static let mobileTabBarHeight: CGFloat = 50
    public static let mobileTabIconOpticalSize: CGFloat = 21
    public static let mobileTabIconFrameSize: CGFloat = 22
    public static let mobileTabSymbolFontSize: CGFloat = 20
    public static let mobileTabLabelFontSize: CGFloat = 10.5
    public static let mobileTabItemSpacing: CGFloat = 3
    /// Coordinate space of the SVG `d` strings used by the mobile tab bar icons.
    public static let mobileTabSVGViewBoxSize: CGFloat = 24

    // MARK: - Sidebar Geometry
    public static let sidebarExpandedWidth: CGFloat = 156
    public static let sidebarMinWidth: CGFloat = 118
    public static let sidebarMaxWidth: CGFloat = 240
    public static let sidebarCollapseSnapThreshold: CGFloat = 96
    public static let sidebarCollapsedWidth: CGFloat = 72

    // MARK: - Settings Sidebar Geometry
    public static let settingsSidebarDefaultWidth: CGFloat = 184
    public static let settingsSidebarEmoDefaultWidth: CGFloat = 204
    public static let settingsSidebarMinWidth: CGFloat = 156
    public static let settingsSidebarMaxWidth: CGFloat = 260

    // MARK: - Split Resizer
    public static let resizerHitWidth: CGFloat = 6
    public static let resizerBandWidth: CGFloat = 2

    // MARK: - Segmented Control (.seg / .sb-theme-seg)
    public static let segmentedHeight: CGFloat = 28
    public static let segmentedPadding: CGFloat = 2
    public static let segmentedGap: CGFloat = 2
    public static let segmentedCornerRadius: CGFloat = 7
    public static let segmentedThumbCornerRadius: CGFloat = 5
    public static let segmentedOuterBorderRetina: CGFloat = 0.5
    public static let segmentedThumbBorderWidth: CGFloat = 0

    // MARK: - Buttons & Toolbar Controls
    public static let toolbarControlHeight: CGFloat = 28
    public static let buttonXSHeight: CGFloat = 24
    public static let buttonSMHeight: CGFloat = 28
    public static let buttonMDHeight: CGFloat = 32
    public static let buttonXSCornerRadius: CGFloat = 6
    public static let buttonSMCornerRadius: CGFloat = 7
    public static let buttonMDCornerRadius: CGFloat = 7
    public static let buttonXSHorizontalPadding: CGFloat = 8
    public static let buttonSMHorizontalPadding: CGFloat = 10
    public static let buttonMDHorizontalPadding: CGFloat = 12

    // MARK: - Navigation & Icons
    public static let navItemHeight: CGFloat = 36
    public static let navItemCornerRadius: CGFloat = 7
    public static let navItemHorizontalPadding: CGFloat = 10
    public static let sidebarIconSize: CGFloat = 18
    public static let collapsedThemeIconSize: CGFloat = 17
    public static let iconStrokeWidth: CGFloat = 1.65

    // MARK: - Switches
    public static let switchStandardWidth: CGFloat = 36
    public static let switchStandardHeight: CGFloat = 20
    public static let switchStandardKnobSize: CGFloat = 16
    public static let switchCompactWidth: CGFloat = 28
    public static let switchCompactHeight: CGFloat = 16
    public static let switchCompactKnobSize: CGFloat = 12

    // MARK: - Surfaces, Cards, Overlays & Status Dots
    public static let macTrafficLightTopInset: CGFloat = 38
    public static let macSidebarTintOpacity: Double = 0.82
    public static let cardCornerRadius: CGFloat = 12
    public static let popMenuCornerRadius: CGFloat = 12
    public static let popMenuCaretWidth: CGFloat = 12
    public static let popMenuCaretHeight: CGFloat = 6
    public static let modalCornerRadius: CGFloat = 16
    public static let toastCornerRadius: CGFloat = 10
    public static let inputCornerRadius: CGFloat = 7
    public static let inputStandardHeight: CGFloat = 32
    public static let inputCompactHeight: CGFloat = 28
    public static let statusDotDefaultSize: CGFloat = 6
    public static let statusDotLargeSize: CGFloat = 7
    public static let progressBarHeight: CGFloat = 2

    // MARK: - Typography Sizes (6-step scale, 11pt floor)
    public static let fontDisplay: CGFloat = 28
    public static let fontPageTitle: CGFloat = 20
    public static let fontSectionTitle: CGFloat = 16
    public static let fontBody: CGFloat = 14
    public static let fontNav: CGFloat = 13
    public static let fontButtonMD: CGFloat = 12.5
    public static let fontControlSM: CGFloat = 12
    public static let fontControlXS: CGFloat = 11.5
    public static let fontMicro: CGFloat = 11

    // MARK: - Spacing Rhythm (4pt / 8pt)
    public static let space1: CGFloat = 4
    public static let space2: CGFloat = 8
    public static let space3: CGFloat = 12
    public static let space4: CGFloat = 16
    public static let space5: CGFloat = 20
    public static let space6: CGFloat = 24
    public static let space8: CGFloat = 32

    // MARK: - Motion Durations (Seconds)
    public static let motionInstant: Double = 0.09
    public static let motionFast: Double = 0.15
    public static let motionNormal: Double = 0.20
    public static let motionSlow: Double = 0.26
    public static let motionPage: Double = 0.32
    public static let beastClickDefaultDuration: Double = 0.38
    public static let beastClickThrottleInterval: Double = 1.20
    public static let dockAnimationFPS: Double = 30.0
    public static let dockAnimationFrameCount: Int = 12
}
