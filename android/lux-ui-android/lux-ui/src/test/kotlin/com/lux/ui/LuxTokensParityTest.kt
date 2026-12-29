// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui

import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxMarkdownBlock
import com.lux.ui.components.LuxMarkdownParser
import com.lux.ui.components.LuxQrMatrixBuilder
import com.lux.ui.components.luxSliderSnapFraction
import com.lux.ui.theme.LuxAppearanceMode
import com.lux.ui.theme.LuxContrastMode
import com.lux.ui.theme.LuxLocaleEnv
import com.lux.ui.theme.LuxSurfaceProfile
import com.lux.ui.theme.resolveLuxDarkTheme
import com.lux.ui.theme.resolveLuxTokenTheme
import dev.luxui.tokens.LuxFormFactors
import dev.luxui.tokens.LuxIconCatalog
import dev.luxui.tokens.LuxLocaleCatalog
import dev.luxui.tokens.LuxMetrics
import dev.luxui.tokens.LuxMotion
import dev.luxui.tokens.LuxStrings
import dev.luxui.tokens.LuxTheme as LuxTokenTheme
import dev.luxui.tokens.LuxTokens
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test
import kotlin.math.abs

class LuxTokensParityTest {

    @Test
    fun fivePalettesAndDualSemanticSwitchMatchGeneratedSsot() {
        assertEquals(0xFF0A0A0AL, LuxTokens.dark.bgCanvas.argb)
        assertEquals(0xFF111111L, LuxTokens.dark.bgSidebar.argb)
        assertEquals(0xFF161616L, LuxTokens.dark.bgCard.argb)
        assertEquals(0xFF1F1F1FL, LuxTokens.dark.bgCardSecondary.argb)
        assertEquals(0xFF0E0E0EL, LuxTokens.dark.bgTrack.argb)
        assertEquals(0xFF222224L, LuxTokens.dark.bgElevated.argb)
        assertEquals(0xFF2A2A2AL, LuxTokens.dark.segThumb.argb)
        assertEquals(0xFFF5F5F5L, LuxTokens.dark.textPrimary.argb)
        assertEquals(0xFF30D158L, LuxTokens.dark.switchGreenOnTrack.argb)
        assertEquals(0xFFFFFFFFL, LuxTokens.dark.switchGreenOnKnob.argb)
        assertEquals(0xFFFFFFFFL, LuxTokens.light.switchGreenOnKnob.argb)
        assertEquals(0xFFF5F5F5L, LuxTokens.dark.switchMonoOnTrack.argb)
        assertEquals(0xFF0A0A0AL, LuxTokens.dark.switchMonoOnKnob.argb)

        // All 5 palettes including High Contrast & OLED Watch resolve cleanly
        assertEquals(0xFF000000L, LuxTokens.darkHighContrast.bgCanvas.argb)
        assertEquals(0xFFFFFFFFL, LuxTokens.lightHighContrast.bgCanvas.argb)
        assertEquals(0xFF000000L, LuxTokens.oledWatch.bgCanvas.argb)
    }

    @Test
    fun darkCoreSurfacesHaveZeroMaterialBluePurpleTint() {
        val neutralSurfaces = listOf(
            LuxTokens.dark.bgCanvas.argb,
            LuxTokens.dark.bgSidebar.argb,
            LuxTokens.dark.bgCard.argb,
            LuxTokens.dark.bgCardSecondary.argb,
            LuxTokens.dark.bgTrack.argb,
            LuxTokens.dark.segThumb.argb,
            LuxTokens.dark.textPrimary.argb,
            LuxTokens.dark.textSecondary.argb,
            LuxTokens.dark.textMuted.argb,
            LuxTokens.dark.switchOffKnob.argb
        )
        neutralSurfaces.forEach { argb ->
            val r = ((argb shr 16) and 0xFF).toInt()
            val g = ((argb shr 8) and 0xFF).toInt()
            val b = (argb and 0xFF).toInt()
            assertTrue("Expected pure neutral R=G=B for 0x${argb.toString(16)}", abs(b - r) <= 1 && abs(g - r) <= 1)
        }
    }

