/**
 * LuxSheet.ets — Adaptive Bottom Sheet (Phone) & Side Drawer (Tablet / PC 2in1).
 *
 * Phone: 20vp top corners, 36x4vp drag handle, swipe-to-dismiss PanGesture.
 * Tablet / PC 2in1: 420vp solid opaque right-aligned drawer with 0.5vp edge hairline.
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
import { LuxButton } from './LuxButton';

export type LuxSheetPlacement = 'bottom' | 'right';

@Component
export struct LuxSheet {
  @Prop visible: boolean = false;
  @Prop title: string = '';
  @Prop placement: LuxSheetPlacement = 'bottom';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @BuilderParam content: () => void = this.defaultContent;
  onDismiss?: () => void;

  @State private dragOffsetY: number = 0;

  @Builder
  private defaultContent() {
  }

  private dismiss(): void {
    this.dragOffsetY = 0;
    if (this.onDismiss) {
      this.onDismiss();
    }
  }

  build() {
    if (this.visible) {
      Stack({
        alignContent: this.placement === 'bottom' ? Alignment.Bottom : Alignment.End
      }) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor(this.palette.bgScrim)
          .onClick(() => {
            this.dismiss();
          })

        if (this.placement === 'bottom') {
          Column() {
            // Centered 36x4vp drag handle
            Row() {
              Row()
                .width(LuxMetrics.sheetHandleWidth)
                .height(LuxMetrics.sheetHandleHeight)
                .borderRadius(LuxMetrics.radiusCapsule)
                .backgroundColor(this.palette.borderStrong)
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .padding({ top: LuxMetrics.space3, bottom: LuxMetrics.space2 })

            Row() {
              Text(this.title)
                .fontSize(LuxTypography.sectionTitleSize)
                .fontWeight(FontWeight.Medium)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textPrimary)
                .layoutWeight(1)
              LuxButton({
                icon: 'close',
                iconOnly: true,
                variant: 'ghost',
                buttonSize: 'sm',
                palette: this.palette,
                onAction: () => {
                  this.dismiss();
                }
              })
            }
            .width('100%')
            .padding({
              left: LuxMetrics.space5,
              right: LuxMetrics.space4,
              bottom: LuxMetrics.space3
            })

            Scroll() {
              Column() {
                this.content()
              }
              .width('100%')
              .padding({
                left: LuxMetrics.space5,
                right: LuxMetrics.space5,
                bottom: LuxMetrics.space6
              })
              .alignItems(HorizontalAlign.Start)
            }
            .align(Alignment.TopStart)
            .constraintSize({ maxHeight: '72%' })
            .scrollBar(BarState.Off)
          }
          .width('100%')
          .backgroundColor(this.palette.bgElevated)
          .opacity(LuxHarmonyOptics.solidAlpha)
          .borderRadius({
            topLeft: LuxMetrics.radiusSheet,
            topRight: LuxMetrics.radiusSheet,
            bottomLeft: LuxMetrics.space0,
            bottomRight: LuxMetrics.space0
          })
          .border({
            width: { top: this.hairlineWidth },
            color: this.palette.borderStrong
          })
          .translate({ x: LuxMetrics.space0, y: Math.max(0, this.dragOffsetY) })
          .gesture(
            PanGesture({ direction: PanDirection.Vertical })
              .onActionUpdate((event: GestureEvent) => {
                if (event.offsetY > 0) {
                  this.dragOffsetY = event.offsetY;
                }
              })
              .onActionEnd((event: GestureEvent) => {
                if (event.offsetY > LuxMetrics.bottomTabBarHeight) {
                  this.dismiss();
                } else {
                  this.dragOffsetY = 0;
                }
              })
          )
        } else {
          // Right side drawer for Foldable / Tablet / PC 2in1
          Column() {
            Row() {
              Text(this.title)
                .fontSize(LuxTypography.sectionTitleSize)
                .fontWeight(FontWeight.Medium)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textPrimary)
                .layoutWeight(1)
              LuxButton({
                icon: 'close',
                iconOnly: true,
                variant: 'ghost',
                buttonSize: 'sm',
                palette: this.palette,
                onAction: () => {
                  this.dismiss();
                }
              })
            }
            .width('100%')
            .padding({
              top: LuxMetrics.space5,
              left: LuxMetrics.space5,
              right: LuxMetrics.space4,
              bottom: LuxMetrics.space4
            })

            Row()
              .width('100%')
              .height(this.hairlineWidth)
              .backgroundColor(this.palette.border)

            Scroll() {
              Column() {
                this.content()
              }
              .width('100%')
              .padding(LuxMetrics.space5)
              .alignItems(HorizontalAlign.Start)
            }
            .align(Alignment.TopStart)
            .layoutWeight(1)
            .scrollBar(BarState.Off)
          }
          .width(LuxMetrics.drawerWidth)
          .height('100%')
          .backgroundColor(this.palette.bgElevated)
          .opacity(LuxHarmonyOptics.solidAlpha)
          .border({
            width: { left: this.hairlineWidth },
            color: this.palette.borderStrong
          })
          .shadow({
            radius: LuxMetrics.space8,
            color: this.palette.overlayShadow,
            offsetX: -LuxMetrics.space2,
            offsetY: LuxMetrics.space0
          })
        }
      }
      .width('100%')
      .height('100%')
      .zIndex(LuxZIndex.drawer)
    }
  }
}
