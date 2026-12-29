/**
 * LuxFilterBar.ets — Horizontal Monochrome Filter Pill Bar.
 *
 * Used across Operation Log, Node Lists, and Inbox Triage views.
 * Scrollable horizontally on compact screens with tabular-nums item counters.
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

export interface LuxFilterOption {
  readonly id: string;
  readonly label: string;
  readonly count?: number;
}

@Component
export struct LuxFilterBar {
  @Prop options: LuxFilterOption[] = [];
  @Prop selectedId: string = '';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  onSelect?: (id: string) => void;

  build() {
    Scroll() {
      Row({ space: LuxMetrics.space2 }) {
        ForEach(
          this.options,
          (opt: LuxFilterOption) => {
            Row({ space: LuxMetrics.space1 }) {
              Text(opt.label)
                .fontSize(LuxTypography.captionSize)
                .fontWeight(opt.id === this.selectedId ? FontWeight.Medium : FontWeight.Regular)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(
                  opt.id === this.selectedId
                    ? this.palette.pillActiveText
                    : this.palette.textSecondary
                )

              if (opt.count !== undefined) {
                Text(`${opt.count}`)
                  .fontSize(LuxTypography.microSize)
                  .fontFamily(LuxTypography.fontFamilyMono)
                  .fontFeature(LuxTypography.tabularNumsFeature)
                  .fontColor(
                    opt.id === this.selectedId
                      ? this.palette.pillActiveText
                      : this.palette.textMuted
                  )
              }
            }
            .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
            .height(LuxMetrics.controlSmHeight)
            .padding({ left: LuxMetrics.space3, right: LuxMetrics.space3 })
            .backgroundColor(
              opt.id === this.selectedId
                ? this.palette.pillActive
                : this.palette.bgCard2
            )
            .borderRadius(LuxMetrics.radiusCapsule)
            .border({
              width: opt.id === this.selectedId ? LuxMetrics.borderNone : this.hairlineWidth,
              color: this.palette.border,
              radius: LuxMetrics.radiusCapsule
            })
            .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
            .onClick(() => {
              if (this.onSelect) {
                this.onSelect(opt.id);
              }
            })
          },
          (opt: LuxFilterOption) => `${opt.id}_${opt.label}_${opt.count !== undefined ? opt.count : ''}`
        )
      }
      .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
      .alignItems(VerticalAlign.Center)
    }
    .align(Alignment.TopStart)
    .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
  }
}
