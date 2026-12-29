/**
 * OpLogSettingsPage.ets — Universal Settings Template #5: Operation Log (操作日志).
 *
 * Tabular-nums timestamps, search filter, jewel severity dots,
 * expandable human-readable detail rows, and sanitized export action.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxStatusDot } from '../components/LuxStatusDot';
import { LuxTextInput } from '../components/LuxTextInput';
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
    actor: '本人',
    action: '切换外观主题',
    target: '深色模式',
    detail: '应用内主题与 HarmonyOS 3.5x 实底画布已即时同步。',
    status: 'muted'
  },
  {
    id: 'log-2',
    timestamp: '01:04:52',
    actor: '助手',
    action: '请求发送消息',
    target: '林悦 · 评审确认',
    detail: '触发 R2 高敏确认并经本人批准后完成。',
    status: 'success'
  },
  {
    id: 'log-3',
    timestamp: '00:57:09',
    actor: '助手',
    action: '已拦截越权写入',
    target: '系统受保护目录',
    detail: '受只读权限策略保护，已自动拦截，未执行任何改动。',
    status: 'danger'
  }
];

@Component
export struct OpLogSettingsPage {
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop entries: LuxOpLogEntry[] = DEFAULT_LOGS;
  onExportSanitized?: () => void;

  @State private query: string = '';
  @State private expandedId: string = '';

  private filteredEntries(): LuxOpLogEntry[] {
    const q: string = this.query.trim().toLowerCase();
    if (q.length === 0) {
      return this.entries;
    }
    return this.entries.filter((entry: LuxOpLogEntry) => {
      return (
        entry.action.toLowerCase().includes(q) ||
        entry.target.toLowerCase().includes(q) ||
        entry.actor.toLowerCase().includes(q)
      );
    });
  }

  build() {
    Scroll() {
      Column({ space: LuxMetrics.space4 }) {
        Row() {
          Column({ space: LuxMetrics.space1 }) {
            Text('操作日志')
              .fontSize(LuxTypography.pageTitleSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
            Text('记录人类与助手的关键操作轨迹，随时可回溯与脱敏导出。')
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textSecondary)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          LuxButton({
            label: '导出脱敏日志',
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
        .alignItems(VerticalAlign.Center)

        LuxTextInput({
          value: this.query,
          placeholder: '搜索操作、对象或执行者',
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
                  Text(entry.timestamp)
                    .fontSize(LuxTypography.captionSize)
                    .fontFamily(LuxTypography.fontFamilyMono)
                    .fontFeature(LuxTypography.tabularNumsFeature)
                    .fontColor(this.palette.textMuted)
                  Text(entry.actor)
                    .fontSize(LuxTypography.captionSize)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textSecondary)
                  Text(entry.action)
                    .fontSize(LuxTypography.navItemSize)
                    .fontWeight(FontWeight.Medium)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textPrimary)
                  Text(entry.target)
                    .fontSize(LuxTypography.captionSize)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textSecondary)
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .width('100%')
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
                  Text(entry.detail)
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
            (entry: LuxOpLogEntry) => entry.id
          )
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
