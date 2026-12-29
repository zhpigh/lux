// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import dev.luxui.tokens.LuxMotion as GenMotion
import dev.luxui.tokens.LuxSpiritMotion

/** All 7 sovereign products (+ mgo-mirror twin) using the Eastern Spirits motion language. */
enum class LuxBrandProduct(
    val lowercaseName: String,
    val iconKey: String,
    val spiritMotion: LuxSpiritMotion
) {
    ORI("ori", "ori.markMono", GenMotion.spiritOri),
    EMO("emo", "emo.markMono", GenMotion.spiritEmo),
    FLX("flx", "flx.markMono", GenMotion.spiritFlx),
    MGO("mgo", "mgo.markMono", GenMotion.spiritMgo),
    MGO_MIRROR("mgo mirror", "mgo-mirror.markMono", GenMotion.spiritMgoMirror),
    SEN("sen", "sen.markMono", GenMotion.spiritSen),
    JVS("jvs", "jvs.markMono", GenMotion.spiritJvs),
    NEO("neo", "neo.markMono", GenMotion.spiritNeo);

    val durationMs: Int get() = spiritMotion.durationMs
}

data class LuxLayerTransform(
    val rotationDeg: Float = 0f,
    val translateX: Float = 0f,
    val translateY: Float = 0f,
    val scale: Float = 1f,
    val scaleY: Float = 1f
)

data class LuxBrandMotionFrame(
    val primary: LuxLayerTransform = LuxLayerTransform(),
    val secondary: LuxLayerTransform = LuxLayerTransform()
)

/**
 * Pure-Kotlin keyframe evaluator for 360-420ms brand click micro-motion (viewBox 512x512).
 * At t=0 and t=1 every layer returns strictly identity (static official mark parity).
 */
object LuxBrandMotionMath {

    const val VIEWBOX: Float = 512f
    val JVS_HEAD_PIVOT_X: Float = GenMotion.spiritJvs.pivotPrimaryX
    val JVS_HEAD_PIVOT_Y: Float = GenMotion.spiritJvs.pivotPrimaryY
    val JVS_MANE_PIVOT_X: Float = GenMotion.spiritJvs.pivotSecondaryX
    val JVS_MANE_PIVOT_Y: Float = GenMotion.spiritJvs.pivotSecondaryY
    val JVS_MANE_DELAY_MS: Int = GenMotion.spiritJvs.secondaryDelayMs

    fun canTrigger(
        lastTriggerAtMs: Long,
        nowMs: Long,
        reducedMotion: Boolean
    ): Boolean {
        if (reducedMotion) return false
        return lastTriggerAtMs < 0L || (nowMs - lastTriggerAtMs) >= GenMotion.spiritThrottleMs.toLong()
    }

