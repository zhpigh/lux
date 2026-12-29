/**
 * OpLogSettingsPage.ets — Universal Settings Template #5: Operation Log (v2.0 SSOT).
 *
 * Tabular-nums BiDi-isolated timestamps, LuxFilterBar (All / Human / AI / High Risk / Failed),
 * search filter, jewel severity dots, expandable details, and export action.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxFilterBar, LuxFilterOption } from '../components/LuxFilterBar';
import { LuxStatusDot } from '../components/LuxStatusDot';
import { LuxTextInput } from '../components/LuxTextInput';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { isLuxLocaleRtl, LUX_LOCALE_CODE_KEY, luxBidiIsolateLtr, luxStr } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxOpLogEntry } from './LuxSettingsTypes';

const DEFAULT_LOGS: LuxOpLogEntry[] = [
  {
    id: 'log-1',
    timestamp: '01:08:14',
    actorKind: 'human',
    action: 'switchTheme',
    target: 'themeDark',
    detail: 'appearanceDesc',
    status: 'muted'
  },
  {
    id: 'log-2',
    timestamp: '01:04:52',
    actorKind: 'ai',
    action: 'permAskApproval',
    target: 'tabMcp',
    detail: 'permAskApprovalDesc',
    highRisk: true,
    status: 'success'
  },
  {
    id: 'log-3',
    timestamp: '00:57:09',
    actorKind: 'ai',
    action: 'permDenyAll',
    target: 'settingsPermissions',
    detail: 'permDenyAllDesc',
    highRisk: true,
    failed: true,
    status: 'danger'
  }
];

@Component
export struct OpLogSettingsPage {
  @Prop locale: string = 'zh-Hans';
  @Prop isPhone: boolean = false;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop entries: LuxOpLogEntry[] = DEFAULT_LOGS;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  onExportSanitized?: () => void;

  @State private query: string = '';
  @State private activeFilter: string = 'all';
  @State private expandedId: string = '';

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  private filterOptions(): LuxFilterOption[] {
    const lc: string = this.activeLocale();
    return [
      { id: 'all', label: luxStr(lc, 'opLogAll'), count: this.entries.length },
      { id: 'human', label: luxStr(lc, 'opLogHuman') },
      { id: 'ai', label: luxStr(lc, 'opLogAi') },
      { id: 'highRisk', label: luxStr(lc, 'opLogHighRisk') },
      { id: 'failed', label: luxStr(lc, 'opLogFailed') }
    ];
  }

  private resolveEntryText(raw: string): string {
    return luxStr(this.activeLocale(), raw);
  }

  private filteredEntries(): LuxOpLogEntry[] {
    const q: string = this.query.trim().toLowerCase();
    return this.entries.filter((entry: LuxOpLogEntry) => {
      if (this.activeFilter === 'human' && entry.actorKind !== 'human') {
        return false;
      }
      if (this.activeFilter === 'ai' && entry.actorKind !== 'ai') {
        return false;
      }
      if (this.activeFilter === 'highRisk' && entry.highRisk !== true) {
        return false;
      }
      if (this.activeFilter === 'failed' && entry.failed !== true) {
        return false;
      }
      if (q.length === 0) {
        return true;
      }
      const actionTxt: string = this.resolveEntryText(entry.action).toLowerCase();
      const targetTxt: string = this.resolveEntryText(entry.target).toLowerCase();
      return actionTxt.includes(q) || targetTxt.includes(q);
    });
  }

  build() {
    Scroll() {
      Column({ space: LuxMetrics.space4 }) {
        Row() {
          Column({ space: LuxMetrics.space1 }) {
            Text(luxStr(this.activeLocale(), 'settingsOpLog'))
              .fontSize(LuxTypography.pageTitleSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
            Text(luxStr(this.activeLocale(), 'settingsOpLogSubtitle'))
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textSecondary)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          LuxButton({
            label: luxStr(this.activeLocale(), 'opLogExport'),
            variant: 'secondary',
            buttonSize: 'sm',
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            onAction: () => {
              if (this.onExportSanitized) {
                this.onExportSanitized();
              }
            }
          })
        }
        .width('100%')
        .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
        .alignItems(VerticalAlign.Center)

        LuxFilterBar({
          options: this.filterOptions(),
          selectedId: this.activeFilter,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onSelect: (id: string) => {
            this.activeFilter = id;
          }
        })

        LuxTextInput({
          value: this.query,
          placeholder: luxUiText(this.activeLocale(), 'searchOpLogPlaceholder'),
          leadingIcon: 'search',
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onValueChange: (val: string) => {
            this.query = val;
          }
        })

        LuxCard({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          cardPadding: LuxMetrics.space2
        }) {
          ForEach(
            this.filteredEntries(),
            (entry: LuxOpLogEntry, idx: number) => {
              Column({ space: LuxMetrics.space2 }) {
                Row({ space: LuxMetrics.space3 }) {
                  LuxStatusDot({ tone: entry.status, palette: this.palette })
                  Text(luxBidiIsolateLtr(entry.timestamp))
                    .fontSize(LuxTypography.captionSize)
                    .fontFamily(LuxTypography.fontFamilyMono)
                    .fontFeature(LuxTypography.tabularNumsFeature)
                    .fontColor(this.palette.textMuted)
                  Text(luxStr(this.activeLocale(), entry.actorKind === 'human' ? 'opLogHuman' : 'opLogAi'))
                    .fontSize(LuxTypography.captionSize)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textSecondary)
                  Text(this.resolveEntryText(entry.action))
                    .fontSize(LuxTypography.navItemSize)
                    .fontWeight(FontWeight.Medium)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textPrimary)
                  Text(this.resolveEntryText(entry.target))
                    .fontSize(LuxTypography.captionSize)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textSecondary)
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .width('100%')
                .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
                .padding({
                  top: LuxMetrics.space2,
                  bottom: LuxMetrics.space2,
                  left: LuxMetrics.space3,
                  right: LuxMetrics.space3
                })
                .borderRadius(LuxMetrics.radiusSm)
                .onClick(() => {
                  this.expandedId = this.expandedId === entry.id ? '' : entry.id;
                })

                if (this.expandedId === entry.id) {
                  Text(this.resolveEntryText(entry.detail))
                    .fontSize(LuxTypography.captionSize)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textSecondary)
                    .padding({
                      left: LuxMetrics.space6,
                      right: LuxMetrics.space4,
                      bottom: LuxMetrics.space2
                    })
                }

                if (idx < this.filteredEntries().length - 1) {
                  Row()
                    .width('100%')
                    .height(this.hairlineWidth)
                    .backgroundColor(this.palette.border)
                }
              }
              .width('100%')
            },
            (entry: LuxOpLogEntry) => `${entry.id}_${this.activeLocale()}`
          )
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
  }
}
