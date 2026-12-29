/**
 * LuxButton.ets — Monochrome Strategy-B Button with 24/28/32/36/44vp Height Ladder.
 *
 * Variants: primary | secondary | ghost | destructive
 * Sizes: xs (24vp) | sm (28vp) | md (32vp) | lg (36vp) | mobile (44vp)
 * Features: 0ms ArkUI .stateStyles + .clickEffect, Zero-CLS loading state.
 *
 * License: MIT OR Apache-2.0
 */

import { LUX_IS_RTL_KEY } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxIcon, LuxIconName } from './LuxIcon';

export type LuxButtonVariant = 'primary' | 'secondary' | 'ghost' | 'destructive';
export type LuxButtonSize = 'xs' | 'sm' | 'md' | 'lg' | 'mobile';

@Component
export struct LuxButton {
  @Prop label: string = '';
  @Prop variant: LuxButtonVariant = 'secondary';
  @Prop buttonSize: LuxButtonSize = 'md';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop icon?: LuxIconName = undefined;
  @Prop iconOnly: boolean = false;
  @Prop fullWidth: boolean = false;
  @Prop disabled: boolean = false;
  @Prop loading: boolean = false;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  onAction?: () => void;

  @State private isHovered: boolean = false;
  @State private isPressed: boolean = false;

  private resolveHeight(): number {
    if (this.buttonSize === 'xs') {
      return LuxMetrics.btnXsHeight;
    }
    if (this.buttonSize === 'sm') {
      return LuxMetrics.controlSmHeight;
    }
    if (this.buttonSize === 'lg') {
      return LuxMetrics.navItemHeight;
    }
    if (this.buttonSize === 'mobile') {
      return LuxMetrics.touchMinHeight;
    }
    return LuxMetrics.btnMdHeight;
  }

  private resolveRadius(): number {
    if (this.buttonSize === 'xs') {
      return LuxMetrics.radiusBtnXs;
    }
    if (this.buttonSize === 'mobile') {
      return LuxMetrics.radiusSm;
    }
    return LuxMetrics.radiusControl;
  }

  private resolveFontSize(): number {
    if (this.buttonSize === 'xs') {
      return LuxTypography.btnXsSize;
    }
    if (this.buttonSize === 'sm') {
      return LuxTypography.captionSize;
    }
    if (this.buttonSize === 'lg' || this.buttonSize === 'mobile') {
      return LuxTypography.bodySize;
    }
    return LuxTypography.btnMdSize;
  }

  private resolveHorizontalPadding(): number {
    if (this.iconOnly) {
      return LuxMetrics.space0;
    }
    if (this.buttonSize === 'xs') {
      return LuxMetrics.btnXsPadX;
    }
    if (this.buttonSize === 'sm') {
      return LuxMetrics.btnSmPadX;
    }
    return LuxMetrics.btnMdPadX;
  }

  private resolveBackground(): string {
    if (this.variant === 'primary') {
      return this.palette.pillActive;
    }
    if (this.variant === 'destructive') {
      return this.isHovered || this.isPressed
        ? this.palette.statusRed
        : this.palette.statusRedSoft;
    }
    if (this.variant === 'ghost') {
      return this.isPressed
        ? this.palette.navActive
        : (this.isHovered ? this.palette.navHover : this.palette.transparent);
    }
    return this.isHovered || this.isPressed
      ? this.palette.bgHoverSurface
      : this.palette.bgCard2;
  }

  private resolveForeground(): string {
    if (this.disabled) {
      return this.palette.textDisabled;
    }
    if (this.variant === 'primary') {
      return this.palette.pillActiveText;
    }
    if (this.variant === 'destructive') {
      return this.isHovered || this.isPressed
        ? this.palette.pillActiveText
        : this.palette.statusRed;
    }
    return this.palette.textPrimary;
  }

  private resolveBorderWidth(): number {
    if (this.variant === 'secondary') {
      return this.hairlineWidth;
    }
    return LuxMetrics.borderNone;
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Row({ space: LuxMetrics.space1 }) {
        if (this.icon !== undefined) {
          LuxIcon({
            name: this.icon,
            iconSize: this.buttonSize === 'xs'
              ? LuxIconMetrics.backIconSize
              : LuxIconMetrics.compactIconSize,
            iconColor: this.resolveForeground()
          })
        }
        if (!this.iconOnly && this.label.length > 0) {
          Text(this.label)
            .fontSize(this.resolveFontSize())
            .fontWeight(this.variant === 'primary' ? FontWeight.Medium : FontWeight.Regular)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.resolveForeground())
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .opacity(this.loading ? 0 : LuxHarmonyOptics.solidAlpha)
      .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)

      if (this.loading) {
        LoadingProgress()
          .width(LuxIconMetrics.compactIconSize)
          .height(LuxIconMetrics.compactIconSize)
          .color(this.resolveForeground())
      }
    }
    .height(this.resolveHeight())
    .width(this.iconOnly ? this.resolveHeight() : (this.fullWidth ? '100%' : 'auto'))
    .padding({
      left: this.resolveHorizontalPadding(),
      right: this.resolveHorizontalPadding()
    })
    .backgroundColor(this.resolveBackground())
    .borderRadius(this.resolveRadius())
    .border({
      width: this.resolveBorderWidth(),
      color: this.isHovered ? this.palette.borderStrong : this.palette.border,
      radius: this.resolveRadius()
    })
    .opacity(this.disabled ? LuxHarmonyOptics.disabledLeafOpacity : LuxHarmonyOptics.solidAlpha)
    .enabled(!this.disabled && !this.loading)
    .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
    .onHover((hovering: boolean) => {
      this.isHovered = hovering;
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.isPressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.isPressed = false;
      }
    })
    .onClick(() => {
      if (!this.disabled && !this.loading && this.onAction) {
        this.onAction();
      }
    })
  }
}
