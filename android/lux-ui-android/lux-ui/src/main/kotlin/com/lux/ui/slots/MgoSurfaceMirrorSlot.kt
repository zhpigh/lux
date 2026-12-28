// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.slots

import android.graphics.PixelFormat
import android.view.MotionEvent
import android.view.Surface
import android.view.SurfaceHolder
import android.view.SurfaceView
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView
import com.lux.ui.components.LuxBadge
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxNumericText
import com.lux.ui.components.LuxStatusDot
import com.lux.ui.components.LuxStatusTone
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

@Immutable
data class MgoMirrorTelemetry(
    val deviceName: String = "Pixel 9 Pro",
    val resolutionLabel: String = "1080×2400",
    val fps: Int = 120,
    val bitrateMbps: Float = 8.4f,
    val latencyMs: Int = 11,
    val streaming: Boolean = true
)

/**
 * Hardware Surface binding contract for mgo MediaCodec / HardwareBuffer decoder output.
 */
interface MgoSurfaceSink {
    fun onSurfaceAvailable(surface: Surface, width: Int, height: Int)
    fun onSurfaceChanged(surface: Surface, width: Int, height: Int) {}
    fun onSurfaceDestroyed() {}
    fun onPointerEvent(action: Int, normX: Float, normY: Float) {}
}

/**
 * Exclusive Business Slot 1/8 (mgo): Native Android SurfaceView hardware video mirror slot.
 * Zero WebView / zero canvas software copy: binds directly to SurfaceHolder for MediaCodec output.
 */
@Composable
fun MgoSurfaceMirrorSlot(
    telemetry: MgoMirrorTelemetry,
    modifier: Modifier = Modifier,
    aspectRatio: Float = 9f / 16f,
    surfaceSink: MgoSurfaceSink? = null,
    onToggleFullscreen: (() -> Unit)? = null
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val shape = RoundedCornerShape(LuxTokens.Radii.MD_DP.dp)

    Column(
        modifier = modifier
            .fillMaxWidth()
            .clip(shape)
            .background(colors.bgCard, shape)
            .border(LuxTheme.metrics.hairline, colors.border, shape)
            .padding(LuxTheme.metrics.s3),
        verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
            ) {
                LuxStatusDot(
                    tone = if (telemetry.streaming) LuxStatusTone.SUCCESS else LuxStatusTone.NEUTRAL
                )
                BasicText(
                    text = telemetry.deviceName,
                    style = typography.bodyMedium.copy(color = colors.textPrimary)
                )
                LuxNumericText(
                    text = "${telemetry.fps} fps · ${LuxSlotsLogic.formatLatency(telemetry.latencyMs)}",
                    style = typography.numericCaption.copy(color = colors.textSecondary)
                )
            }
            if (onToggleFullscreen != null) {
                LuxButton(
                    text = "全屏",
                    size = LuxButtonSize.XS,
                    variant = LuxButtonVariant.SECONDARY,
                    leadingIcon = LuxIconGlyph.EXPAND,
                    onClick = onToggleFullscreen
                )
            }
        }

        // Hardware SurfaceView container (pure OLED black backing, zero fake bezel chrome)
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = LuxTokens.Heights.MIRROR_MIN_DP.dp)
                .aspectRatio(aspectRatio.coerceIn(0.4f, 2.2f))
                .clip(RoundedCornerShape(LuxTokens.Radii.SM_DP.dp))
                .background(colors.oledBlack),
            contentAlignment = Alignment.BottomEnd
        ) {
            AndroidView(
                modifier = Modifier.fillMaxSize(),
                factory = { context ->
                    SurfaceView(context).apply {
                        holder.setFormat(PixelFormat.RGBA_8888)
                        holder.addCallback(object : SurfaceHolder.Callback {
                            override fun surfaceCreated(holder: SurfaceHolder) {
                                surfaceSink?.onSurfaceAvailable(holder.surface, width, height)
                            }

                            override fun surfaceChanged(
                                holder: SurfaceHolder,
                                format: Int,
                                width: Int,
                                height: Int
                            ) {
                                surfaceSink?.onSurfaceChanged(holder.surface, width, height)
                            }

                            override fun surfaceDestroyed(holder: SurfaceHolder) {
                                surfaceSink?.onSurfaceDestroyed()
                            }
                        })
                        setOnTouchListener { view, event ->
                            if (view.width > 0 && view.height > 0 && surfaceSink != null) {
                                val nx = (event.x / view.width).coerceIn(0f, 1f)
                                val ny = (event.y / view.height).coerceIn(0f, 1f)
                                surfaceSink.onPointerEvent(event.actionMasked, nx, ny)
                            }
                            event.actionMasked == MotionEvent.ACTION_DOWN
                        }
                    }
                }
            )

            // Subtle corner resolution pill
            LuxBadge(
                text = "${telemetry.resolutionLabel} · ${"%.1f".format(telemetry.bitrateMbps)} Mbps",
                modifier = Modifier.padding(LuxTheme.metrics.s2)
            )
        }
    }
}
