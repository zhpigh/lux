// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import com.lux.ui.theme.LuxTheme
import dev.luxui.tokens.LuxMetrics as GenMetrics

internal sealed interface LuxMarkdownBlock {
    data class Heading(val level: Int, val text: String) : LuxMarkdownBlock
    data class Bullet(val text: String) : LuxMarkdownBlock
    data class CodeBlock(val code: String) : LuxMarkdownBlock
    data class Paragraph(val text: String) : LuxMarkdownBlock
    data object Rule : LuxMarkdownBlock
}

internal object LuxMarkdownParser {
    fun parse(markdown: String): List<LuxMarkdownBlock> {
        val out = mutableListOf<LuxMarkdownBlock>()
        val lines = markdown.replace("\r\n", "\n").split('\n')
        var inFence = false
        val codeBuf = StringBuilder()

        for (raw in lines) {
            val trimmed = raw.trim()
            if (trimmed.startsWith("```")) {
                if (inFence) {
                    out += LuxMarkdownBlock.CodeBlock(codeBuf.toString().trimEnd())
                    codeBuf.clear()
                    inFence = false
                } else {
                    inFence = true
                }
                continue
            }
            if (inFence) {
                codeBuf.append(raw).append('\n')
                continue
            }
            when {
                trimmed.isEmpty() -> Unit
                trimmed == "---" || trimmed == "***" -> out += LuxMarkdownBlock.Rule
                trimmed.startsWith("### ") -> out += LuxMarkdownBlock.Heading(3, trimmed.removePrefix("### "))
                trimmed.startsWith("## ") -> out += LuxMarkdownBlock.Heading(2, trimmed.removePrefix("## "))
                trimmed.startsWith("# ") -> out += LuxMarkdownBlock.Heading(1, trimmed.removePrefix("# "))
                trimmed.startsWith("- ") || trimmed.startsWith("* ") ->
                    out += LuxMarkdownBlock.Bullet(trimmed.drop(2))
                else -> out += LuxMarkdownBlock.Paragraph(trimmed)
            }
        }
        if (inFence && codeBuf.isNotEmpty()) {
            out += LuxMarkdownBlock.CodeBlock(codeBuf.toString().trimEnd())
        }
        return out
    }
}

/**
 * Pure Compose native Markdown renderer (zero WebView, zero external markdown library).
 * Supports headings (# / ## / ###), bullet lists, fenced code blocks, dividers, **bold**, and `inline code`.
 */
@Composable
fun LuxMarkdownView(
    markdown: String,
    modifier: Modifier = Modifier
) {
    val colors = LuxTheme.colors
    val typography = LuxTheme.typography
    val blocks = remember(markdown) { LuxMarkdownParser.parse(markdown) }
    val codeShape = RoundedCornerShape(GenMetrics.radiusSm.dp)

    Column(
        modifier = modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
    ) {
        blocks.forEach { block ->
            when (block) {
                is LuxMarkdownBlock.Heading -> {
                    val style = when (block.level) {
                        1 -> typography.pageTitle
                        2 -> typography.sectionTitle
                        else -> typography.bodyMedium
                    }
                    BasicText(
                        text = formatInlineMarkdown(block.text),
                        style = style.copy(color = colors.textPrimary)
                    )
                }
                is LuxMarkdownBlock.Bullet -> {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(LuxTheme.metrics.s2)
                    ) {
                        BasicText(
                            text = "•",
                            style = typography.bodyCompact.copy(color = colors.textMuted)
                        )
                        BasicText(
                            text = formatInlineMarkdown(block.text),
                            style = typography.bodyCompact.copy(color = colors.textSecondary),
                            modifier = Modifier.weight(1f)
                        )
                    }
                }
                is LuxMarkdownBlock.CodeBlock -> {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(codeShape)
                            .background(colors.bgCard2, codeShape)
                            .border(LuxTheme.metrics.hairline, colors.border, codeShape)
                            .padding(LuxTheme.metrics.s3)
                    ) {
                        BasicText(
                            text = block.code,
                            style = typography.mono.copy(color = colors.textPrimary)
                        )
                    }
                }
                is LuxMarkdownBlock.Paragraph -> {
                    BasicText(
                        text = formatInlineMarkdown(block.text),
                        style = typography.bodyCompact.copy(color = colors.textSecondary)
                    )
                }
                LuxMarkdownBlock.Rule -> LuxDivider()
            }
        }
    }
}

@Composable
private fun formatInlineMarkdown(text: String): AnnotatedString {
    val colors = LuxTheme.colors
    return buildAnnotatedString {
        var i = 0
        while (i < text.length) {
            when {
                text.startsWith("**", i) -> {
                    val end = text.indexOf("**", i + 2)
                    if (end > i + 2) {
                        withStyle(SpanStyle(fontWeight = FontWeight.SemiBold, color = colors.textPrimary)) {
                            append(text.substring(i + 2, end))
                        }
                        i = end + 2
                    } else {
                        append(text[i])
                        i++
                    }
                }
                text[i] == '`' -> {
                    val end = text.indexOf('`', i + 1)
                    if (end > i + 1) {
                        withStyle(
                            SpanStyle(
                                fontFamily = FontFamily.Monospace,
                                background = colors.bgCard2,
                                color = colors.textPrimary
                            )
                        ) {
                            append(" ${text.substring(i + 1, end)} ")
                        }
                        i = end + 1
                    } else {
                        append(text[i])
                        i++
                    }
                }
                else -> {
                    append(text[i])
                    i++
                }
            }
        }
    }
}
