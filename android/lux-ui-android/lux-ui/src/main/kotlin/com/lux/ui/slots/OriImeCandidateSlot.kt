// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.slots

import android.content.Context
import android.content.Intent
import android.provider.Settings
import android.view.inputmethod.InputMethodManager
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.unit.dp
import com.lux.ui.components.LuxButton
import com.lux.ui.components.LuxButtonSize
import com.lux.ui.components.LuxButtonVariant
import com.lux.ui.components.LuxDivider
import com.lux.ui.components.LuxIconButton
import com.lux.ui.components.LuxIconGlyph
import com.lux.ui.components.LuxStatusDot
import com.lux.ui.components.LuxStatusTone
import com.lux.ui.theme.LuxTheme
import com.lux.ui.tokens.LuxTokens

/**
 * Native Android InputMethodManager bridge for checking and enabling the "ori" IME.
 */
object OriInputMethodBridge {
    fun isImeEnabled(context: Context, packageName: String = context.packageName): Boolean {
        val imm = context.getSystemService(Context.INPUT_METHOD_SERVICE) as? InputMethodManager
            ?: return false
        return imm.enabledInputMethodList.any { it.packageName == packageName }
    }

    fun openImeSettingsIntent(): Intent = Intent(Settings.ACTION_INPUT_METHOD_SETTINGS)
}

/**
 * Exclusive Business Slot 5/8 (ori): InputMethodService candidate strip & onboarding guide bar.
 * Pure monochrome strip (0.5.dp top hairline, zero Material purple), voice input trigger,
 * and clean single-step guide when ori is not yet active in system IME settings.
 */
@Composable
fun OriImeCandidateSlot(
    imeEnabled: Boolean,
    composingText: String,
    candidates: List<OriCandidateItem>,
    onCommitCandidate: (OriCandidateItem) -> Unit,
    onVoiceInput: () -> Unit,
    onOpenImeSettings: () -> Unit,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val shape = RoundedCornerShape(LuxTokens.Radii.MD_DP.dp)

    Column(
        modifier = modifier
            .fillMaxWidth()
            .clip(shape)
            .background(colors.bgCard, shape)
            .border(LuxTheme.metrics.hairline, colors.border, shape)
    ) {
        if (!imeEnabled) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(LuxTokens.Heights.IME_GUIDE_DP.dp)
                    .padding(horizontal = LuxTheme.metrics.s3),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
            ) {
                LuxStatusDot(tone = LuxStatusTone.WARNING)
                BasicText(
                    text = "在系统输入法中启用 ori 即可全场景使用",
                    style = typography.caption.copy(color = colors.textSecondary),
                    modifier = Modifier.weight(1f)
                )
                LuxButton(
                    text = "前往启用",
                    size = LuxButtonSize.XS,
                    variant = LuxButtonVariant.PRIMARY,
                    onClick = onOpenImeSettings
                )
            }
            LuxDivider()
        }

        // Candidate bar
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .height(LuxTokens.Heights.IME_BAR_DP.dp)
                .padding(horizontal = LuxTheme.metrics.s2),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
        ) {
            if (composingText.isNotEmpty()) {
                BasicText(
                    text = composingText,
                    style = typography.captionMedium.copy(color = colors.textMuted),
                    modifier = Modifier.padding(horizontal = LuxTheme.metrics.s1)
                )
                LuxDivider(vertical = true, modifier = Modifier.height(LuxTokens.Icons.NAV_DP.dp))
            }

            LazyRow(
                modifier = Modifier.weight(1f),
                contentPadding = PaddingValues(horizontal = LuxTheme.metrics.s1),
                horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s1),
                verticalAlignment = Alignment.CenterVertically
            ) {
                itemsIndexed(candidates, key = { _, item -> item.id }) { index, item ->
                    val isTop = index == 0
                    val pillShape = RoundedCornerShape(LuxTokens.Radii.XS_DP.dp)
                    Box(
                        modifier = Modifier
                            .clip(pillShape)
                            .background(
                                if (isTop) colors.navActive else colors.bgCard,
                                pillShape
                            )
                            .clickable { onCommitCandidate(item) }
                            .padding(
                                horizontal = LuxTokens.Spacing.S2_5_DP.dp,
                                vertical = LuxTokens.Spacing.S1_DP.dp
                            ),
                        contentAlignment = Alignment.Center
                    ) {
                        BasicText(
                            text = item.text,
                            style = typography.bodyCompact.copy(
                                color = if (isTop) colors.textPrimary else colors.textSecondary
                            )
                        )
                    }
                }
            }

            LuxIconButton(
                glyph = LuxIconGlyph.MIC,
                contentDescription = "语音输入",
                outlined = false,
                onClick = onVoiceInput
            )
        }
    }
}
