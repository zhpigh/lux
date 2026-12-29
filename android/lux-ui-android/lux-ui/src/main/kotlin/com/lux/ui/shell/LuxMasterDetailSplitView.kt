// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.shell

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxTheme

/**
 * Built-in Tablet Master-Detail SplitView container:
 * - Active side-by-side at >= 900.dp ([LuxShellMath.supportsMasterDetail]) with draggable divider,
 *   double-tap reset, and automatic RTL column mirroring + drag delta inversion.
 * - Below 900.dp renders [detail] when [showDetailOnCompact] is true, otherwise [master].
 */
@Composable
fun LuxMasterDetailSplitView(
    master: @Composable () -> Unit,
    detail: @Composable () -> Unit,
    modifier: Modifier = Modifier,
    defaultMasterWidthDp: Float = 340f,
    minMasterWidthDp: Float = 260f,
    maxMasterWidthDp: Float = 480f,
    showDetailOnCompact: Boolean = false
) {
    val colors = LuxTheme.colors
    val density = LocalDensity.current
    val isRtl = LocalLayoutDirection.current == LayoutDirection.Rtl

    var masterWidthDp by remember { mutableFloatStateOf(defaultMasterWidthDp) }
    var dragging by remember { mutableStateOf(false) }

    BoxWithConstraints(
        modifier = modifier
            .fillMaxSize()
            .background(colors.bgCanvas)
    ) {
        if (LuxShellMath.supportsMasterDetail(maxWidth.value)) {
            Row(modifier = Modifier.fillMaxSize()) {
                Box(
                    modifier = Modifier
                        .width(masterWidthDp.dp)
                        .fillMaxHeight()
                        .background(colors.bgCanvas)
                ) {
                    master()
                }

                LuxSidebarResizer(
                    active = dragging,
                    onDragStart = { dragging = true },
                    onDragEnd = { dragging = false },
                    onDoubleTap = { masterWidthDp = defaultMasterWidthDp },
                    onDragDeltaPx = { deltaPx ->
                        val deltaDp = with(density) { deltaPx.toDp().value }
                        masterWidthDp = LuxShellMath.applyMasterDetailDrag(
                            currentMasterWidthDp = masterWidthDp,
                            dragDeltaDp = deltaDp,
                            isRtl = isRtl,
                            minDp = minMasterWidthDp,
                            maxDp = maxMasterWidthDp
                        )
                    }
                )

                Box(
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxHeight()
                        .background(colors.bgCanvas)
                ) {
                    detail()
                }
            }
        } else {
            Box(modifier = Modifier.fillMaxSize()) {
                if (showDetailOnCompact) detail() else master()
            }
        }
    }
}
