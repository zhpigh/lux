/**
 * LuxMasterDetailSplit.ets — General-Purpose Adaptive Master-Detail Split View.
 *
 * Reusable across all apps (ori / emo / flx / mgo / sen / jvs / neo):
 * - Auto-activates dual-pane split at viewport >= 900vp (Tablet landscape / PC 2in1)
 *   with a draggable 6vp resizer divider, horizontal resize pointer cursor, and
 *   automatic RTL drag-delta inversion.
 * - Automatically collapses into single-pane stack navigation on compact screens / Phone.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxPointerCursorHelper } from '../shell/LuxHarmonyWindowChrome';
import { LUX_IS_RTL_KEY } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxZIndex
} from '../tokens/LuxTokens';

@Component
export struct LuxMasterDetailSplit {
  @Prop compactSinglePane?: boolean = undefined;
  @Prop showingDetail: boolean = false;
  @Prop initialMasterWidth: number = LuxMetrics.dualListPaneWidth;
  @Prop minMasterWidth: number = LuxMetrics.dualListMinWidth;
  @Prop maxMasterWidth: number = LuxMetrics.dualListMaxWidth;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  @BuilderParam masterPane: () => void = this.emptyPane;
  @BuilderParam detailPane: () => void = this.emptyPane;

  @State private containerWidth: number = LuxMetrics.masterDetailBreakpoint;
  @State private masterWidth: number = LuxMetrics.dualListPaneWidth;
  @State private dragStartWidth: number = LuxMetrics.dualListPaneWidth;
  @State private dividerHovered: boolean = false;
  @State private dividerDragging: boolean = false;

  aboutToAppear(): void {
    this.masterWidth = this.clampWidth(this.initialMasterWidth);
  }

  @Builder
  private emptyPane() {
  }

  private clampWidth(candidate: number): number {
    if (candidate < this.minMasterWidth) {
      return this.minMasterWidth;
    }
    if (candidate > this.maxMasterWidth) {
      return this.maxMasterWidth;
    }
    return candidate;
  }

  private isSinglePane(): boolean {
    if (this.compactSinglePane !== undefined) {
      return this.compactSinglePane;
    }
    return this.containerWidth < LuxMetrics.masterDetailBreakpoint;
  }

  private updateCursor(active: boolean): void {
    LuxPointerCursorHelper.setHorizontalResize(getContext(this), active);
  }

  build() {
    Row() {
      if (this.isSinglePane()) {
        if (this.showingDetail) {
          Column() {
            this.detailPane()
          }
          .width('100%')
          .height('100%')
          .backgroundColor(this.palette.bgCanvas)
        } else {
          Column() {
            this.masterPane()
          }
          .width('100%')
          .height('100%')
          .backgroundColor(this.palette.bgCard)
        }
      } else {
        Column() {
          this.masterPane()
        }
        .width(this.masterWidth)
        .height('100%')
        .backgroundColor(this.palette.bgCard)

        // Draggable 6vp resizer divider with WEST_EAST cursor & RTL delta inversion
        Stack({ alignContent: Alignment.Center }) {
          Row()
            .width(this.hairlineWidth)
            .height('100%')
            .backgroundColor(this.palette.border)

          Row()
            .width(LuxMetrics.resizerHitWidth)
            .height('100%')
            .backgroundColor(
              this.dividerDragging
                ? this.palette.resizerActive
                : (this.dividerHovered ? this.palette.resizerHover : this.palette.transparent)
            )
        }
        .width(LuxMetrics.resizerHitWidth)
        .height('100%')
        .margin({ left: LuxMetrics.resizerMarginOffset, right: LuxMetrics.resizerMarginOffset })
        .zIndex(LuxZIndex.resizer)
        .onHover((hovering: boolean) => {
          this.dividerHovered = hovering;
          this.updateCursor(hovering || this.dividerDragging);
        })
        .gesture(
          GestureGroup(
            GestureMode.Exclusive,
            TapGesture({ count: 2 }).onAction(() => {
              this.masterWidth = this.clampWidth(this.initialMasterWidth);
            }),
            PanGesture({ direction: PanDirection.Horizontal })
              .onActionStart(() => {
                this.dividerDragging = true;
                this.dragStartWidth = this.masterWidth;
                this.updateCursor(true);
              })
              .onActionUpdate((event: GestureEvent) => {
                const deltaX: number = this.appIsRtl ? -event.offsetX : event.offsetX;
                this.masterWidth = this.clampWidth(this.dragStartWidth + deltaX);
              })
              .onActionEnd(() => {
                this.dividerDragging = false;
                this.updateCursor(this.dividerHovered);
              })
          )
        )

        Column() {
          this.detailPane()
        }
        .layoutWeight(1)
        .height('100%')
        .backgroundColor(this.palette.bgCanvas)
      }
    }
    .width('100%')
    .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
    .height('100%')
    .backgroundColor(this.palette.bgCard)
    .opacity(LuxHarmonyOptics.solidAlpha)
    .borderRadius(LuxMetrics.radiusMd)
    .clip(true)
    .border({
      width: this.hairlineWidth,
      color: this.palette.border,
      radius: LuxMetrics.radiusMd
    })
    .onAreaChange((_oldArea: Area, newArea: Area) => {
      const w: number = Number(newArea.width);
      if (w > 0 && w !== this.containerWidth) {
        this.containerWidth = w;
      }
    })
  }
}
