// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/** Unified 24x24 monochrome icon set matching Lux SSOT line weights. */
enum class LuxIconGlyph {
    GENERAL,
    AI_SPARKLE,
    MCP_CLI,
    PERMISSIONS,
    OP_LOG,
    ADVANCED,
    ABOUT,
    FEEDBACK,
    SETTINGS,
    THEME_SYSTEM,
    THEME_LIGHT,
    THEME_DARK,
    BACK,
    CHEVRON_DOWN,
    CHEVRON_RIGHT,
    SEARCH,
    CLOSE,
    PLUS,
    CHECK,
    REFRESH,
    CLOCK,
    USER,
    ALERT,
    GITHUB,
    SIDEBAR_TOGGLE,
    HOME,
    SLOTS,
    SHIELD_VPN,
    CAMERA_QR,
    KEYBOARD,
    MIRROR_SCREEN,
    MESSAGE,
    SEND,
    MIC,
    PAUSE,
    STOP,
    TORCH,
    EXPAND
}

@Composable
fun LuxIcon(
    glyph: LuxIconGlyph,
    modifier: Modifier = Modifier,
    size: Dp = LuxTokens.Icons.NAV_DP.dp,
    tint: Color = LuxTheme.colors.textPrimary,
    strokeWidth: Dp = defaultStrokeFor(glyph),
    fillMaskColor: Color = LuxTheme.colors.bgSidebar,
    contentDescription: String? = null
) {
    val semModifier = if (contentDescription != null) {
        modifier.semantics {
            this.contentDescription = contentDescription
            this.role = Role.Image
        }
    } else {
        modifier
    }

    Canvas(modifier = semModifier.size(size)) {
        val u = this.size.minDimension / 24f
        val sw = strokeWidth.toPx()
        val stroke = Stroke(width = sw, cap = StrokeCap.Round, join = StrokeJoin.Round)
        drawLuxGlyph(glyph, u, tint, fillMaskColor, stroke)
    }
}

private fun defaultStrokeFor(glyph: LuxIconGlyph): Dp = when (glyph) {
    LuxIconGlyph.FEEDBACK -> LuxTokens.Icons.STROKE_FEEDBACK_DP.dp
    LuxIconGlyph.BACK -> LuxTokens.Icons.STROKE_BACK_DP.dp
    LuxIconGlyph.GENERAL,
    LuxIconGlyph.AI_SPARKLE,
    LuxIconGlyph.MCP_CLI,
    LuxIconGlyph.PERMISSIONS,
    LuxIconGlyph.OP_LOG,
    LuxIconGlyph.ADVANCED,
    LuxIconGlyph.ABOUT -> LuxTokens.Icons.STROKE_SETTINGS_DP.dp
    else -> LuxTokens.Icons.STROKE_UI_DP.dp
}
