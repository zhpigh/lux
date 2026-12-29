// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.absoluteOffset
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.AbsoluteAlignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxAndroidSpec
import com.lux.ui.theme.LuxTheme
import dev.luxui.tokens.LuxMetrics as GenMetrics
import dev.luxui.tokens.LuxSwitchTone
import kotlin.math.roundToInt

/**
 * Computes normalized knob X fraction in [0f, 1f] (0 = physical left, 1 = physical right)
 * with automatic RTL mirroring.
 */
fun luxSwitchKnobFraction(checked: Boolean, isRtl: Boolean): Float {
    val ltrFraction = if (checked) 1f else 0f
    return if (isRtl) 1f - ltrFraction else ltrFraction
}

/**
 * Dual-semantic v2 LuxSwitch:
 * - [LuxSwitchTone.MONOCHROME] (default): Dark ON #F5F5F5 / knob #0A0A0A; Light ON #111318 / knob #FFFFFF.
 * - [LuxSwitchTone.SEMANTIC_GREEN] (master service power ONLY): ON #30D158 / knob ALWAYS #FFFFFF.
 * - Full RTL mirroring via [LocalLayoutDirection] and absolute pixel travel (zero double-flip).
 */
@Composable
fun LuxSwitch(
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier,
    tone: LuxSwitchTone = LuxSwitchTone.MONOCHROME,
    compact: Boolean = false,
    enabled: Boolean = true
) {
    val colors = LuxTheme.colors
    val motion = LuxTheme.motion
    val isRtl = LocalLayoutDirection.current == LayoutDirection.Rtl

    val trackWidth = if (compact) GenMetrics.switchCompactWidth.dp else GenMetrics.switchWidth.dp
    val trackHeight = if (compact) GenMetrics.switchCompactHeight.dp else GenMetrics.switchHeight.dp
    val knobSize = if (compact) GenMetrics.switchCompactKnob.dp else GenMetrics.switchKnob.dp
    val inset = LuxAndroidSpec.KNOB_INSET_DP.dp

    val targetTrack = when (tone) {
        LuxSwitchTone.MONOCHROME -> if (checked) colors.switchMonoOnTrack else colors.switchMonoOffTrack
        LuxSwitchTone.SEMANTIC_GREEN -> if (checked) colors.switchGreenOnTrack else colors.switchGreenOffTrack
    }
    val targetKnob = when (tone) {
        LuxSwitchTone.MONOCHROME -> if (checked) colors.switchMonoOnKnob else colors.switchMonoOffKnob
        LuxSwitchTone.SEMANTIC_GREEN -> if (checked) colors.switchGreenOnKnob else colors.switchGreenOffKnob
    }

    val trackColor by animateColorAsState(
        targetValue = targetTrack,
        animationSpec = motion.fastTween(),
        label = "luxSwitchTrack"
    )
    val knobColor by animateColorAsState(
        targetValue = targetKnob,
        animationSpec = motion.fastTween(),
        label = "luxSwitchKnob"
    )
    val fraction by animateFloatAsState(
        targetValue = luxSwitchKnobFraction(checked = checked, isRtl = isRtl),
        animationSpec = motion.crispSpring(),
        label = "luxSwitchTravel"
    )

    val interactionSource = remember { MutableInteractionSource() }
    val travelDp = trackWidth - knobSize - inset * 2

    Box(
        modifier = modifier
            .size(width = trackWidth, height = trackHeight)
            .alpha(if (enabled) 1f else 0.45f)
            .clip(CircleShape)
            .background(trackColor, CircleShape)
            .semantics {
                role = Role.Switch
                stateDescription = if (checked) "On" else "Off"
            }
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                enabled = enabled
            ) { onCheckedChange(!checked) },
        contentAlignment = AbsoluteAlignment.CenterLeft
    ) {
        Box(
            modifier = Modifier
                .absoluteOffset {
                    val xPx = (inset.toPx() + travelDp.toPx() * fraction).roundToInt()
                    IntOffset(xPx, 0)
                }
                .size(knobSize)
                .clip(CircleShape)
                .background(knobColor, CircleShape)
        )
    }
}
