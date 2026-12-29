// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui

import com.lux.ui.settings.LuxOpActor
import com.lux.ui.settings.LuxSettingsLogic
import com.lux.ui.settings.LuxSettingsSection
import com.lux.ui.settings.defaultLuxOpLogs
import com.lux.ui.settings.defaultLuxPermissions
import com.lux.ui.slots.JvsLiveUpdateMode
import com.lux.ui.slots.JvsLiveUpdateState
import com.lux.ui.slots.LuxSlotsLogic
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class LuxSettingsAndSlotsStateTest {

    @Test
    fun sevenUniversalSettingsSectionsExistInCanonicalOrderAcrossLocales() {
        assertEquals(7, LuxSettingsSection.entries.size)
        assertEquals(
            listOf("通用", "AI 与模型", "MCP 与 CLI", "系统权限", "操作日志", "高级", "关于"),
            LuxSettingsSection.entries.map { it.localizedLabel("zh-Hans") }
        )
        assertEquals(
            listOf("General", "AI & Models", "MCP & CLI", "System Permissions", "Operation Log", "Advanced", "About"),
            LuxSettingsSection.entries.map { it.localizedLabel("en") }
        )
        assertEquals("Follow system", LuxSettingsLogic.languageLabel("system", "en"))
        assertEquals("简体中文", LuxSettingsLogic.languageLabel("zh-CN", "en"))
        assertEquals("العربية", LuxSettingsLogic.languageLabel("ar", "en"))
    }

    @Test
    fun permissionsPinUngrantedFirstAndOpLogsFilterAndRevertCountCorrectly() {
        val sorted = LuxSettingsLogic.sortedPermissions(defaultLuxPermissions())
        assertFalse(sorted.first().granted)
        assertTrue(sorted.last().granted)

        val logs = defaultLuxOpLogs()
        val aiOnly = LuxSettingsLogic.filterOpLogs(logs, LuxOpActor.AI, "")
        assertEquals(1, aiOnly.size)
        assertEquals("op-2", aiOnly.first().id)

        val queryMatch = LuxSettingsLogic.filterOpLogs(logs, null, "dark")
        assertEquals(1, queryMatch.size)
        assertEquals("op-1", queryMatch.first().id)

        assertEquals(2, LuxSettingsLogic.timeMachineRevertCount(logs, "op-3"))
        assertEquals(0, LuxSettingsLogic.timeMachineRevertCount(logs, "op-1"))
    }

    @Test
    fun vpnFormattersAndJvsTakeoverAndSparklineNormalizationWork() {
        assertEquals("0 B/s", LuxSlotsLogic.formatByteRate(0L))
        assertEquals("512 B/s", LuxSlotsLogic.formatByteRate(512L))
        assertEquals("2.0 KB/s", LuxSlotsLogic.formatByteRate(2048L))
        assertEquals("10.0 MB/s", LuxSlotsLogic.formatByteRate(10L * 1024L * 1024L))
        assertEquals("28 ms", LuxSlotsLogic.formatLatency(28))

        val controlling = JvsLiveUpdateState(mode = JvsLiveUpdateMode.CONTROLLING, currentStep = 2, totalSteps = 4)
        assertEquals(0.5f, controlling.progressFraction, 0.001f)

        val paused = LuxSlotsLogic.togglePause(controlling)
        assertEquals(JvsLiveUpdateMode.PAUSED, paused.mode)
        val resumed = LuxSlotsLogic.togglePause(paused)
        assertEquals(JvsLiveUpdateMode.CONTROLLING, resumed.mode)

        val handedBack = LuxSlotsLogic.immediateTakeover(controlling)
        assertEquals(JvsLiveUpdateMode.HANDED_BACK, handedBack.mode)

        val norm = LuxSlotsLogic.normalizeSparkline(listOf(10f, 20f, 30f))
        assertEquals(listOf(0f, 0.5f, 1f), norm)
        val flat = LuxSlotsLogic.normalizeSparkline(listOf(5f, 5f, 5f))
        assertEquals(listOf(0.5f, 0.5f, 0.5f), flat)
        assertTrue(LuxSlotsLogic.normalizeSparkline(emptyList()).isEmpty())
    }
}
