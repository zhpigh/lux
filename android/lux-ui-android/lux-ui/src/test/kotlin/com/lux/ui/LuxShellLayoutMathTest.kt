// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui

import com.lux.ui.components.luxSwitchKnobFraction
import com.lux.ui.shell.LuxDeviceFormFactor
import com.lux.ui.shell.LuxShellMath
import com.lux.ui.tokens.LuxTokens
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class LuxShellLayoutMathTest {

    @Test
    fun adaptiveBreakpointsDistinguishPhoneTabletAndThreePane() {
        assertEquals(LuxDeviceFormFactor.PHONE, LuxShellMath.formFactorForWidth(390f))
        assertEquals(LuxDeviceFormFactor.PHONE, LuxShellMath.formFactorForWidth(599.9f))
        assertEquals(LuxDeviceFormFactor.TABLET_FOLDABLE, LuxShellMath.formFactorForWidth(600f))
        assertEquals(LuxDeviceFormFactor.TABLET_FOLDABLE, LuxShellMath.formFactorForWidth(1024f))
        assertFalse(LuxShellMath.supportsThreePane(720f))
        assertTrue(LuxShellMath.supportsThreePane(840f))
    }

    @Test
    fun mainSidebarDragClampsSnapsAndInvertsForRtl() {
        // Normal expand within [118..240]
        val widened = LuxShellMath.applyMainSidebarDrag(156f, false, 40f, isRtl = false)
        assertFalse(widened.collapsed)
        assertEquals(196f, widened.widthDp, 0.01f)

        // Clamp upper bound at 240dp
        val maxClamped = LuxShellMath.applyMainSidebarDrag(220f, false, 80f, isRtl = false)
        assertEquals(LuxTokens.Sidebar.EXPANDED_MAX_DP, maxClamped.widthDp, 0.01f)

        // Dragging below 96dp snaps to collapsed 72dp
        val snapped = LuxShellMath.applyMainSidebarDrag(120f, false, -30f, isRtl = false)
        assertTrue(snapped.collapsed)
        assertEquals(LuxTokens.Sidebar.COLLAPSED_DP, snapped.widthDp, 0.01f)

        // RTL mirrors drag direction: dragging left (negative delta) widens sidebar
        val rtlWidened = LuxShellMath.applyMainSidebarDrag(156f, false, -30f, isRtl = true)
        assertFalse(rtlWidened.collapsed)
        assertEquals(186f, rtlWidened.widthDp, 0.01f)

        // Double-tap reset returns 156dp expanded
        val reset = LuxShellMath.resetMainSidebar()
        assertFalse(reset.collapsed)
        assertEquals(LuxTokens.Sidebar.EXPANDED_DEFAULT_DP, reset.widthDp, 0.01f)
    }

    @Test
    fun settingsSidebarDragClampsWithin156To260AndResetsTo184() {
        assertEquals(184f, LuxShellMath.resetSettingsSidebar(), 0.01f)
        assertEquals(
            156f,
            LuxShellMath.applySettingsSidebarDrag(184f, -100f, isRtl = false),
            0.01f
        )
        assertEquals(
            260f,
            LuxShellMath.applySettingsSidebarDrag(184f, 200f, isRtl = false),
            0.01f
        )
        // RTL drag left expands settings sidebar
        assertEquals(
            204f,
            LuxShellMath.applySettingsSidebarDrag(184f, -20f, isRtl = true),
            0.01f
        )
    }

    @Test
    fun collapsedThemeButtonOffsetXIsStrictlyZero() {
        assertEquals(0f, LuxShellMath.collapsedThemeButtonOffsetX(), 0.0001f)
    }

    @Test
    fun switchKnobMirrorsInRtl() {
        assertEquals(0f, luxSwitchKnobFraction(checked = false, isRtl = false), 0.001f)
        assertEquals(1f, luxSwitchKnobFraction(checked = true, isRtl = false), 0.001f)
        assertEquals(1f, luxSwitchKnobFraction(checked = false, isRtl = true), 0.001f)
        assertEquals(0f, luxSwitchKnobFraction(checked = true, isRtl = true), 0.001f)
    }
}
