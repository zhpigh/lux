/**
 * LuxSheet.ets — Adaptive Bottom Sheet (Phone + 0px IME Docking) & Side Drawer (Tablet / PC).
 *
 * Phone: 20vp top corners, 36x4vp drag handle, swipe-to-dismiss PanGesture,
 * and automatic `window.AvoidAreaType.TYPE_KEYBOARD` (`avoidAreaChange`) 0px soft-keyboard docking.
 * Tablet / PC 2in1: 420vp solid opaque edge-aligned drawer with 0.5vp hairline (RTL-aware).
 *
 * License: MIT OR Apache-2.0
 */

import window from '@ohos.window';
import { LUX_IS_RTL_KEY } from '../tokens/LuxLocale';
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
  @Prop keyboardHeightOverride: number = 0;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  @BuilderParam content: () => void = this.defaultContent;
  onDismiss?: () => void;

  @State private dragOffsetY: number = 0;
  @State private keyboardHeightVp: number = 0;
  private activeWindow: window.Window | undefined = undefined;
  private avoidAreaHandler: ((data: window.AvoidAreaOptions) => void) | undefined = undefined;

  aboutToAppear(): void {
    this.subscribeKeyboardAvoidArea();
  }

  aboutToDisappear(): void {
    this.unsubscribeKeyboardAvoidArea();
  }

  private subscribeKeyboardAvoidArea(): void {
    try {
      const ctx = getContext(this);
      window.getLastWindow(ctx).then((win: window.Window) => {
        this.activeWindow = win;
        const initial: window.AvoidArea = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_KEYBOARD);
        this.keyboardHeightVp = initial.bottomRect.height > 0 ? px2vp(initial.bottomRect.height) : 0;
        this.avoidAreaHandler = (data: window.AvoidAreaOptions) => {
          if (data.type === window.AvoidAreaType.TYPE_KEYBOARD) {
            this.keyboardHeightVp = data.area.bottomRect.height > 0
              ? px2vp(data.area.bottomRect.height)
              : 0;
          }
        };
        win.on('avoidAreaChange', this.avoidAreaHandler);
      }).catch(() => {
        this.keyboardHeightVp = 0;
      });
    } catch (_err) {
      this.keyboardHeightVp = 0;
    }
  }

  private unsubscribeKeyboardAvoidArea(): void {
    try {
      if (this.activeWindow !== undefined && this.avoidAreaHandler !== undefined) {
        this.activeWindow.off('avoidAreaChange', this.avoidAreaHandler);
      }
    } catch (_err) {
      // Safe cleanup in preview/headless environments
    }
    this.avoidAreaHandler = undefined;
    this.activeWindow = undefined;
  }

  private effectiveKeyboardDockVp(): number {
    return this.keyboardHeightOverride > 0 ? this.keyboardHeightOverride : this.keyboardHeightVp;
  }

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
        alignContent: this.placement === 'bottom'
          ? Alignment.Bottom
          : (this.appIsRtl ? Alignment.Start : Alignment.End)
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
          .padding({ bottom: this.effectiveKeyboardDockVp() })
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
          // Side drawer for Foldable / Tablet / PC 2in1 (RTL-aware)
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
            width: this.appIsRtl
              ? { right: this.hairlineWidth }
              : { left: this.hairlineWidth },
            color: this.palette.borderStrong
          })
          .shadow({
            radius: LuxMetrics.space8,
            color: this.palette.overlayShadow,
            offsetX: this.appIsRtl ? LuxMetrics.space2 : -LuxMetrics.space2,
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
