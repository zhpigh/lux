/**
 * LiveViewControlSlot.ets — HarmonyOS Live View Kit (实况窗) Control Capsule Slot (jvs).
 *
 * Aligned with jvs-motion-orb-dynamic-island.md §3:
 * - Pure OLED black (#000000 via palette.oledBlack), zero fake outer border.
 * - Concentric radii: Compact 18vp / Expanded 44vp; 38vp bottom action capsules.
 * - Zero engineering jargon; natural human copy + 0ms "立即接管" human override.
 * - Ready to pair with @kit.LiveViewKit LiveViewData payload serialization.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxBrandMotion } from '../components/LuxBrandMotion';
import { LuxProgressBar } from '../components/LuxProgressBar';
import { LuxStatusDot } from '../components/LuxStatusDot';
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
  @Prop titleText: string = 'jvs 正在控机';
  @Prop actionSummary: string = '微信 · 正在填写收件人信息…';
  @Prop stepMeta: string = '第 2/4 步 · 00:14';
  @Prop progressPercent: number = 50;
  @Prop approvalSummary: string = '发给林悦：「周四 14:00 评审可直接演示」';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop reducedMotion: boolean = false;

  onPause?: () => void;
  onTakeoverNow?: () => void;
  onRejectApproval?: () => void;
  onConfirmApproval?: () => void;

  private isApproval(): boolean {
    return this.mode === 'compact_approval' || this.mode === 'expanded_approval';
  }

  private isCompact(): boolean {
    return this.mode === 'compact_controlling' || this.mode === 'compact_approval';
  }

  build() {
    if (this.isCompact()) {
      // Compact HarmonyOS Live View Capsule (18vp concentric radius)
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

        Text(this.isApproval() ? '待确认' : '2/4')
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
      // Expanded HarmonyOS Live View Card (44vp concentric radius, pure OLED #000000)
      Column({ space: LuxMetrics.space3 }) {
        // Top status header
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

          Text(this.isApproval() ? '等你点头 · 确认发送' : this.titleText)
            .fontSize(LuxTypography.bodySize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(LUX_DARK_PALETTE.textPrimary)
            .layoutWeight(1)

          Text(this.isApproval() ? '高敏操作' : this.stepMeta)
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

        // Middle human-readable summary + 2vp hairline progress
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

        // Bottom dual 38vp capsules
        Row({ space: LuxMetrics.space2 }) {
          Row() {
            Text(this.isApproval() ? '拒绝' : '暂停')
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
            Text(this.isApproval() ? '确认执行' : '立即接管')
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
