/**
 * McpCliSettingsPage.ets — Universal Settings Template #3: MCP & CLI (v2.0 SSOT).
 *
 * - 3-tab LuxSegmentedControl: MCP | CLI | Permissions
 * - MCP: Local stdio (default ON) & HTTP Service (default OFF) + one-click presets
 * - CLI: PATH status + default-collapsed capability groups
 * - Permissions: 4 equal-width radio cards localized via LuxStrings (zero hardcoded CJK).
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxIcon } from '../components/LuxIcon';
import { LuxListRow } from '../components/LuxListRow';
import { LuxSegmentedControl, LuxSegmentOption } from '../components/LuxSegmentedControl';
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
import { LuxPermissionLevel } from './LuxSettingsTypes';

interface PermLevelOption {
  readonly id: LuxPermissionLevel;
  readonly labelKey: string;
  readonly descKey: string;
}

const PERM_LEVELS: PermLevelOption[] = [
  { id: 'deny_all', labelKey: 'permDenyAll', descKey: 'permDenyAllDesc' },
  { id: 'read_only', labelKey: 'permReadOnly', descKey: 'permReadOnlyDesc' },
  { id: 'ask_approval', labelKey: 'permAskApproval', descKey: 'permAskApprovalDesc' },
  { id: 'full_access', labelKey: 'permFullAccess', descKey: 'permFullAccessDesc' }
];

@Component
export struct McpCliSettingsPage {
  @Prop locale: string = 'zh-Hans';
  @Prop isPhone: boolean = false;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop reducedMotion: boolean = false;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';

  @State private activeTab: string = 'mcp';
  @State private stdioEnabled: boolean = true;
  @State private httpEnabled: boolean = false;
  @State private cliGroupExpanded: boolean = false;
  @State private globalLevel: LuxPermissionLevel = 'ask_approval';

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  private mcpTabs(): LuxSegmentOption[] {
    const lc: string = this.activeLocale();
    return [
      { id: 'mcp', label: luxStr(lc, 'tabMcp') },
      { id: 'cli', label: luxStr(lc, 'tabCli') },
      { id: 'perms', label: luxStr(lc, 'tabPermissions') }
    ];
  }

  private currentLevelDescription(): string {
    for (let i = 0; i < PERM_LEVELS.length; i++) {
      if (PERM_LEVELS[i].id === this.globalLevel) {
        return luxStr(this.activeLocale(), PERM_LEVELS[i].descKey);
      }
    }
    return '';
  }

  build() {
    Scroll() {
      Column({ space: LuxMetrics.space4 }) {
        Column({ space: LuxMetrics.space1 }) {
          Text(luxStr(this.activeLocale(), 'settingsMcpCli'))
            .fontSize(LuxTypography.pageTitleSize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
          Text(luxStr(this.activeLocale(), 'settingsMcpCliSubtitle'))
            .fontSize(LuxTypography.captionSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textSecondary)
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        LuxSegmentedControl({
          options: this.mcpTabs(),
          selectedId: this.activeTab,
          palette: this.palette,
          reducedMotion: this.reducedMotion,
          onSelect: (id: string) => {
            this.activeTab = id;
          }
        })

        if (this.activeTab === 'mcp') {
          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space2
          }) {
            LuxListRow({
              title: luxUiText(this.activeLocale(), 'localStdio'),
              subtitle: luxUiText(this.activeLocale(), 'localStdioDesc'),
              showDivider: true,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth
            }) {
              LuxSwitch({
                checked: this.stdioEnabled,
                switchSize: 'sm',
                palette: this.palette,
                reducedMotion: this.reducedMotion,
                onToggle: (next: boolean) => {
                  this.stdioEnabled = next;
                }
              })
            }

            LuxListRow({
              title: luxUiText(this.activeLocale(), 'httpService'),
              subtitle: luxUiText(this.activeLocale(), 'httpServiceDesc'),
              showDivider: false,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth
            }) {
              LuxSwitch({
                checked: this.httpEnabled,
                switchSize: 'sm',
                palette: this.palette,
                reducedMotion: this.reducedMotion,
                onToggle: (next: boolean) => {
                  this.httpEnabled = next;
                }
              })
            }
          }

          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space4
          }) {
            Row({ space: LuxMetrics.space2 }) {
              Text(luxUiText(this.activeLocale(), 'oneClickClientConfig'))
                .fontSize(LuxTypography.bodySize)
                .fontWeight(FontWeight.Medium)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textPrimary)
              Blank()
              LuxButton({
                label: luxUiText(this.activeLocale(), 'copyJson'),
                icon: 'copy',
                variant: 'secondary',
                buttonSize: 'xs',
                palette: this.palette,
                hairlineWidth: this.hairlineWidth
              })
            }
            .width('100%')
            .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
          }
        } else if (this.activeTab === 'cli') {
          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space2
          }) {
            LuxListRow({
              title: luxUiText(this.activeLocale(), 'cliPathLink'),
              subtitle: `${luxBidiIsolateLtr('/usr/local/bin/jvs')} · ${luxStr(this.activeLocale(), 'tvConnected')}`,
              showDivider: true,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth
            }) {
              LuxButton({
                label: luxUiText(this.activeLocale(), 'reverify'),
                variant: 'secondary',
                buttonSize: 'xs',
                palette: this.palette,
                hairlineWidth: this.hairlineWidth
              })
            }

            LuxListRow({
              title: luxUiText(this.activeLocale(), 'cliAppCapabilities'),
              subtitle: luxUiText(this.activeLocale(), 'cliExpandHint'),
              showDivider: false,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth,
              onRowClick: () => {
                this.cliGroupExpanded = !this.cliGroupExpanded;
              }
            }) {
              LuxIcon({
                name: this.cliGroupExpanded ? 'chevronDown' : 'chevronRight',
                iconSize: LuxIconMetrics.backIconSize,
                iconColor: this.palette.textMuted
              })
            }

            if (this.cliGroupExpanded) {
              Column({ space: LuxMetrics.space2 }) {
                Text(luxBidiIsolateLtr('jvs status --json'))
                  .fontSize(LuxTypography.captionSize)
                  .fontFamily(LuxTypography.fontFamilyMono)
                  .fontColor(this.palette.textPrimary)
                Text(luxUiText(this.activeLocale(), 'cliStatusDesc'))
                  .fontSize(LuxTypography.captionSize)
                  .fontFamily(LuxTypography.fontFamilySans)
                  .fontColor(this.palette.textSecondary)
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding({
                left: LuxMetrics.space4,
                right: LuxMetrics.space4,
                bottom: LuxMetrics.space3
              })
            }
          }
        } else {
          Column({ space: LuxMetrics.space3 }) {
            Text(luxUiText(this.activeLocale(), 'globalDefaultPermission'))
              .fontSize(LuxTypography.bodySize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)

            Row({ space: LuxMetrics.space2 }) {
              ForEach(
                PERM_LEVELS,
                (opt: PermLevelOption) => {
                  Column({ space: LuxMetrics.space1 }) {
                    Text(luxStr(this.activeLocale(), opt.labelKey))
                      .fontSize(LuxTypography.navItemSize)
                      .fontWeight(
                        this.globalLevel === opt.id ? FontWeight.Medium : FontWeight.Regular
                      )
                      .fontFamily(LuxTypography.fontFamilySans)
                      .fontColor(this.palette.textPrimary)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                  .layoutWeight(1)
                  .height(LuxMetrics.touchMinHeight)
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                  .padding({ left: LuxMetrics.space1, right: LuxMetrics.space1 })
                  .backgroundColor(
                    this.globalLevel === opt.id
                      ? this.palette.navActive
                      : this.palette.bgCard
                  )
                  .borderRadius(LuxMetrics.radiusSm)
                  .border({
                    width: this.hairlineWidth,
                    color: this.globalLevel === opt.id
                      ? this.palette.borderStrong
                      : this.palette.border,
                    radius: LuxMetrics.radiusSm
                  })
                  .onClick(() => {
                    this.globalLevel = opt.id;
                  })
                },
                (opt: PermLevelOption) => `${opt.id}_${this.activeLocale()}`
              )
            }
            .width('100%')
            .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)

            Text(this.currentLevelDescription())
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textSecondary)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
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
