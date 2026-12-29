/**
 * LuxSlider.ets — Precision Stepped Slider (4-Level AI Thinking Effort Knob).
 *
 * Supports discrete labeled levels (e.g. Low / Medium / High / Maximum) with
 * keyboard/tap/drag interaction, 0.5vp track hairline, monochrome active fill,
 * and automatic RTL directionality.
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

export interface LuxSliderStop {
  readonly id: string;
  readonly label: string;
}

@Component
export struct LuxSlider {
  @Prop stops: LuxSliderStop[] = [];
  @Prop selectedIndex: number = 1;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop disabled: boolean = false;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  onSelectIndex?: (index: number, stopId: string) => void;

  private clampedIndex(): number {
    if (this.stops.length === 0) {
      return 0;
    }
    return Math.max(0, Math.min(this.stops.length - 1, this.selectedIndex));
  }

  private fillPercent(): number {
    if (this.stops.length <= 1) {
      return 0;
    }
    return (this.clampedIndex() / (this.stops.length - 1)) * 100;
  }

  private selectStop(idx: number): void {
    if (this.disabled || idx < 0 || idx >= this.stops.length) {
      return;
    }
    if (this.onSelectIndex) {
      this.onSelectIndex(idx, this.stops[idx].id);
    }
  }

  build() {
    Column({ space: LuxMetrics.space2 }) {
      // Track + stepped stop knobs
      Stack({ alignContent: this.appIsRtl ? Alignment.End : Alignment.Start }) {
        Row()
          .width('100%')
          .height(LuxMetrics.space1)
          .backgroundColor(this.palette.bgTrack)
          .borderRadius(LuxMetrics.radiusCapsule)
          .border({
            width: this.hairlineWidth,
            color: this.palette.border,
            radius: LuxMetrics.radiusCapsule
          })

        Row()
          .width(`${this.fillPercent()}%`)
          .height(LuxMetrics.space1)
          .backgroundColor(this.palette.pillActive)
          .borderRadius(LuxMetrics.radiusCapsule)

        Row() {
          ForEach(
            this.stops,
            (stop: LuxSliderStop, idx: number) => {
              Row() {
                Row()
                  .width(idx === this.clampedIndex() ? LuxMetrics.switchKnobSize : LuxMetrics.space2)
                  .height(idx === this.clampedIndex() ? LuxMetrics.switchKnobSize : LuxMetrics.space2)
                  .borderRadius(LuxMetrics.radiusCapsule)
                  .backgroundColor(
                    idx <= this.clampedIndex()
                      ? this.palette.pillActive
                      : this.palette.borderStrong
                  )
                  .border({
                    width: idx === this.clampedIndex() ? LuxMetrics.auraRingWidth : LuxMetrics.borderNone,
                    color: this.palette.bgCard,
                    radius: LuxMetrics.radiusCapsule
                  })
              }
              .width(LuxMetrics.btnXsHeight)
              .height(LuxMetrics.btnXsHeight)
              .justifyContent(FlexAlign.Center)
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.selectStop(idx);
              })
            },
            (stop: LuxSliderStop) => `${stop.id}_${stop.label}`
          )
        }
        .width('100%')
        .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .height(LuxMetrics.btnXsHeight)

      // Stop labels row
      Row() {
        ForEach(
          this.stops,
          (stop: LuxSliderStop, idx: number) => {
            Text(stop.label)
              .fontSize(LuxTypography.microSize)
              .fontWeight(idx === this.clampedIndex() ? FontWeight.Medium : FontWeight.Regular)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(
                idx === this.clampedIndex()
                  ? this.palette.textPrimary
                  : this.palette.textMuted
              )
              .onClick(() => {
                this.selectStop(idx);
              })
          },
          (stop: LuxSliderStop) => `${stop.id}_${stop.label}_lbl`
        )
      }
      .width('100%')
      .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .enabled(!this.disabled)
  }
}
