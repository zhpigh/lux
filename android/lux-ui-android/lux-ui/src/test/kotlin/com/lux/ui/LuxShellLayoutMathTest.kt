// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui

import com.lux.ui.components.luxSwitchKnobFraction
import com.lux.ui.shell.LuxDeviceFormFactor
import com.lux.ui.shell.LuxShellMath
import dev.luxui.tokens.LuxMetrics
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class LuxShellLayoutMathTest {

    @Test
    fun adaptiveBreakpointsDistinguishPhoneTabletMasterDetailAndThreePane() {
        assertEquals(LuxDeviceFormFactor.PHONE, LuxShellMath.formFactorForWidth(390f))
        assertEquals(LuxDeviceFormFactor.PHONE, LuxShellMath.formFactorForWidth(599.9f))
        assertEquals(LuxDeviceFormFactor.TABLET_FOLDABLE, LuxShellMath.formFactorForWidth(600f))
        assertEquals(LuxDeviceFormFactor.TABLET_FOLDABLE, LuxShellMath.formFactorForWidth(1024f))
        assertFalse(LuxShellMath.supportsThreePane(720f))
        assertTrue(LuxShellMath.supportsThreePane(840f))
        assertFalse(LuxShellMath.supportsMasterDetail(899f))
        assertTrue(LuxShellMath.supportsMasterDetail(900f))
    }

    @Test
    fun mainSidebarDragClampsSnapsAndInvertsForRtl() {
        val widened = LuxShellMath.applyMainSidebarDrag(156f, false, 40f, isRtl = false)
        assertFalse(widened.collapsed)
        assertEquals(196f, widened.widthDp, 0.01f)

        val maxClamped = LuxShellMath.applyMainSidebarDrag(220f, false, 80f, isRtl = false)
        assertEquals(LuxMetrics.sidebarMaxWidth, maxClamped.widthDp, 0.01f)

        val snapped = LuxShellMath.applyMainSidebarDrag(120f, false, -30f, isRtl = false)
        assertTrue(snapped.collapsed)
        assertEquals(LuxMetrics.sidebarCollapsedWidth, snapped.widthDp, 0.01f)

        val rtlWidened = LuxShellMath.applyMainSidebarDrag(156f, false, -30f, isRtl = true)
        assertFalse(rtlWidened.collapsed)
        assertEquals(186f, rtlWidened.widthDp, 0.01f)

        val reset = LuxShellMath.resetMainSidebar()
        assertFalse(reset.collapsed)
        assertEquals(LuxMetrics.sidebarDefaultWidth, reset.widthDp, 0.01f)
    }

    @Test
    fun settingsSidebarAndMasterDetailDragClampAndInvertInRtl() {
        assertEquals(184f, LuxShellMath.resetSettingsSidebar(), 0.01f)
        assertEquals(156f, LuxShellMath.applySettingsSidebarDrag(184f, -100f, isRtl = false), 0.01f)
        assertEquals(260f, LuxShellMath.applySettingsSidebarDrag(184f, 200f, isRtl = false), 0.01f)
        assertEquals(204f, LuxShellMath.applySettingsSidebarDrag(184f, -20f, isRtl = true), 0.01f)

        assertEquals(380f, LuxShellMath.applyMasterDetailDrag(340f, 40f, isRtl = false), 0.01f)
        assertEquals(380f, LuxShellMath.applyMasterDetailDrag(340f, -40f, isRtl = true), 0.01f)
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
