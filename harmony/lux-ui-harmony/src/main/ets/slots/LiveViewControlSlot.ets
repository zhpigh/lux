/**
 * LiveViewControlSlot.ets — HarmonyOS Live View Kit Control Capsule Slot (jvs).
 *
 * - Pure OLED black (#000000 via palette.oledBlack), zero fake outer border.
 * - Concentric radii: Compact 18vp / Expanded 44vp; 38vp bottom action capsules.
 * - 30-locale copy via LuxStrings (wristApprove / wristReject / wristTakeover / wristPause).
 *
 * License: MIT OR Apache-2.0
 */

import { LuxBrandMotion } from '../components/LuxBrandMotion';
import { LuxProgressBar } from '../components/LuxProgressBar';
import { LuxStatusDot } from '../components/LuxStatusDot';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { LUX_LOCALE_CODE_KEY, luxBidiIsolateLtr, luxStr } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxLiveViewMode } from './LuxSlotTypes';

@Component
export struct LiveViewControlSlot {
  @Prop mode: LuxLiveViewMode = 'expanded_controlling';
  @Prop titleText: string = '';
  @Prop actionSummary: string = 'Messages · Drafting reply...';
  @Prop stepMeta: string = '2/4 · 00:14';
  @Prop progressPercent: number = 50;
  @Prop approvalSummary: string = 'Send message to Lin Yue?';
  @Prop locale: string = 'zh-Hans';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop reducedMotion: boolean = false;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';

  onPause?: () => void;
  onTakeoverNow?: () => void;
  onRejectApproval?: () => void;
  onConfirmApproval?: () => void;

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  private isApproval(): boolean {
    return this.mode === 'compact_approval' || this.mode === 'expanded_approval';
  }

  private isCompact(): boolean {
    return this.mode === 'compact_controlling' || this.mode === 'compact_approval';
  }

  private resolvedTitle(): string {
    if (this.isApproval()) {
      return luxUiText(this.activeLocale(), 'liveWaitingApproval');
    }
    if (this.titleText.length > 0) {
      return this.titleText;
    }
    return luxUiText(this.activeLocale(), 'liveControlling');
  }

  build() {
    if (this.isCompact()) {
      Row({ space: LuxMetrics.space3 }) {
        Row({ space: LuxMetrics.space1 }) {
          LuxBrandMotion({
            brandSize: LuxIconMetrics.compactIconSize,
            palette: LUX_DARK_PALETTE,
            reducedMotion: this.reducedMotion
          })
          LuxStatusDot({
            tone: this.isApproval() ? 'warning' : 'success',
            palette: LUX_DARK_PALETTE
          })
        }

        Text(this.isApproval()
          ? luxUiText(this.activeLocale(), 'livePending')
          : luxBidiIsolateLtr('2/4'))
          .fontSize(LuxTypography.microSize)
          .fontWeight(this.isApproval() ? FontWeight.Medium : FontWeight.Regular)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontFeature(LuxTypography.tabularNumsFeature)
          .fontColor(
            this.isApproval()
              ? LUX_DARK_PALETTE.statusYellow
              : LUX_DARK_PALETTE.textSecondary
          )
      }
      .height(LuxMetrics.navItemHeight)
      .padding({ left: LuxMetrics.space3, right: LuxMetrics.space3 })
      .backgroundColor(this.palette.oledBlack)
      .opacity(LuxHarmonyOptics.solidAlpha)
      .borderRadius(LuxMetrics.radiusIslandCompact)
    } else {
      Column({ space: LuxMetrics.space3 }) {
        Row({ space: LuxMetrics.space2 }) {
          Row() {
            LuxBrandMotion({
              brandSize: LuxIconMetrics.navIconSize,
              palette: LUX_DARK_PALETTE,
              reducedMotion: this.reducedMotion
            })
          }
          .width(LuxMetrics.controlSmHeight)
          .height(LuxMetrics.controlSmHeight)
          .borderRadius(LuxMetrics.radiusCapsule)
          .backgroundColor(LUX_DARK_PALETTE.bgCard2)
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)

          LuxStatusDot({
            tone: this.isApproval() ? 'warning' : 'success',
            palette: LUX_DARK_PALETTE
          })

          Text(this.resolvedTitle())
            .fontSize(LuxTypography.bodySize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(LUX_DARK_PALETTE.textPrimary)
            .layoutWeight(1)

          Text(this.isApproval()
            ? luxUiText(this.activeLocale(), 'liveSensitiveAction')
            : luxBidiIsolateLtr(this.stepMeta))
            .fontSize(LuxTypography.microSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontFeature(LuxTypography.tabularNumsFeature)
            .fontColor(
              this.isApproval()
                ? LUX_DARK_PALETTE.statusYellow
                : LUX_DARK_PALETTE.textSecondary
            )
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        if (this.isApproval()) {
          Text(this.approvalSummary)
            .fontSize(LuxTypography.navItemSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(LUX_DARK_PALETTE.textPrimary)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
        } else {
          Column({ space: LuxMetrics.space2 }) {
            Text(this.actionSummary)
              .fontSize(LuxTypography.navItemSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(LUX_DARK_PALETTE.textSecondary)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')

            LuxProgressBar({
              percent: this.progressPercent,
              palette: LUX_DARK_PALETTE,
              quotaMode: false
            })
          }
          .width('100%')
        }

        Row({ space: LuxMetrics.space2 }) {
          Row() {
            Text(luxStr(this.activeLocale(), this.isApproval() ? 'wristReject' : 'wristPause'))
              .fontSize(LuxTypography.navItemSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(LUX_DARK_PALETTE.textPrimary)
          }
          .layoutWeight(1)
          .height(LuxMetrics.liveCapsuleBtnHeight)
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .backgroundColor(LUX_DARK_PALETTE.bgCard2)
          .borderRadius(LuxMetrics.radiusIslandCompact)
          .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
          .onClick(() => {
            if (this.isApproval()) {
              if (this.onRejectApproval) {
                this.onRejectApproval();
              }
            } else if (this.onPause) {
              this.onPause();
            }
          })

          Row() {
            Text(luxStr(this.activeLocale(), this.isApproval() ? 'wristApprove' : 'wristTakeover'))
              .fontSize(LuxTypography.navItemSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(
                this.isApproval()
                  ? LUX_DARK_PALETTE.pillActiveText
                  : LUX_DARK_PALETTE.statusRed
              )
          }
          .layoutWeight(1)
          .height(LuxMetrics.liveCapsuleBtnHeight)
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .backgroundColor(
            this.isApproval()
              ? LUX_DARK_PALETTE.pillActive
              : LUX_DARK_PALETTE.statusRedSoft
          )
          .borderRadius(LuxMetrics.radiusIslandCompact)
          .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
          .onClick(() => {
            if (this.isApproval()) {
              if (this.onConfirmApproval) {
                this.onConfirmApproval();
              }
            } else if (this.onTakeoverNow) {
              this.onTakeoverNow();
            }
          })
        }
        .width('100%')
      }
      .width(LuxMetrics.liveIslandWidth)
      .constraintSize({
        minHeight: this.isApproval()
          ? LuxMetrics.liveIslandApprovalHeight
          : LuxMetrics.liveIslandControllingHeight,
        maxWidth: '100%'
      })
      .padding(LuxMetrics.space5)
      .backgroundColor(this.palette.oledBlack)
      .opacity(LuxHarmonyOptics.solidAlpha)
      .borderRadius(LuxMetrics.radiusIslandExpanded)
    }
  }
}
