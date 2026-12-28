/**
 * LuxCard.ets — Crisp Surface Card with 0.5vp Hairline & Dark Top Catchlight.
 *
 * Dark: #161616 + 0.5vp rgba(255,255,255,0.11) border + top 0.5vp catchlight.
 * Light: #FFFFFF + 0.5vp rgba(15,23,42,0.095) border + micro elevation shadow.
 *
 * License: MIT OR Apache-2.0
 */

import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics
} from '../tokens/LuxTokens';

@Component
export struct LuxCard {
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop cardPadding: number = LuxMetrics.space4;
  @Prop cardRadius: number = LuxMetrics.radiusMd;
  @Prop elevated: boolean = false;
  @BuilderParam content: () => void = this.defaultContent;

  @Builder
  private defaultContent() {
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Column() {
        this.content()
      }
      .width('100%')
      .padding(this.cardPadding)
      .alignItems(HorizontalAlign.Start)

      // Precision 0.5vp top-edge hardware catchlight (visible in dark mode via palette token)
      Row()
        .width('100%')
        .height(this.hairlineWidth)
        .backgroundColor(this.palette.cardCatchlight)
        .hitTestBehavior(HitTestMode.None)
    }
    .width('100%')
    .backgroundColor(this.elevated ? this.palette.bgElevated : this.palette.bgCard)
    .opacity(LuxHarmonyOptics.solidAlpha)
    .borderRadius(this.cardRadius)
    .clip(true)
    .border({
      width: this.hairlineWidth,
      color: this.elevated ? this.palette.borderStrong : this.palette.border,
      radius: this.cardRadius
    })
    .shadow({
      radius: this.elevated ? LuxMetrics.space4 : LuxMetrics.space1,
      color: this.elevated ? this.palette.overlayShadow : this.palette.cardShadow,
      offsetX: LuxMetrics.space0,
      offsetY: this.elevated ? LuxMetrics.space2 : LuxMetrics.hairlineWidth
    })
  }
}
