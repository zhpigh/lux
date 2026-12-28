/**
 * LuxSwitch.ets — Strategy-B Monochrome Toggle Switch (36x20vp & Compact 28x16vp).
 *
 * Dark OFF: rgba(255,255,255,0.22) track + #9A9A9A soft-gray knob (never pure white).
 * Dark ON: #F5F5F5 track + #0A0A0A knob.
 * Light OFF: rgba(15,23,42,0.18) track + #FFFFFF knob.
 * Light ON: #111318 track + #FFFFFF knob.
 *
 * License: MIT OR Apache-2.0
 */

import curves from '@ohos.curves';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxMotion
} from '../tokens/LuxTokens';

export type LuxSwitchSize = 'md' | 'sm';

@Component
export struct LuxSwitch {
  @Prop checked: boolean = false;
  @Prop switchSize: LuxSwitchSize = 'md';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop disabled: boolean = false;
  @Prop reducedMotion: boolean = false;
  @Prop accessibilityLabel: string = '';
  onToggle?: (nextValue: boolean) => void;

  private trackWidth(): number {
    return this.switchSize === 'sm' ? LuxMetrics.switchSmWidth : LuxMetrics.switchWidth;
  }

  private trackHeight(): number {
    return this.switchSize === 'sm' ? LuxMetrics.switchSmHeight : LuxMetrics.switchHeight;
  }

  private knobSize(): number {
    return this.switchSize === 'sm' ? LuxMetrics.switchSmKnobSize : LuxMetrics.switchKnobSize;
  }

  private knobOffsetX(): number {
    if (!this.checked) {
      return LuxMetrics.space0;
    }
    return this.trackWidth() - this.knobSize() - (LuxMetrics.switchPadding * 2);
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
        .backgroundColor(
          this.checked ? this.palette.switchOnKnob : this.palette.switchOffKnob
        )
        .translate({ x: this.knobOffsetX(), y: LuxMetrics.space0 })
    }
    .width(this.trackWidth())
    .height(this.trackHeight())
    .padding(LuxMetrics.switchPadding)
    .alignItems(VerticalAlign.Center)
    .justifyContent(FlexAlign.Start)
    .backgroundColor(
      this.checked ? this.palette.switchOnTrack : this.palette.switchOffTrack
    )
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
