// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.slots

import android.content.Context
import android.view.SurfaceView
import android.view.View
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxIconButton
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxMetrics as GenMetrics
import dev.luxui.tokens.LuxMotion as GenMotion

fun interface LuxCameraHostFactory {
    fun createPreviewView(context: Context): View
}

/** Exclusive Business Slot 3/8 (flx / mgo / emo): Native CameraX QR / Pairing Scanner Slot. */
@Composable
fun LuxCameraQrSlot(
    hasCameraPermission: Boolean,
    torchEnabled: Boolean,
    hintText: String,
    onRequestPermission: () -> Unit,
    onToggleTorch: () -> Unit,
    onPickFromGallery: () -> Unit,
    modifier: Modifier = Modifier,
    cameraHostFactory: LuxCameraHostFactory = LuxCameraHostFactory { ctx -> SurfaceView(ctx) }
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val reducedMotion = LuxTheme.motion.reducedMotion
    val shape = RoundedCornerShape(GenMetrics.radiusMd.dp)

    val scanFraction = if (hasCameraPermission && !reducedMotion) {
        val transition = rememberInfiniteTransition(label = "luxQrScan")
        val f by transition.animateFloat(
            initialValue = 0.15f,
            targetValue = 0.85f,
            animationSpec = infiniteRepeatable(
                animation = tween(durationMillis = GenMotion.orbWorkingSpinMs),
                repeatMode = RepeatMode.Reverse
            ),
            label = "luxQrLine"
        )
        f
    } else {
        0.5f
    }

    Column(
        modifier = modifier
            .fillMaxWidth()
            .clip(shape)
            .background(colors.bgCard, shape)
            .border(LuxTheme.metrics.hairline, colors.border, shape)
            .padding(LuxTheme.metrics.s3),
        verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s3)
    ) {
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(LuxAndroidSpec.SCANNER_MIN_DP.dp)
                .clip(RoundedCornerShape(GenMetrics.radiusSm.dp))
                .background(colors.oledBlack),
            contentAlignment = Alignment.Center
        ) {
            if (hasCameraPermission) {
                AndroidView(
                    factory = { ctx -> cameraHostFactory.createPreviewView(ctx) },
                    modifier = Modifier.fillMaxSize()
                )
                Canvas(modifier = Modifier.fillMaxSize()) {
                    val boxSize = size.minDimension * 0.62f
                    val left = (size.width - boxSize) / 2f
                    val top = (size.height - boxSize) / 2f
                    val right = left + boxSize
                    val bottom = top + boxSize
                    val corner = boxSize * 0.16f
                    val sw = LuxAndroidSpec.SCAN_CORNER_DP.dp.toPx()
                    val strokeColor = colors.islandTextPrimary

                    drawLine(strokeColor, Offset(left, top), Offset(left + corner, top), sw, StrokeCap.Round)
                    drawLine(strokeColor, Offset(left, top), Offset(left, top + corner), sw, StrokeCap.Round)
                    drawLine(strokeColor, Offset(right, top), Offset(right - corner, top), sw, StrokeCap.Round)
                    drawLine(strokeColor, Offset(right, top), Offset(right, top + corner), sw, StrokeCap.Round)
                    drawLine(strokeColor, Offset(left, bottom), Offset(left + corner, bottom), sw, StrokeCap.Round)
                    drawLine(strokeColor, Offset(left, bottom), Offset(left, bottom - corner), sw, StrokeCap.Round)
                    drawLine(strokeColor, Offset(right, bottom), Offset(right - corner, bottom), sw, StrokeCap.Round)
                    drawLine(strokeColor, Offset(right, bottom), Offset(right, bottom - corner), sw, StrokeCap.Round)

                    val lineY = top + boxSize * scanFraction
                    drawLine(
                        color = colors.islandTextSecondary,
                        start = Offset(left + corner * 0.5f, lineY),
                        end = Offset(right - corner * 0.5f, lineY),
                        strokeWidth = GenMetrics.hairline2x.dp.toPx() * 2f,
                        cap = StrokeCap.Round
                    )
                }
            } else {
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2),
                    modifier = Modifier.padding(LuxTheme.metrics.s4)
                ) {
                    BasicText(
                        text = luxString("settingsPermissions"),
                        style = typography.bodyCompact.copy(color = colors.islandTextPrimary)
                    )
                    LuxButton(
                        text = luxString("permOpenSystemSettings"),
                        size = LuxButtonSize.SM,
                        variant = LuxButtonVariant.PRIMARY,
                        onClick = onRequestPermission
                    )
                }
            }
        }

        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            BasicText(
                text = hintText,
                style = typography.caption.copy(color = colors.textSecondary),
                modifier = Modifier.weight(1f)
            )
            Row(horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)) {
                LuxIconButton(
                    glyph = LuxIconGlyph.TORCH,
                    contentDescription = if (torchEnabled) luxString("close") else luxString("apply"),
                    onClick = onToggleTorch
                )
                LuxButton(
                    text = luxString("advImportSnapshot"),
                    size = LuxButtonSize.SM,
                    variant = LuxButtonVariant.SECONDARY,
                    onClick = onPickFromGallery
                )
            }
        }
    }
}
