/**
 * LuxModal.ets — 100% Solid Opaque Centered Modal & 540vp Tablet Form Sheet.
 *
 * Modes:
 * - Compact mobile (`compactMobile`): 352vp max width
 * - Default desktop (`sm`): 460vp width (`LuxMetrics.modalSmWidth`)
 * - Wide (`wide`): 520vp width (`LuxMetrics.modalMdWidth`)
 * - Tablet Form Sheet (`formSheet`): 540vp centered form sheet (`LuxMetrics.tabletFormSheetWidth`)
 *
 * License: MIT OR Apache-2.0
 */

import { LUX_IS_RTL_KEY, LUX_LOCALE_CODE_KEY, luxStr } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxTypography,
  LuxZIndex
} from '../tokens/LuxTokens';
import { LuxButton, LuxButtonVariant } from './LuxButton';

@Component
export struct LuxModal {
  @Prop visible: boolean = false;
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop compactMobile: boolean = false;
  @Prop wide: boolean = false;
  @Prop formSheet: boolean = false;
  @Prop cancelLabel?: string = undefined;
  @Prop confirmLabel?: string = undefined;
  @Prop confirmVariant: LuxButtonVariant = 'primary';
  @Prop dismissOnBackdrop: boolean = true;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  @BuilderParam body: () => void = this.defaultBody;
  onCancel?: () => void;
  onConfirm?: () => void;

  @Builder
  private defaultBody() {
  }

  private resolveModalWidth(): number {
    if (this.compactMobile) {
      return LuxMetrics.mobileModalMaxWidth;
    }
    if (this.formSheet) {
      return LuxMetrics.tabletFormSheetWidth;
    }
    return this.wide ? LuxMetrics.modalMdWidth : LuxMetrics.modalSmWidth;
  }

  private resolvedCancelLabel(): string {
    if (this.cancelLabel !== undefined) {
      return this.cancelLabel;
    }
    return luxStr(this.appLocale, 'cancel');
  }

  private resolvedConfirmLabel(): string {
    if (this.confirmLabel !== undefined) {
      return this.confirmLabel;
    }
    return luxStr(this.appLocale, 'confirm');
  }

  build() {
    if (this.visible) {
      Stack({ alignContent: Alignment.Center }) {
        // Edge-to-edge full scrim
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor(this.palette.bgScrim)
          .onClick(() => {
            if (this.dismissOnBackdrop && this.onCancel) {
              this.onCancel();
            }
          })

        // 100% solid opaque elevated modal card
        Column() {
          // Fixed header
          Row({ space: LuxMetrics.space2 }) {
            Column({ space: LuxMetrics.space1 }) {
              Text(this.title)
                .fontSize(LuxTypography.sectionTitleSize)
                .fontWeight(FontWeight.Medium)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textPrimary)
              if (this.subtitle.length > 0) {
                Text(this.subtitle)
                  .fontSize(LuxTypography.captionSize)
                  .fontFamily(LuxTypography.fontFamilySans)
                  .fontColor(this.palette.textSecondary)
              }
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            LuxButton({
              icon: 'close',
              iconOnly: true,
              variant: 'ghost',
              buttonSize: 'md',
              palette: this.palette,
              onAction: () => {
                if (this.onCancel) {
                  this.onCancel();
                }
              }
            })
          }
          .width('100%')
          .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
          .padding({
            top: LuxMetrics.space5,
            left: LuxMetrics.space6,
            right: LuxMetrics.space5,
            bottom: LuxMetrics.space3
          })

          // Scrollable content body
          Scroll() {
            Column() {
              this.body()
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding({
              top: LuxMetrics.space2,
              left: LuxMetrics.space6,
              right: LuxMetrics.space6,
              bottom: LuxMetrics.space5
            })
          }
          .align(Alignment.TopStart)
          .constraintSize({ maxHeight: this.formSheet ? LuxMetrics.tabletFormSheetWidth : LuxMetrics.modalMdWidth })
          .scrollBar(BarState.Off)

          // Hairline divider + fixed footer
          Row()
            .width('100%')
            .height(this.hairlineWidth)
            .backgroundColor(this.palette.border)

          Row({ space: LuxMetrics.space2 }) {
            Blank()
            if (this.resolvedCancelLabel().length > 0) {
              LuxButton({
                label: this.resolvedCancelLabel(),
                variant: 'secondary',
                buttonSize: 'md',
                palette: this.palette,
                hairlineWidth: this.hairlineWidth,
                onAction: () => {
                  if (this.onCancel) {
                    this.onCancel();
                  }
                }
              })
            }
            if (this.resolvedConfirmLabel().length > 0) {
              LuxButton({
                label: this.resolvedConfirmLabel(),
                variant: this.confirmVariant,
                buttonSize: 'md',
                palette: this.palette,
                hairlineWidth: this.hairlineWidth,
                onAction: () => {
                  if (this.onConfirm) {
                    this.onConfirm();
                  }
                }
              })
            }
          }
          .width('100%')
          .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
          .padding({
            top: LuxMetrics.space4,
            left: LuxMetrics.space6,
            right: LuxMetrics.space6,
            bottom: LuxMetrics.space4
          })
        }
        .width(this.resolveModalWidth())
        .constraintSize({ maxWidth: '92%' })
        .backgroundColor(this.palette.bgElevated)
        .opacity(LuxHarmonyOptics.solidAlpha)
        .borderRadius(LuxMetrics.radiusLg)
        .clip(true)
        .border({
          width: this.hairlineWidth,
          color: this.palette.borderStrong,
          radius: LuxMetrics.radiusLg
        })
        .shadow({
          radius: LuxMetrics.space8,
          color: this.palette.overlayShadow,
          offsetX: LuxMetrics.space0,
          offsetY: LuxMetrics.space4
        })
      }
      .width('100%')
      .height('100%')
      .zIndex(LuxZIndex.modal)
    }
  }
}
