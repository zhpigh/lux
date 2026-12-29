// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathFillType
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.withTransform
import androidx.compose.ui.graphics.vector.PathParser
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxTheme
import dev.luxui.tokens.LuxIconCatalog
import dev.luxui.tokens.LuxMetrics as GenMetrics
import dev.luxui.tokens.LuxVectorIcon
import dev.luxui.tokens.LuxVectorPath
import java.util.concurrent.ConcurrentHashMap

/** Canonical UI icon enum mapped 1:1 to generated [LuxIconCatalog] SVG vectors. */
enum class LuxIconGlyph(val catalogKey: String) {
    GENERAL("settingsGeneral"),
    AI_SPARKLE("settingsAi"),
    MCP_CLI("settingsMcp"),
    PERMISSIONS("shield"),
    OP_LOG("settingsLogs"),
    ADVANCED("settingsAdvanced"),
    ABOUT("settingsAbout"),
    FEEDBACK("feedback"),
    SETTINGS("settings"),
    THEME_SYSTEM("themeSystem"),
    THEME_LIGHT("themeLight"),
    THEME_DARK("themeDark"),
    BACK("back"),
    FORWARD("forward"),
    CHEVRON_LEFT("chevronLeft"),
    CHEVRON_RIGHT("chevronRight"),
    CHEVRON_UP("chevronUp"),
    CHEVRON_DOWN("chevronDown"),
    SEARCH("search"),
    CLOSE("close"),
    PLUS("plus"),
    MINUS("minus"),
    CHECK("check"),
    CHECK_CIRCLE("checkCircle"),
    REFRESH("refresh"),
    CLOCK("clock"),
    HISTORY("history"),
    USER("user"),
    ALERT("alertTriangle"),
    INFO("infoCircle"),
    GITHUB("thirdParty.github"),
    SIDEBAR_TOGGLE("sidebarCollapse"),
    HOME("home"),
    GLOBE("globe"),
    MESH("mesh"),
    SLOTS("layers"),
    SHIELD_VPN("shieldCheck"),
    CAMERA_QR("scan"),
    QR_CODE("qrCode"),
    KEYBOARD("keyboard"),
    MIRROR_SCREEN("phone"),
    MESSAGE("message"),
    INBOX("inbox"),
    CONTACTS("contacts"),
    SEND("send"),
    REPLY("reply"),
    MIC("mic"),
    PAUSE("pause"),
    PLAY("play"),
    STOP("stop"),
    TORCH("bolt"),
    EXPAND("expand"),
    COLLAPSE("collapse"),
    SPLIT_PANE("splitPane"),
    FILTER("filter"),
    SLIDERS("sliders"),
    COPY("copy"),
    TRASH("trash"),
    EDIT("edit"),
    MORE("more"),
    TRANSLATE("translate"),
    SPARKLES("sparkles"),
    LOCK("lock")
}

internal data class LuxViewBox(
    val minX: Float,
    val minY: Float,
    val width: Float,
    val height: Float
)

internal object LuxSvgPathCache {
    private val pathCache = ConcurrentHashMap<String, Path>()
    private val viewBoxCache = ConcurrentHashMap<String, LuxViewBox>()

    fun parsePath(d: String, evenOdd: Boolean): Path {
        val key = if (evenOdd) "eo:$d" else "nz:$d"
        return pathCache.getOrPut(key) {
            PathParser().parsePathString(d).toPath().apply {
                fillType = if (evenOdd) PathFillType.EvenOdd else PathFillType.NonZero
            }
        }
    }

    fun parseViewBox(viewBox: String): LuxViewBox = viewBoxCache.getOrPut(viewBox) {
        val parts = viewBox.trim().split(' ').mapNotNull { it.toFloatOrNull() }
        if (parts.size == 4 && parts[2] > 0f && parts[3] > 0f) {
            LuxViewBox(parts[0], parts[1], parts[2], parts[3])
        } else {
            LuxViewBox(0f, 0f, 24f, 24f)
        }
    }
}

/**
 * Draws a [LuxVectorIcon] from [LuxIconCatalog] using Compose native [PathParser] geometry.
 * Automatically handles:
 * - Arbitrary SVG `viewBox` aspect ratios (24x24 UI, 512x512 spirits, 24x16 flags)
 * - RTL horizontal mirroring when `vector.mirrorInRtl && isRtl`
 * - Multi-color per-path explicit ARGB colors (43 vector country flags)
 */
