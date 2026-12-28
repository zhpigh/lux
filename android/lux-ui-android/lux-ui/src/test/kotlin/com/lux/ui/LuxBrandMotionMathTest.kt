// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui

import com.lux.ui.components.LuxBrandMotionMath
import com.lux.ui.components.LuxBrandProduct
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class LuxBrandMotionMathTest {

    @Test
    fun allBrandProductsFollowLowercaseNamingAnd360To420msDurationBounds() {
        LuxBrandProduct.entries.forEach { product ->
            assertEquals(product.lowercaseName, product.lowercaseName.lowercase())
            assertTrue(
                "${product.lowercaseName} duration ${product.durationMs} outside 360..420ms",
                product.durationMs in 360..420
            )
            // Start and end frames MUST return strictly static identity
            val start = LuxBrandMotionMath.evaluate(product, 0f)
            val end = LuxBrandMotionMath.evaluate(product, 1f)
            assertEquals(0f, start.primary.rotationDeg, 0.0001f)
            assertEquals(1f, start.primary.scale, 0.0001f)
            assertEquals(0f, end.primary.rotationDeg, 0.0001f)
            assertEquals(1f, end.primary.scale, 0.0001f)
        }
    }

    @Test
    fun jvsBaiZeMatchesExactSsotKeyframesAnd30msManeDelay() {
        assertEquals(380, LuxBrandProduct.JVS.durationMs)
        assertEquals(242f, LuxBrandMotionMath.JVS_HEAD_PIVOT_X, 0.01f)
        assertEquals(278f, LuxBrandMotionMath.JVS_HEAD_PIVOT_Y, 0.01f)
        assertEquals(204f, LuxBrandMotionMath.JVS_MANE_PIVOT_X, 0.01f)
        assertEquals(262f, LuxBrandMotionMath.JVS_MANE_PIVOT_Y, 0.01f)

        // Before 30ms (p = 0.05 < 30/380 ~= 0.0789), secondary mane stays still while head starts lifting
        val early = LuxBrandMotionMath.evaluate(LuxBrandProduct.JVS, 0.05f)
        assertTrue(early.primary.rotationDeg < 0f)
        assertEquals(0f, early.secondary.rotationDeg, 0.001f)

        // At 34% peak: head rotates -4deg and translates -4px
        val peakHead = LuxBrandMotionMath.evaluate(LuxBrandProduct.JVS, 0.34f)
        assertEquals(-4f, peakHead.primary.rotationDeg, 0.05f)
        assertEquals(-4f, peakHead.primary.translateY, 0.05f)
        assertTrue(peakHead.secondary.rotationDeg > 0f)
        assertTrue(peakHead.secondary.scale > 1f)
    }

    @Test
    fun throttleGuardAndReducedMotionWorkCorrectly() {
        assertTrue(LuxBrandMotionMath.canTrigger(lastTriggerAtMs = -1L, nowMs = 1000L, reducedMotion = false))
        assertFalse(LuxBrandMotionMath.canTrigger(lastTriggerAtMs = 1000L, nowMs = 1800L, reducedMotion = false))
        assertTrue(LuxBrandMotionMath.canTrigger(lastTriggerAtMs = 1000L, nowMs = 2200L, reducedMotion = false))
        assertFalse(LuxBrandMotionMath.canTrigger(lastTriggerAtMs = -1L, nowMs = 5000L, reducedMotion = true))
    }
}
