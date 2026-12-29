/**
 * AboutSettingsPage.ets — Universal Settings Template #7: About (关于).
 *
 * Strict lowercase brand name ("jvs" / "ori" / "emo" / "flx" / "mgo" / "sen" / "neo"),
 * interactive 380ms LuxBrandMotion click micro-motion, tabular-nums version metadata,
 * MIT / Apache-2.0 clean-room licensing, and 1-step feedback modal trigger.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxBrandMotion } from '../components/LuxBrandMotion';
import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxListRow } from '../components/LuxListRow';
import { LuxModal } from '../components/LuxModal';
import { LuxSegmentedControl, LuxSegmentOption } from '../components/LuxSegmentedControl';
import { LuxTextInput } from '../components/LuxTextInput';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';

const FEEDBACK_TYPES: LuxSegmentOption[] = [
  { id: 'issue', label: '遇到问题' },
  { id: 'feature', label: '想要新功能' },
  { id: 'friction', label: '体验不顺手' }
];

@Component
export struct AboutSettingsPage {
  @Prop appName: string = 'jvs';
  @Prop version: string = '0.1.0';
  @Prop buildNumber: string = '2026.1229';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop reducedMotion: boolean = false;
  onSubmitFeedback?: (kind: string, message: string) => void;

  @State private feedbackOpen: boolean = false;
  @State private feedbackType: string = 'issue';
  @State private feedbackMessage: string = '';

  build() {
    Stack() {
      Scroll() {
        Column({ space: LuxMetrics.space5 }) {
          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space6
          }) {
            Row({ space: LuxMetrics.space4 }) {
              LuxBrandMotion({
                brandSize: LuxMetrics.orbDiameter,
                palette: this.palette,
                reducedMotion: this.reducedMotion
              })

              Column({ space: LuxMetrics.space1 }) {
                Text(this.appName)
                  .fontSize(LuxTypography.pageTitleSize)
                  .fontWeight(FontWeight.Medium)
                  .fontFamily(LuxTypography.fontFamilySans)
                  .fontColor(this.palette.textPrimary)
                Text(`v${this.version} · Build ${this.buildNumber}`)
                  .fontSize(LuxTypography.captionSize)
                  .fontFamily(LuxTypography.fontFamilyMono)
                  .fontFeature(LuxTypography.tabularNumsFeature)
                  .fontColor(this.palette.textSecondary)
                Text('点击标志体验 380ms 灵兽微动效')
                  .fontSize(LuxTypography.microSize)
                  .fontFamily(LuxTypography.fontFamilySans)
                  .fontColor(this.palette.textMuted)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              LuxButton({
                label: '问题与建议',
                icon: 'feedback',
                variant: 'primary',
                buttonSize: 'md',
                palette: this.palette,
                onAction: () => {
                  this.feedbackOpen = true;
                }
              })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }

          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space2
          }) {
            LuxListRow({
              title: '原生 UI 框架',
              valueText: '@lux-ui/harmony · ArkTS + ArkUI',
              showDivider: true,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth
            })
            LuxListRow({
              title: '开源许可',
              valueText: 'MIT OR Apache-2.0',
              showDivider: false,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth
            })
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

      // 1-step feedback modal (sovereign.feedback.v1)
      LuxModal({
        visible: this.feedbackOpen,
        title: '问题与建议',
        subtitle: '写一句话即可直发，默认仅附带脱敏诊断摘要。',
        cancelLabel: '取消',
        confirmLabel: '发送反馈',
        confirmVariant: 'primary',
        palette: this.palette,
        hairlineWidth: this.hairlineWidth,
        onCancel: () => {
          this.feedbackOpen = false;
        },
        onConfirm: () => {
          if (this.onSubmitFeedback) {
            this.onSubmitFeedback(this.feedbackType, this.feedbackMessage);
          }
          this.feedbackMessage = '';
          this.feedbackOpen = false;
        }
      }) {
        Column({ space: LuxMetrics.space3 }) {
          LuxSegmentedControl({
            options: FEEDBACK_TYPES,
            selectedId: this.feedbackType,
            palette: this.palette,
            fullWidth: true,
            reducedMotion: this.reducedMotion,
            onSelect: (id: string) => {
              this.feedbackType = id;
            }
          })
          LuxTextInput({
            value: this.feedbackMessage,
            placeholder: '描述你遇到的情况或想法…',
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            onValueChange: (val: string) => {
              this.feedbackMessage = val;
            }
          })
        }
        .width('100%')
      }
    }
    .width('100%')
    .height('100%')
  }
}
