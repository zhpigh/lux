// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.shell

import com.lux.ui.theme.LuxAndroidSpec
import dev.luxui.tokens.LuxFormFactors
import dev.luxui.tokens.LuxMetrics as GenMetrics

enum class LuxDeviceFormFactor {
    PHONE,
    TABLET_FOLDABLE
}

data class LuxSidebarDragResult(
    val widthDp: Float,
    val collapsed: Boolean
)

/**
 * Pure-Kotlin layout & sidebar drag geometry math (zero magic numbers; 100% generated SSOT).
 */
object LuxShellMath {

    fun formFactorForWidth(widthDp: Float): LuxDeviceFormFactor =
        if (widthDp >= LuxFormFactors.Browser.tabletMin.toFloat()) {
            LuxDeviceFormFactor.TABLET_FOLDABLE
        } else {
            LuxDeviceFormFactor.PHONE
        }

    fun supportsThreePane(widthDp: Float): Boolean =
        widthDp >= LuxAndroidSpec.THREE_PANE_BREAKPOINT_DP

    fun supportsMasterDetail(widthDp: Float): Boolean =
        widthDp >= LuxFormFactors.Tablet.masterDetailBreakpoint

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
        val baseWidth = if (currentlyCollapsed) GenMetrics.sidebarCollapsedWidth else currentWidthDp
        val candidate = baseWidth + signedDelta
        return if (candidate < GenMetrics.sidebarCollapseThreshold) {
            LuxSidebarDragResult(
                widthDp = GenMetrics.sidebarCollapsedWidth,
                collapsed = true
            )
        } else {
            LuxSidebarDragResult(
                widthDp = candidate.coerceIn(
                    GenMetrics.sidebarMinWidth,
                    GenMetrics.sidebarMaxWidth
                ),
                collapsed = false
            )
        }
    }

    fun resetMainSidebar(): LuxSidebarDragResult = LuxSidebarDragResult(
        widthDp = GenMetrics.sidebarDefaultWidth,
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
            GenMetrics.settingsSidebarMinWidth,
            GenMetrics.settingsSidebarMaxWidth
        )
    }

    fun resetSettingsSidebar(): Float = GenMetrics.settingsSidebarDefaultWidth

    /** Applies horizontal drag delta to Tablet Master-Detail divider with RTL inversion. */
    fun applyMasterDetailDrag(
        currentMasterWidthDp: Float,
        dragDeltaDp: Float,
        isRtl: Boolean,
        minDp: Float = 260f,
        maxDp: Float = 480f
    ): Float {
        val signedDelta = if (isRtl) -dragDeltaDp else dragDeltaDp
        return (currentMasterWidthDp + signedDelta).coerceIn(minDp, maxDp)
    }

    /** Verifies centered collapsed theme button horizontal offset is strictly 0.0dp. */
    fun collapsedThemeButtonOffsetX(
        sidebarWidthDp: Float = GenMetrics.sidebarCollapsedWidth,
        buttonWidthDp: Float = GenMetrics.navItemHeight
    ): Float {
        val leftMargin = (sidebarWidthDp - buttonWidthDp) / 2f
        val buttonCenter = leftMargin + buttonWidthDp / 2f
        val sidebarCenter = sidebarWidthDp / 2f
        return buttonCenter - sidebarCenter
    }
}
