/**
 * LuxListRow.ets — Unified Settings/List Row & Borderless Back Button.
 *
 * Dark mode selection uses soft elevated neutral tint (navActive),
 * never full-width inverted white slabs. Includes 0.5vp inset hairline divider,
 * optional 52vp Phone inset-grouped row height, and localized RTL-aware back button.
 *
 * License: MIT OR Apache-2.0
 */

import { LUX_IS_RTL_KEY, LUX_LOCALE_CODE_KEY, luxStr } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxIcon, LuxIconName } from './LuxIcon';

@Component
export struct LuxListRow {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop valueText: string = '';
  @Prop icon?: LuxIconName = undefined;
  @Prop selected: boolean = false;
  @Prop showDivider: boolean = false;
  @Prop showChevron: boolean = false;
  @Prop minRowHeight: number = LuxMetrics.listRowMinHeight;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  @BuilderParam trailing: () => void = this.emptyTrailing;
  onRowClick?: () => void;

  @State private hovered: boolean = false;

  @Builder
  private emptyTrailing() {
  }

  build() {
    Column() {
      Row({ space: LuxMetrics.space3 }) {
        if (this.icon !== undefined) {
          LuxIcon({
            name: this.icon,
            iconSize: LuxIconMetrics.settingsNavIconSize,
            iconColor: this.selected ? this.palette.textPrimary : this.palette.textSecondary
          })
        }

        Column({ space: LuxMetrics.segGap }) {
          Text(this.title)
            .width('100%')
            .textAlign(TextAlign.Start)
            .fontSize(LuxTypography.bodySize)
            .fontWeight(FontWeight.Regular)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          if (this.subtitle.length > 0) {
            Text(this.subtitle)
              .width('100%')
              .textAlign(TextAlign.Start)
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textSecondary)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        if (this.valueText.length > 0) {
          Text(this.valueText)
            .fontSize(LuxTypography.navItemSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontFeature(LuxTypography.tabularNumsFeature)
            .fontColor(this.palette.textSecondary)
        }

        this.trailing()

        if (this.showChevron) {
          LuxIcon({
            name: 'chevronRight',
            iconSize: LuxIconMetrics.backIconSize,
            iconColor: this.palette.textMuted
          })
        }
      }
      .width('100%')
      .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
      .constraintSize({ minHeight: this.minRowHeight })
      .padding({
        top: LuxMetrics.space2,
        bottom: LuxMetrics.space2,
        left: LuxMetrics.space3,
        right: LuxMetrics.space3
      })
      .borderRadius(LuxMetrics.radiusSm)
      .backgroundColor(
        this.selected
          ? this.palette.navActive
          : (this.hovered ? this.palette.navHover : this.palette.transparent)
      )
      .onHover((isHovering: boolean) => {
        this.hovered = isHovering;
      })
      .onClick(() => {
        if (this.onRowClick) {
          this.onRowClick();
        }
      })

      if (this.showDivider) {
        Row()
          .width('100%')
          .height(this.hairlineWidth)
          .backgroundColor(this.palette.border)
          .margin({ left: LuxMetrics.space3, right: LuxMetrics.space3 })
      }
    }
    .width('100%')
  }
}

@Component
export struct LuxBackButton {
  @Prop label?: string = undefined;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  onBack?: () => void;

  @State private hovered: boolean = false;

  private resolvedLabel(): string {
    if (this.label !== undefined && this.label.length > 0) {
      return this.label;
    }
    return luxStr(this.appLocale, 'back');
  }

  build() {
    Row({ space: LuxMetrics.space1 }) {
      LuxIcon({
        name: 'back',
        iconSize: LuxIconMetrics.backIconSize,
        iconColor: this.palette.textPrimary
      })
      Text(this.resolvedLabel())
        .fontSize(LuxTypography.navItemSize)
        .fontWeight(FontWeight.Medium)
        .fontFamily(LuxTypography.fontFamilySans)
        .fontColor(this.palette.textPrimary)
    }
    .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
    .height(LuxMetrics.controlSmHeight)
    .padding({ left: LuxMetrics.space2, right: LuxMetrics.space3 })
    .borderRadius(LuxMetrics.radiusControl)
    .backgroundColor(this.hovered ? this.palette.navHover : this.palette.transparent)
    .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
    .onHover((isHovering: boolean) => {
      this.hovered = isHovering;
    })
    .onClick(() => {
      if (this.onBack) {
        this.onBack();
      }
    })
  }
}
