/**
 * AboutSettingsPage.ets — Universal Settings Template #7: About (v2.0 SSOT).
 *
 * Strict lowercase brand name ("jvs"), interactive 380ms LuxBrandMotion click motion,
 * BiDi-isolated tabular-nums version metadata, MIT/Apache-2.0 clean-room licensing,
 * privacy commitment, and 1-step feedback modal.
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
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { isLuxLocaleRtl, LUX_LOCALE_CODE_KEY, luxBidiIsolateLtr, luxStr } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';

@Component
export struct AboutSettingsPage {
  @Prop appName: string = 'jvs';
  @Prop version: string = '2.0.0';
  @Prop buildNumber: string = '2026.1229';
  @Prop locale: string = 'zh-Hans';
  @Prop isPhone: boolean = false;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop reducedMotion: boolean = false;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  onSubmitFeedback?: (kind: string, message: string) => void;

  @State private feedbackOpen: boolean = false;
  @State private feedbackType: string = 'issue';
  @State private feedbackMessage: string = '';

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  private feedbackTypes(): LuxSegmentOption[] {
    const lc: string = this.activeLocale();
    return [
      { id: 'issue', label: luxUiText(lc, 'feedbackIssue') },
      { id: 'feature', label: luxUiText(lc, 'feedbackFeature') },
      { id: 'friction', label: luxUiText(lc, 'feedbackFriction') }
    ];
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: LuxMetrics.space5 }) {
          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space5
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
                Text(luxBidiIsolateLtr(`v${this.version} · Build ${this.buildNumber}`))
                  .fontSize(LuxTypography.captionSize)
                  .fontFamily(LuxTypography.fontFamilyMono)
                  .fontFeature(LuxTypography.tabularNumsFeature)
                  .fontColor(this.palette.textSecondary)
                Text(luxUiText(this.activeLocale(), 'tapBrandHint'))
                  .fontSize(LuxTypography.microSize)
                  .fontFamily(LuxTypography.fontFamilySans)
                  .fontColor(this.palette.textMuted)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              LuxButton({
                label: luxStr(this.activeLocale(), 'feedback'),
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
            .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
            .alignItems(VerticalAlign.Center)
          }

          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space2
          }) {
            LuxListRow({
              title: luxUiText(this.activeLocale(), 'nativeUiFramework'),
              valueText: luxBidiIsolateLtr('@lux-ui/harmony · ArkTS'),
              showDivider: true,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth
            })
            LuxListRow({
              title: luxStr(this.activeLocale(), 'aboutLicense'),
              valueText: luxBidiIsolateLtr('MIT OR Apache-2.0'),
              showDivider: true,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth
            })
            LuxListRow({
              title: luxStr(this.activeLocale(), 'aboutCheckUpdates'),
              valueText: luxStr(this.activeLocale(), 'aboutUpToDate'),
              showDivider: false,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth
            })
          }

          Text(luxStr(this.activeLocale(), 'aboutPrivacy'))
            .fontSize(LuxTypography.captionSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textMuted)
        }
        .width('100%')
        .constraintSize({ maxWidth: LuxMetrics.settingsMaxWidth })
        .padding(this.isPhone ? LuxMetrics.space4 : LuxMetrics.space6)
        .alignItems(HorizontalAlign.Start)
      }
      .align(Alignment.TopStart)
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)

      // 1-step feedback modal
      LuxModal({
        visible: this.feedbackOpen,
        title: luxStr(this.activeLocale(), 'feedback'),
        subtitle: luxUiText(this.activeLocale(), 'feedbackModalSubtitle'),
        cancelLabel: luxStr(this.activeLocale(), 'cancel'),
        confirmLabel: luxUiText(this.activeLocale(), 'feedbackSend'),
        confirmVariant: 'primary',
        compactMobile: this.isPhone,
        formSheet: !this.isPhone,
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
            options: this.feedbackTypes(),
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
            placeholder: luxUiText(this.activeLocale(), 'feedbackPlaceholder'),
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