    @Test
    fun formFactorMetricsLockPhone22dpTabIconsAndTabletRail() {
        assertEquals(0.5f, LuxMetrics.hairline2x, 0.001f)
        assertEquals(0f, LuxMetrics.segmentThumbBorderWidth, 0.001f)
        assertEquals(28f, LuxMetrics.segmentHeight, 0.001f)
        assertEquals(22f, LuxFormFactors.Phone.tabIconOptical, 0.001f)
        assertEquals(52f, LuxFormFactors.Phone.tabBarHeight, 0.001f)
        assertEquals(10.5f, LuxFormFactors.Phone.tabLabelSize, 0.001f)
        assertEquals(52f, LuxFormFactors.Phone.insetGroupedRowMinHeight, 0.001f)
        assertEquals(72f, LuxFormFactors.Tablet.railWidth, 0.001f)
        assertEquals(900f, LuxFormFactors.Tablet.masterDetailBreakpoint, 0.001f)
        assertEquals(540f, LuxFormFactors.Tablet.formSheetWidth, 0.001f)
        assertEquals(380, LuxMotion.spiritDefaultMs)
    }

    @Test
    fun svgIconCatalogCoversAll195IconsRtlMirroringAndMulticolorFlags() {
        assertEquals(251, LuxIconCatalog.TOTAL_COUNT)
        LuxIconGlyph.entries.forEach { glyph ->
            assertNotNull("Missing catalog icon for ${glyph.name} (${glyph.catalogKey})", LuxIconCatalog.find(glyph.catalogKey))
        }
        assertTrue(LuxIconCatalog.find("back")!!.mirrorInRtl)
        assertTrue(LuxIconCatalog.find("chevronRight")!!.mirrorInRtl)
        assertTrue(LuxIconCatalog.find("send")!!.mirrorInRtl)
        assertFalse(LuxIconCatalog.find("check")!!.mirrorInRtl)
        assertFalse(LuxIconCatalog.find("jvs.markMono")!!.mirrorInRtl)
        val jpFlag = LuxIconCatalog.find("flag.JP")!!
        assertTrue(jpFlag.paths.all { it.colorArgb != null })
    }

    @Test
    fun localeCatalog30LocalesRtlAndFallbackWorkDeterministically() {
        assertEquals(30, LuxLocaleCatalog.all.size)
        assertTrue(LuxLocaleEnv.fromCode("ar").isRtl)
        assertTrue(LuxLocaleEnv.fromCode("fa").isRtl)
        assertTrue(LuxLocaleEnv.fromCode("he").isRtl)
        assertFalse(LuxLocaleEnv.fromCode("en").isRtl)
        assertFalse(LuxLocaleEnv.fromCode("zh-CN").isRtl)
        assertEquals("zh-Hans", LuxLocaleEnv.fromCode("zh-CN").resolvedCode)
        assertEquals("Settings", LuxStrings.get("en", "settings"))
        assertEquals("设置", LuxStrings.get("zh-Hans", "settings"))
        assertEquals("الإعدادات", LuxStrings.get("ar", "settings"))
        assertEquals("missingKeyXyz", LuxStrings.get("ar", "missingKeyXyz"))
        assertEquals("\u206614.6 MB/s\u2069", LuxStrings.bidiIsolateLtr("14.6 MB/s"))
    }

    @Test
    fun themeResolutionAndNewWidgetsMathWork() {
        assertTrue(resolveLuxDarkTheme(LuxAppearanceMode.SYSTEM, systemDark = true))
        assertFalse(resolveLuxDarkTheme(LuxAppearanceMode.LIGHT, systemDark = true))
        assertEquals(LuxTokenTheme.OLED_WATCH, resolveLuxTokenTheme(LuxAppearanceMode.DARK, true, LuxContrastMode.STANDARD, LuxSurfaceProfile.OLED_BLACK))
        assertEquals(LuxTokenTheme.DARK_HIGH_CONTRAST, resolveLuxTokenTheme(LuxAppearanceMode.DARK, true, LuxContrastMode.HIGH))

        assertEquals(0f, luxSliderSnapFraction(0.1f, 4), 0.001f)
        assertEquals(1f / 3f, luxSliderSnapFraction(0.35f, 4), 0.001f)
        assertEquals(1f, luxSliderSnapFraction(0.95f, 4), 0.001f)

        val qr = LuxQrMatrixBuilder.build("lux://pair/test")
        assertEquals(25, qr.size)
        assertTrue(qr[0][0] && qr[0][6] && qr[3][3])

        val blocks = LuxMarkdownParser.parse("# Title\n- item\n```\ncode\n```")
        assertEquals(3, blocks.size)
        assertTrue(blocks[0] is LuxMarkdownBlock.Heading)
        assertTrue(blocks[1] is LuxMarkdownBlock.Bullet)
        assertTrue(blocks[2] is LuxMarkdownBlock.CodeBlock)
    }
}
