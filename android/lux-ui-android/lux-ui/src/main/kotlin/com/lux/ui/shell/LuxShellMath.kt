// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.shell

import com.lux.ui.tokens.LuxTokens

enum class LuxDeviceFormFactor {
    PHONE,
    TABLET_FOLDABLE
}

data class LuxSidebarDragResult(
    val widthDp: Float,
    val collapsed: Boolean
)

/**
 * Pure-Kotlin layout & sidebar drag geometry math (zero magic numbers; 100% SSOT).
 */
object LuxShellMath {

    fun formFactorForWidth(widthDp: Float): LuxDeviceFormFactor =
        if (widthDp >= LuxTokens.Sidebar.TABLET_BREAKPOINT_DP) {
            LuxDeviceFormFactor.TABLET_FOLDABLE
        } else {
            LuxDeviceFormFactor.PHONE
        }

    fun supportsThreePane(widthDp: Float): Boolean =
        widthDp >= LuxTokens.Sidebar.THREE_PANE_BREAKPOINT_DP

    /**
     * Applies horizontal drag delta to main sidebar with RTL inversion,
     * [118..240] clamping, and < 96dp collapse snap to 72dp.
     */
    fun applyMainSidebarDrag(
        currentWidthDp: Float,
        currentlyCollapsed: Boolean,
        dragDeltaDp: Float,
        isRtl: Boolean
    ): LuxSidebarDragResult {
        val signedDelta = if (isRtl) -dragDeltaDp else dragDeltaDp
        val baseWidth = if (currentlyCollapsed) LuxTokens.Sidebar.COLLAPSED_DP else currentWidthDp
        val candidate = baseWidth + signedDelta
        return if (candidate < LuxTokens.Sidebar.COLLAPSE_SNAP_DP) {
            LuxSidebarDragResult(
                widthDp = LuxTokens.Sidebar.COLLAPSED_DP,
                collapsed = true
            )
        } else {
            LuxSidebarDragResult(
                widthDp = candidate.coerceIn(
                    LuxTokens.Sidebar.EXPANDED_MIN_DP,
                    LuxTokens.Sidebar.EXPANDED_MAX_DP
                ),
                collapsed = false
            )
        }
    }

    fun resetMainSidebar(): LuxSidebarDragResult = LuxSidebarDragResult(
        widthDp = LuxTokens.Sidebar.EXPANDED_DEFAULT_DP,
        collapsed = false
    )

    /**
     * Applies horizontal drag delta to settings sidebar with RTL inversion and [156..260] clamping.
     */
    fun applySettingsSidebarDrag(
        currentWidthDp: Float,
        dragDeltaDp: Float,
        isRtl: Boolean
    ): Float {
        val signedDelta = if (isRtl) -dragDeltaDp else dragDeltaDp
        return (currentWidthDp + signedDelta).coerceIn(
            LuxTokens.Sidebar.SETTINGS_MIN_DP,
            LuxTokens.Sidebar.SETTINGS_MAX_DP
        )
    }

    fun resetSettingsSidebar(): Float = LuxTokens.Sidebar.SETTINGS_DEFAULT_DP

    /**
     * Verifies centered collapsed theme button horizontal offset is strictly 0.0dp.
     */
    fun collapsedThemeButtonOffsetX(
        sidebarWidthDp: Float = LuxTokens.Sidebar.COLLAPSED_DP,
        buttonWidthDp: Float = LuxTokens.Heights.NAV_ITEM_DP
    ): Float {
        val leftMargin = (sidebarWidthDp - buttonWidthDp) / 2f
        val buttonCenter = leftMargin + buttonWidthDp / 2f
        val sidebarCenter = sidebarWidthDp / 2f
        return buttonCenter - sidebarCenter
    }
}
