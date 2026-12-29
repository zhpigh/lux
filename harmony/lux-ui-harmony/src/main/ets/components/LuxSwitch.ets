/**
 * LuxSwitch.ets — Dual-Semantic Toggle Switch (36x20vp & Compact 28x16vp).
 *
 * Dual-Semantic Contract (lux-ui v2.0):
 * - tone = 'monochrome' (default, ~90% of settings rows/toggles):
 *   Dark ON: #F5F5F5 track / #0A0A0A knob; Dark OFF: rgba(255,255,255,0.22) / #9A9A9A.
 *   Light ON: #111318 track / #FFFFFF knob; Light OFF: rgba(15,23,42,0.18) / #FFFFFF.
 * - tone = 'semanticGreen' (primary master service power ONLY):
 *   Dark & Light ON: #30D158 track / ALWAYS #FFFFFF knob.
 * - RTL knob mirroring: mirrors knob start and slide direction when RTL is active.
 *
 * License: MIT OR Apache-2.0
 */

import curves from '@ohos.curves';
import { LUX_IS_RTL_KEY } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxMotion
} from '../tokens/LuxTokens';

export type LuxSwitchSize = 'md' | 'sm';
export type LuxSwitchTone = 'monochrome' | 'semanticGreen';

@Component
export struct LuxSwitch {
  @Prop checked: boolean = false;
  @Prop switchSize: LuxSwitchSize = 'md';
  @Prop tone: LuxSwitchTone = 'monochrome';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop disabled: boolean = false;
  @Prop reducedMotion: boolean = false;
  @Prop isRtl?: boolean = undefined;
  @Prop accessibilityLabel: string = '';
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  onToggle?: (nextValue: boolean) => void;

  private effectiveRtl(): boolean {
    return this.isRtl !== undefined ? this.isRtl : this.appIsRtl;
  }

  private trackWidth(): number {
    return this.switchSize === 'sm' ? LuxMetrics.switchSmWidth : LuxMetrics.switchWidth;
  }

  private trackHeight(): number {
    return this.switchSize === 'sm' ? LuxMetrics.switchSmHeight : LuxMetrics.switchHeight;
  }

  private knobSize(): number {
    return this.switchSize === 'sm' ? LuxMetrics.switchSmKnobSize : LuxMetrics.switchKnobSize;
  }

  private resolveTrackColor(): string {
    if (this.tone === 'semanticGreen') {
      return this.checked
        ? this.palette.switchGreenOnTrack
        : this.palette.switchGreenOffTrack;
    }
    return this.checked
      ? this.palette.switchMonoOnTrack
      : this.palette.switchMonoOffTrack;
  }

  private resolveKnobColor(): string {
    if (this.tone === 'semanticGreen') {
      return this.checked
        ? this.palette.switchGreenOnKnob
        : this.palette.switchGreenOffKnob;
    }
    return this.checked
      ? this.palette.switchMonoOnKnob
      : this.palette.switchMonoOffKnob;
  }

  private knobOffsetX(): number {
    if (!this.checked) {
      return LuxMetrics.space0;
    }
    const travel: number = this.trackWidth() - this.knobSize() - (LuxMetrics.switchPadding * 2);
    return this.effectiveRtl() ? -travel : travel;
  }

  private handleToggle(): void {
    if (this.disabled) {
      return;
    }
    const nextValue: boolean = !this.checked;
    if (this.reducedMotion) {
      if (this.onToggle) {
        this.onToggle(nextValue);
      }
      return;
    }
    const springCurve = curves.springCurve(
      0,
      LuxMotion.springMass,
      LuxMotion.springStiffness,
      LuxMotion.springDamping
    );
    animateTo({ duration: LuxMotion.durationFastMs, curve: springCurve }, () => {
      if (this.onToggle) {
        this.onToggle(nextValue);
      }
    });
  }

  build() {
    Row() {
      Row()
        .width(this.knobSize())
        .height(this.knobSize())
        .borderRadius(LuxMetrics.radiusCapsule)
        .backgroundColor(this.resolveKnobColor())
        .translate({ x: this.knobOffsetX(), y: LuxMetrics.space0 })
    }
    .direction(Direction.Ltr)
    .width(this.trackWidth())
    .height(this.trackHeight())
    .padding(LuxMetrics.switchPadding)
    .alignItems(VerticalAlign.Center)
    .justifyContent(this.effectiveRtl() ? FlexAlign.End : FlexAlign.Start)
    .backgroundColor(this.resolveTrackColor())
    .borderRadius(LuxMetrics.radiusCapsule)
    .opacity(this.disabled ? LuxHarmonyOptics.disabledLeafOpacity : LuxHarmonyOptics.solidAlpha)
    .enabled(!this.disabled)
    .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.96 })
    .accessibilityText(this.accessibilityLabel)
    .onClick(() => {
      this.handleToggle();
    })
  }
}
