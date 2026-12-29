// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.slots

import java.util.Locale

enum class JvsLiveUpdateMode {
    IDLE,
    CONTROLLING,
    NEEDS_APPROVAL,
    PAUSED,
    HANDED_BACK
}

enum class JvsOrbState {
    IDLE,
    WAKE,
    LISTENING,
    WORKING,
    REPLYING,
    NEEDS_APPROVAL
}

data class JvsLiveUpdateState(
    val mode: JvsLiveUpdateMode = JvsLiveUpdateMode.CONTROLLING,
    val targetApp: String = "emo",
    val humanAction: String = "Drafting reply...",
    val currentStep: Int = 2,
    val totalSteps: Int = 4,
    val elapsedLabel: String = "00:14",
    val approvalSummary: String = "Send message to Lin Yue (14:00 review)",
    val expanded: Boolean = true
) {
    val progressFraction: Float
        get() = if (totalSteps <= 0) 0f else (currentStep.toFloat() / totalSteps.toFloat()).coerceIn(0f, 1f)
}

data class FlxVpnTelemetry(
    val connected: Boolean = false,
    val nodeName: String = "Tokyo · Express 01",
    val flagIconKey: String = "flag.JP",
    val latencyMs: Int = 28,
    val rxBytesPerSec: Long = 0L,
    val txBytesPerSec: Long = 0L,
    val uptimeLabel: String = "00:00:00",
    val historySamples: List<Float> = listOf(0.1f, 0.25f, 0.42f, 0.35f, 0.62f, 0.54f, 0.78f, 0.68f)
)

data class OriCandidateItem(
    val id: String,
    val text: String,
    val hint: String? = null
)

/** Pure-Kotlin formatting and state math for native business slots (JVM unit-tested). */
object LuxSlotsLogic {

    /** Formats byte rate with mandatory space between digits and unit ("0 B/s", "12.4 MB/s"). */
    fun formatByteRate(bytesPerSec: Long): String {
        val safe = bytesPerSec.coerceAtLeast(0L)
        return when {
            safe < 1024L -> "$safe B/s"
            safe < 1024L * 1024L -> String.format(Locale.US, "%.1f KB/s", safe / 1024.0)
            safe < 1024L * 1024L * 1024L -> String.format(Locale.US, "%.1f MB/s", safe / (1024.0 * 1024.0))
            else -> String.format(Locale.US, "%.2f GB/s", safe / (1024.0 * 1024.0 * 1024.0))
        }
    }

    /** Formats latency with tabular-ready spacing ("28 ms"). */
    fun formatLatency(latencyMs: Int): String = "${latencyMs.coerceAtLeast(0)} ms"

    /** 0ms human handoff transition for jvs Live Updates. */
    fun immediateTakeover(state: JvsLiveUpdateState): JvsLiveUpdateState =
        state.copy(mode = JvsLiveUpdateMode.HANDED_BACK, humanAction = "Handed back")

    fun togglePause(state: JvsLiveUpdateState): JvsLiveUpdateState = when (state.mode) {
        JvsLiveUpdateMode.CONTROLLING -> state.copy(mode = JvsLiveUpdateMode.PAUSED, humanAction = "Paused")
        JvsLiveUpdateMode.PAUSED -> state.copy(mode = JvsLiveUpdateMode.CONTROLLING, humanAction = "Running...")
        else -> state
    }

    /** Normalizes sparkline samples into [0f, 1f] avoiding division by zero on flat series. */
    fun normalizeSparkline(values: List<Float>): List<Float> {
        if (values.isEmpty()) return emptyList()
        val min = values.min()
        val max = values.max()
        val span = max - min
        if (span <= 0.0001f) return List(values.size) { 0.5f }
        return values.map { ((it - min) / span).coerceIn(0f, 1f) }
    }
}
