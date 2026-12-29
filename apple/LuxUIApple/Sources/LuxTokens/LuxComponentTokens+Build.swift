// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import CoreGraphics

public extension LuxComponentTokens {
    /// Builds the complete component-level semantic token hierarchy from a resolved `LuxPalette`.
    static func build(
        palette: LuxPalette,
        materials: LuxMaterials = .standard,
        typography: LuxTypographyScale = .standard
    ) -> LuxComponentTokens {
        let isDark = palette.resolvedTheme.isDark
        let overlayShadow = LuxShadowToken(
            color: isDark ? LuxColorToken(r: 0, g: 0, b: 0, a: 0.48) : LuxColorToken(r: 15, g: 23, b: 42, a: 0.10),
            radius: isDark ? 20 : 14,
            y: isDark ? 10 : 6
        )
        let modalShadow = LuxShadowToken(
            color: isDark ? LuxColorToken(r: 0, g: 0, b: 0, a: 0.56) : LuxColorToken(r: 15, g: 23, b: 42, a: 0.14),
            radius: isDark ? 32 : 24,
            y: isDark ? 14 : 10
        )
        let segShadow = LuxShadowToken(
            color: isDark ? LuxColorToken(r: 0, g: 0, b: 0, a: 0.28) : LuxColorToken(r: 15, g: 23, b: 42, a: 0.07),
            radius: 2,
            y: 1
        )
        let segCatchlight = LuxCatchlightToken(
            color: isDark ? LuxColorToken(r: 255, g: 255, b: 255, a: 0.10) : LuxColorToken(r: 255, g: 255, b: 255, a: 0.0),
            thickness: 0.5
        )
        return LuxComponentTokens(
            card: Card(
                background: palette.bgCard,
                secondaryBackground: palette.bgCard2,
                border: palette.border,
                catchlight: LuxCatchlightToken(color: palette.cardCatchlight, thickness: 0.5),
                shadow: LuxShadowToken(color: palette.cardShadow, radius: isDark ? 0 : 2, y: isDark ? 0 : 1),
                cornerRadius: LuxMetrics.cardCornerRadius,
                padding: LuxMetrics.space4,
                material: materials.card
            ),
            segmented: Segmented(
                height: LuxMetrics.segmentedHeight,
                padding: LuxMetrics.segmentedPadding,
                gap: LuxMetrics.segmentedGap,
                outerCornerRadius: LuxMetrics.segmentedCornerRadius,
                thumbCornerRadius: LuxMetrics.segmentedThumbCornerRadius,
                trackBackground: palette.bgTrack,
                outerBorder: palette.segBorder,
                outerBorderRetinaWidth: LuxMetrics.segmentedOuterBorderRetina,
                thumbBackground: palette.segThumb,
                thumbBorderWidth: LuxMetrics.segmentedThumbBorderWidth,
                thumbCatchlight: segCatchlight,
                thumbShadow: segShadow,
                activeText: palette.textPrimary,
                inactiveText: palette.textSecondary,
                horizontalPadding: LuxMetrics.buttonSMHorizontalPadding,
                font: typography.controlSM
            ),
            button: Button(
                xsHeight: LuxMetrics.buttonXSHeight,
                smHeight: LuxMetrics.buttonSMHeight,
                mdHeight: LuxMetrics.buttonMDHeight,
                xsRadius: LuxMetrics.buttonXSCornerRadius,
                smRadius: LuxMetrics.buttonSMCornerRadius,
                mdRadius: LuxMetrics.buttonMDCornerRadius,
                xsHorizontalPadding: LuxMetrics.buttonXSHorizontalPadding,
                smHorizontalPadding: LuxMetrics.buttonSMHorizontalPadding,
                mdHorizontalPadding: LuxMetrics.buttonMDHorizontalPadding,
                iconButtonSize: LuxMetrics.toolbarControlHeight,
                contentGap: 6,
                primaryBackground: palette.pillActive,
                primaryText: palette.pillActiveText,
                primaryHoverOpacity: 0.90,
                secondaryBackground: isDark ? palette.bgCard2 : palette.bgCard,
                secondaryHover: palette.bgBtnHover,
                secondaryBorder: palette.border,
                secondaryText: palette.textPrimary,
                ghostHover: palette.navHover,
                ghostText: palette.textSecondary,
                dangerBackground: LuxColorToken(
                    r: palette.statusDanger.red,
                    g: palette.statusDanger.green,
                    b: palette.statusDanger.blue,
                    a: isDark ? 0.18 : 0.10
                ),
                dangerText: palette.statusDanger,
                dangerIdleOpacity: 0.85,
                disabledOpacity: 0.42
            ),
            switchControl: Switch(
                standardWidth: LuxMetrics.switchStandardWidth,
                standardHeight: LuxMetrics.switchStandardHeight,
                standardKnob: LuxMetrics.switchStandardKnobSize,
                compactWidth: LuxMetrics.switchCompactWidth,
                compactHeight: LuxMetrics.switchCompactHeight,
                compactKnob: LuxMetrics.switchCompactKnobSize,
                knobInset: 2,
                offTrack: palette.switchOffTrack,
                offKnob: palette.switchOffKnob,
                onTrack: palette.switchOnTrack,
                onKnob: palette.switchOnKnob,
                semanticGreenOnTrack: palette.statusSuccess,
                semanticGreenOnKnob: LuxPalette.semanticGreenOnKnob,
                knobShadow: LuxShadowToken(color: LuxColorToken(r: 0, g: 0, b: 0, a: isDark ? 0.24 : 0.14), radius: 1.5, y: 1)
            ),
            popMenu: PopMenu(
                background: palette.bgPopMenu,
                border: palette.borderStrong,
                catchlight: LuxCatchlightToken(color: palette.cardCatchlight, thickness: 0.5),
                shadow: overlayShadow,
                cornerRadius: LuxMetrics.popMenuCornerRadius,
                caretWidth: LuxMetrics.popMenuCaretWidth,
                caretHeight: LuxMetrics.popMenuCaretHeight,
                itemHeight: LuxMetrics.buttonMDHeight,
                itemCornerRadius: LuxMetrics.buttonXSCornerRadius,
                itemHover: palette.navHover,
                itemHorizontalPadding: LuxMetrics.navItemHorizontalPadding,
                contentPadding: 6,
                minWidth: 184,
                material: materials.popMenu
            ),
            modal: Modal(
                background: palette.bgElevated,
                scrim: palette.bgScrim,
                border: palette.borderStrong,
                catchlight: LuxCatchlightToken(color: palette.cardCatchlight, thickness: 0.5),
                shadow: modalShadow,
                cornerRadius: LuxMetrics.modalCornerRadius,
                padding: LuxMetrics.space5,
                sectionGap: LuxMetrics.space3,
                footerGap: LuxMetrics.space2,
                maxWidth: 440,
                material: materials.modal
            ),
            textInput: TextInput(
                standardHeight: LuxMetrics.inputStandardHeight,
                compactHeight: LuxMetrics.inputCompactHeight,
                cornerRadius: LuxMetrics.inputCornerRadius,
                horizontalPadding: LuxMetrics.buttonSMHorizontalPadding,
                background: palette.bgCard,
                border: palette.border,
                focusBorder: palette.borderStrong,
                text: palette.textPrimary,
                placeholder: palette.textMuted,
                clearIconColor: palette.textMuted,
                font: typography.nav,
                material: materials.textInput
            ),
            statusDot: StatusDot(
                defaultSize: LuxMetrics.statusDotDefaultSize,
                largeSize: LuxMetrics.statusDotLargeSize,
                success: palette.statusSuccess,
                info: palette.statusInfo,
                warning: palette.statusWarning,
                danger: palette.statusDanger,
                neutral: palette.textMuted
            ),
            toast: Toast(
                background: palette.bgElevated,
                border: palette.borderStrong,
                shadow: overlayShadow,
                cornerRadius: LuxMetrics.toastCornerRadius,
                horizontalPadding: LuxMetrics.space3,
                verticalPadding: LuxMetrics.space2,
                contentGap: LuxMetrics.space2,
                material: materials.toast
            ),
            icon: Icon(
                sidebarSize: LuxMetrics.sidebarIconSize,
                collapsedThemeSize: LuxMetrics.collapsedThemeIconSize,
                inlineSize: 15,
                smallSize: 13,
                strokeWidth: LuxMetrics.iconStrokeWidth
            ),
            sidebar: Sidebar(
                expandedWidth: LuxMetrics.sidebarExpandedWidth,
                minWidth: LuxMetrics.sidebarMinWidth,
                maxWidth: LuxMetrics.sidebarMaxWidth,
                collapseSnapThreshold: LuxMetrics.sidebarCollapseSnapThreshold,
                collapsedWidth: LuxMetrics.sidebarCollapsedWidth,
                settingsDefaultWidth: LuxMetrics.settingsSidebarDefaultWidth,
                settingsMinWidth: LuxMetrics.settingsSidebarMinWidth,
                settingsMaxWidth: LuxMetrics.settingsSidebarMaxWidth,
                resizerHitWidth: LuxMetrics.resizerHitWidth,
                resizerBandWidth: LuxMetrics.resizerBandWidth,
                resizerHover: palette.resizerHover,
                resizerDrag: palette.resizerDrag,
                navItemHeight: LuxMetrics.navItemHeight,
                navItemCornerRadius: LuxMetrics.navItemCornerRadius,
                navItemHorizontalPadding: LuxMetrics.navItemHorizontalPadding,
                navItemGap: LuxMetrics.space2,
                footerSpacing: 4,
                contentHorizontalPadding: LuxMetrics.space2,
                headerTopPadding: LuxMetrics.space3,
                collapsedThemeButtonSize: LuxMetrics.navItemHeight,
                brandMarkSize: 22,
                sidebarBackground: palette.bgSidebar,
                canvasBackground: palette.bgCanvas,
                mobileGroupedCanvas: palette.bgMobileGroupedCanvas,
                divider: palette.border,
                navHover: palette.navHover,
                navActive: palette.navActive,
                navTextActive: palette.textPrimary,
                navTextInactive: palette.textSecondary,
                sidebarMaterial: materials.mainSidebar,
                canvasMaterial: materials.mainCanvas
            )
        )
    }
}
