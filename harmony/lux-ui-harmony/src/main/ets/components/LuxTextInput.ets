/**
 * LuxTextInput.ets — Crisp Monochrome Text Input (32vp Desktop / 44vp Mobile).
 *
 * Restraint rules:
 * - Subtle 0.5vp idle hairline border (never blinding white idle outline).
 * - Soft focus ring on active focus.
 * - Zero cliché hints ("Enter to send" is strictly omitted).
 * - Inline error text below input without jarring layout shifts.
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

@Component
export struct LuxTextInput {
  @Prop value: string = '';
  @Prop placeholder: string = '';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop leadingIcon?: LuxIconName = undefined;
  @Prop errorMessage: string = '';
  @Prop mobileTouchHeight: boolean = false;
  @Prop isPassword: boolean = false;
  @Prop disabled: boolean = false;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  onValueChange?: (nextValue: string) => void;
  onSubmitValue?: (value: string) => void;

  @State private focused: boolean = false;

  private resolveBorderColor(): string {
    if (this.errorMessage.length > 0) {
      return this.palette.statusRed;
    }
    if (this.focused) {
      return this.palette.borderStrong;
    }
    return this.palette.border;
  }

  build() {
    Column({ space: LuxMetrics.space1 }) {
      Row({ space: LuxMetrics.space2 }) {
        if (this.leadingIcon !== undefined) {
          LuxIcon({
            name: this.leadingIcon,
            iconSize: LuxIconMetrics.compactIconSize,
            iconColor: this.focused ? this.palette.textPrimary : this.palette.textMuted
          })
        }

        TextInput({ text: this.value, placeholder: this.placeholder })
          .layoutWeight(1)
          .height('100%')
          .backgroundColor(this.palette.transparent)
          .fontSize(this.mobileTouchHeight ? LuxTypography.sectionTitleSize : LuxTypography.navItemSize)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.palette.textPrimary)
          .placeholderColor(this.palette.textMuted)
          .caretColor(this.palette.pillActive)
          .type(this.isPassword ? InputType.Password : InputType.Normal)
          .padding(LuxMetrics.space0)
          .enabled(!this.disabled)
          .onFocus(() => {
            this.focused = true;
          })
          .onBlur(() => {
            this.focused = false;
          })
          .onChange((nextValue: string) => {
            if (this.onValueChange) {
              this.onValueChange(nextValue);
            }
          })
          .onSubmit(() => {
            if (this.onSubmitValue) {
              this.onSubmitValue(this.value);
            }
          })
      }
      .width('100%')
      .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
      .height(this.mobileTouchHeight ? LuxMetrics.touchMinHeight : LuxMetrics.btnMdHeight)
      .padding({ left: LuxMetrics.space3, right: LuxMetrics.space3 })
      .backgroundColor(this.palette.bgInput)
      .opacity(this.disabled ? LuxHarmonyOptics.disabledLeafOpacity : LuxHarmonyOptics.solidAlpha)
      .borderRadius(LuxMetrics.radiusSm)
      .border({
        width: this.focused ? LuxMetrics.auraRingWidth : this.hairlineWidth,
        color: this.resolveBorderColor(),
        radius: LuxMetrics.radiusSm
      })
      .shadow(
        this.focused
          ? {
              radius: LuxMetrics.space2,
              color: this.palette.focusRing,
              offsetX: LuxMetrics.space0,
              offsetY: LuxMetrics.space0
            }
          : {
              radius: LuxMetrics.space0,
              color: this.palette.transparent,
              offsetX: LuxMetrics.space0,
              offsetY: LuxMetrics.space0
            }
      )

      if (this.errorMessage.length > 0) {
        Text(this.errorMessage)
          .fontSize(LuxTypography.captionSize)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.palette.statusRed)
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}
