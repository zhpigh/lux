/**
 * McpCliSettingsPage.ets — Universal Settings Template #3: MCP & CLI (MCP 与 CLI).
 *
 * Follows sovereign-brain-ui.md §4:
 * - 3-tab LuxSegmentedControl: MCP | CLI | 权限
 * - MCP: independent Local stdio (default ON) & HTTP Service (default OFF) + one-click presets
 * - CLI: PATH status + default-collapsed capability groups
 * - Permissions: 4 equal-width radio cards (完全禁止 / 只读权限 / 请求批准 / 完全访问)
 *   + 4-column resource access table (strictly no .seg for persistent 4-level radio).
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxIcon } from '../components/LuxIcon';
import { LuxListRow } from '../components/LuxListRow';
import { LuxSegmentedControl, LuxSegmentOption } from '../components/LuxSegmentedControl';
import { LuxSwitch } from '../components/LuxSwitch';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxPermissionLevel } from './LuxSettingsTypes';

const MCP_TABS: LuxSegmentOption[] = [
  { id: 'mcp', label: 'MCP' },
  { id: 'cli', label: 'CLI' },
  { id: 'perms', label: '权限' }
];

interface PermLevelOption {
  readonly id: LuxPermissionLevel;
  readonly label: string;
  readonly desc: string;
}

const PERM_LEVELS: PermLevelOption[] = [
  { id: 'deny_all', label: '完全禁止', desc: 'AI 不可见，不可读取或执行任何操作。' },
  { id: 'read_only', label: '只读权限', desc: '仅允许读取状态、查询与导出脱敏日志。' },
  { id: 'ask_approval', label: '请求批准', desc: '常规读取放行，修改或执行前须经你确认。' },
  { id: 'full_access', label: '完全访问', desc: '允许自主调用已开启能力，高危仍受保护。' }
];

@Component
export struct McpCliSettingsPage {
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop reducedMotion: boolean = false;

  @State private activeTab: string = 'mcp';
  @State private stdioEnabled: boolean = true;
  @State private httpEnabled: boolean = false;
  @State private cliGroupExpanded: boolean = false;
  @State private globalLevel: LuxPermissionLevel = 'ask_approval';

  private currentLevelDescription(): string {
    for (let i = 0; i < PERM_LEVELS.length; i++) {
      if (PERM_LEVELS[i].id === this.globalLevel) {
        return PERM_LEVELS[i].desc;
      }
    }
    return '';
  }

  build() {
    Scroll() {
      Column({ space: LuxMetrics.space4 }) {
        Column({ space: LuxMetrics.space1 }) {
          Text('MCP 与 CLI')
            .fontSize(LuxTypography.pageTitleSize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
          Text('开放标准化本机协议接口，让人类与外部助手安全协作。')
            .fontSize(LuxTypography.captionSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textSecondary)
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        LuxSegmentedControl({
          options: MCP_TABS,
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
              title: '本地 stdio',
              subtitle: '通过本地进程通信，不监听端口（推荐）',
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
              title: 'HTTP 服务',
              subtitle: '仅绑定本机回环地址，默认关闭以缩小暴露面。',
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
              Text('一键写入客户端配置')
                .fontSize(LuxTypography.bodySize)
                .fontWeight(FontWeight.Medium)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textPrimary)
              Blank()
              LuxButton({
                label: '复制 JSON',
                icon: 'copy',
                variant: 'secondary',
                buttonSize: 'xs',
                palette: this.palette,
                hairlineWidth: this.hairlineWidth
              })
            }
            .width('100%')
          }
        } else if (this.activeTab === 'cli') {
          LuxCard({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            cardPadding: LuxMetrics.space2
          }) {
            LuxListRow({
              title: '命令行 PATH 链接',
              subtitle: '/usr/local/bin/jvs · 已连接',
              showDivider: true,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth
            }) {
              LuxButton({
                label: '重新校验',
                variant: 'secondary',
                buttonSize: 'xs',
                palette: this.palette,
                hairlineWidth: this.hairlineWidth
              })
            }

            LuxListRow({
              title: '应用设置与查询能力',
              subtitle: '点击展开查看命令与独立开关',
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
                Text('jvs status --json')
                  .fontSize(LuxTypography.captionSize)
                  .fontFamily(LuxTypography.fontFamilyMono)
                  .fontColor(this.palette.textPrimary)
                Text('读取当前在线设备与服务健康状态（只读）')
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
          // 4-level equal-width radio cards (SSOT sovereign-brain-ui.md)
          Column({ space: LuxMetrics.space3 }) {
            Text('全局默认权限')
              .fontSize(LuxTypography.bodySize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)

            Row({ space: LuxMetrics.space2 }) {
              ForEach(
                PERM_LEVELS,
                (opt: PermLevelOption) => {
                  Column({ space: LuxMetrics.space1 }) {
                    Text(opt.label)
                      .fontSize(LuxTypography.navItemSize)
                      .fontWeight(
                        this.globalLevel === opt.id ? FontWeight.Medium : FontWeight.Regular
                      )
                      .fontFamily(LuxTypography.fontFamilySans)
                      .fontColor(this.palette.textPrimary)
                  }
                  .layoutWeight(1)
                  .height(LuxMetrics.touchMinHeight)
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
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
                (opt: PermLevelOption) => opt.id
              )
            }
            .width('100%')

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
      .padding(LuxMetrics.space6)
      .alignItems(HorizontalAlign.Start)
    }
    .align(Alignment.TopStart)
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
