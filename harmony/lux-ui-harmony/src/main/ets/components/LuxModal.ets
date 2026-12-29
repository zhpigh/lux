/**
 * LuxModal.ets — 100% Solid Opaque Centered Modal Dialog.
 *
 * Edge-to-edge full scrim overlay (compatible with HarmonyOS 3.5x DPR status bar).
 * Solid elevated surface (#222224 Dark / #FFFFFF Light), fixed header/footer,
 * scrollable body, compact 352vp max width on phone and 420/520vp on tablet/PC.
 *
 * License: MIT OR Apache-2.0
 */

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
  @Prop cancelLabel: string = '取消';
  @Prop confirmLabel: string = '确认';
  @Prop confirmVariant: LuxButtonVariant = 'primary';
  @Prop dismissOnBackdrop: boolean = true;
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
    return this.wide ? LuxMetrics.modalMdWidth : LuxMetrics.modalSmWidth;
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
          .constraintSize({ maxHeight: LuxMetrics.modalMdWidth })
          .scrollBar(BarState.Off)

          // Hairline divider + fixed footer
          Row()
            .width('100%')
            .height(this.hairlineWidth)
            .backgroundColor(this.palette.border)

          Row({ space: LuxMetrics.space2 }) {
            Blank()
            if (this.cancelLabel.length > 0) {
              LuxButton({
                label: this.cancelLabel,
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
            if (this.confirmLabel.length > 0) {
              LuxButton({
                label: this.confirmLabel,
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
