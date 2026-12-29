/**
 * LuxBadge.ets — Compact Semantic Pill Badge & Monospace Keyboard Keycap.
 *
 * Strictly consumes Layer 0 SSOT palette & metric tokens.
 *
 * License: MIT OR Apache-2.0
 */

import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxStatusTone } from './LuxStatusDot';

@Component
export struct LuxBadge {
  @Prop label: string = '';
  @Prop tone: LuxStatusTone = 'muted';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;

  private resolveBg(): string {
    if (this.tone === 'success') {
      return this.palette.statusGreenSoft;
    }
    if (this.tone === 'info') {
      return this.palette.statusBlueSoft;
    }
    if (this.tone === 'warning') {
      return this.palette.statusYellowSoft;
    }
    if (this.tone === 'danger') {
      return this.palette.statusRedSoft;
    }
    return this.palette.bgCard2;
  }

  private resolveFg(): string {
    if (this.tone === 'success') {
      return this.palette.statusGreen;
    }
    if (this.tone === 'info') {
      return this.palette.statusBlue;
    }
    if (this.tone === 'warning') {
      return this.palette.statusYellow;
    }
    if (this.tone === 'danger') {
      return this.palette.statusRed;
    }
    return this.palette.textSecondary;
  }

  build() {
    Row() {
      Text(this.label)
        .fontSize(LuxTypography.microSize)
        .fontWeight(FontWeight.Medium)
        .fontFamily(LuxTypography.fontFamilySans)
        .fontFeature(LuxTypography.tabularNumsFeature)
        .fontColor(this.resolveFg())
        .maxLines(1)
    }
    .padding({
      top: LuxMetrics.segPadding,
      bottom: LuxMetrics.segPadding,
      left: LuxMetrics.space2,
      right: LuxMetrics.space2
    })
    .backgroundColor(this.resolveBg())
    .borderRadius(LuxMetrics.radiusCapsule)
    .border({
      width: this.tone === 'muted' || this.tone === 'idle' ? this.hairlineWidth : LuxMetrics.borderNone,
      color: this.palette.border,
      radius: LuxMetrics.radiusCapsule
    })
  }
}

@Component
export struct LuxKeycap {
  @Prop label: string = '';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;

  build() {
    Text(this.label)
      .fontSize(LuxTypography.microSize)
      .fontWeight(FontWeight.Medium)
      .fontFamily(LuxTypography.fontFamilyMono)
      .fontFeature(LuxTypography.tabularNumsFeature)
      .fontColor(this.palette.textSecondary)
      .padding({
        top: LuxMetrics.space1,
        bottom: LuxMetrics.space1,
        left: LuxMetrics.space2,
        right: LuxMetrics.space2
      })
      .backgroundColor(this.palette.bgCard2)
      .borderRadius(LuxMetrics.radiusBtnXs)
      .border({
        width: this.hairlineWidth,
        color: this.palette.border,
        radius: LuxMetrics.radiusBtnXs
      })
  }
}