    /** Evaluates normalized progress [0f, 1f] into exact dual-layer transforms. */
    fun evaluate(product: LuxBrandProduct, progress: Float): LuxBrandMotionFrame {
        val p = progress.coerceIn(0f, 1f)
        if (p <= 0f || p >= 1f) return LuxBrandMotionFrame()

        return when (product) {
            LuxBrandProduct.JVS -> {
                val headRot = keyframe3(p, 0.34f, product.spiritMotion.primaryPeakDeg, 0.68f, 1f)
                val headTy = keyframe3(p, 0.34f, -4f, 0.68f, 0.5f)
                val delayFrac = JVS_MANE_DELAY_MS.toFloat() / product.durationMs.toFloat()
                val mp = ((p - delayFrac) / (1f - delayFrac)).coerceIn(0f, 1f)
                val maneRot = keyframe3(mp, 0.36f, 6.5f, 0.72f, -1.2f)
                val maneScale = 1f + keyframe3(mp, 0.36f, 0.025f, 0.72f, 0f)
                LuxBrandMotionFrame(
                    primary = LuxLayerTransform(rotationDeg = headRot, translateY = headTy),
                    secondary = LuxLayerTransform(rotationDeg = maneRot, scale = maneScale)
                )
            }
            LuxBrandProduct.ORI -> LuxBrandMotionFrame(
                primary = LuxLayerTransform(
                    rotationDeg = keyframe3(p, 0.34f, product.spiritMotion.primaryPeakDeg, 0.68f, -1.4f),
                    translateY = keyframe3(p, 0.34f, 4f, 0.68f, 0f)
                ),
                secondary = LuxLayerTransform(
                    rotationDeg = keyframe3(p, 0.30f, -2.5f, 0.68f, 0.6f),
                    translateY = keyframe3(p, 0.30f, -6f, 0.68f, 0f),
                    scale = 1f + keyframe3(p, 0.30f, 0.038f, 0.68f, 0f)
                )
            )
            LuxBrandProduct.EMO -> LuxBrandMotionFrame(
                primary = LuxLayerTransform(
                    rotationDeg = keyframe3(p, 0.34f, product.spiritMotion.primaryPeakDeg, 0.68f, 1f),
                    translateX = keyframe3(p, 0.34f, 4f, 0.68f, 0f),
                    translateY = keyframe3(p, 0.34f, -4f, 0.68f, 0f)
                ),
                secondary = LuxLayerTransform(
                    rotationDeg = keyframe3(p, 0.38f, 12f, 0.72f, -1.5f)
                )
            )
            LuxBrandProduct.FLX -> LuxBrandMotionFrame(
                primary = LuxLayerTransform(
                    rotationDeg = keyframe3(p, 0.38f, product.spiritMotion.primaryPeakDeg, 0.72f, 0.8f),
                    translateX = keyframe3(p, 0.38f, 12f, 0.72f, 0f),
                    translateY = keyframe3(p, 0.38f, -8f, 0.72f, 0f),
                    scale = 1f + keyframe3(p, 0.38f, 0.028f, 0.72f, 0f)
                ),
                secondary = LuxLayerTransform(
                    rotationDeg = keyframe3(p, 0.34f, 11f, 0.72f, -1f)
                )
            )
            LuxBrandProduct.MGO -> LuxBrandMotionFrame(
                primary = LuxLayerTransform(
                    rotationDeg = keyframe3(p, 0.38f, product.spiritMotion.primaryPeakDeg, 0.72f, 0.6f),
                    translateY = keyframe3(p, 0.38f, -4f, 0.72f, 0f)
                ),
                secondary = LuxLayerTransform(
                    rotationDeg = keyframe3(p, 0.26f, -10f, 0.56f, 10f)
                )
            )
            LuxBrandProduct.MGO_MIRROR -> LuxBrandMotionFrame(
                primary = LuxLayerTransform(scale = 1f + keyframe3(p, 0.34f, 0.06f, 0.68f, 0f)),
                secondary = LuxLayerTransform(translateX = keyframe3(p, 0.30f, -15f, 0.54f, -12f))
            )
            LuxBrandProduct.SEN -> {
                val eyeScaleY = when {
                    p < 0.26f -> lerp(1f, 0.11f, p / 0.26f)
                    p < 0.46f -> 0.11f
                    p < 0.82f -> lerp(0.11f, 1.05f, (p - 0.46f) / 0.36f)
                    else -> lerp(1.05f, 1f, (p - 0.82f) / 0.18f)
                }
                LuxBrandMotionFrame(
                    primary = LuxLayerTransform(scaleY = eyeScaleY),
                    secondary = LuxLayerTransform(translateY = keyframe3(p, 0.30f, 4.5f, 0.72f, 0f))
                )
            }
            LuxBrandProduct.NEO -> LuxBrandMotionFrame(
                primary = LuxLayerTransform(
                    rotationDeg = keyframe3(p, 0.32f, product.spiritMotion.primaryPeakDeg, 0.68f, -1f),
                    translateY = keyframe3(p, 0.32f, 2f, 0.68f, 0f)
                ),
                secondary = LuxLayerTransform(
                    translateY = keyframe3(p, 0.36f, -3f, 0.72f, 0f),
                    scale = 1f + keyframe3(p, 0.36f, 0.045f, 0.72f, 0f)
                )
            )
        }
    }

    private fun keyframe3(p: Float, k1: Float, v1: Float, k2: Float, v2: Float): Float = when {
        p <= 0f -> 0f
        p < k1 -> lerp(0f, v1, p / k1)
        p < k2 -> lerp(v1, v2, (p - k1) / (k2 - k1))
        p < 1f -> lerp(v2, 0f, (p - k2) / (1f - k2))
        else -> 0f
    }

    private fun lerp(a: Float, b: Float, t: Float): Float = a + (b - a) * t.coerceIn(0f, 1f)
}
