// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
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
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens
import kotlin.math.roundToInt

/**
 * Computes normalized knob X fraction in [0f, 1f] with automatic RTL mirroring.
 */
fun luxSwitchKnobFraction(checked: Boolean, isRtl: Boolean): Float {
    val ltrFraction = if (checked) 1f else 0f
    return if (isRtl) 1f - ltrFraction else ltrFraction
}

/**
 * SSOT LuxSwitch:
 * - Standard 36x20.dp (16.dp knob) or Compact 28x16.dp (12.dp knob)
 * - Dark OFF: track rgba(255,255,255,0.22) + soft gray #9A9A9A knob (never harsh white or invisible black)
 * - Dark ON: track #F5F5F5 + #0A0A0A knob
 * - Light OFF: track rgba(15,23,42,0.18) + #FFFFFF knob; Light ON: #111318 + #FFFFFF knob
 * - Full RTL mirroring via [LocalLayoutDirection]
 */
@Composable
fun LuxSwitch(
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier,
    compact: Boolean = false,
    enabled: Boolean = true
) {
    val colors = LuxTheme.colors
    val motion = LuxTheme.motion
    val isRtl = LocalLayoutDirection.current == LayoutDirection.Rtl

    val trackWidth = if (compact) LuxTokens.Switch.COMPACT_WIDTH_DP.dp else LuxTokens.Switch.STD_WIDTH_DP.dp
    val trackHeight = if (compact) LuxTokens.Switch.COMPACT_HEIGHT_DP.dp else LuxTokens.Switch.STD_HEIGHT_DP.dp
    val knobSize = if (compact) LuxTokens.Switch.COMPACT_KNOB_DP.dp else LuxTokens.Switch.STD_KNOB_DP.dp
    val inset = LuxTokens.Switch.KNOB_INSET_DP.dp

    val trackColor by animateColorAsState(
        targetValue = if (checked) colors.pillActive else colors.switchOffTrack,
        animationSpec = motion.fastTween(),
        label = "luxSwitchTrack"
    )
    val knobColor by animateColorAsState(
        targetValue = if (checked) colors.pillActiveText else colors.switchOffKnob,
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
        contentAlignment = Alignment.CenterStart
    ) {
        Box(
            modifier = Modifier
                .offset {
                    val xPx = (inset.toPx() + travelDp.toPx() * fraction).roundToInt()
                    IntOffset(xPx, 0)
                }
                .size(knobSize)
                .clip(CircleShape)
                .background(knobColor, CircleShape)
        )
    }
}