@Composable
fun LuxIcon(
    vector: LuxVectorIcon,
    modifier: Modifier = Modifier,
    size: Dp = vector.defaultSize.dp,
    tint: Color = LuxTheme.colors.textPrimary,
    strokeWidthOverride: Float? = null,
    contentDescription: String? = null
) {
    val isRtl = LocalLayoutDirection.current == LayoutDirection.Rtl
    val vb = remember(vector.viewBox) { LuxSvgPathCache.parseViewBox(vector.viewBox) }
    val compiled = remember(vector) {
        vector.paths.map { vp -> vp to LuxSvgPathCache.parsePath(vp.d, vp.evenOdd) }
    }
    val isFlag = vector.viewBox == "0 0 24 16"
    val aspect = if (vb.height > 0f) vb.width / vb.height else 1f
    val widthDp = if (aspect > 1.05f) size * aspect else size
    val heightDp = size

    val semModifier = if (contentDescription != null) {
        modifier.semantics {
            this.contentDescription = contentDescription
            this.role = Role.Image
        }
    } else {
        modifier
    }

    val flagShape = RoundedCornerShape(2.dp)
    val flagBorderModifier = if (isFlag) {
        Modifier
            .clip(flagShape)
            .border(LuxTheme.metrics.hairline, LuxTheme.colors.border, flagShape)
    } else {
        Modifier
    }

    Canvas(
        modifier = semModifier
            .size(width = widthDp, height = heightDp)
            .then(flagBorderModifier)
    ) {
        drawLuxVectorPaths(
            compiled = compiled,
            vb = vb,
            tint = tint,
            mirror = vector.mirrorInRtl && isRtl,
            strokeWidthOverride = strokeWidthOverride
        )
    }
}

/** Renders any of the 195 icons from generated [LuxIconCatalog] by canonical key. */
@Composable
fun LuxIcon(
    name: String,
    modifier: Modifier = Modifier,
    size: Dp? = null,
    tint: Color = LuxTheme.colors.textPrimary,
    strokeWidthOverride: Float? = null,
    contentDescription: String? = null
) {
    val vector = remember(name) { LuxIconCatalog.find(name) ?: LuxIconCatalog.uiLux }
    LuxIcon(
        vector = vector,
        modifier = modifier,
        size = size ?: vector.defaultSize.dp,
        tint = tint,
        strokeWidthOverride = strokeWidthOverride,
        contentDescription = contentDescription
    )
}

/** Renders a typed [LuxIconGlyph] backed by the canonical [LuxIconCatalog] SVG paths. */
@Composable
fun LuxIcon(
    glyph: LuxIconGlyph,
    modifier: Modifier = Modifier,
    size: Dp = GenMetrics.sidebarIconSize.dp,
    tint: Color = LuxTheme.colors.textPrimary,
    strokeWidth: Dp? = null,
    @Suppress("UNUSED_PARAMETER") fillMaskColor: Color = LuxTheme.colors.bgSidebar,
    contentDescription: String? = null
) {
    val vector = remember(glyph) { LuxIconCatalog.find(glyph.catalogKey) ?: LuxIconCatalog.uiLux }
    LuxIcon(
        vector = vector,
        modifier = modifier,
        size = size,
        tint = tint,
        strokeWidthOverride = strokeWidth?.value,
        contentDescription = contentDescription
    )
}

internal fun DrawScope.drawLuxVectorPaths(
    compiled: List<Pair<LuxVectorPath, Path>>,
    vb: LuxViewBox,
    tint: Color,
    mirror: Boolean,
    strokeWidthOverride: Float? = null
) {
    val scaleX = size.width / vb.width
    val scaleY = size.height / vb.height
    val uniformScale = minOf(scaleX, scaleY)
    val offsetX = (size.width - vb.width * uniformScale) * 0.5f - vb.minX * uniformScale
    val offsetY = (size.height - vb.height * uniformScale) * 0.5f - vb.minY * uniformScale

    withTransform({
        if (mirror) {
            scale(scaleX = -1f, scaleY = 1f, pivot = Offset(size.width * 0.5f, size.height * 0.5f))
        }
        translate(left = offsetX, top = offsetY)
        scale(scaleX = uniformScale, scaleY = uniformScale, pivot = Offset.Zero)
    }) {
        compiled.forEach { (vp, path) ->
            val baseColor = vp.colorArgb?.let { Color(it) } ?: tint
            val resolvedColor = if (vp.opacity < 0.999f) {
                baseColor.copy(alpha = baseColor.alpha * vp.opacity)
            } else {
                baseColor
            }
            if (vp.isFill) {
                drawPath(path = path, color = resolvedColor)
            } else {
                val sw = strokeWidthOverride ?: vp.strokeWidth.takeIf { it > 0f } ?: GenMetrics.toolbarIconStroke
                drawPath(
                    path = path,
                    color = resolvedColor,
                    style = Stroke(width = sw, cap = StrokeCap.Round, join = StrokeJoin.Round)
                )
            }
        }
    }
}
