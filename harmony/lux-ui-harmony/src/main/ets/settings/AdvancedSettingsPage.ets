/**
 * AdvancedSettingsPage.ets — Universal Settings Template #6: Advanced (高级).
 *
 * Progressive Disclosure: diagnostic, cache, and HarmonyOS 3.5x DPR optical guard
 * details remain collapsed by default; destructive reset requires a solid LuxModal.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxIcon } from '../components/LuxIcon';
import { LuxListRow } from '../components/LuxListRow';
import { LuxModal } from '../components/LuxModal';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';

@Component
export struct AdvancedSettingsPage {
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  onResetDefaults?: () => void;

  @State private diagnosticsExpanded: boolean = false;
  @State private confirmResetOpen: boolean = false;

  build() {
    Stack() {
      Scroll() {
        Column({ space: LuxMetrics.space4 }) {
          Column({ space: LuxMetrics.space1 }) {
            Text('高级')
              .fontSize(LuxTypography.pageTitleSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
            Text('底层运行参数与诊断工具，平时默认折叠保持安静。')
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textSecondary)
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space2
          }) {
            LuxListRow({
              title: '诊断与光学渲染详情',
              subtitle: 'HarmonyOS 3.5× DPR 实底防护与发丝线参数',
              showDivider: this.diagnosticsExpanded,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth,
              onRowClick: () => {
                this.diagnosticsExpanded = !this.diagnosticsExpanded;
              }
            }) {
              LuxIcon({
                name: this.diagnosticsExpanded ? 'chevronDown' : 'chevronRight',
                iconSize: LuxIconMetrics.backIconSize,
                iconColor: this.palette.textMuted
              })
            }

            if (this.diagnosticsExpanded) {
              Column({ space: LuxMetrics.space2 }) {
                Text(`参考像素比：${LuxHarmonyOptics.referenceDpr}× · 发丝线 ${LuxHarmonyOptics.hairlineVp} vp (${LuxHarmonyOptics.hairlinePxAt35Dpr} px)`)
                  .fontSize(LuxTypography.captionSize)
                  .fontFamily(LuxTypography.fontFamilyMono)
                  .fontFeature(LuxTypography.tabularNumsFeature)
                  .fontColor(this.palette.textSecondary)
                Text('主画布与浮层不透明度：100% 实底（防顶带漏色与文字穿透）')
                  .fontSize(LuxTypography.captionSize)
                  .fontFamily(LuxTypography.fontFamilySans)
                  .fontColor(this.palette.textSecondary)
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding({
                top: LuxMetrics.space2,
                left: LuxMetrics.space4,
                right: LuxMetrics.space4,
                bottom: LuxMetrics.space3
              })
            }
          }

          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space2
          }) {
            LuxListRow({
              title: '恢复默认设置',
              subtitle: '重置本应用的外观、侧栏宽度与常规偏好，不影响个人数据。',
              showDivider: false,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth
            }) {
              LuxButton({
                label: '恢复默认',
                variant: 'destructive',
                buttonSize: 'sm',
                palette: this.palette,
                onAction: () => {
                  this.confirmResetOpen = true;
                }
              })
            }
          }
        }
        .width('100%')
        .constraintSize({ maxWidth: LuxMetrics.settingsMaxWidth })
        .padding(LuxMetrics.space6)
        .alignItems(HorizontalAlign.Start)
      }
      .align(Alignment.TopStart)
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)

      LuxModal({
        visible: this.confirmResetOpen,
        title: '确认恢复默认设置？',
        subtitle: '将重置当前应用的界面偏好与侧栏尺寸。',
        cancelLabel: '取消',
        confirmLabel: '确认重置',
        confirmVariant: 'destructive',
        palette: this.palette,
        hairlineWidth: this.hairlineWidth,
        onCancel: () => {
          this.confirmResetOpen = false;
        },
        onConfirm: () => {
          this.confirmResetOpen = false;
          if (this.onResetDefaults) {
            this.onResetDefaults();
          }
        }
      }) {
        Text('已保存的本地账号与历史日志不会被删除。')
          .fontSize(LuxTypography.navItemSize)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.palette.textSecondary)
      }
    }
    .width('100%')
    .height('100%')
  }
}
