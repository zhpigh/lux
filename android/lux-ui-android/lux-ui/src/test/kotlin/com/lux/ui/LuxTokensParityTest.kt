// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui

import com.lux.ui.theme.LuxAppearanceMode
import com.lux.ui.theme.resolveLuxDarkTheme
import com.lux.ui.tokens.LuxTokens
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import kotlin.math.abs

class LuxTokensParityTest {

    @Test
    fun darkPaletteMatchesSsotExactHex() {
        assertEquals(0xFF0A0A0AL, LuxTokens.Dark.BG_CANVAS)
        assertEquals(0xFF111111L, LuxTokens.Dark.BG_SIDEBAR)
        assertEquals(0xFF161616L, LuxTokens.Dark.BG_CARD)
        assertEquals(0xFF1F1F1FL, LuxTokens.Dark.BG_CARD_2)
        assertEquals(0xFF0E0E0EL, LuxTokens.Dark.BG_TRACK)
        assertEquals(0xFF222224L, LuxTokens.Dark.BG_ELEVATED)
        assertEquals(0xFF2A2A2AL, LuxTokens.Dark.SEG_THUMB)
        assertEquals(0xFFF5F5F5L, LuxTokens.Dark.TEXT_PRIMARY)
        assertEquals(0xFFB5B5B5L, LuxTokens.Dark.TEXT_SECONDARY)
        assertEquals(0xFF888888L, LuxTokens.Dark.TEXT_MUTED)
        assertEquals(0xFF9A9A9AL, LuxTokens.Dark.SWITCH_OFF_KNOB)
        assertEquals(0xFF30D158L, LuxTokens.Dark.STATUS_SUCCESS)
        assertEquals(0xFF64D2FFL, LuxTokens.Dark.STATUS_INFO)
        assertEquals(0xFFFFD60AL, LuxTokens.Dark.STATUS_WARNING)
        assertEquals(0xFFFF453AL, LuxTokens.Dark.STATUS_DANGER)
        assertEquals(0xFF000000L, LuxTokens.Dark.OLED_BLACK)
    }

    @Test
    fun darkCoreSurfacesHaveZeroMaterialBluePurpleTint() {
        val neutralSurfaces = listOf(
            LuxTokens.Dark.BG_CANVAS,
            LuxTokens.Dark.BG_SIDEBAR,
            LuxTokens.Dark.BG_CARD,
            LuxTokens.Dark.BG_CARD_2,
            LuxTokens.Dark.BG_TRACK,
            LuxTokens.Dark.SEG_THUMB,
            LuxTokens.Dark.TEXT_PRIMARY,
            LuxTokens.Dark.TEXT_SECONDARY,
            LuxTokens.Dark.TEXT_MUTED,
            LuxTokens.Dark.SWITCH_OFF_KNOB
        )
        neutralSurfaces.forEach { argb ->
            val r = ((argb shr 16) and 0xFF).toInt()
            val g = ((argb shr 8) and 0xFF).toInt()
            val b = (argb and 0xFF).toInt()
            assertTrue("Expected pure neutral R=G=B for 0x${argb.toString(16)}", abs(b - r) <= 1 && abs(g - r) <= 1)
        }
    }

    @Test
    fun lightPaletteMatchesSsotExactHex() {
        assertEquals(0xFFFAFAFBL, LuxTokens.Light.BG_CANVAS)
        assertEquals(0xFFF7F7F9L, LuxTokens.Light.BG_CANVAS_GROUPED)
        assertEquals(0xFFF6F7F9L, LuxTokens.Light.BG_SIDEBAR)
        assertEquals(0xFFFFFFFFL, LuxTokens.Light.BG_CARD)
        assertEquals(0xFFFFFFFFL, LuxTokens.Light.BG_ELEVATED)
        assertEquals(0xFFECEEF2L, LuxTokens.Light.BG_TRACK)
        assertEquals(0xFF0F1115L, LuxTokens.Light.TEXT_PRIMARY)
        assertEquals(0xFF454B54L, LuxTokens.Light.TEXT_SECONDARY)
        assertEquals(0xFF68707CL, LuxTokens.Light.TEXT_MUTED)
        assertEquals(0xFF248A3DL, LuxTokens.Light.STATUS_SUCCESS)
        assertEquals(0xFF0071E3L, LuxTokens.Light.STATUS_INFO)
        assertEquals(0xFFB25000L, LuxTokens.Light.STATUS_WARNING)
        assertEquals(0xFFD70015L, LuxTokens.Light.STATUS_DANGER)
    }

    @Test
    fun componentMetricsHairlinesAndTypographyFloorMatchSsot() {
        assertEquals(0.5f, LuxTokens.Border.HAIRLINE_DP, 0.001f)
        assertEquals(0f, LuxTokens.Border.ZERO_DP, 0.001f)
        assertEquals(24f, LuxTokens.Heights.BUTTON_XS_DP, 0.001f)
        assertEquals(28f, LuxTokens.Heights.BUTTON_SM_DP, 0.001f)
        assertEquals(28f, LuxTokens.Heights.SEGMENT_DP, 0.001f)
        assertEquals(32f, LuxTokens.Heights.BUTTON_MD_DP, 0.001f)
        assertEquals(36f, LuxTokens.Heights.NAV_ITEM_DP, 0.001f)
        assertEquals(156f, LuxTokens.Sidebar.EXPANDED_DEFAULT_DP, 0.001f)
        assertEquals(72f, LuxTokens.Sidebar.COLLAPSED_DP, 0.001f)
        assertEquals(184f, LuxTokens.Sidebar.SETTINGS_DEFAULT_DP, 0.001f)
        assertEquals(156f, LuxTokens.Sidebar.SETTINGS_MIN_DP, 0.001f)
        assertEquals(260f, LuxTokens.Sidebar.SETTINGS_MAX_DP, 0.001f)
        assertEquals(17f, LuxTokens.Icons.COLLAPSED_THEME_DP, 0.001f)
        assertEquals(18f, LuxTokens.Icons.NAV_DP, 0.001f)
        assertEquals(380, LuxTokens.Motion.BRAND_MOTION_MS)
        assertEquals("tnum", LuxTokens.Typography.TABULAR_NUMS_FEATURE)
        assertTrue(LuxTokens.Typography.MICRO_SP >= LuxTokens.Typography.MIN_FLOOR_SP)
    }

    @Test
    fun appearanceModeResolutionAndCycle() {
        assertTrue(resolveLuxDarkTheme(LuxAppearanceMode.SYSTEM, systemDark = true))
        assertFalse(resolveLuxDarkTheme(LuxAppearanceMode.SYSTEM, systemDark = false))
        assertFalse(resolveLuxDarkTheme(LuxAppearanceMode.LIGHT, systemDark = true))
        assertTrue(resolveLuxDarkTheme(LuxAppearanceMode.DARK, systemDark = false))

        assertEquals(LuxAppearanceMode.LIGHT, LuxAppearanceMode.SYSTEM.next())
        assertEquals(LuxAppearanceMode.DARK, LuxAppearanceMode.LIGHT.next())
        assertEquals(LuxAppearanceMode.SYSTEM, LuxAppearanceMode.DARK.next())
    }
}
