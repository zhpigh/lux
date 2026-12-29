/**
 * LuxPopMenu.ets — 100% Solid Opaque Floating Popover & Adaptive Phone Menu.
 *
 * HarmonyOS 3.5x DPR & Solid Overlay Hard Rule:
 * - Strictly 100% opaque solid background (bgPopMenu: #222224 Dark / #FFFFFF Light),
 *   BlurStyle.NONE, never pushes layout rows down.
 * - LuxAdaptiveMenu renders a true floating ArkUI .bindPopup overlay on PC/Tablet
 *   and automatically degrades to a 20vp Bottom Sheet (LuxSheet) on Phone (< 600vp).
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
  LuxTypography,
  LuxZIndex
} from '../tokens/LuxTokens';
import { LuxIcon, LuxIconName } from './LuxIcon';
import { LuxSheet } from './LuxSheet';

export interface LuxPopMenuItem {
  readonly id: string;
  readonly label: string;
  readonly shortcut?: string;
  readonly icon?: LuxIconName;
  readonly selected?: boolean;
  readonly danger?: boolean;
  readonly disabled?: boolean;
}

@Component
export struct LuxPopMenu {
  @Prop visible: boolean = false;
  @Prop items: LuxPopMenuItem[] = [];
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop showCaret: boolean = true;
  @Prop caretOffsetX: number = LuxMetrics.space6;
  @Prop touchItemHeight: boolean = false;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  onSelect?: (id: string) => void;
  onDismiss?: () => void;

  @State private hoveredId: string = '';

  private regularItems(): LuxPopMenuItem[] {
    return this.items.filter((item: LuxPopMenuItem) => !item.danger);
  }

  private dangerItems(): LuxPopMenuItem[] {
    return this.items.filter((item: LuxPopMenuItem) => item.danger === true);
  }

  @Builder
  private renderMenuItem(item: LuxPopMenuItem) {
    Row({ space: LuxMetrics.space2 }) {
      if (item.icon !== undefined) {
        LuxIcon({
          name: item.icon,
          iconSize: LuxIconMetrics.compactIconSize,
          iconColor: item.danger
            ? this.palette.statusRed
            : (item.disabled ? this.palette.textDisabled : this.palette.textSecondary)
        })
      }
      Text(item.label)
        .fontSize(this.touchItemHeight ? LuxTypography.bodySize : LuxTypography.navItemSize)
        .fontWeight(item.selected === true ? FontWeight.Medium : FontWeight.Regular)
        .fontFamily(LuxTypography.fontFamilySans)
        .fontColor(
          item.danger
            ? this.palette.statusRed
            : (item.disabled ? this.palette.textDisabled : this.palette.textPrimary)
        )
        .layoutWeight(1)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      if (item.shortcut !== undefined && item.shortcut.length > 0) {
        Text(item.shortcut)
          .fontSize(LuxTypography.microSize)
          .fontFamily(LuxTypography.fontFamilyMono)
          .fontColor(this.palette.textMuted)
      }

      if (item.selected === true) {
        LuxIcon({
          name: 'check',
          iconSize: LuxIconMetrics.backIconSize,
          iconColor: this.palette.textPrimary
        })
      }
    }
    .width('100%')
    .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
    .height(this.touchItemHeight ? LuxMetrics.touchMinHeight : LuxMetrics.btnMdHeight)
    .padding({ left: LuxMetrics.space3, right: LuxMetrics.space3 })
    .borderRadius(LuxMetrics.radiusSm)
    .backgroundColor(
      this.hoveredId === item.id
        ? this.palette.navHover
        : (item.selected === true ? this.palette.navActive : this.palette.transparent)
    )
    .enabled(item.disabled !== true)
    .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.99 })
    .onHover((hovering: boolean) => {
      this.hoveredId = hovering ? item.id : '';
    })
    .onClick(() => {
      if (item.disabled === true) {
        return;
      }
      if (this.onSelect) {
        this.onSelect(item.id);
      }
      if (this.onDismiss) {
        this.onDismiss();
      }
    })
  }

  build() {
    if (this.visible) {
      Column() {
        if (this.showCaret) {
          Row() {
            Row()
              .width(LuxMetrics.popMenuArrowSize)
              .height(LuxMetrics.popMenuArrowSize)
              .backgroundColor(this.palette.bgPopMenu)
              .rotate({ angle: 45 })
              .border({
                width: { top: this.hairlineWidth, left: this.hairlineWidth },
                color: this.palette.borderStrong
              })
              .margin({ left: this.caretOffsetX, bottom: -(LuxMetrics.popMenuArrowSize / 2) })
          }
          .width('100%')
          .zIndex(LuxZIndex.popover + 1)
        }

        Scroll() {
          Column({ space: LuxMetrics.segGap }) {
            ForEach(
              this.regularItems(),
              (item: LuxPopMenuItem) => {
                this.renderMenuItem(item);
              },
              (item: LuxPopMenuItem) => `${item.id}_${item.label}_${item.selected === true ? '1' : '0'}`
            )

            if (this.dangerItems().length > 0) {
              Row()
                .width('100%')
                .height(this.hairlineWidth)
                .backgroundColor(this.palette.border)
                .margin({ top: LuxMetrics.space1, bottom: LuxMetrics.space1 })

              ForEach(
                this.dangerItems(),
                (item: LuxPopMenuItem) => {
                  this.renderMenuItem(item);
                },
                (item: LuxPopMenuItem) => `${item.id}_${item.label}_${item.selected === true ? '1' : '0'}`
              )
            }
          }
          .width('100%')
          .padding(LuxMetrics.popMenuPadding)
        }
        .align(Alignment.TopStart)
        .constraintSize({
          minWidth: LuxMetrics.popMenuMinWidth,
          maxWidth: LuxMetrics.popMenuMaxWidth,
          maxHeight: LuxMetrics.popMenuMaxHeight
        })
        .scrollBar(BarState.Off)
        .backgroundColor(this.palette.bgPopMenu)
        .opacity(LuxHarmonyOptics.solidAlpha)
        .borderRadius(LuxMetrics.radiusMd)
        .border({
          width: this.hairlineWidth,
          color: this.palette.borderStrong,
          radius: LuxMetrics.radiusMd
        })
        .shadow({
          radius: LuxMetrics.space6,
          color: this.palette.overlayShadow,
          offsetX: LuxMetrics.space0,
          offsetY: LuxMetrics.space2
        })
      }
      .alignItems(HorizontalAlign.Start)
      .opacity(LuxHarmonyOptics.solidAlpha)
      .zIndex(LuxZIndex.popover)
    }
  }
}

@Component
export struct LuxAdaptiveMenu {
  @Prop open: boolean = false;
  @Prop sheetTitle: string = '';
  @Prop isPhone: boolean = false;
  @Prop items: LuxPopMenuItem[] = [];
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @BuilderParam trigger: () => void = this.defaultTrigger;
  onSelect?: (id: string) => void;
  onOpenChange?: (nextOpen: boolean) => void;

  @Builder
  private defaultTrigger() {
  }

  private setOpen(next: boolean): void {
    if (this.onOpenChange) {
      this.onOpenChange(next);
    }
  }

  @Builder
  private renderPopupBody() {
    Column() {
      LuxPopMenu({
        visible: true,
        items: this.items,
        palette: this.palette,
        hairlineWidth: this.hairlineWidth,
        showCaret: false,
        onSelect: (id: string) => {
          if (this.onSelect) {
            this.onSelect(id);
          }
          this.setOpen(false);
        },
        onDismiss: () => {
          this.setOpen(false);
        }
      })
    }
    .backgroundColor(this.palette.bgPopMenu)
    .opacity(LuxHarmonyOptics.solidAlpha)
    .borderRadius(LuxMetrics.radiusMd)
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        this.trigger()
      }
      .bindPopup(!this.isPhone && this.open, {
        builder: this.renderPopupBody,
        placement: Placement.Bottom,
        popupColor: this.palette.bgPopMenu,
        backgroundBlurStyle: BlurStyle.NONE,
        enableArrow: true,
        autoCancel: true,
        mask: false,
        radius: LuxMetrics.radiusMd,
        shadow: {
          radius: LuxMetrics.space6,
          color: this.palette.overlayShadow,
          offsetX: LuxMetrics.space0,
          offsetY: LuxMetrics.space2
        },
        onStateChange: (event) => {
          if (!event.isVisible && this.open) {
            this.setOpen(false);
          }
        }
      })

      if (this.isPhone && this.open) {
        LuxSheet({
          visible: true,
          title: this.sheetTitle,
          placement: 'bottom',
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onDismiss: () => {
            this.setOpen(false);
          }
        }) {
          LuxPopMenu({
            visible: true,
            items: this.items,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            showCaret: false,
            touchItemHeight: true,
            onSelect: (id: string) => {
              if (this.onSelect) {
                this.onSelect(id);
              }
              this.setOpen(false);
            },
            onDismiss: () => {
              this.setOpen(false);
            }
          })
        }
      }
    }
  }
}
