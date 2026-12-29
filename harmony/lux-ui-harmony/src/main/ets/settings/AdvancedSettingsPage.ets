/**
 * AdvancedSettingsPage.ets — Universal Settings Template #6: Advanced (v2.0 SSOT).
 *
 * Progressive Disclosure: diagnostic & display optics details remain collapsed
 * by default; destructive reset requires a 100% solid LuxModal confirmation.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxIcon } from '../components/LuxIcon';
import { LuxListRow } from '../components/LuxListRow';
import { LuxModal } from '../components/LuxModal';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { isLuxLocaleRtl, LUX_LOCALE_CODE_KEY, luxBidiIsolateLtr, luxStr } from '../tokens/LuxLocale';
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
  @Prop locale: string = 'zh-Hans';
  @Prop isPhone: boolean = false;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  onResetDefaults?: () => void;

  @State private diagnosticsExpanded: boolean = false;
  @State private confirmResetOpen: boolean = false;

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: LuxMetrics.space4 }) {
          Column({ space: LuxMetrics.space1 }) {
            Text(luxStr(this.activeLocale(), 'settingsAdvanced'))
              .width('100%')
              .textAlign(TextAlign.Start)
              .fontSize(LuxTypography.pageTitleSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
            Text(luxStr(this.activeLocale(), 'settingsAdvancedSubtitle'))
              .width('100%')
              .textAlign(TextAlign.Start)
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textSecondary)
          }
          .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space2
          }) {
            LuxListRow({
              title: luxUiText(this.activeLocale(), 'diagnosticsTitle'),
              subtitle: luxUiText(this.activeLocale(), 'diagnosticsDesc'),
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
                Text(luxBidiIsolateLtr(
                  `${LuxHarmonyOptics.referenceDpr}x DPR · ${LuxHarmonyOptics.hairlineVp} vp (${LuxHarmonyOptics.hairlinePxAt35Dpr} px)`
                ))
                  .fontSize(LuxTypography.captionSize)
                  .fontFamily(LuxTypography.fontFamilyMono)
                  .fontFeature(LuxTypography.tabularNumsFeature)
                  .fontColor(this.palette.textSecondary)
                Text(luxUiText(this.activeLocale(), 'diagnosticsOpaqueNote'))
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
              title: luxStr(this.activeLocale(), 'advResetDefaults'),
              subtitle: luxStr(this.activeLocale(), 'advResetDefaultsDesc'),
              showDivider: false,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth
            }) {
              LuxButton({
                label: luxStr(this.activeLocale(), 'reset'),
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
        .padding(this.isPhone ? LuxMetrics.space4 : LuxMetrics.space6)
        .alignItems(HorizontalAlign.Start)
      }
      .align(Alignment.TopStart)
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)

      LuxModal({
        visible: this.confirmResetOpen,
        title: luxUiText(this.activeLocale(), 'confirmResetTitle'),
        subtitle: luxStr(this.activeLocale(), 'advResetDefaultsDesc'),
        cancelLabel: luxStr(this.activeLocale(), 'cancel'),
        confirmLabel: luxStr(this.activeLocale(), 'confirm'),
        confirmVariant: 'destructive',
        compactMobile: this.isPhone,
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
        Text(luxUiText(this.activeLocale(), 'confirmResetBody'))
          .fontSize(LuxTypography.navItemSize)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.palette.textSecondary)
      }
    }
    .width('100%')
    .height('100%')
  }
}
