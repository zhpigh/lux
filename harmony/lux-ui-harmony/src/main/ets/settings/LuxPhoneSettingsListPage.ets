/**
 * LuxPhoneSettingsListPage.ets — Native Phone Inset Grouped Settings Root Screen.
 *
 * Matches iOS & Android 1:1 on HarmonyOS Phone (< 600vp):
 * - Top `< Back` button ABOVE `Large Title "Settings"` (28fp displaySize)
 * - 52vp min-height Inset Grouped card containing all 7 universal settings pages
 * - Dedicated bottom Feedback Inset Grouped card (52vp min-height)
 * - Full RTL mirroring and 30-locale live strings via LuxStrings.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxCard } from '../components/LuxCard';
import { LuxBackButton, LuxListRow } from '../components/LuxListRow';
import { LuxNavItem } from '../shell/LuxShellTypes';
import { isLuxLocaleRtl, LUX_LOCALE_CODE_KEY, luxStr } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { buildUniversalSettingsTabs, LuxSettingsTabId } from './LuxSettingsTypes';

@Component
export struct LuxPhoneSettingsListPage {
  @Prop locale: string = 'zh-Hans';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  onBack?: () => void;
  onSelectTab?: (tabId: LuxSettingsTabId) => void;
  onOpenFeedback?: () => void;

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  private settingsTabs(): LuxNavItem[] {
    return buildUniversalSettingsTabs(this.activeLocale(), false);
  }

  build() {
    Column() {
      // Top `< Back` bar ABOVE Large Title "Settings"
      Row() {
        LuxBackButton({
          label: luxStr(this.activeLocale(), 'back'),
          palette: this.palette,
          onBack: () => {
            if (this.onBack) {
              this.onBack();
            }
          }
        })
        Blank()
      }
      .width('100%')
      .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
      .height(LuxHarmonyOptics.topBandOpaqueGuardHeight)
      .padding({ left: LuxMetrics.space2, right: LuxMetrics.space4 })
      .backgroundColor(this.palette.bgCanvasMobileGrouped)
      .opacity(LuxHarmonyOptics.solidAlpha)
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column({ space: LuxMetrics.space4 }) {
          // Large Title "Settings" (28fp displaySize)
          Text(luxStr(this.activeLocale(), 'settings'))
            .textAlign(TextAlign.Start)
            .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
            .fontSize(LuxTypography.displaySize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
            .width('100%')
            .padding({ left: LuxMetrics.space1, right: LuxMetrics.space1 })

          // 52vp Inset Grouped 7-page card
          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space1,
            cardRadius: LuxMetrics.radiusMd
          }) {
            ForEach(
              this.settingsTabs(),
              (tab: LuxNavItem, idx: number) => {
                LuxListRow({
                  title: tab.label,
                  icon: tab.icon,
                  showDivider: idx < this.settingsTabs().length - 1,
                  showChevron: true,
                  minRowHeight: LuxMetrics.phoneInsetRowMinHeight,
                  palette: this.palette,
                  hairlineWidth: this.hairlineWidth,
                  onRowClick: () => {
                    if (this.onSelectTab) {
                      this.onSelectTab(tab.id as LuxSettingsTabId);
                    }
                  }
                })
              },
              (tab: LuxNavItem) => `${tab.id}_${tab.label}`
            )
          }

          // Dedicated bottom Feedback Inset Grouped card
          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space1,
            cardRadius: LuxMetrics.radiusMd
          }) {
            LuxListRow({
              title: luxStr(this.activeLocale(), 'feedback'),
              icon: 'feedback',
              showDivider: false,
              showChevron: true,
              minRowHeight: LuxMetrics.phoneInsetRowMinHeight,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth,
              onRowClick: () => {
                if (this.onOpenFeedback) {
                  this.onOpenFeedback();
                }
              }
            })
          }
        }
        .width('100%')
        .padding({
          top: LuxMetrics.space1,
          left: LuxMetrics.space4,
          right: LuxMetrics.space4,
          bottom: LuxMetrics.space6
        })
        .alignItems(HorizontalAlign.Start)
      }
      .align(Alignment.TopStart)
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.palette.bgCanvasMobileGrouped)
    .opacity(LuxHarmonyOptics.solidAlpha)
  }
}
