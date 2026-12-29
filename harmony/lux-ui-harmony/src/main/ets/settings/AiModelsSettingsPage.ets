/**
 * AiModelsSettingsPage.ets — Universal Settings Template #2: AI & Models (AI 与模型).
 *
 * Follows sovereign-brain-ui.md:
 * - Top single-line AI Assistant card with compact switch + unified model picker trigger & quota ring.
 * - 2-tab LuxSegmentedControl (本机工具 | 云端模型) + auto-failover switch.
 * - Multi-account entries with 3-tier honest quota progress bars & capability icons.
 * - Collapsible uninstalled local tools / unconfigured cloud vendors.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxIcon } from '../components/LuxIcon';
import { LuxPopMenu, LuxPopMenuItem } from '../components/LuxPopMenu';
import { LuxProgressBar, LuxQuotaRing } from '../components/LuxProgressBar';
import { LuxSegmentedControl, LuxSegmentOption } from '../components/LuxSegmentedControl';
import { LuxSwitch } from '../components/LuxSwitch';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxAiAccountEntry } from './LuxSettingsTypes';

const AI_TAB_OPTIONS: LuxSegmentOption[] = [
  { id: 'local', label: '本机工具' },
  { id: 'cloud', label: '云端模型' }
];

const DEFAULT_ACCOUNTS: LuxAiAccountEntry[] = [
  {
    id: 'local-1',
    providerName: 'Claude Code',
    accountLabel: '#1 主账号',
    summary: '已就绪 · 2 账号 · 每周',
    remainingPercent: 68,
    resetHint: '· 周一重置',
    enabled: true,
    isLocal: true,
    contextWindow: '200K'
  },
  {
    id: 'local-2',
    providerName: 'Codex CLI',
    accountLabel: '#1 工作账号',
    summary: '已就绪 · 5 小时窗口',
    remainingPercent: 24,
    resetHint: '· 2h 后重置',
    enabled: true,
    isLocal: true,
    contextWindow: '200K'
  },
  {
    id: 'cloud-1',
    providerName: 'Gemini API',
    accountLabel: '生产密钥',
    summary: '已配置 · 余额充足',
    remainingPercent: 86,
    resetHint: '· 月预算',
    enabled: true,
    isLocal: false,
    contextWindow: '1M'
  },
  {
    id: 'cloud-2',
    providerName: 'DeepSeek',
    accountLabel: '备用通道',
    summary: '低余额提醒',
    remainingPercent: 9,
    resetHint: '· 需充值',
    enabled: true,
    isLocal: false,
    contextWindow: '128K'
  }
];

@Component
export struct AiModelsSettingsPage {
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop reducedMotion: boolean = false;
  @Prop accounts: LuxAiAccountEntry[] = DEFAULT_ACCOUNTS;

  @State private aiEnabled: boolean = true;
  @State private activeTab: string = 'local';
  @State private autoFailover: boolean = true;
  @State private selectedModelLabel: string = 'Gemini 2.5 Pro · 中';
  @State private pickerOpen: boolean = false;
  @State private showUninstalled: boolean = false;

  private filteredAccounts(): LuxAiAccountEntry[] {
    const wantLocal: boolean = this.activeTab === 'local';
    return this.accounts.filter((acc: LuxAiAccountEntry) => acc.isLocal === wantLocal);
  }

  private modelMenuItems(): LuxPopMenuItem[] {
    return [
      { id: 'Gemini 2.5 Pro · 中', label: 'Gemini 2.5 Pro · 中', shortcut: '1M', selected: this.selectedModelLabel === 'Gemini 2.5 Pro · 中' },
      { id: 'Claude Sonnet · 高', label: 'Claude Sonnet · 高', shortcut: '200K', selected: this.selectedModelLabel === 'Claude Sonnet · 高' },
      { id: 'Codex · 自动', label: 'Codex · 自动', shortcut: '200K', selected: this.selectedModelLabel === 'Codex · 自动' }
    ];
  }

  build() {
    Scroll() {
      Column({ space: LuxMetrics.space4 }) {
        Column({ space: LuxMetrics.space1 }) {
          Text('AI 与模型')
            .fontSize(LuxTypography.pageTitleSize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
          Text('统一管理本机工具与云端模型账号，额度透明可控。')
            .fontSize(LuxTypography.captionSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textSecondary)
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        // Single-line AI Assistant master card
        LuxCard({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          cardPadding: LuxMetrics.space4
        }) {
          Row({ space: LuxMetrics.space3 }) {
            Row({ space: LuxMetrics.space2 }) {
              Text('AI 助手')
                .fontSize(LuxTypography.bodySize)
                .fontWeight(FontWeight.Medium)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textPrimary)
              LuxSwitch({
                checked: this.aiEnabled,
                switchSize: 'sm',
                palette: this.palette,
                reducedMotion: this.reducedMotion,
                accessibilityLabel: '启用 AI 助手',
                onToggle: (next: boolean) => {
                  this.aiEnabled = next;
                }
              })
              Text(this.aiEnabled ? '已启用' : '未启用')
                .fontSize(LuxTypography.captionSize)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textMuted)
            }
            .layoutWeight(1)

            if (this.aiEnabled) {
              Row({ space: LuxMetrics.space2 }) {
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
                LuxQuotaRing({
                  remainingPercent: 68,
                  palette: this.palette
                })
              }
            }
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          if (this.pickerOpen) {
            Row() {
              Blank()
              LuxPopMenu({
                visible: this.pickerOpen,
                items: this.modelMenuItems(),
                palette: this.palette,
                hairlineWidth: this.hairlineWidth,
                onSelect: (id: string) => {
                  this.selectedModelLabel = id;
                },
                onDismiss: () => {
                  this.pickerOpen = false;
                }
              })
            }
            .width('100%')
            .padding({ top: LuxMetrics.space2 })
          }
        }

        // Provider segment bar + Auto-failover toggle (aligned 28vp row)
        Row({ space: LuxMetrics.space3 }) {
          LuxSegmentedControl({
            options: AI_TAB_OPTIONS,
            selectedId: this.activeTab,
            palette: this.palette,
            reducedMotion: this.reducedMotion,
            onSelect: (id: string) => {
              this.activeTab = id;
            }
          })
          Blank()
          Row({ space: LuxMetrics.space2 }) {
            Text('额度不足自动切换')
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textSecondary)
            LuxSwitch({
              checked: this.autoFailover,
              switchSize: 'sm',
              palette: this.palette,
              reducedMotion: this.reducedMotion,
              accessibilityLabel: '额度不足自动切换',
              onToggle: (next: boolean) => {
                this.autoFailover = next;
              }
            })
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // Account cards with honest 3-tier quota bars & capability glyphs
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
                  Text(entry.accountLabel)
                    .fontSize(LuxTypography.captionSize)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textMuted)
                  Blank()
                  // Capability monochrome glyphs (Text / Brain / Eye) + context window
                  Row({ space: LuxMetrics.space1 }) {
                    LuxIcon({ name: 'text', iconSize: LuxIconMetrics.backIconSize, iconColor: this.palette.textMuted })
                    LuxIcon({ name: 'brain', iconSize: LuxIconMetrics.backIconSize, iconColor: this.palette.textMuted })
                    LuxIcon({ name: 'eye', iconSize: LuxIconMetrics.backIconSize, iconColor: this.palette.textMuted })
                    Text(entry.contextWindow)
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
                  label: entry.isLocal ? '额度' : '余额',
                  valueText: `剩 ${entry.remainingPercent}%`,
                  resetHint: entry.resetHint
                })
              }
              .width('100%')
            }
          },
          (entry: LuxAiAccountEntry) => entry.id
        )

        // Collapsible uninstalled/unconfigured section
        Row({ space: LuxMetrics.space2 }) {
          LuxIcon({
            name: this.showUninstalled ? 'chevronDown' : 'chevronRight',
            iconSize: LuxIconMetrics.backIconSize,
            iconColor: this.palette.textMuted
          })
          Text(this.activeTab === 'local' ? '未安装的本机工具' : '未配置的云端模型')
            .fontSize(LuxTypography.navItemSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textSecondary)
          Blank()
          LuxButton({
            label: '重新检测',
            icon: 'refresh',
            variant: 'ghost',
            buttonSize: 'xs',
            palette: this.palette
          })
        }
        .width('100%')
        .padding({ top: LuxMetrics.space2 })
        .onClick(() => {
          this.showUninstalled = !this.showUninstalled;
        })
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
  }
}
