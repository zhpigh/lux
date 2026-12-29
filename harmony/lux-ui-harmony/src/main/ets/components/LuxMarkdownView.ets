/**
 * LuxMarkdownView.ets — Clean Pure ArkUI Structured Markdown Renderer.
 *
 * Parses headings (# / ## / ###), unordered bullets (- / *), blockquotes (>),
 * horizontal rules (---), fenced monospace code blocks (```), and body paragraphs
 * with zero WebView dependencies.
 *
 * License: MIT OR Apache-2.0
 */

import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';

type MdBlockKind = 'h1' | 'h2' | 'h3' | 'bullet' | 'quote' | 'code' | 'divider' | 'paragraph';

interface MdBlock {
  readonly id: string;
  readonly kind: MdBlockKind;
  readonly text: string;
}

function parseMarkdownBlocks(source: string): MdBlock[] {
  const lines: string[] = source.split('\n');
  const blocks: MdBlock[] = [];
  let inCode: boolean = false;
  let codeLines: string[] = [];
  let seq: number = 0;

  for (let i = 0; i < lines.length; i++) {
    const raw: string = lines[i];
    const trimmed: string = raw.trim();

    if (trimmed.startsWith('```')) {
      if (inCode) {
        blocks.push({ id: `md_${seq++}`, kind: 'code', text: codeLines.join('\n') });
        codeLines = [];
        inCode = false;
      } else {
        inCode = true;
      }
      continue;
    }

    if (inCode) {
      codeLines.push(raw);
      continue;
    }

    if (trimmed.length === 0) {
      continue;
    }
    if (trimmed === '---' || trimmed === '***') {
      blocks.push({ id: `md_${seq++}`, kind: 'divider', text: '' });
    } else if (trimmed.startsWith('### ')) {
      blocks.push({ id: `md_${seq++}`, kind: 'h3', text: trimmed.substring(4) });
    } else if (trimmed.startsWith('## ')) {
      blocks.push({ id: `md_${seq++}`, kind: 'h2', text: trimmed.substring(3) });
    } else if (trimmed.startsWith('# ')) {
      blocks.push({ id: `md_${seq++}`, kind: 'h1', text: trimmed.substring(2) });
    } else if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
      blocks.push({ id: `md_${seq++}`, kind: 'bullet', text: trimmed.substring(2) });
    } else if (trimmed.startsWith('> ')) {
      blocks.push({ id: `md_${seq++}`, kind: 'quote', text: trimmed.substring(2) });
    } else {
      blocks.push({ id: `md_${seq++}`, kind: 'paragraph', text: trimmed });
    }
  }

  if (inCode && codeLines.length > 0) {
    blocks.push({ id: `md_${seq++}`, kind: 'code', text: codeLines.join('\n') });
  }
  return blocks;
}

@Component
export struct LuxMarkdownView {
  @Prop markdown: string = '';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;

  build() {
    Column({ space: LuxMetrics.space2 }) {
      ForEach(
        parseMarkdownBlocks(this.markdown),
        (block: MdBlock) => {
          if (block.kind === 'h1') {
            Text(block.text)
              .fontSize(LuxTypography.pageTitleSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
          } else if (block.kind === 'h2') {
            Text(block.text)
              .fontSize(LuxTypography.sectionTitleSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
          } else if (block.kind === 'h3') {
            Text(block.text)
              .fontSize(LuxTypography.bodySize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
          } else if (block.kind === 'bullet') {
            Row({ space: LuxMetrics.space2 }) {
              Row()
                .width(LuxMetrics.space1)
                .height(LuxMetrics.space1)
                .borderRadius(LuxMetrics.radiusCapsule)
                .backgroundColor(this.palette.textMuted)
                .margin({ top: LuxMetrics.space2 })
              Text(block.text)
                .fontSize(LuxTypography.navItemSize)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textSecondary)
                .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
          } else if (block.kind === 'quote') {
            Row({ space: LuxMetrics.space3 }) {
              Row()
                .width(LuxMetrics.progressBarHeight)
                .height(LuxTypography.lineHeightBody)
                .backgroundColor(this.palette.borderStrong)
                .borderRadius(LuxMetrics.radiusCapsule)
              Text(block.text)
                .fontSize(LuxTypography.navItemSize)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textSecondary)
                .layoutWeight(1)
            }
            .width('100%')
            .padding({ top: LuxMetrics.space1, bottom: LuxMetrics.space1 })
          } else if (block.kind === 'code') {
            Text(block.text)
              .width('100%')
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilyMono)
              .fontColor(this.palette.textPrimary)
              .padding(LuxMetrics.space3)
              .backgroundColor(this.palette.bgTrack)
              .borderRadius(LuxMetrics.radiusSm)
              .border({
                width: this.hairlineWidth,
                color: this.palette.border,
                radius: LuxMetrics.radiusSm
              })
          } else if (block.kind === 'divider') {
            Row()
              .width('100%')
              .height(this.hairlineWidth)
              .backgroundColor(this.palette.border)
              .margin({ top: LuxMetrics.space1, bottom: LuxMetrics.space1 })
          } else {
            Text(block.text)
              .fontSize(LuxTypography.navItemSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textSecondary)
          }
        },
        (block: MdBlock) => block.id
      )
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}
