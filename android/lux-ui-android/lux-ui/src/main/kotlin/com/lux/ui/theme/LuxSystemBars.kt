// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.theme

import android.app.Activity
import android.content.Context
import android.content.ContextWrapper
import android.graphics.Color
import android.os.Build
import android.view.Window
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.ui.platform.LocalView
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat

/**
 * Applies monochrome edge-to-edge system bar appearance via [WindowInsetsControllerCompat]
 * so status bar and navigation bar icons stay crisp dark in Light mode and crisp light in Dark mode.
 */
@Suppress("DEPRECATION")
fun applyLuxSystemBars(
    window: Window,
    isDark: Boolean,
    hideNavigationBar: Boolean = false
) {
    WindowCompat.setDecorFitsSystemWindows(window, false)
    window.statusBarColor = Color.TRANSPARENT
    window.navigationBarColor = Color.TRANSPARENT
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
        window.isNavigationBarContrastEnforced = false
        window.isStatusBarContrastEnforced = false
    }
    val applyAppearance = {
        val controller = WindowInsetsControllerCompat(window, window.decorView)
        controller.isAppearanceLightStatusBars = !isDark
        controller.isAppearanceLightNavigationBars = !isDark
        if (hideNavigationBar) {
            controller.systemBarsBehavior =
                WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            controller.hide(WindowInsetsCompat.Type.navigationBars())
        } else {
            controller.show(WindowInsetsCompat.Type.navigationBars())
        }
    }
    applyAppearance()
    window.decorView.post { applyAppearance() }
}

private tailrec fun Context.findActivity(): Activity? = when (this) {
    is Activity -> this
    is ContextWrapper -> baseContext.findActivity()
    else -> null
}

/** Composable side-effect keeping Android system status/navigation bar icon polarity synced with [isDark]. */
@Composable
fun LuxSystemBarsEffect(
    isDark: Boolean,
    hideNavigationBar: Boolean = false
) {
    val view = LocalView.current
    val window = view.context.findActivity()?.window ?: return
    SideEffect {
        applyLuxSystemBars(window, isDark, hideNavigationBar)
    }
    LaunchedEffect(window, isDark, hideNavigationBar) {
        applyLuxSystemBars(window, isDark, hideNavigationBar)
    }
}
