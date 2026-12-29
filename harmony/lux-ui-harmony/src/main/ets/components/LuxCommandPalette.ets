/**
 * LuxCommandPalette.ets — PC 2in1 Ctrl+K 600vp Command Palette Overlay.
 *
 * 100% solid opaque elevated surface (#222224 Dark / #FFFFFF Light), instant
 * fuzzy substring filtering, monochrome keycap hints, and Esc dismissal.
 *
 * License: MIT OR Apache-2.0
 */

import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { LUX_IS_RTL_KEY, LUX_LOCALE_CODE_KEY } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography,
  LuxZIndex
} from '../tokens/LuxTokens';
import { LuxKeycap } from './LuxBadge';
import { LuxIcon, LuxIconName } from './LuxIcon';
import { LuxTextInput } from './LuxTextInput';

export interface LuxCommandItem {
  readonly id: string;
  readonly label: string;
  readonly subtitle?: string;
  readonly icon?: LuxIconName;
  readonly shortcut?: string;
}

@Component
export struct LuxCommandPalette {
  @Prop visible: boolean = false;
  @Prop items: LuxCommandItem[] = [];
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop locale: string = 'zh-Hans';
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  onSelect?: (id: string) => void;
  onDismiss?: () => void;

  @State private query: string = '';
  @State private hoveredId: string = '';

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  private filteredItems(): LuxCommandItem[] {
    const q: string = this.query.trim().toLowerCase();
    if (q.length === 0) {
      return this.items;
    }
    return this.items.filter((item: LuxCommandItem) => {
      const sub: string = item.subtitle !== undefined ? item.subtitle.toLowerCase() : '';
      return item.label.toLowerCase().includes(q) || sub.includes(q);
    });
  }

  private close(): void {
    this.query = '';
    if (this.onDismiss) {
      this.onDismiss();
    }
  }

  build() {
    if (this.visible) {
      Stack({ alignContent: Alignment.Top }) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor(this.palette.bgScrim)
          .onClick(() => {
            this.close();
          })

        Column() {
          Row({ space: LuxMetrics.space2 }) {
            Column() {
              LuxTextInput({
                value: this.query,
                placeholder: luxUiText(this.activeLocale(), 'cmdkPlaceholder'),
                leadingIcon: 'search',
                palette: this.palette,
                hairlineWidth: this.hairlineWidth,
                onValueChange: (val: string) => {
                  this.query = val;
                },
                onSubmitValue: () => {
                  const list: LuxCommandItem[] = this.filteredItems();
                  if (list.length > 0 && this.onSelect) {
                    this.onSelect(list[0].id);
                    this.close();
                  }
                }
              })
            }
            .layoutWeight(1)

            LuxKeycap({
              label: 'Esc',
              palette: this.palette,
              hairlineWidth: this.hairlineWidth
            })
          }
          .width('100%')
          .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
          .padding(LuxMetrics.space3)
          .alignItems(VerticalAlign.Center)

          Row()
            .width('100%')
            .height(this.hairlineWidth)
            .backgroundColor(this.palette.border)

          Scroll() {
            Column({ space: LuxMetrics.segGap }) {
              if (this.filteredItems().length === 0) {
                Text(luxUiText(this.activeLocale(), 'cmdkEmpty'))
                  .fontSize(LuxTypography.captionSize)
                  .fontFamily(LuxTypography.fontFamilySans)
                  .fontColor(this.palette.textMuted)
                  .padding(LuxMetrics.space4)
              } else {
                ForEach(
                  this.filteredItems(),
                  (item: LuxCommandItem) => {
                    Row({ space: LuxMetrics.space3 }) {
                      if (item.icon !== undefined) {
                        LuxIcon({
                          name: item.icon,
                          iconSize: LuxIconMetrics.compactIconSize,
                          iconColor: this.palette.textSecondary
                        })
                      }
                      Column({ space: LuxMetrics.segGap }) {
                        Text(item.label)
                          .fontSize(LuxTypography.navItemSize)
                          .fontWeight(FontWeight.Medium)
                          .fontFamily(LuxTypography.fontFamilySans)
                          .fontColor(this.palette.textPrimary)
                        if (item.subtitle !== undefined && item.subtitle.length > 0) {
                          Text(item.subtitle)
                            .fontSize(LuxTypography.microSize)
                            .fontFamily(LuxTypography.fontFamilySans)
                            .fontColor(this.palette.textMuted)
                        }
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)

                      if (item.shortcut !== undefined && item.shortcut.length > 0) {
                        LuxKeycap({
                          label: item.shortcut,
                          palette: this.palette,
                          hairlineWidth: this.hairlineWidth
                        })
                      }
                    }
                    .width('100%')
                    .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
                    .constraintSize({ minHeight: LuxMetrics.navItemHeight })
                    .padding({
                      top: LuxMetrics.space2,
                      bottom: LuxMetrics.space2,
                      left: LuxMetrics.space3,
                      right: LuxMetrics.space3
                    })
                    .borderRadius(LuxMetrics.radiusSm)
                    .backgroundColor(
                      this.hoveredId === item.id ? this.palette.navHover : this.palette.transparent
                    )
                    .onHover((hovering: boolean) => {
                      this.hoveredId = hovering ? item.id : '';
                    })
                    .onClick(() => {
                      if (this.onSelect) {
                        this.onSelect(item.id);
                      }
                      this.close();
                    })
                  },
                  (item: LuxCommandItem) => `${item.id}_${item.label}_${item.subtitle ?? ''}`
                )
              }
            }
            .width('100%')
            .padding(LuxMetrics.space2)
          }
          .align(Alignment.TopStart)
          .constraintSize({ maxHeight: LuxMetrics.popMenuMaxHeight })
          .scrollBar(BarState.Off)
        }
        .width(LuxMetrics.cmdkWidth)
        .constraintSize({ maxWidth: '92%' })
        .margin({ top: LuxMetrics.orbDiameter })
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
      .onKeyEvent((event: KeyEvent) => {
        if (event.type === KeyType.Down && event.keyCode === 2070) {
          this.close();
        }
      })
    }
  }
}
