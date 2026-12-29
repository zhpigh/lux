/**
 * LuxSegmentedControl.ets — Unified 28vp Segmented Control (SSOT Locked).
 *
 * Exact geometry locked to unified-component-metrics-ssot.md:
 * - Outer track height: 28vp, padding: 2vp, gap: 2vp, radius: 7vp.
 * - Outer track border: 0.5vp subtle hairline (segOuterBorder).
 * - Active thumb border: 0vp (borderNone), radius: 5vp, fill: segThumb (#2A2A2A / #FFFFFF).
 * - 120Hz critically damped spring transition (stiffness 420, damping 34).
 *
 * License: MIT OR Apache-2.0
 */

import curves from '@ohos.curves';
import { LUX_IS_RTL_KEY } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxIconMetrics,
  LuxMetrics,
  LuxMotion,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxIcon, LuxIconName } from './LuxIcon';

export interface LuxSegmentOption {
  readonly id: string;
  readonly label: string;
  readonly icon?: LuxIconName;
  readonly accessibilityLabel?: string;
}

@Component
export struct LuxSegmentedControl {
  @Prop options: LuxSegmentOption[] = [];
  @Prop selectedId: string = '';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop fullWidth: boolean = false;
  @Prop iconOnly: boolean = false;
  @Prop reducedMotion: boolean = false;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  onSelect?: (id: string) => void;

  private handleSelect(id: string): void {
    if (id === this.selectedId) {
      return;
    }
    const springCurve = curves.springCurve(
      0,
      LuxMotion.springMass,
      LuxMotion.springStiffness,
      LuxMotion.springDamping
    );
    if (this.reducedMotion) {
      if (this.onSelect) {
        this.onSelect(id);
      }
      return;
    }
    animateTo(
      {
        duration: LuxMotion.durationNormalMs,
        curve: springCurve
      },
      () => {
        if (this.onSelect) {
          this.onSelect(id);
        }
      }
    );
  }

  build() {
    Row({ space: LuxMetrics.segGap }) {
      ForEach(
        this.options,
        (option: LuxSegmentOption) => {
          Row({ space: LuxMetrics.space1 }) {
            if (option.icon !== undefined) {
              LuxIcon({
                name: option.icon,
                iconSize: LuxIconMetrics.compactIconSize,
                iconColor: option.id === this.selectedId
                  ? this.palette.textPrimary
                  : this.palette.textMuted
              })
            }
            if (!this.iconOnly && option.label.length > 0) {
              Text(option.label)
                .fontSize(LuxTypography.captionSize)
                .fontWeight(FontWeight.Medium)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(
                  option.id === this.selectedId
                    ? this.palette.textPrimary
                    : this.palette.textMuted
                )
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
          }
          .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
          .height('100%')
          .layoutWeight(this.fullWidth ? 1 : 0)
          .padding({
            left: this.iconOnly ? LuxMetrics.space0 : LuxMetrics.btnSmPadX,
            right: this.iconOnly ? LuxMetrics.space0 : LuxMetrics.btnSmPadX
          })
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .backgroundColor(
            option.id === this.selectedId
              ? this.palette.segThumb
              : this.palette.transparent
          )
          .borderRadius(LuxMetrics.radiusThumb)
          .border({
            width: LuxMetrics.segThumbBorderWidth,
            color: this.palette.transparent
          })
          .shadow(
            option.id === this.selectedId
              ? {
                  radius: LuxMetrics.space1,
                  color: this.palette.segThumbShadow,
                  offsetX: LuxMetrics.space0,
                  offsetY: LuxMetrics.hairlineWidth
                }
              : {
                  radius: LuxMetrics.space0,
                  color: this.palette.transparent,
                  offsetX: LuxMetrics.space0,
                  offsetY: LuxMetrics.space0
                }
          )
          .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.98 })
          .accessibilityText(option.accessibilityLabel ?? option.label)
          .onClick(() => {
            this.handleSelect(option.id);
          })
        },
        (option: LuxSegmentOption) => `${option.id}_${option.label}_${option.accessibilityLabel ?? ''}`
      )
    }
    .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
    .width(this.fullWidth ? '100%' : 'auto')
    .height(LuxMetrics.segHeight)
    .padding(LuxMetrics.segPadding)
    .backgroundColor(this.palette.bgTrack)
    .opacity(LuxHarmonyOptics.solidAlpha)
    .borderRadius(LuxMetrics.radiusControl)
    .border({
      width: LuxMetrics.segOuterBorderWidth,
      color: this.palette.segOuterBorder,
      radius: LuxMetrics.radiusControl
    })
  }
}
