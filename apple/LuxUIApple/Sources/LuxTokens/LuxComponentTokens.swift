// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import CoreGraphics

/// Component-level semantic token structures (`LuxTheme.current.components.*`).
/// Ensures 100% zero magic numbers or hardcoded color values in all `LuxCore` views.
public struct LuxComponentTokens: Equatable, Sendable {
    public struct Card: Equatable, Sendable {
        public let background: LuxColorToken
        public let secondaryBackground: LuxColorToken
        public let border: LuxColorToken
        public let catchlight: LuxCatchlightToken
        public let shadow: LuxShadowToken
        public let cornerRadius: CGFloat
        public let padding: CGFloat
        public let material: LuxSurfaceMaterial
    }

    public struct Segmented: Equatable, Sendable {
        public let height: CGFloat
        public let padding: CGFloat
        public let gap: CGFloat
        public let outerCornerRadius: CGFloat
        public let thumbCornerRadius: CGFloat
        public let trackBackground: LuxColorToken
        public let outerBorder: LuxColorToken
        public let outerBorderRetinaWidth: CGFloat
        public let thumbBackground: LuxColorToken
        public let thumbBorderWidth: CGFloat
        public let thumbCatchlight: LuxCatchlightToken
        public let thumbShadow: LuxShadowToken
        public let activeText: LuxColorToken
        public let inactiveText: LuxColorToken
        public let horizontalPadding: CGFloat
        public let font: LuxFontSpec
    }

    public struct Button: Equatable, Sendable {
        public let xsHeight: CGFloat
        public let smHeight: CGFloat
        public let mdHeight: CGFloat
        public let xsRadius: CGFloat
        public let smRadius: CGFloat
        public let mdRadius: CGFloat
        public let xsHorizontalPadding: CGFloat
        public let smHorizontalPadding: CGFloat
        public let mdHorizontalPadding: CGFloat
        public let iconButtonSize: CGFloat
        public let contentGap: CGFloat
        public let primaryBackground: LuxColorToken
        public let primaryText: LuxColorToken
        public let primaryHoverOpacity: Double
        public let secondaryBackground: LuxColorToken
        public let secondaryHover: LuxColorToken
        public let secondaryBorder: LuxColorToken
        public let secondaryText: LuxColorToken
        public let ghostHover: LuxColorToken
        public let ghostText: LuxColorToken
        public let dangerBackground: LuxColorToken
        public let dangerText: LuxColorToken
        public let dangerIdleOpacity: Double
        public let disabledOpacity: Double
    }

    public struct Switch: Equatable, Sendable {
        public let standardWidth: CGFloat
        public let standardHeight: CGFloat
        public let standardKnob: CGFloat
        public let compactWidth: CGFloat
        public let compactHeight: CGFloat
        public let compactKnob: CGFloat
        public let knobInset: CGFloat
        public let offTrack: LuxColorToken
        public let offKnob: LuxColorToken
        public let onTrack: LuxColorToken
        public let onKnob: LuxColorToken
        public let semanticGreenOnTrack: LuxColorToken
        public let semanticGreenOnKnob: LuxColorToken
        public let knobShadow: LuxShadowToken
    }

    public struct PopMenu: Equatable, Sendable {
        public let background: LuxColorToken
        public let border: LuxColorToken
        public let catchlight: LuxCatchlightToken
        public let shadow: LuxShadowToken
        public let cornerRadius: CGFloat
        public let caretWidth: CGFloat
        public let caretHeight: CGFloat
        public let itemHeight: CGFloat
        public let itemCornerRadius: CGFloat
        public let itemHover: LuxColorToken
        public let itemHorizontalPadding: CGFloat
        public let contentPadding: CGFloat
        public let minWidth: CGFloat
        public let material: LuxSurfaceMaterial
    }

    public struct Modal: Equatable, Sendable {
        public let background: LuxColorToken
        public let scrim: LuxColorToken
        public let border: LuxColorToken
        public let catchlight: LuxCatchlightToken
        public let shadow: LuxShadowToken
        public let cornerRadius: CGFloat
        public let padding: CGFloat
        public let sectionGap: CGFloat
        public let footerGap: CGFloat
        public let maxWidth: CGFloat
        public let material: LuxSurfaceMaterial
    }

    public struct TextInput: Equatable, Sendable {
        public let standardHeight: CGFloat
        public let compactHeight: CGFloat
        public let cornerRadius: CGFloat
        public let horizontalPadding: CGFloat
        public let background: LuxColorToken
        public let border: LuxColorToken
        public let focusBorder: LuxColorToken
        public let text: LuxColorToken
        public let placeholder: LuxColorToken
        public let clearIconColor: LuxColorToken
        public let font: LuxFontSpec
        public let material: LuxSurfaceMaterial
    }

    public struct StatusDot: Equatable, Sendable {
        public let defaultSize: CGFloat
        public let largeSize: CGFloat
        public let success: LuxColorToken
        public let info: LuxColorToken
        public let warning: LuxColorToken
        public let danger: LuxColorToken
        public let neutral: LuxColorToken
    }

    public struct Toast: Equatable, Sendable {
        public let background: LuxColorToken
        public let border: LuxColorToken
        public let shadow: LuxShadowToken
        public let cornerRadius: CGFloat
        public let horizontalPadding: CGFloat
        public let verticalPadding: CGFloat
        public let contentGap: CGFloat
        public let material: LuxSurfaceMaterial
    }

    public struct Icon: Equatable, Sendable {
        public let sidebarSize: CGFloat
        public let collapsedThemeSize: CGFloat
        public let inlineSize: CGFloat
        public let smallSize: CGFloat
        public let strokeWidth: CGFloat
    }

    public struct Sidebar: Equatable, Sendable {
        public let expandedWidth: CGFloat
        public let minWidth: CGFloat
        public let maxWidth: CGFloat
        public let collapseSnapThreshold: CGFloat
        public let collapsedWidth: CGFloat
        public let settingsDefaultWidth: CGFloat
        public let settingsMinWidth: CGFloat
        public let settingsMaxWidth: CGFloat
        public let resizerHitWidth: CGFloat
        public let resizerBandWidth: CGFloat
        public let resizerHover: LuxColorToken
        public let resizerDrag: LuxColorToken
        public let navItemHeight: CGFloat
        public let navItemCornerRadius: CGFloat
        public let navItemHorizontalPadding: CGFloat
        public let navItemGap: CGFloat
        public let footerSpacing: CGFloat
        public let contentHorizontalPadding: CGFloat
        public let headerTopPadding: CGFloat
        public let collapsedThemeButtonSize: CGFloat
        public let brandMarkSize: CGFloat
        public let sidebarBackground: LuxColorToken
        public let canvasBackground: LuxColorToken
        public let mobileGroupedCanvas: LuxColorToken
        public let divider: LuxColorToken
        public let navHover: LuxColorToken
        public let navActive: LuxColorToken
        public let navTextActive: LuxColorToken
        public let navTextInactive: LuxColorToken
        public let sidebarMaterial: LuxSurfaceMaterial
        public let canvasMaterial: LuxSurfaceMaterial
    }

    public let card: Card
    public let segmented: Segmented
    public let button: Button
    public let switchControl: Switch
    public let popMenu: PopMenu
    public let modal: Modal
    public let textInput: TextInput
    public let statusDot: StatusDot
    public let toast: Toast
    public let icon: Icon
    public let sidebar: Sidebar
}
