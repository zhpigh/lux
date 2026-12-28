// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import kotlin.math.cos
import kotlin.math.sin

internal fun DrawScope.drawLuxGlyph(
    glyph: LuxIconGlyph,
    u: Float,
    tint: Color,
    mask: Color,
    stroke: Stroke
) {
    fun pt(x: Float, y: Float) = Offset(x * u, y * u)

    when (glyph) {
        LuxIconGlyph.GENERAL -> {
            drawLine(tint, pt(4f, 7f), pt(20f, 7f), stroke.width, StrokeCap.Round)
            drawCircle(mask, 2.2f * u, pt(9f, 7f))
            drawCircle(tint, 2.2f * u, pt(9f, 7f), style = stroke)
            drawLine(tint, pt(4f, 17f), pt(20f, 17f), stroke.width, StrokeCap.Round)
            drawCircle(mask, 2.2f * u, pt(15f, 17f))
            drawCircle(tint, 2.2f * u, pt(15f, 17f), style = stroke)
        }
        LuxIconGlyph.AI_SPARKLE -> {
            val p = Path().apply {
                moveTo(12f * u, 3f * u); lineTo(13.9f * u, 8.1f * u); lineTo(19f * u, 10f * u)
                lineTo(13.9f * u, 11.9f * u); lineTo(12f * u, 17f * u); lineTo(10.1f * u, 11.9f * u)
                lineTo(5f * u, 10f * u); lineTo(10.1f * u, 8.1f * u); close()
            }
            drawPath(p, tint, style = stroke)
        }
        LuxIconGlyph.MCP_CLI -> {
            val p = Path().apply {
                moveTo(4f * u, 17f * u); lineTo(10f * u, 11f * u); lineTo(4f * u, 5f * u)
            }
            drawPath(p, tint, style = stroke)
            drawLine(tint, pt(12f, 19f), pt(20f, 19f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.PERMISSIONS, LuxIconGlyph.SHIELD_VPN -> {
            val p = Path().apply {
                moveTo(12f * u, 3f * u); lineTo(19f * u, 6f * u); lineTo(19f * u, 11.5f * u)
                cubicTo(19f * u, 16f * u, 16f * u, 19.3f * u, 12f * u, 21f * u)
                cubicTo(8f * u, 19.3f * u, 5f * u, 16f * u, 5f * u, 11.5f * u)
                lineTo(5f * u, 6f * u); close()
            }
            drawPath(p, tint, style = stroke)
        }
        LuxIconGlyph.OP_LOG -> {
            drawLine(tint, pt(4f, 6f), pt(20f, 6f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(4f, 12f), pt(20f, 12f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(4f, 18f), pt(14f, 18f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.ADVANCED -> {
            drawPath(Path().apply { moveTo(16f * u, 18f * u); lineTo(22f * u, 12f * u); lineTo(16f * u, 6f * u) }, tint, style = stroke)
            drawPath(Path().apply { moveTo(8f * u, 6f * u); lineTo(2f * u, 12f * u); lineTo(8f * u, 18f * u) }, tint, style = stroke)
        }
        LuxIconGlyph.ABOUT -> {
            drawCircle(tint, 9f * u, pt(12f, 12f), style = stroke)
            drawLine(tint, pt(12f, 11f), pt(12f, 16f), stroke.width, StrokeCap.Round)
            drawCircle(tint, 0.9f * u, pt(12f, 8f))
        }
        LuxIconGlyph.FEEDBACK -> {
            val box = Path().apply {
                moveTo(11.7f * u, 5.2f * u); lineTo(6.7f * u, 5.2f * u)
                quadraticTo(4.5f * u, 5.2f * u, 4.5f * u, 7.4f * u); lineTo(4.5f * u, 16.8f * u)
                quadraticTo(4.5f * u, 19f * u, 6.7f * u, 19f * u); lineTo(16.1f * u, 19f * u)
                quadraticTo(18.3f * u, 19f * u, 18.3f * u, 16.8f * u); lineTo(18.3f * u, 11.8f * u)
            }
            val pen = Path().apply {
                moveTo(16.8f * u, 4.8f * u); lineTo(19f * u, 7f * u); lineTo(12.4f * u, 13.6f * u)
                lineTo(9.5f * u, 14.3f * u); lineTo(10.2f * u, 11.4f * u); close()
            }
            drawPath(box, tint, style = stroke)
            drawPath(pen, tint, style = stroke)
        }
        LuxIconGlyph.SETTINGS -> {
            drawCircle(tint, 3.2f * u, pt(12f, 12f), style = stroke)
            for (i in 0 until 8) {
                val a = i * (Math.PI / 4.0)
                drawLine(tint, pt(12f + (6.6f * cos(a)).toFloat(), 12f + (6.6f * sin(a)).toFloat()),
                    pt(12f + (9.2f * cos(a)).toFloat(), 12f + (9.2f * sin(a)).toFloat()), stroke.width, StrokeCap.Round)
            }
        }
        LuxIconGlyph.THEME_SYSTEM -> {
            drawRoundRect(tint, pt(3.5f, 4.5f), Size(17f * u, 12f * u), CornerRadius(2.2f * u), style = stroke)
            drawLine(tint, pt(9f, 19.5f), pt(15f, 19.5f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(12f, 16.5f), pt(12f, 19.5f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.THEME_LIGHT -> {
            drawCircle(tint, 4.2f * u, pt(12f, 12f), style = stroke)
            for (i in 0 until 8) {
                val a = i * (Math.PI / 4.0)
                drawLine(tint, pt(12f + (7.2f * cos(a)).toFloat(), 12f + (7.2f * sin(a)).toFloat()),
                    pt(12f + (9.3f * cos(a)).toFloat(), 12f + (9.3f * sin(a)).toFloat()), stroke.width, StrokeCap.Round)
            }
        }
        LuxIconGlyph.THEME_DARK -> {
            val moon = Path().apply {
                moveTo(19.2f * u, 14.5f * u)
                cubicTo(17.8f * u, 15.1f * u, 16.2f * u, 15.3f * u, 14.6f * u, 14.8f * u)
                cubicTo(11.3f * u, 13.8f * u, 9.5f * u, 10.3f * u, 10.5f * u, 7f * u)
                cubicTo(10.8f * u, 6f * u, 11.4f * u, 5.1f * u, 12.1f * u, 4.4f * u)
                cubicTo(7.9f * u, 4.6f * u, 4.5f * u, 8.1f * u, 4.5f * u, 12.4f * u)
                cubicTo(4.5f * u, 16.8f * u, 8.1f * u, 20.4f * u, 12.5f * u, 20.4f * u)
                cubicTo(15.6f * u, 20.4f * u, 18.2f * u, 18.7f * u, 19.5f * u, 16.1f * u); close()
            }
            drawPath(moon, tint, style = stroke)
        }
        LuxIconGlyph.BACK -> drawPath(Path().apply { moveTo(15f * u, 18f * u); lineTo(9f * u, 12f * u); lineTo(15f * u, 6f * u) }, tint, style = stroke)
        LuxIconGlyph.CHEVRON_DOWN -> drawPath(Path().apply { moveTo(6f * u, 9f * u); lineTo(12f * u, 15f * u); lineTo(18f * u, 9f * u) }, tint, style = stroke)
        LuxIconGlyph.CHEVRON_RIGHT -> drawPath(Path().apply { moveTo(9f * u, 6f * u); lineTo(15f * u, 12f * u); lineTo(9f * u, 18f * u) }, tint, style = stroke)
        LuxIconGlyph.SEARCH -> {
            drawCircle(tint, 6.5f * u, pt(11f, 11f), style = stroke)
            drawLine(tint, pt(16f, 16f), pt(20f, 20f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.CLOSE -> {
            drawLine(tint, pt(6f, 6f), pt(18f, 18f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(18f, 6f), pt(6f, 18f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.PLUS -> {
            drawLine(tint, pt(12f, 5f), pt(12f, 19f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(5f, 12f), pt(19f, 12f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.CHECK -> drawPath(Path().apply { moveTo(5f * u, 12.5f * u); lineTo(9.8f * u, 17.2f * u); lineTo(19f * u, 7.5f * u) }, tint, style = stroke)
        LuxIconGlyph.REFRESH -> {
            drawArc(tint, 40f, 280f, false, pt(5f, 5f), Size(14f * u, 14f * u), style = stroke)
            drawPath(Path().apply { moveTo(19f * u, 5f * u); lineTo(19f * u, 9.5f * u); lineTo(14.5f * u, 9.5f * u) }, tint, style = stroke)
        }
        LuxIconGlyph.CLOCK -> {
            drawCircle(tint, 8.5f * u, pt(12f, 12f), style = stroke)
            drawLine(tint, pt(12f, 7.5f), pt(12f, 12f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(12f, 12f), pt(15.5f, 13.8f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.USER -> {
            drawCircle(tint, 3.6f * u, pt(12f, 8.2f), style = stroke)
            val body = Path().apply {
                moveTo(5.5f * u, 19.5f * u)
                cubicTo(5.5f * u, 15.8f * u, 8.4f * u, 14f * u, 12f * u, 14f * u)
                cubicTo(15.6f * u, 14f * u, 18.5f * u, 15.8f * u, 18.5f * u, 19.5f * u)
            }
            drawPath(body, tint, style = stroke)
        }
        LuxIconGlyph.ALERT -> {
            val tri = Path().apply { moveTo(12f * u, 4.5f * u); lineTo(19.5f * u, 18.5f * u); lineTo(4.5f * u, 18.5f * u); close() }
            drawPath(tri, tint, style = stroke)
            drawLine(tint, pt(12f, 10f), pt(12f, 14f), stroke.width, StrokeCap.Round)
            drawCircle(tint, 0.8f * u, pt(12f, 16.3f))
        }
        LuxIconGlyph.GITHUB -> {
            drawCircle(tint, 8.5f * u, pt(12f, 12f), style = stroke)
            drawLine(tint, pt(9f, 18.5f), pt(9f, 15.5f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(15f, 18.5f), pt(15f, 15.5f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(8.5f, 13f), pt(15.5f, 13f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.SIDEBAR_TOGGLE -> {
            drawRoundRect(tint, pt(3.5f, 4.5f), Size(17f * u, 15f * u), CornerRadius(2.5f * u), style = stroke)
            drawLine(tint, pt(9.5f, 4.5f), pt(9.5f, 19.5f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.HOME -> drawPath(Path().apply {
            moveTo(4f * u, 10.5f * u); lineTo(12f * u, 4f * u); lineTo(20f * u, 10.5f * u)
            lineTo(20f * u, 19.5f * u); lineTo(4f * u, 19.5f * u); close()
        }, tint, style = stroke)
        LuxIconGlyph.SLOTS -> {
            drawRoundRect(tint, pt(4f, 4f), Size(6.5f * u, 6.5f * u), CornerRadius(1.5f * u), style = stroke)
            drawRoundRect(tint, pt(13.5f, 4f), Size(6.5f * u, 6.5f * u), CornerRadius(1.5f * u), style = stroke)
            drawRoundRect(tint, pt(4f, 13.5f), Size(6.5f * u, 6.5f * u), CornerRadius(1.5f * u), style = stroke)
            drawRoundRect(tint, pt(13.5f, 13.5f), Size(6.5f * u, 6.5f * u), CornerRadius(1.5f * u), style = stroke)
        }
        LuxIconGlyph.CAMERA_QR -> {
            drawLine(tint, pt(4f, 8f), pt(4f, 4f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(4f, 4f), pt(8f, 4f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(16f, 4f), pt(20f, 4f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(20f, 4f), pt(20f, 8f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(4f, 16f), pt(4f, 20f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(4f, 20f), pt(8f, 20f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(16f, 20f), pt(20f, 20f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(20f, 20f), pt(20f, 16f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(7f, 12f), pt(17f, 12f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.KEYBOARD -> {
            drawRoundRect(tint, pt(3f, 6f), Size(18f * u, 12f * u), CornerRadius(2f * u), style = stroke)
            drawLine(tint, pt(7f, 14f), pt(17f, 14f), stroke.width, StrokeCap.Round)
            drawCircle(tint, 0.8f * u, pt(7.5f, 10f)); drawCircle(tint, 0.8f * u, pt(12f, 10f)); drawCircle(tint, 0.8f * u, pt(16.5f, 10f))
        }
        LuxIconGlyph.MIRROR_SCREEN -> {
            drawRoundRect(tint, pt(6.5f, 3.5f), Size(11f * u, 17f * u), CornerRadius(2.2f * u), style = stroke)
            drawLine(tint, pt(10.5f, 17.5f), pt(13.5f, 17.5f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.MESSAGE -> drawPath(Path().apply {
            moveTo(5f * u, 6f * u); lineTo(19f * u, 6f * u); lineTo(19f * u, 16f * u)
            lineTo(10f * u, 16f * u); lineTo(5f * u, 19.5f * u); close()
        }, tint, style = stroke)
        LuxIconGlyph.SEND -> drawPath(Path().apply {
            moveTo(4f * u, 12f * u); lineTo(20f * u, 5f * u); lineTo(16f * u, 19f * u); lineTo(11.5f * u, 13.5f * u); close()
        }, tint, style = stroke)
        LuxIconGlyph.MIC -> {
            drawRoundRect(tint, pt(9f, 4f), Size(6f * u, 10f * u), CornerRadius(3f * u), style = stroke)
            drawArc(tint, 0f, 180f, false, pt(6f, 8f), Size(12f * u, 9f * u), style = stroke)
            drawLine(tint, pt(12f, 17f), pt(12f, 20f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.PAUSE -> {
            drawLine(tint, pt(9f, 6f), pt(9f, 18f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(15f, 6f), pt(15f, 18f), stroke.width, StrokeCap.Round)
        }
        LuxIconGlyph.STOP -> drawRoundRect(tint, pt(6.5f, 6.5f), Size(11f * u, 11f * u), CornerRadius(2f * u), style = stroke)
        LuxIconGlyph.TORCH -> drawPath(Path().apply {
            moveTo(13f * u, 3f * u); lineTo(6f * u, 13f * u); lineTo(12f * u, 13f * u)
            lineTo(11f * u, 21f * u); lineTo(18f * u, 11f * u); lineTo(12f * u, 11f * u); close()
        }, tint, style = stroke)
        LuxIconGlyph.EXPAND -> {
            drawLine(tint, pt(14f, 4f), pt(20f, 4f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(20f, 4f), pt(20f, 10f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(20f, 4f), pt(13.5f, 10.5f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(10f, 20f), pt(4f, 20f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(4f, 20f), pt(4f, 14f), stroke.width, StrokeCap.Round)
            drawLine(tint, pt(4f, 20f), pt(10.5f, 13.5f), stroke.width, StrokeCap.Round)
        }
    }
}
