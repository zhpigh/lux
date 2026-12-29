// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.showcase

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import com.lux.ui.slots.EmoChannelSummary
import com.lux.ui.slots.EmoMessageFlowSlot
import com.lux.ui.slots.EmoMessageItem
import com.lux.ui.slots.FlxVpnRateSlot
import com.lux.ui.slots.FlxVpnTelemetry
import com.lux.ui.slots.JvsFloatingOrb
import com.lux.ui.slots.JvsLiveUpdateCapsuleSlot
import com.lux.ui.slots.JvsLiveUpdateMode
import com.lux.ui.slots.JvsLiveUpdateState
import com.lux.ui.slots.JvsOrbState
import com.lux.ui.slots.LuxCameraQrSlot
import com.lux.ui.slots.LuxSlotsLogic
import com.lux.ui.slots.MgoMirrorTelemetry
import com.lux.ui.slots.MgoSurfaceMirrorSlot
import com.lux.ui.slots.NeoFocusCardItem
import com.lux.ui.slots.NeoSparklineFocusSlot
import com.lux.ui.slots.OriCandidateItem
import com.lux.ui.slots.OriImeCandidateSlot
import com.lux.ui.slots.SenNativeHostGlowSlot
import com.lux.ui.theme.LuxTheme
import com.lux.ui.theme.luxString
import dev.luxui.tokens.LuxIconCatalog

/** Interactive showcase of all 8 exclusive native business slots across the 7 apps. */
@Composable
fun LuxSlotsShowcase(
    onShowToast: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val locale = LuxTheme.locale

    var jvsState by remember { mutableStateOf(JvsLiveUpdateState()) }
    var orbState by remember { mutableStateOf(JvsOrbState.WORKING) }
    var vpnState by remember {
        mutableStateOf(
            FlxVpnTelemetry(
                connected = true,
                rxBytesPerSec = 14_820_000L,
                txBytesPerSec = 2_140_000L,
                uptimeLabel = "01:18:42"
            )
        )
    }
    var cameraGranted by remember { mutableStateOf(true) }
    var torchOn by remember { mutableStateOf(false) }
    var senGlow by remember { mutableStateOf(true) }
    var emoChannel by remember { mutableStateOf("ch1") }
    var emoDraft by remember { mutableStateOf("") }
    var neoIndex by remember { mutableIntStateOf(0) }

    val neoCards = remember {
        listOf(
            NeoFocusCardItem(
                id = "n1",
                title = "lux-ui v2.0",
                author = "Sovereign Suite",
                summary = "Pure native optical design tokens, ${LuxIconCatalog.TOTAL_COUNT} SVG vectors, and 120Hz springs.",
                metricLabel = "Weekly installs",
                metricValue = "12,480",
                sparkline = listOf(12f, 18f, 15f, 24f, 29f, 34f, 41f)
            ),
            NeoFocusCardItem(
                id = "n2",
                title = "Local Translate",
                author = "Open Craft",
                summary = "On-device dictionary and instant selection with zero cloud upload.",
                metricLabel = "Active nodes",
                metricValue = "3,920",
                sparkline = listOf(8f, 10f, 14f, 12f, 19f, 22f, 27f)
            )
        )
    }

    Column(
        modifier = modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(LuxTheme.metrics.s4),
        verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s4)
    ) {
        JvsLiveUpdateCapsuleSlot(
            state = jvsState,
            onToggleExpand = { jvsState = jvsState.copy(expanded = !jvsState.expanded) },
            onPauseResume = { jvsState = LuxSlotsLogic.togglePause(jvsState) },
            onTakeover = {
                jvsState = LuxSlotsLogic.immediateTakeover(jvsState)
                onShowToast(locale.str("wristTakeover"))
            },
            onReject = { jvsState = jvsState.copy(mode = JvsLiveUpdateMode.CONTROLLING) },
            onApprove = {
                jvsState = jvsState.copy(mode = JvsLiveUpdateMode.CONTROLLING)
                onShowToast(locale.str("wristApprove"))
            }
        )

        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            BasicText(
                text = "jvs · ${luxString("aiAssistant")}",
                style = typography.caption.copy(color = colors.textSecondary)
            )
            JvsFloatingOrb(
                state = orbState,
                onClick = {
                    val all = JvsOrbState.entries
                    orbState = all[(orbState.ordinal + 1) % all.size]
                }
            )
        }

        FlxVpnRateSlot(
            telemetry = vpnState,
            onToggleConnection = {
                vpnState = vpnState.copy(
                    connected = !vpnState.connected,
                    rxBytesPerSec = if (vpnState.connected) 0L else 14_820_000L,
                    txBytesPerSec = if (vpnState.connected) 0L else 2_140_000L
                )
            }
        )

        OriImeCandidateSlot(
            imeEnabled = false,
            composingText = "lux",
            candidates = listOf(
                OriCandidateItem("1", "lux-ui"),
                OriCandidateItem("2", "compose"),
                OriCandidateItem("3", "vector")
            ),
            onCommitCandidate = { onShowToast(it.text) },
            onVoiceInput = { onShowToast(locale.str("aiAssistant")) },
            onOpenImeSettings = { onShowToast(locale.str("permOpenSystemSettings")) }
        )

        SenNativeHostGlowSlot(
            title = "sen · Reader",
            urlDisplay = "docs.local/lux-optics",
            aiGlowActive = senGlow,
            onToggleAiGlow = { senGlow = !senGlow }
        ) {
            BasicText(
                text = luxString("aboutPrivacy"),
                style = typography.bodyCompact.copy(color = colors.textSecondary)
            )
        }

        EmoMessageFlowSlot(
            channels = listOf(
                EmoChannelSummary("ch1", "Lin Yue", "14:00 design review ready", 2, "thirdParty.feishu"),
                EmoChannelSummary("ch2", "Design Sync", "0.5dp hairlines verified", 0, "thirdParty.slack")
            ),
            selectedChannelId = emoChannel,
            messages = listOf(
                EmoMessageItem("m1", "Lin Yue", "14:28", "14:00 design review ready"),
                EmoMessageItem("m2", "Me", "14:29", "Android Compose v2 is ready", fromSelf = true)
            ),
            draftText = emoDraft,
            contextSummary = luxString("aboutPrivacy"),
            onSelectChannel = { emoChannel = it },
            onDraftChange = { emoDraft = it },
            onSendMessage = {
                onShowToast(locale.str("done"))
                emoDraft = ""
            }
        )

        NeoSparklineFocusSlot(
            card = neoCards[neoIndex],
            currentIndex = neoIndex,
            totalCount = neoCards.size,
            onPrevious = { if (neoIndex > 0) neoIndex -= 1 },
            onNext = { if (neoIndex < neoCards.lastIndex) neoIndex += 1 },
            onPrimaryAction = { onShowToast(it.title) }
        )

        MgoSurfaceMirrorSlot(
            telemetry = MgoMirrorTelemetry(),
            aspectRatio = 16f / 9f,
            onToggleFullscreen = { onShowToast(locale.str("more")) }
        )

        LuxCameraQrSlot(
            hasCameraPermission = cameraGranted,
            torchEnabled = torchOn,
            hintText = luxString("tvScanToPair"),
            onRequestPermission = { cameraGranted = true },
            onToggleTorch = { torchOn = !torchOn },
            onPickFromGallery = { onShowToast(locale.str("advImportSnapshot")) }
        )
    }
}
