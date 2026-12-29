/**
 * DualPaneMessagingSlot.ets — Adaptive Dual-Pane Messaging Slot (emo / neo).
 *
 * Built on the general-purpose LuxMasterDetailSplit (auto-active >= 900vp with
 * draggable divider + RTL flip; collapses cleanly to single-pane stack on Phone).
 * Uses LuxAvatar, soft dark-mode selection tint, and zero hardcoded CJK strings.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxAvatar } from '../components/LuxAvatar';
import { LuxButton } from '../components/LuxButton';
import { LuxBackButton } from '../components/LuxListRow';
import { LuxMasterDetailSplit } from '../components/LuxMasterDetailSplit';
import { LuxStatusDot } from '../components/LuxStatusDot';
import { LuxTextInput } from '../components/LuxTextInput';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { LUX_LOCALE_CODE_KEY, luxBidiIsolateLtr } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxMessageItem, LuxMessageThread } from './LuxSlotTypes';

const DEFAULT_THREADS: LuxMessageThread[] = [
  {
    id: 'th-1',
    sender: 'Lin Yue',
    preview: 'Thursday 14:00 demo is ready on HarmonyOS.',
    timestamp: '01:06',
    unreadCount: 2,
    channelLabel: 'Feishu'
  },
  {
    id: 'th-2',
    sender: 'Chen Mo',
    preview: 'Synced the v2.0 token parity checklist.',
    timestamp: '00:48',
    unreadCount: 0,
    channelLabel: 'Mail'
  }
];

const DEFAULT_MESSAGES: LuxMessageItem[] = [
  { id: 'm-1', fromSelf: false, body: 'Ready for the 3-device HarmonyOS showcase review?', timestamp: '01:05' },
  { id: 'm-2', fromSelf: true, body: 'Yes, PC 2in1, Tablet, and Phone layouts are all verified.', timestamp: '01:06' }
];

@Component
export struct DualPaneMessagingSlot {
  @Prop compactSinglePane?: boolean = undefined;
  @Prop locale: string = 'zh-Hans';
  @Prop threads: LuxMessageThread[] = DEFAULT_THREADS;
  @Prop messages: LuxMessageItem[] = DEFAULT_MESSAGES;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  onSendMessage?: (threadId: string, text: string) => void;

  @State private activeThreadId: string = 'th-1';
  @State private mobileViewingDetail: boolean = false;
  @State private draftText: string = '';

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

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
            Row({ space: LuxMetrics.space3 }) {
              LuxAvatar({
                initials: thread.sender,
                avatarSize: LuxMetrics.navItemHeight,
                statusTone: thread.unreadCount > 0 ? 'info' : undefined,
                palette: this.palette,
                hairlineWidth: this.hairlineWidth
              })

              Column({ space: LuxMetrics.space1 }) {
                Row({ space: LuxMetrics.space2 }) {
                  Text(thread.sender)
                    .fontSize(LuxTypography.bodySize)
                    .fontWeight(FontWeight.Medium)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textPrimary)
                    .layoutWeight(1)
                  Text(luxBidiIsolateLtr(thread.timestamp))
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
              .layoutWeight(1)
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
        if (this.compactSinglePane === true) {
          LuxBackButton({
            label: luxUiText(this.activeLocale(), 'conversations'),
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
                  Text(luxBidiIsolateLtr(msg.timestamp))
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
            placeholder: luxUiText(this.activeLocale(), 'writeMessagePlaceholder'),
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            mobileTouchHeight: this.compactSinglePane === true,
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
          label: luxUiText(this.activeLocale(), 'send'),
          icon: 'send',
          variant: 'primary',
          buttonSize: this.compactSinglePane === true ? 'mobile' : 'md',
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
    LuxMasterDetailSplit({
      compactSinglePane: this.compactSinglePane,
      showingDetail: this.mobileViewingDetail,
      palette: this.palette,
      hairlineWidth: this.hairlineWidth,
      masterPane: () => {
        this.renderThreadList();
      },
      detailPane: () => {
        this.renderDetailPane();
      }
    })
  }
}
