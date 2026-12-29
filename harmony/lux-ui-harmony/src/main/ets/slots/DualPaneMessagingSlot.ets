/**
 * DualPaneMessagingSlot.ets — Adaptive Dual-Pane Messaging Slot (emo / neo).
 *
 * Adapts automatically between Phone single-stack and Foldable/Tablet/PC dual-pane.
 * Uses soft dark-mode selected tint (never inverted white slabs) and zero cliché
 * "Enter to send" input placeholder text.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxBackButton } from '../components/LuxListRow';
import { LuxStatusDot } from '../components/LuxStatusDot';
import { LuxTextInput } from '../components/LuxTextInput';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxMessageItem, LuxMessageThread } from './LuxSlotTypes';

const DEFAULT_THREADS: LuxMessageThread[] = [
  {
    id: 'th-1',
    sender: '林悦',
    preview: '周四 14:00 评审可以直接用鸿蒙真机演示。',
    timestamp: '01:06',
    unreadCount: 2,
    channelLabel: '飞书'
  },
  {
    id: 'th-2',
    sender: '陈默',
    preview: '刚刚同步了最新的多端 Token 对齐清单。',
    timestamp: '00:48',
    unreadCount: 0,
    channelLabel: '邮件'
  }
];

const DEFAULT_MESSAGES: LuxMessageItem[] = [
  { id: 'm-1', fromSelf: false, body: '周四 14:00 评审可以直接用鸿蒙真机演示吗？', timestamp: '01:05' },
  { id: 'm-2', fromSelf: true, body: '可以，4 形态自适应与 3.5× 实底防护已全部就绪。', timestamp: '01:06' }
];

@Component
export struct DualPaneMessagingSlot {
  @Prop compactSinglePane: boolean = false;
  @Prop threads: LuxMessageThread[] = DEFAULT_THREADS;
  @Prop messages: LuxMessageItem[] = DEFAULT_MESSAGES;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  onSendMessage?: (threadId: string, text: string) => void;

  @State private activeThreadId: string = 'th-1';
  @State private mobileViewingDetail: boolean = false;
  @State private draftText: string = '';

  private activeThread(): LuxMessageThread {
    for (let i = 0; i < this.threads.length; i++) {
      if (this.threads[i].id === this.activeThreadId) {
        return this.threads[i];
      }
    }
    return this.threads[0];
  }

  private sendDraft(): void {
    const clean: string = this.draftText.trim();
    if (clean.length === 0) {
      return;
    }
    if (this.onSendMessage) {
      this.onSendMessage(this.activeThreadId, clean);
    }
    this.draftText = '';
  }

  @Builder
  private renderThreadList() {
    Scroll() {
      Column({ space: LuxMetrics.space1 }) {
        ForEach(
          this.threads,
          (thread: LuxMessageThread) => {
            Column({ space: LuxMetrics.space1 }) {
              Row({ space: LuxMetrics.space2 }) {
                Text(thread.sender)
                  .fontSize(LuxTypography.bodySize)
                  .fontWeight(FontWeight.Medium)
                  .fontFamily(LuxTypography.fontFamilySans)
                  .fontColor(this.palette.textPrimary)
                  .layoutWeight(1)
                Text(thread.timestamp)
                  .fontSize(LuxTypography.microSize)
                  .fontFamily(LuxTypography.fontFamilyMono)
                  .fontFeature(LuxTypography.tabularNumsFeature)
                  .fontColor(this.palette.textMuted)
              }
              .width('100%')

              Row({ space: LuxMetrics.space2 }) {
                Text(thread.preview)
                  .fontSize(LuxTypography.captionSize)
                  .fontFamily(LuxTypography.fontFamilySans)
                  .fontColor(this.palette.textSecondary)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .layoutWeight(1)
                if (thread.unreadCount > 0) {
                  LuxStatusDot({ tone: 'info', palette: this.palette })
                }
              }
              .width('100%')
            }
            .width('100%')
            .padding(LuxMetrics.space3)
            .borderRadius(LuxMetrics.radiusSm)
            .backgroundColor(
              thread.id === this.activeThreadId
                ? this.palette.navActive
                : this.palette.transparent
            )
            .onClick(() => {
              this.activeThreadId = thread.id;
              this.mobileViewingDetail = true;
            })
          },
          (thread: LuxMessageThread) => thread.id
        )
      }
      .width('100%')
      .padding(LuxMetrics.space2)
    }
    .align(Alignment.TopStart)
    .height('100%')
    .scrollBar(BarState.Off)
  }

  @Builder
  private renderDetailPane() {
    Column() {
      Row({ space: LuxMetrics.space2 }) {
        if (this.compactSinglePane) {
          LuxBackButton({
            label: '会话',
            palette: this.palette,
            onBack: () => {
              this.mobileViewingDetail = false;
            }
          })
        }
        Text(this.activeThread().sender)
          .fontSize(LuxTypography.bodySize)
          .fontWeight(FontWeight.Medium)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.palette.textPrimary)
          .layoutWeight(1)
        Text(this.activeThread().channelLabel)
          .fontSize(LuxTypography.microSize)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.palette.textMuted)
      }
      .width('100%')
      .height(LuxMetrics.touchMinHeight)
      .padding({ left: LuxMetrics.space4, right: LuxMetrics.space4 })
      .border({
        width: { bottom: this.hairlineWidth },
        color: this.palette.border
      })

      Scroll() {
        Column({ space: LuxMetrics.space3 }) {
          ForEach(
            this.messages,
            (msg: LuxMessageItem) => {
              Row() {
                if (msg.fromSelf) {
                  Blank()
                }
                Column({ space: LuxMetrics.space1 }) {
                  Text(msg.body)
                    .fontSize(LuxTypography.bodySize)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(
                      msg.fromSelf ? this.palette.pillActiveText : this.palette.textPrimary
                    )
                  Text(msg.timestamp)
                    .fontSize(LuxTypography.microSize)
                    .fontFamily(LuxTypography.fontFamilyMono)
                    .fontFeature(LuxTypography.tabularNumsFeature)
                    .fontColor(
                      msg.fromSelf ? this.palette.pillActiveText : this.palette.textMuted
                    )
                }
                .padding({
                  top: LuxMetrics.space2,
                  bottom: LuxMetrics.space2,
                  left: LuxMetrics.space3,
                  right: LuxMetrics.space3
                })
                .backgroundColor(
                  msg.fromSelf ? this.palette.pillActive : this.palette.bgCard2
                )
                .borderRadius(LuxMetrics.radiusMd)
                .constraintSize({ maxWidth: '80%' })
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
            },
            (msg: LuxMessageItem) => msg.id
          )
        }
        .width('100%')
        .padding(LuxMetrics.space4)
      }
      .align(Alignment.TopStart)
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      Row({ space: LuxMetrics.space2 }) {
        Column() {
          LuxTextInput({
            value: this.draftText,
            placeholder: '写一条消息…',
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            mobileTouchHeight: this.compactSinglePane,
            onValueChange: (val: string) => {
              this.draftText = val;
            },
            onSubmitValue: () => {
              this.sendDraft();
            }
          })
        }
        .layoutWeight(1)

        LuxButton({
          label: '发送',
          variant: 'primary',
          buttonSize: this.compactSinglePane ? 'mobile' : 'md',
          palette: this.palette,
          disabled: this.draftText.trim().length === 0,
          onAction: () => {
            this.sendDraft();
          }
        })
      }
      .width('100%')
      .padding(LuxMetrics.space3)
      .border({
        width: { top: this.hairlineWidth },
        color: this.palette.border
      })
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Row() {
      if (this.compactSinglePane) {
        if (this.mobileViewingDetail) {
          this.renderDetailPane()
        } else {
          this.renderThreadList()
        }
      } else {
        Column() {
          this.renderThreadList()
        }
        .width(LuxMetrics.dualListPaneWidth)
        .height('100%')
        .backgroundColor(this.palette.bgCard)

        Row()
          .width(this.hairlineWidth)
          .height('100%')
          .backgroundColor(this.palette.border)

        Column() {
          this.renderDetailPane()
        }
        .layoutWeight(1)
        .height('100%')
        .backgroundColor(this.palette.bgCanvas)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.palette.bgCard)
    .opacity(LuxHarmonyOptics.solidAlpha)
    .borderRadius(LuxMetrics.radiusMd)
    .clip(true)
    .border({
      width: this.hairlineWidth,
      color: this.palette.border,
      radius: LuxMetrics.radiusMd
    })
  }
}
