/**
 * LuxMarkdownView.ets — Clean Pure ArkUI Structured Markdown Renderer.
 *
 * Parses headings (# / ## / ###), unordered bullets (- / *), blockquotes (>),
 * horizontal rules (---), fenced monospace code blocks (```), and body paragraphs
 * reactively in build() with content-inclusive ForEach keys and explicit RTL alignment.
 *
 * License: MIT OR Apache-2.0
 */

import { LUX_IS_RTL_KEY } from '../tokens/LuxLocale';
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
        const codeTxt: string = codeLines.join('\n');
        blocks.push({ id: `${seq++}_code_${codeTxt}`, kind: 'code', text: codeTxt });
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
      blocks.push({ id: `${seq++}_div`, kind: 'divider', text: '' });
    } else if (trimmed.startsWith('### ')) {
      const txt: string = trimmed.substring(4);
      blocks.push({ id: `${seq++}_h3_${txt}`, kind: 'h3', text: txt });
    } else if (trimmed.startsWith('## ')) {
      const txt: string = trimmed.substring(3);
      blocks.push({ id: `${seq++}_h2_${txt}`, kind: 'h2', text: txt });
    } else if (trimmed.startsWith('# ')) {
      const txt: string = trimmed.substring(2);
      blocks.push({ id: `${seq++}_h1_${txt}`, kind: 'h1', text: txt });
    } else if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
      const txt: string = trimmed.substring(2);
      blocks.push({ id: `${seq++}_li_${txt}`, kind: 'bullet', text: txt });
    } else if (trimmed.startsWith('> ')) {
      const txt: string = trimmed.substring(2);
      blocks.push({ id: `${seq++}_qt_${txt}`, kind: 'quote', text: txt });
    } else {
      blocks.push({ id: `${seq++}_p_${trimmed}`, kind: 'paragraph', text: trimmed });
    }
  }

  if (inCode && codeLines.length > 0) {
    const codeTxt: string = codeLines.join('\n');
    blocks.push({ id: `${seq++}_code_${codeTxt}`, kind: 'code', text: codeTxt });
  }
  return blocks;
}

@Component
export struct LuxMarkdownView {
  @Prop markdown: string = '';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;

  build() {
    Column({ space: LuxMetrics.space2 }) {
      ForEach(
        parseMarkdownBlocks(this.markdown),
        (block: MdBlock) => {
          if (block.kind === 'h1') {
            Text(block.text)
              .width('100%')
              .textAlign(TextAlign.Start)
              .fontSize(LuxTypography.pageTitleSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
          } else if (block.kind === 'h2') {
            Text(block.text)
              .width('100%')
              .textAlign(TextAlign.Start)
              .fontSize(LuxTypography.sectionTitleSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
          } else if (block.kind === 'h3') {
            Text(block.text)
              .width('100%')
              .textAlign(TextAlign.Start)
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
                .textAlign(TextAlign.Start)
                .fontSize(LuxTypography.navItemSize)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textSecondary)
                .layoutWeight(1)
            }
            .width('100%')
            .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
            .alignItems(VerticalAlign.Top)
          } else if (block.kind === 'quote') {
            Row({ space: LuxMetrics.space3 }) {
              Row()
                .width(LuxMetrics.progressBarHeight)
                .height(LuxTypography.lineHeightBody)
                .backgroundColor(this.palette.borderStrong)
                .borderRadius(LuxMetrics.radiusCapsule)
              Text(block.text)
                .textAlign(TextAlign.Start)
                .fontSize(LuxTypography.navItemSize)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textSecondary)
                .layoutWeight(1)
            }
            .width('100%')
            .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
            .padding({ top: LuxMetrics.space1, bottom: LuxMetrics.space1 })
          } else if (block.kind === 'code') {
            Text(block.text)
              .width('100%')
              .textAlign(TextAlign.Start)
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
              .width('100%')
              .textAlign(TextAlign.Start)
              .fontSize(LuxTypography.navItemSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textSecondary)
          }
        },
        (block: MdBlock, idx: number) => `${idx}_${block.id}`
      )
    }
    .width('100%')
    .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
    .alignItems(HorizontalAlign.Start)
  }
}
