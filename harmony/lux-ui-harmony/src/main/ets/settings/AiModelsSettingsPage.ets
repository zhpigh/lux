/**
 * AiModelsSettingsPage.ets — Universal Settings Template #2: AI & Models (v2.0 SSOT).
 *
 * Follows sovereign-brain-ui.md:
 * - Top single-line AI Assistant card with compact switch + true floating LuxAdaptiveMenu picker & LuxQuotaRing.
 * - 4-level AI Thinking Effort LuxSlider (Low / Medium / High / Maximum).
 * - 2-tab LuxSegmentedControl (Local Tools | Cloud Models) + auto-failover switch.
 * - Multi-account entries with 3-tier honest quota bars, BiDi-isolated context windows & capability icons.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxIcon } from '../components/LuxIcon';
import { LuxAdaptiveMenu, LuxPopMenuItem } from '../components/LuxPopMenu';
import { LuxProgressBar, LuxQuotaRing } from '../components/LuxProgressBar';
import { LuxSegmentedControl, LuxSegmentOption } from '../components/LuxSegmentedControl';
import { LuxSlider, LuxSliderStop } from '../components/LuxSlider';
import { LuxSwitch } from '../components/LuxSwitch';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { isLuxLocaleRtl, LUX_LOCALE_CODE_KEY, luxBidiIsolateLtr, luxStr } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxAiAccountEntry } from './LuxSettingsTypes';

const DEFAULT_ACCOUNTS: LuxAiAccountEntry[] = [
  {
    id: 'local-1',
    providerName: 'Claude Code',
    accountLabel: '#1',
    summary: 'quotaWeekly',
    remainingPercent: 68,
    resetHint: '7d',
    enabled: true,
    isLocal: true,
    contextWindow: '200K'
  },
  {
    id: 'local-2',
    providerName: 'Codex CLI',
    accountLabel: '#1',
    summary: 'quotaFiveHour',
    remainingPercent: 24,
    resetHint: '2h',
    enabled: true,
    isLocal: true,
    contextWindow: '200K'
  },
  {
    id: 'cloud-1',
    providerName: 'Gemini API',
    accountLabel: '#1',
    summary: 'quotaMonthlyBudget',
    remainingPercent: 86,
    resetHint: '30d',
    enabled: true,
    isLocal: false,
    contextWindow: '1M'
  },
  {
    id: 'cloud-2',
    providerName: 'DeepSeek',
    accountLabel: '#2',
    summary: 'quotaBalance',
    remainingPercent: 9,
    resetHint: 'low',
    enabled: true,
    isLocal: false,
    contextWindow: '128K'
  }
];

@Component
export struct AiModelsSettingsPage {
  @Prop locale: string = 'zh-Hans';
  @Prop isPhone: boolean = false;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop reducedMotion: boolean = false;
  @Prop accounts: LuxAiAccountEntry[] = DEFAULT_ACCOUNTS;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';

  @State private aiEnabled: boolean = true;
  @State private activeTab: string = 'local';
  @State private autoFailover: boolean = true;
  @State private thinkingLevelIdx: number = 1;
  @State private selectedModelLabel: string = 'Gemini 2.5 Pro';
  @State private pickerOpen: boolean = false;
  @State private showUninstalled: boolean = false;

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  private tabOptions(): LuxSegmentOption[] {
    const lc: string = this.activeLocale();
    return [
      { id: 'local', label: luxStr(lc, 'aiLocalTools') },
      { id: 'cloud', label: luxStr(lc, 'aiCloudModels') }
    ];
  }

  private thinkingStops(): LuxSliderStop[] {
    const lc: string = this.activeLocale();
    return [
      { id: 'low', label: luxStr(lc, 'aiThinkingLow') },
      { id: 'medium', label: luxStr(lc, 'aiThinkingMedium') },
      { id: 'high', label: luxStr(lc, 'aiThinkingHigh') },
      { id: 'xhigh', label: luxStr(lc, 'aiThinkingXhigh') }
    ];
  }

  private filteredAccounts(): LuxAiAccountEntry[] {
    const wantLocal: boolean = this.activeTab === 'local';
    return this.accounts.filter((acc: LuxAiAccountEntry) => acc.isLocal === wantLocal);
  }

  private modelMenuItems(): LuxPopMenuItem[] {
    return [
      { id: 'Gemini 2.5 Pro', label: 'Gemini 2.5 Pro', icon: 'thirdParty.gemini', shortcut: '1M', selected: this.selectedModelLabel === 'Gemini 2.5 Pro' },
      { id: 'Claude Sonnet', label: 'Claude Sonnet', icon: 'thirdParty.claude', shortcut: '200K', selected: this.selectedModelLabel === 'Claude Sonnet' },
      { id: 'Codex', label: 'Codex', icon: 'thirdParty.openai', shortcut: '200K', selected: this.selectedModelLabel === 'Codex' }
    ];
  }

  build() {
    Scroll() {
      Column({ space: LuxMetrics.space4 }) {
        Column({ space: LuxMetrics.space1 }) {
          Text(luxStr(this.activeLocale(), 'settingsAiModels'))
            .width('100%')
            .textAlign(TextAlign.Start)
            .fontSize(LuxTypography.pageTitleSize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
          Text(luxStr(this.activeLocale(), 'settingsAiModelsSubtitle'))
            .width('100%')
            .textAlign(TextAlign.Start)
            .fontSize(LuxTypography.captionSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textSecondary)
        }
        .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        // Single-line AI Assistant master card
        LuxCard({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          cardPadding: LuxMetrics.space4
        }) {
          Column({ space: LuxMetrics.space3 }) {
            Row({ space: LuxMetrics.space3 }) {
              Row({ space: LuxMetrics.space2 }) {
                Text(luxStr(this.activeLocale(), 'aiAssistant'))
                  .fontSize(LuxTypography.bodySize)
                  .fontWeight(FontWeight.Medium)
                  .fontFamily(LuxTypography.fontFamilySans)
                  .fontColor(this.palette.textPrimary)
                LuxSwitch({
                  checked: this.aiEnabled,
                  switchSize: 'sm',
                  palette: this.palette,
                  reducedMotion: this.reducedMotion,
                  accessibilityLabel: luxStr(this.activeLocale(), 'aiAssistant'),
                  onToggle: (next: boolean) => {
                    this.aiEnabled = next;
                  }
                })
                Text(luxUiText(this.activeLocale(), this.aiEnabled ? 'enabled' : 'disabled'))
                  .fontSize(LuxTypography.captionSize)
                  .fontFamily(LuxTypography.fontFamilySans)
                  .fontColor(this.palette.textMuted)
              }
              .layoutWeight(1)

              if (this.aiEnabled) {
                Row({ space: LuxMetrics.space2 }) {
                  LuxAdaptiveMenu({
                    open: this.pickerOpen,
                    sheetTitle: luxStr(this.activeLocale(), 'settingsAiModels'),
                    isPhone: this.isPhone,
                    items: this.modelMenuItems(),
                    palette: this.palette,
                    hairlineWidth: this.hairlineWidth,
                    onOpenChange: (nextOpen: boolean) => {
                      this.pickerOpen = nextOpen;
                    },
                    onSelect: (id: string) => {
                      this.selectedModelLabel = id;
                    }
                  }) {
                    LuxButton({
                      label: this.selectedModelLabel,
                      icon: 'aiSpark',
                      variant: 'secondary',
                      buttonSize: 'sm',
                      palette: this.palette,
                      hairlineWidth: this.hairlineWidth,
                      onAction: () => {
                        this.pickerOpen = !this.pickerOpen;
                      }
                    })
                  }
                  LuxQuotaRing({
                    remainingPercent: 68,
                    palette: this.palette
                  })
                }
              }
            }
            .width('100%')
            .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
            .alignItems(VerticalAlign.Center)

            if (this.aiEnabled) {
              Row()
                .width('100%')
                .height(this.hairlineWidth)
                .backgroundColor(this.palette.border)

              Column({ space: LuxMetrics.space2 }) {
                Row() {
                  Text(luxStr(this.activeLocale(), 'aiThinkingEffort'))
                    .fontSize(LuxTypography.navItemSize)
                    .fontWeight(FontWeight.Medium)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textPrimary)
                  Blank()
                  Text(luxUiText(this.activeLocale(), 'thinkingEffortDesc'))
                    .fontSize(LuxTypography.microSize)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textMuted)
                }
                .width('100%')

                LuxSlider({
                  stops: this.thinkingStops(),
                  selectedIndex: this.thinkingLevelIdx,
                  palette: this.palette,
                  hairlineWidth: this.hairlineWidth,
                  onSelectIndex: (idx: number) => {
                    this.thinkingLevelIdx = idx;
                  }
                })
              }
              .width('100%')
            }
          }
          .width('100%')
        }

        // Provider segment bar + Auto-failover toggle
        Row({ space: LuxMetrics.space3 }) {
          LuxSegmentedControl({
            options: this.tabOptions(),
            selectedId: this.activeTab,
            palette: this.palette,
            reducedMotion: this.reducedMotion,
            onSelect: (id: string) => {
              this.activeTab = id;
            }
          })
          Blank()
          Row({ space: LuxMetrics.space2 }) {
            Text(luxStr(this.activeLocale(), 'aiAutoFailover'))
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textSecondary)
            LuxSwitch({
              checked: this.autoFailover,
              switchSize: 'sm',
              palette: this.palette,
              reducedMotion: this.reducedMotion,
              accessibilityLabel: luxStr(this.activeLocale(), 'aiAutoFailover'),
              onToggle: (next: boolean) => {
                this.autoFailover = next;
              }
            })
          }
        }
        .width('100%')
        .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
        .alignItems(VerticalAlign.Center)

        // Account cards with honest 3-tier quota bars & BiDi-safe metrics
        ForEach(
          this.filteredAccounts(),
          (entry: LuxAiAccountEntry) => {
            LuxCard({
              palette: this.palette,
              hairlineWidth: this.hairlineWidth,
              cardPadding: LuxMetrics.space4
            }) {
              Column({ space: LuxMetrics.space3 }) {
                Row({ space: LuxMetrics.space2 }) {
                  Text(entry.providerName)
                    .fontSize(LuxTypography.bodySize)
                    .fontWeight(FontWeight.Medium)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textPrimary)
                  Text(luxBidiIsolateLtr(entry.accountLabel))
                    .fontSize(LuxTypography.captionSize)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textMuted)
                  Blank()
                  Row({ space: LuxMetrics.space1 }) {
                    LuxIcon({ name: 'file', iconSize: LuxIconMetrics.backIconSize, iconColor: this.palette.textMuted })
                    LuxIcon({ name: 'brain', iconSize: LuxIconMetrics.backIconSize, iconColor: this.palette.textMuted })
                    LuxIcon({ name: 'eye', iconSize: LuxIconMetrics.backIconSize, iconColor: this.palette.textMuted })
                    Text(luxBidiIsolateLtr(entry.contextWindow))
                      .fontSize(LuxTypography.microSize)
                      .fontFamily(LuxTypography.fontFamilyMono)
                      .fontFeature(LuxTypography.tabularNumsFeature)
                      .fontColor(this.palette.textMuted)
                  }
                }
                .width('100%')

                LuxProgressBar({
                  percent: entry.remainingPercent,
                  palette: this.palette,
                  quotaMode: true,
                  label: luxStr(this.activeLocale(), entry.isLocal ? 'quotaRemaining' : 'quotaBalance'),
                  valueText: luxBidiIsolateLtr(`${entry.remainingPercent}%`),
                  resetHint: luxStr(this.activeLocale(), entry.summary)
                })
              }
              .width('100%')
            }
          },
          (entry: LuxAiAccountEntry) => `${entry.id}_${this.activeLocale()}`
        )

        // Collapsible uninstalled/unconfigured section
        Row({ space: LuxMetrics.space2 }) {
          LuxIcon({
            name: this.showUninstalled ? 'chevronDown' : 'chevronRight',
            iconSize: LuxIconMetrics.backIconSize,
            iconColor: this.palette.textMuted
          })
          Text(luxUiText(
            this.activeLocale(),
            this.activeTab === 'local' ? 'uninstalledLocalTools' : 'unconfiguredCloudModels'
          ))
            .fontSize(LuxTypography.navItemSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textSecondary)
          Blank()
          LuxButton({
            label: luxUiText(this.activeLocale(), 'rescan'),
            icon: 'refresh',
            variant: 'ghost',
            buttonSize: 'xs',
            palette: this.palette
          })
        }
        .width('100%')
        .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
        .padding({ top: LuxMetrics.space2 })
        .onClick(() => {
          this.showUninstalled = !this.showUninstalled;
        })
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
  }
}
