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

/** Interactive showcase of all 8 exclusive native business slots across the 7 apps. */
@Composable
fun LuxSlotsShowcase(
    onShowToast: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography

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
                title = "lux-ui 原生组件库",
                author = "Sovereign Suite",
                summary = "零 WebView、纯原生多端同源视觉光学体系，支持 120Hz 紧致弹簧动效。",
                metricLabel = "本周安装趋势",
                metricValue = "12,480",
                sparkline = listOf(12f, 18f, 15f, 24f, 29f, 34f, 41f)
            ),
            NeoFocusCardItem(
                id = "n2",
                title = "极简离线翻译器",
                author = "Open Craft",
                summary = "本地词典优先，毫秒级划词响应，不上传任何原文内容。",
                metricLabel = "活跃节点",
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
        BasicText(
            text = "7 端原生业务槽位",
            style = typography.pageTitle.copy(color = colors.textPrimary)
        )

        // 1. jvs Live Updates + 6-state Floating Orb
        JvsLiveUpdateCapsuleSlot(
            state = jvsState,
            onToggleExpand = { jvsState = jvsState.copy(expanded = !jvsState.expanded) },
            onPauseResume = { jvsState = LuxSlotsLogic.togglePause(jvsState) },
            onTakeover = {
                jvsState = LuxSlotsLogic.immediateTakeover(jvsState)
                onShowToast("已 0ms 交还操控权")
            },
            onReject = { jvsState = jvsState.copy(mode = JvsLiveUpdateMode.CONTROLLING) },
            onApprove = {
                jvsState = jvsState.copy(mode = JvsLiveUpdateMode.CONTROLLING)
                onShowToast("已确认执行")
            }
        )
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            BasicText(
                text = "jvs 边角悬浮助手 (点击循环 6 态)",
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

        // 2. flx VpnService Live Rate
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

        // 3. ori InputMethodService Candidate & Guide
        OriImeCandidateSlot(
            imeEnabled = false,
            composingText = "nihao",
            candidates = listOf(
                OriCandidateItem("1", "你好"),
                OriCandidateItem("2", "拟好"),
                OriCandidateItem("3", "霓虹")
            ),
            onCommitCandidate = { onShowToast("已上屏：${it.text}") },
            onVoiceInput = { onShowToast("开始语音输入") },
            onOpenImeSettings = { onShowToast("前往系统输入法设置") }
        )

        // 4. sen Native Host + 3-Layer AI Glow
        SenNativeHostGlowSlot(
            title = "技术文档纯净阅读",
            urlDisplay = "docs.local/lux-optics",
            aiGlowActive = senGlow,
            onToggleAiGlow = { senGlow = !senGlow }
        ) {
            BasicText(
                text = "原生内容宿主区域 · AI 活跃时呈现三层极克制光学微光",
                style = typography.bodyCompact.copy(color = colors.textSecondary)
            )
        }

        // 5. emo Adaptive 3-pane / single-stack Message Flow
        EmoMessageFlowSlot(
            channels = listOf(
                EmoChannelSummary("ch1", "林悦", "周四 14:00 评审可直接演示", 2),
                EmoChannelSummary("ch2", "设计同步", "已拉齐 0.5dp 发丝线")
            ),
            selectedChannelId = emoChannel,
            messages = listOf(
                EmoMessageItem("m1", "林悦", "14:28", "周四 14:00 评审可直接演示"),
                EmoMessageItem("m2", "我", "14:29", "收到，Android Compose 端已就绪", fromSelf = true)
            ),
            draftText = emoDraft,
            contextSummary = "最近约定：周四 14:00 评审演示；偏好简短直接沟通。",
            onSelectChannel = { emoChannel = it },
            onDraftChange = { emoDraft = it },
            onSendMessage = {
                onShowToast("已发送：$emoDraft")
                emoDraft = ""
            }
        )

        // 6. neo Sparkline + Focus Single-Card Stream
        NeoSparklineFocusSlot(
            card = neoCards[neoIndex],
            currentIndex = neoIndex,
            totalCount = neoCards.size,
            onPrevious = { if (neoIndex > 0) neoIndex -= 1 },
            onNext = { if (neoIndex < neoCards.lastIndex) neoIndex += 1 },
            onPrimaryAction = { onShowToast("开始安装：${it.title}") }
        )

        // 7. mgo Hardware SurfaceView Video Mirror
        MgoSurfaceMirrorSlot(
            telemetry = MgoMirrorTelemetry(),
            aspectRatio = 16f / 9f,
            onToggleFullscreen = { onShowToast("切换镜像全屏") }
        )

        // 8. flx / mgo / emo CameraX QR Scanner
        LuxCameraQrSlot(
            hasCameraPermission = cameraGranted,
            torchEnabled = torchOn,
            hintText = "将二维码置于取景框内自动识别",
            onRequestPermission = { cameraGranted = true },
            onToggleTorch = { torchOn = !torchOn },
            onPickFromGallery = { onShowToast("打开系统相册识别") }
        )
    }
}
