/**
 * LuxPopMenu.ets — 100% Solid Opaque Popover / Dropdown Menu.
 *
 * HarmonyOS 3.5x DPR & Solid Overlay Hard Rule:
 * - Strictly 100% opaque solid background (bgPopMenu: #222224 Dark / #FFFFFF Light).
 * - Never relies on backdrop blur over text; never inherits ancestor opacity < 1.
 * - Concentric geometry: outer 12vp radius, 5vp padding, inner item 8vp radius.
 * - Inner scroll container prevents clipping the upward pointer caret.
 *
 * License: MIT OR Apache-2.0
 */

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
        .fontSize(LuxTypography.navItemSize)
        .fontWeight(FontWeight.Regular)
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
    .height(LuxMetrics.btnMdHeight)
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
              (item: LuxPopMenuItem) => item.id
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
                (item: LuxPopMenuItem) => item.id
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
