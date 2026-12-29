/**
 * LuxProgressBar.ets — 2vp Fine Progress Bar & Circular Quota Ring.
 *
 * Implements the 3-tier honest quota color scale:
 * - Remaining > 30%: monochrome neutral (pillActive)
 * - Remaining 11%-30%: amber warning (statusYellow)
 * - Remaining <= 10%: critical red (statusRed)
 * Always uses tabular-nums, single-line non-wrapping label (.maxLines(1).flexShrink(0)),
 * and explicit RTL directionality.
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

export function resolveQuotaColor(
  remainingPercent: number,
  palette: LuxColorPalette,
  quotaMode: boolean = true
): string {
  if (!quotaMode) {
    return palette.pillActive;
  }
  if (remainingPercent <= 10) {
    return palette.statusRed;
  }
  if (remainingPercent <= 30) {
    return palette.statusYellow;
  }
  return palette.pillActive;
}

@Component
export struct LuxProgressBar {
  @Prop percent: number = 0;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop quotaMode: boolean = false;
  @Prop label: string = '';
  @Prop valueText: string = '';
  @Prop resetHint: string = '';
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;

  private clampedPercent(): number {
    if (this.percent < 0) {
      return 0;
    }
    if (this.percent > 100) {
      return 100;
    }
    return this.percent;
  }

  private fillColor(): string {
    return resolveQuotaColor(this.clampedPercent(), this.palette, this.quotaMode);
  }

  build() {
    Row({ space: LuxMetrics.space3 }) {
      if (this.label.length > 0) {
        Text(this.label)
          .fontSize(LuxTypography.captionSize)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.palette.textSecondary)
          .maxLines(1)
          .flexShrink(0)
      }

      Stack({ alignContent: this.appIsRtl ? Alignment.End : Alignment.Start }) {
        Row()
          .width('100%')
          .height(LuxMetrics.progressBarHeight)
          .backgroundColor(this.palette.bgTrack)
          .borderRadius(LuxMetrics.radiusCapsule)

        Row()
          .width(`${this.clampedPercent()}%`)
          .height(LuxMetrics.progressBarHeight)
          .backgroundColor(this.fillColor())
          .borderRadius(LuxMetrics.radiusCapsule)
      }
      .layoutWeight(1)
      .height(LuxMetrics.space2)

      if (this.valueText.length > 0 || this.resetHint.length > 0) {
        Row({ space: LuxMetrics.space1 }) {
          if (this.valueText.length > 0) {
            Text(this.valueText)
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontFeature(LuxTypography.tabularNumsFeature)
              .fontColor(
                this.quotaMode && this.clampedPercent() <= 30
                  ? this.fillColor()
                  : this.palette.textSecondary
              )
              .maxLines(1)
          }
          if (this.resetHint.length > 0) {
            Text(this.resetHint)
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontFeature(LuxTypography.tabularNumsFeature)
              .fontColor(this.palette.textMuted)
              .maxLines(1)
          }
        }
        .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
        .justifyContent(FlexAlign.End)
        .flexShrink(0)
      }
    }
    .width('100%')
    .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
    .alignItems(VerticalAlign.Center)
  }
}

@Component
export struct LuxQuotaRing {
  @Prop remainingPercent: number = 100;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;

  build() {
    Progress({
      value: Math.max(0, Math.min(100, this.remainingPercent)),
      total: 100,
      type: ProgressType.Ring
    })
      .width(LuxMetrics.quotaRingSize)
      .height(LuxMetrics.quotaRingSize)
      .color(resolveQuotaColor(this.remainingPercent, this.palette, true))
      .backgroundColor(this.palette.bgTrack)
      .style({ strokeWidth: LuxMetrics.progressBarHeight })
  }
}
