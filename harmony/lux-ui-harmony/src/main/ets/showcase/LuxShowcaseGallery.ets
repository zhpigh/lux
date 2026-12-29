/**
 * LuxShowcaseGallery.ets — Responsive 3-Form Components Gallery for LuxShowcasePage.
 *
 * - Tablet & PC 2in1: Full-width balanced 2-column grid (zero blank right void).
 * - Phone: Clean single-column layout with concise 'Lux UI' title and scrollable filter bar.
 * - Full RTL direction propagation on every Row/Flex, 8 Spirit+AI icons (22vp) + 8 flags (28vp),
 *   dual-semantic switches, structured LuxTable, LuxMarkdownView, and LuxQrCode.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxAvatar } from '../components/LuxAvatar';
import { LuxBadge, LuxKeycap } from '../components/LuxBadge';
import { LuxBrandMotion } from '../components/LuxBrandMotion';
import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxFilterBar, LuxFilterOption } from '../components/LuxFilterBar';
import { LuxIcon } from '../components/LuxIcon';
import { LuxMarkdownView } from '../components/LuxMarkdownView';
import { LuxAdaptiveMenu, LuxPopMenuItem } from '../components/LuxPopMenu';
import { LuxProgressBar } from '../components/LuxProgressBar';
import { LuxQrCode } from '../components/LuxQrCode';
import { LuxSegmentedControl, LuxSegmentOption } from '../components/LuxSegmentedControl';
import { LuxStatusDot } from '../components/LuxStatusDot';
import { LuxSwitch } from '../components/LuxSwitch';
import { LuxTable, LuxTableColumn, LuxTableRow } from '../components/LuxTable';
import { LuxTextInput } from '../components/LuxTextInput';
import { LuxFormFactor } from '../shell/LuxShellTypes';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { isLuxLocaleRtl, luxBidiIsolateLtr, luxStr } from '../tokens/LuxLocale';
import { LUX_DARK_PALETTE, LuxColorPalette, LuxMetrics, LuxTypography } from '../tokens/LuxTokens';

export type LuxCaptureState =
  | 'dark-zh'
  | 'light-zh'
  | 'dark-en'
  | 'light-en'
  | 'dark-ar-rtl'
  | 'settings-dark';

const CAPTURE_STATE_FILTERS: LuxFilterOption[] = [
  { id: 'dark-zh', label: 'dark-zh' },
  { id: 'light-zh', label: 'light-zh' },
  { id: 'dark-en', label: 'dark-en' },
  { id: 'light-en', label: 'light-en' },
  { id: 'dark-ar-rtl', label: 'dark-ar-rtl' },
  { id: 'settings-dark', label: 'settings-dark' }
];

const SHOWCASE_BRAND_KEYS: string[] = [
  'ori.markMono', 'emo.markMono', 'flx.markMono', 'jvs.markMono',
  'thirdParty.openai', 'thirdParty.claude', 'thirdParty.gemini', 'thirdParty.feishu'
];

const SHOWCASE_FLAG_KEYS: string[] = [
  'flag.CN', 'flag.US', 'flag.JP', 'flag.SG',
  'flag.KR', 'flag.DE', 'flag.GB', 'flag.AE'
];

const BRAND_ICON_SIZE_VP: number = 22;
const FLAG_ICON_SIZE_VP: number = 28;

@Component
export struct LuxShowcaseComponentsGallery {
  @Prop locale: string = 'zh-Hans';
  @Prop formFactor: LuxFormFactor = 'pc2in1';
  @Prop captureState: LuxCaptureState = 'dark-zh';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop reducedMotion: boolean = false;

  onChangeFormFactor?: (ff: LuxFormFactor) => void;
  onApplyCaptureState?: (state: LuxCaptureState) => void;
  onOpenModal?: () => void;
  onOpenSheet?: () => void;
  onOpenCmdk?: () => void;
  onNotify?: (message: string) => void;

  @State private monoSwitchOn: boolean = true;
  @State private masterPowerOn: boolean = true;
  @State private sampleInput: string = '';
  @State private menuOpen: boolean = false;
  @State private selectedNodeId: string = 'n-hk';

  private isPhone(): boolean {
    return this.formFactor === 'phone';
  }

  private layoutDir(): Direction {
    return isLuxLocaleRtl(this.locale) ? Direction.Rtl : Direction.Ltr;
  }

  private formFactorOptions(): LuxSegmentOption[] {
    return [
      { id: 'phone', label: luxUiText(this.locale, 'formPhone') },
      { id: 'tablet', label: luxUiText(this.locale, 'formTablet') },
      { id: 'pc2in1', label: luxUiText(this.locale, 'formPc') }
    ];
  }

  private demoMenuItems(): LuxPopMenuItem[] {
    return [
      { id: 'copy', label: luxUiText(this.locale, 'menuCopyLink'), icon: 'copy', shortcut: 'Ctrl+C' },
      { id: 'refresh', label: luxStr(this.locale, 'refresh'), icon: 'refresh', selected: true },
      { id: 'remove', label: luxUiText(this.locale, 'menuRemoveNode'), icon: 'trash', danger: true }
    ];
  }

  private tableColumns(): LuxTableColumn[] {
    return [
      { id: 'node', header: luxUiText(this.locale, 'tableColNode'), weight: 2 },
      { id: 'latency', header: luxUiText(this.locale, 'tableColLatency'), weight: 1, mono: true },
      { id: 'status', header: luxUiText(this.locale, 'tableColStatus'), weight: 1, alignEnd: true }
    ];
  }

  private tableRows(): LuxTableRow[] {
    return [
      { id: 'n-hk', cells: ['HK-Edge-01', luxBidiIsolateLtr('14 ms'), luxStr(this.locale, 'tvConnected')] },
      { id: 'n-jp', cells: ['JP-TYO-02', luxBidiIsolateLtr('28 ms'), luxStr(this.locale, 'tvConnected')] },
      { id: 'n-sg', cells: ['SG-Core-03', luxBidiIsolateLtr('36 ms'), luxStr(this.locale, 'tvDisconnected')] }
    ];
  }

  private sampleMarkdown(): string {
    return `## ${luxUiText(this.locale, 'markdownSampleTitle')}\n- ${luxUiText(this.locale, 'markdownSampleBullet1')}\n- ${luxUiText(this.locale, 'markdownSampleBullet2')}`;
  }

  @Builder
  private renderControlsCard() {
    LuxCard({ palette: this.palette, hairlineWidth: this.hairlineWidth }) {
      Column({ space: LuxMetrics.space3 }) {
        Row({ space: LuxMetrics.space2 }) {
          LuxBrandMotion({
            brandSize: LuxMetrics.navItemHeight,
            palette: this.palette,
            reducedMotion: this.reducedMotion,
            onBrandClick: () => { if (this.onNotify) { this.onNotify(luxUiText(this.locale, 'tapBrandHint')); } }
          })
          LuxAvatar({ initials: 'LY', statusTone: 'success', palette: this.palette, hairlineWidth: this.hairlineWidth })
          LuxBadge({ label: luxBidiIsolateLtr('v2.0'), tone: 'info', palette: this.palette })
          LuxKeycap({ label: 'Ctrl+K', palette: this.palette, hairlineWidth: this.hairlineWidth })
          Blank()
          LuxStatusDot({ tone: 'success', palette: this.palette })
          LuxStatusDot({ tone: 'warning', palette: this.palette })
          LuxStatusDot({ tone: 'danger', palette: this.palette })
        }
        .width('100%')
        .direction(this.layoutDir())
        .alignItems(VerticalAlign.Center)

        Row({ space: LuxMetrics.space3 }) {
          Column({ space: LuxMetrics.segGap }) {
            Text(luxUiText(this.locale, 'masterSwitchLabel'))
              .width('100%')
              .textAlign(TextAlign.Start)
              .fontSize(LuxTypography.navItemSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
            Text(luxUiText(this.locale, 'masterSwitchDesc'))
              .width('100%')
              .textAlign(TextAlign.Start)
              .fontSize(LuxTypography.microSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textMuted)
          }
          .direction(this.layoutDir())
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          LuxSwitch({
            checked: this.monoSwitchOn,
            tone: 'monochrome',
            palette: this.palette,
            reducedMotion: this.reducedMotion,
            onToggle: (next: boolean) => { this.monoSwitchOn = next; }
          })
          LuxSwitch({
            checked: this.masterPowerOn,
            tone: 'semanticGreen',
            palette: this.palette,
            reducedMotion: this.reducedMotion,
            onToggle: (next: boolean) => { this.masterPowerOn = next; }
          })
        }
        .width('100%')
        .direction(this.layoutDir())
        .alignItems(VerticalAlign.Center)

        LuxTextInput({
          value: this.sampleInput,
          placeholder: luxUiText(this.locale, 'searchPlaceholder'),
          leadingIcon: 'search',
          mobileTouchHeight: this.isPhone(),
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onValueChange: (val: string) => { this.sampleInput = val; }
        })

        LuxProgressBar({
          percent: 72,
          palette: this.palette,
          quotaMode: true,
          label: luxStr(this.locale, 'quotaRemaining'),
          valueText: luxBidiIsolateLtr('72%')
        })

        Flex({ wrap: FlexWrap.Wrap, alignItems: ItemAlign.Center }) {
          Row() {
            LuxButton({
              label: luxUiText(this.locale, 'primaryCta'),
              variant: 'primary',
              buttonSize: 'sm',
              palette: this.palette,
              onAction: () => { if (this.onOpenModal) { this.onOpenModal(); } }
            })
          }.margin({ right: LuxMetrics.space2, bottom: LuxMetrics.space2 })

          Row() {
            LuxAdaptiveMenu({
              open: this.menuOpen,
              sheetTitle: luxUiText(this.locale, 'openPopMenu'),
              isPhone: this.isPhone(),
              items: this.demoMenuItems(),
              palette: this.palette,
              hairlineWidth: this.hairlineWidth,
              onOpenChange: (nextOpen: boolean) => { this.menuOpen = nextOpen; },
              onSelect: (id: string) => { if (this.onNotify) { this.onNotify(id); } }
            }) {
              LuxButton({
                label: luxUiText(this.locale, 'openPopMenu'),
                icon: 'chevronDown',
                variant: 'secondary',
                buttonSize: 'sm',
                palette: this.palette,
                hairlineWidth: this.hairlineWidth,
                onAction: () => { this.menuOpen = !this.menuOpen; }
              })
            }
          }.margin({ right: LuxMetrics.space2, bottom: LuxMetrics.space2 })

          Row() {
            LuxButton({
              label: luxUiText(this.locale, 'openSheet'),
              variant: 'secondary',
              buttonSize: 'sm',
              palette: this.palette,
              hairlineWidth: this.hairlineWidth,
              onAction: () => { if (this.onOpenSheet) { this.onOpenSheet(); } }
            })
          }.margin({ right: LuxMetrics.space2, bottom: LuxMetrics.space2 })

          if (this.formFactor === 'pc2in1') {
            Row() {
              LuxButton({
                label: luxUiText(this.locale, 'openCmdk'),
                icon: 'search',
                variant: 'ghost',
                buttonSize: 'sm',
                palette: this.palette,
                onAction: () => { if (this.onOpenCmdk) { this.onOpenCmdk(); } }
              })
            }.margin({ bottom: LuxMetrics.space2 })
          }
        }
        .width('100%')
        .direction(this.layoutDir())
      }
      .width('100%')
    }
  }

  @Builder
  private renderIconsCatalogCard() {
    LuxCard({ palette: this.palette, hairlineWidth: this.hairlineWidth }) {
      Column({ space: LuxMetrics.space3 }) {
        Flex({ wrap: FlexWrap.Wrap, alignItems: ItemAlign.Center }) {
          ForEach(SHOWCASE_BRAND_KEYS, (key: string) => {
            Row() {
              LuxIcon({ name: key, iconSize: BRAND_ICON_SIZE_VP, iconColor: this.palette.textPrimary })
            }.margin({ right: LuxMetrics.space3, bottom: LuxMetrics.space2 })
          }, (key: string) => `${key}_${this.captureState}`)
        }
        .width('100%')
        .direction(this.layoutDir())

        Flex({ wrap: FlexWrap.Wrap, alignItems: ItemAlign.Center }) {
          ForEach(SHOWCASE_FLAG_KEYS, (key: string) => {
            Row() {
              LuxIcon({ name: key, iconSize: FLAG_ICON_SIZE_VP, iconColor: this.palette.textPrimary })
            }.margin({ right: LuxMetrics.space3, bottom: LuxMetrics.space2 })
          }, (key: string) => `${key}_${this.captureState}`)
        }
        .width('100%')
        .direction(this.layoutDir())
      }
      .width('100%')
    }
  }

  @Builder
  private renderDataAndNotesColumn() {
    Column({ space: LuxMetrics.space4 }) {
      LuxTable({
        columns: this.tableColumns(),
        rows: this.tableRows(),
        selectedRowId: this.selectedNodeId,
        palette: this.palette,
        hairlineWidth: this.hairlineWidth,
        onSelectRow: (id: string) => { this.selectedNodeId = id; }
      })

      LuxCard({ palette: this.palette, hairlineWidth: this.hairlineWidth }) {
        Row({ space: LuxMetrics.space4 }) {
          Column() {
            LuxMarkdownView({ markdown: this.sampleMarkdown(), palette: this.palette, hairlineWidth: this.hairlineWidth })
          }.layoutWeight(1)

          LuxQrCode({
            payload: 'lux-ui://harmony-v2/pair',
            qrSize: 96,
            caption: luxUiText(this.locale, 'qrPairHint'),
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          })
        }
        .width('100%')
        .direction(this.layoutDir())
        .alignItems(VerticalAlign.Center)
      }
    }
    .width('100%')
  }

  build() {
    Scroll() {
      Column({ space: LuxMetrics.space4 }) {
        Row({ space: LuxMetrics.space3 }) {
          Text(luxUiText(this.locale, this.isPhone() ? 'showcaseTitleCompact' : 'showcaseTitle'))
            .textAlign(TextAlign.Start)
            .fontSize(this.isPhone() ? LuxTypography.sectionTitleSize : LuxTypography.pageTitleSize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          LuxSegmentedControl({
            options: this.formFactorOptions(),
            selectedId: this.formFactor === 'foldable' ? 'tablet' : this.formFactor,
            palette: this.palette,
            reducedMotion: this.reducedMotion,
            onSelect: (id: string) => { if (this.onChangeFormFactor) { this.onChangeFormFactor(id as LuxFormFactor); } }
          })
        }
        .width('100%')
        .direction(this.layoutDir())
        .alignItems(VerticalAlign.Center)

        LuxFilterBar({
          options: CAPTURE_STATE_FILTERS,
          selectedId: this.captureState,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onSelect: (id: string) => { if (this.onApplyCaptureState) { this.onApplyCaptureState(id as LuxCaptureState); } }
        })

        if (this.isPhone()) {
          Column({ space: LuxMetrics.space4 }) {
            this.renderControlsCard()
            this.renderIconsCatalogCard()
            this.renderDataAndNotesColumn()
          }.width('100%')
        } else {
          Row({ space: LuxMetrics.space4 }) {
            Column({ space: LuxMetrics.space4 }) {
              this.renderControlsCard()
              this.renderIconsCatalogCard()
            }.layoutWeight(1).alignItems(HorizontalAlign.Start)

            Column({ space: LuxMetrics.space4 }) {
              this.renderDataAndNotesColumn()
            }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .direction(this.layoutDir())
          .alignItems(VerticalAlign.Top)
        }
      }
      .width('100%')
      .padding(this.isPhone() ? LuxMetrics.space4 : LuxMetrics.space6)
    }
    .align(Alignment.TopStart)
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
