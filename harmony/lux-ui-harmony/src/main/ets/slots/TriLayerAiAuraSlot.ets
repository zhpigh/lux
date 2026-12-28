/**
 * TriLayerAiAuraSlot.ets — 3-Layer AI Optical Aura & Native Content Viewport Slot (sen / jvs).
 *
 * Restraint rules:
 * - Zero AI noise when idle (0% CPU, zero visible aura rings).
 * - When AI is actively operating, displays 3 concentric optical hairline aura layers
 *   around the native content container + compact human "接管" override capsule.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxStatusDot } from '../components/LuxStatusDot';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';

@Component
export struct TriLayerAiAuraSlot {
  @Prop aiActive: boolean = false;
  @Prop statusMessage: string = '正在整理当前页面摘要…';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @BuilderParam nativeContent: () => void = this.defaultContent;
  onHumanTakeover?: () => void;

  @Builder
  private defaultContent() {
    Column({ space: LuxMetrics.space2 }) {
      Text('原生内容视口槽位')
        .fontSize(LuxTypography.sectionTitleSize)
        .fontWeight(FontWeight.Medium)
        .fontFamily(LuxTypography.fontFamilySans)
        .fontColor(this.palette.textPrimary)
      Text('独立承载原生文档、空间视图或安全沙盒内容，绝不嵌套低效 iframe。')
        .fontSize(LuxTypography.captionSize)
        .fontFamily(LuxTypography.fontFamilySans)
        .fontColor(this.palette.textSecondary)
    }
    .padding(LuxMetrics.space5)
    .alignItems(HorizontalAlign.Start)
    .width('100%')
  }

  build() {
    // Layer 3 (outermost optical halo, transparent when idle)
    Column() {
      // Layer 2 (mid concentric optical aura)
      Column() {
        // Layer 1 (innermost precision frame + native content viewport)
        Stack({ alignContent: Alignment.Top }) {
          Column() {
            this.nativeContent()
          }
          .width('100%')
          .height('100%')
          .backgroundColor(this.palette.bgCard)
          .opacity(LuxHarmonyOptics.solidAlpha)
          .borderRadius(LuxMetrics.radiusMd)
          .clip(true)

          // Active AI light-weight human-override capsule (hidden when idle)
          if (this.aiActive) {
            Row({ space: LuxMetrics.space2 }) {
              LuxStatusDot({
                tone: 'info',
                palette: this.palette
              })
              Text(this.statusMessage)
                .fontSize(LuxTypography.captionSize)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textPrimary)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              LuxButton({
                label: '接管',
                variant: 'secondary',
                buttonSize: 'xs',
                palette: this.palette,
                hairlineWidth: this.hairlineWidth,
                onAction: () => {
                  if (this.onHumanTakeover) {
                    this.onHumanTakeover();
                  }
                }
              })
            }
            .height(LuxMetrics.btnMdHeight)
            .padding({ left: LuxMetrics.space3, right: LuxMetrics.space2 })
            .margin({ top: LuxMetrics.space3 })
            .backgroundColor(this.palette.bgElevated)
            .opacity(LuxHarmonyOptics.solidAlpha)
            .borderRadius(LuxMetrics.radiusCapsule)
            .border({
              width: this.hairlineWidth,
              color: this.palette.borderStrong,
              radius: LuxMetrics.radiusCapsule
            })
            .shadow({
              radius: LuxMetrics.space4,
              color: this.palette.overlayShadow,
              offsetX: LuxMetrics.space0,
              offsetY: LuxMetrics.space2
            })
          }
        }
        .width('100%')
        .height('100%')
        .borderRadius(LuxMetrics.radiusMd)
        .border({
          width: this.aiActive ? LuxMetrics.auraRingWidth : this.hairlineWidth,
          color: this.aiActive ? this.palette.statusBlue : this.palette.border,
          radius: LuxMetrics.radiusMd
        })
      }
      .width('100%')
      .height('100%')
      .padding(this.aiActive ? LuxMetrics.segPadding : LuxMetrics.space0)
      .borderRadius(LuxMetrics.radiusLg)
      .border({
        width: this.aiActive ? this.hairlineWidth : LuxMetrics.borderNone,
        color: this.aiActive ? this.palette.statusBlueSoft : this.palette.transparent,
        radius: LuxMetrics.radiusLg
      })
    }
    .width('100%')
    .height('100%')
    .padding(this.aiActive ? LuxMetrics.segPadding : LuxMetrics.space0)
    .borderRadius(LuxMetrics.radiusSheet)
    .border({
      width: this.aiActive ? this.hairlineWidth : LuxMetrics.borderNone,
      color: this.aiActive ? this.palette.border : this.palette.transparent,
      radius: LuxMetrics.radiusSheet
    })
  }
}
