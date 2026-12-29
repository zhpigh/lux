/**
 * SparklineTelemetrySlot.ets — Monochrome Hardware-Canvas Sparkline Slot (flx).
 *
 * Renders live throughput/latency curves with neutral monochrome stroke,
 * BiDi-isolated tabular-nums metrics, and 2vp quota bar (zero hardcoded CJK).
 *
 * License: MIT OR Apache-2.0
 */

import { LuxCard } from '../components/LuxCard';
import { LuxProgressBar } from '../components/LuxProgressBar';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { LUX_LOCALE_CODE_KEY, luxBidiIsolateLtr } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';

const DEFAULT_SAMPLES: number[] = [18, 22, 20, 29, 25, 34, 31, 42, 38, 36, 44, 41];

@Component
export struct SparklineTelemetrySlot {
  @Prop title: string = '';
  @Prop primaryMetric: string = '42.6 MB/s';
  @Prop secondaryMetric: string = '24 ms · JP-TYO';
  @Prop quotaPercent: number = 76;
  @Prop samples: number[] = DEFAULT_SAMPLES;
  @Prop locale: string = 'zh-Hans';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';

  private renderingSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(
    this.renderingSettings
  );

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  private drawSparkline(): void {
    const ctx: CanvasRenderingContext2D = this.canvasContext;
    const width: number = ctx.width;
    const height: number = ctx.height;
    ctx.clearRect(0, 0, width, height);

    if (this.samples.length < 2 || width <= 0 || height <= 0) {
      return;
    }

    let minVal: number = this.samples[0];
    let maxVal: number = this.samples[0];
    for (let i = 1; i < this.samples.length; i++) {
      if (this.samples[i] < minVal) {
        minVal = this.samples[i];
      }
      if (this.samples[i] > maxVal) {
        maxVal = this.samples[i];
      }
    }
    const span: number = Math.max(1, maxVal - minVal);
    const padY: number = LuxMetrics.space2;
    const usableH: number = Math.max(1, height - padY * 2);

    ctx.beginPath();
    ctx.strokeStyle = this.palette.textSecondary;
    ctx.lineWidth = LuxIconMetrics.strokeSettings;
    ctx.lineJoin = 'round';
    ctx.lineCap = 'round';

    for (let i = 0; i < this.samples.length; i++) {
      const x: number = (i / (this.samples.length - 1)) * width;
      const norm: number = (this.samples[i] - minVal) / span;
      const y: number = height - padY - norm * usableH;
      if (i === 0) {
        ctx.moveTo(x, y);
      } else {
        ctx.lineTo(x, y);
      }
    }
    ctx.stroke();
  }

  build() {
    LuxCard({
      palette: this.palette,
      hairlineWidth: this.hairlineWidth,
      cardPadding: LuxMetrics.space4
    }) {
      Column({ space: LuxMetrics.space3 }) {
        Row() {
          Text(this.title.length > 0 ? this.title : luxUiText(this.activeLocale(), 'linkThroughput'))
            .fontSize(LuxTypography.captionSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textSecondary)
          Blank()
          Text(luxBidiIsolateLtr(this.secondaryMetric))
            .fontSize(LuxTypography.captionSize)
            .fontFamily(LuxTypography.fontFamilyMono)
            .fontFeature(LuxTypography.tabularNumsFeature)
            .fontColor(this.palette.textMuted)
        }
        .width('100%')

        Text(luxBidiIsolateLtr(this.primaryMetric))
          .fontSize(LuxTypography.pageTitleSize)
          .fontWeight(FontWeight.Medium)
          .fontFamily(LuxTypography.fontFamilyMono)
          .fontFeature(LuxTypography.tabularNumsFeature)
          .fontColor(this.palette.textPrimary)

        Canvas(this.canvasContext)
          .width('100%')
          .height(LuxMetrics.sparklineHeight)
          .onReady(() => {
            this.drawSparkline();
          })

        LuxProgressBar({
          percent: this.quotaPercent,
          palette: this.palette,
          quotaMode: false,
          label: luxUiText(this.activeLocale(), 'monthlyRemaining'),
          valueText: luxBidiIsolateLtr(`${this.quotaPercent}%`)
        })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
  }
}
